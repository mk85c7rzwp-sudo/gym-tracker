import XCTest
import SwiftData
import GymCore
@testable import GymTracker

/// Déroulé d'une séance tel que l'utilisateur le vit, à travers le ViewModel (docs/UX_SEANCE.md).
@MainActor
final class ActiveWorkoutViewModelTests: XCTestCase {
    private var store: TestStore!
    /// Horloge contrôlée : chaque validation avance d'une seconde, sauf si le test la fige.
    private var clock = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() async throws {
        store = try TestStore()
        clock = Date(timeIntervalSince1970: 1_800_000_000)
    }

    override func tearDown() async throws {
        store = nil
    }

    /// Nouveau ViewModel sur le même stockage : équivaut à un redémarrage de l'app.
    private func makeViewModel() -> ActiveWorkoutViewModel {
        let notifications = NotificationService()
        let now: () -> Date = { [unowned self] in self.clock }
        let viewModel = ActiveWorkoutViewModel(
            workouts: WorkoutService(context: store.context),
            records: PersonalRecordService(context: store.context),
            library: ExerciseLibraryService(context: store.context),
            restTimer: RestTimerController(context: store.context, notifications: notifications, now: now),
            notifications: notifications,
            defaults: store.defaults,
            now: now
        )
        viewModel.restore()
        return viewModel
    }

    private func startWith(_ id: String) throws -> ActiveWorkoutViewModel {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn(id))
        return viewModel
    }

    private func validate(_ viewModel: ActiveWorkoutViewModel) {
        clock += 1
        viewModel.validateSet()
    }

    // MARK: Enchaînement des séries

    func testValidatedSetIsSavedImmediately() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        XCTAssertEqual(try store.count(ExerciseSet.self), 1)
        XCTAssertEqual(viewModel.currentEntry?.completedSets.count, 1)
        XCTAssertEqual(viewModel.nextSetNumber, 2, "La série suivante est préparée")
    }

    func testNextSetReusesWeightRepsAndRIR() throws {
        let viewModel = try startWith("barbell-bench-press")
        viewModel.stepReps(-1, multiplier: 2)     // 10 → 8
        viewModel.stepWeight(1, multiplier: 4)    // 20 → 30 kg
        viewModel.toggleRIR(2)
        validate(viewModel)

        XCTAssertEqual(viewModel.draftReps, 8)
        XCTAssertEqual(viewModel.draftWeight, 30)
        XCTAssertEqual(viewModel.draftRIR, 2)
        XCTAssertEqual(viewModel.draftSummary, "30 kg × 8 · RIR 2")

        for _ in 0..<5 { validate(viewModel) }
        XCTAssertEqual(viewModel.currentEntry?.completedSets.count, 6, "Nombre de séries illimité, sans création manuelle")
        XCTAssertEqual(viewModel.currentEntry?.completedSets.map(\.rir), Array(repeating: 2, count: 6))
    }

    func testRIRIsOptionalAndCanBeCleared() throws {
        let viewModel = try startWith("barbell-bench-press")
        XCTAssertNil(viewModel.draftRIR, "Non renseigné par défaut")
        viewModel.toggleRIR(3)
        viewModel.toggleRIR(3)
        XCTAssertNil(viewModel.draftRIR, "Un second tap sur la même pastille efface")
        validate(viewModel)
        XCTAssertNil(viewModel.currentEntry?.completedSets.first?.rir)
    }

    func testRIRHiddenForDurationAndIgnoredWhenDisabled() throws {
        let plank = try startWith("plank")
        XCTAssertFalse(plank.isRIRApplicable)

        store.defaults.set(false, forKey: AppSettings.rirEnabledKey)
        let viewModel = try startWith("barbell-curl")
        viewModel.toggleRIR(1)
        validate(viewModel)
        XCTAssertNil(viewModel.currentEntry?.completedSets.first?.rir, "RIR désactivé : non enregistré")
    }

    func testDoubleValidationCreatesOneSet() throws {
        let viewModel = try startWith("barbell-bench-press")
        clock += 1
        viewModel.validateSet()
        clock += 0.2
        viewModel.validateSet()
        XCTAssertEqual(try store.count(ExerciseSet.self), 1)
        clock += 1
        viewModel.validateSet()
        XCTAssertEqual(try store.count(ExerciseSet.self), 2)
    }

    func testUndoRemovesLastSetAndRestoresValues() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        viewModel.stepWeight(1, multiplier: 2)    // 20 → 25 kg
        viewModel.toggleRIR(1)
        validate(viewModel)
        XCTAssertEqual(viewModel.undoable?.setNumber, 2)

        viewModel.undoLastValidation()

        XCTAssertNil(viewModel.undoable)
        XCTAssertEqual(viewModel.currentEntry?.completedSets.count, 1)
        XCTAssertEqual(try store.count(ExerciseSet.self), 1)
        XCTAssertEqual(viewModel.nextSetNumber, 2)
        XCTAssertEqual(viewModel.draftWeight, 25, "Les valeurs annulées reviennent dans les contrôles")
        XCTAssertEqual(viewModel.draftRIR, 1)
    }

    func testEmptySetCannotBeValidated() throws {
        let viewModel = try startWith("barbell-curl")
        viewModel.stepReps(-1, multiplier: 50)
        XCTAssertFalse(viewModel.canValidate)
        validate(viewModel)
        XCTAssertEqual(try store.count(ExerciseSet.self), 0)
    }

    // MARK: Repos

    func testRestDoesNotStartOnValidation() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        XCTAssertNil(viewModel.restTimer.state, "Pas de démarrage automatique")
        XCTAssertTrue(viewModel.isRestPromptVisible, "Le bouton « Démarrer le repos » apparaît")
        XCTAssertEqual(try store.count(RestTimer.self), 0)
    }

    func testRestStartsOnlyOnStartRest() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        viewModel.startRest()

        let state = try XCTUnwrap(viewModel.restTimer.state)
        XCTAssertEqual(state.duration, RestDuration.minutes3.timeInterval, "Repos de l'exercice")
        XCTAssertFalse(viewModel.isRestPromptVisible)
        XCTAssertEqual(try store.count(RestTimer.self), 1, "Le chrono est persisté")

        validate(viewModel)
        XCTAssertNil(viewModel.restTimer.state, "Valider une nouvelle série termine le repos")
    }

    func testRestDurationIsStoredOnExerciseAndUsedForAllSets() throws {
        let viewModel = try startWith("barbell-bench-press")
        let bench = try store.builtIn("barbell-bench-press")
        viewModel.setRestDuration(.minute1_30)
        XCTAssertEqual(bench.restDuration, .minute1_30, "Enregistré sur l'exercice")
        XCTAssertTrue(bench.isCustomized)

        for _ in 0..<3 {
            validate(viewModel)
            viewModel.startRest()
            XCTAssertEqual(viewModel.restTimer.state?.duration, 90)
        }

        // Séance suivante : même durée.
        viewModel.finishSession()
        let next = try startWith("barbell-bench-press")
        XCTAssertEqual(next.currentRestDuration, .minute1_30)
    }

    func testPlusMinus15DoNotChangeStoredDuration() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        viewModel.startRest()
        viewModel.restTimer.add(seconds: 15)
        viewModel.restTimer.add(seconds: 15)
        viewModel.restTimer.add(seconds: -15)
        XCTAssertEqual(viewModel.restTimer.state?.remaining(at: clock), 195)
        XCTAssertEqual(try store.builtIn("barbell-bench-press").restDuration, .minutes3)

        clock += 30
        viewModel.restartRest()
        XCTAssertEqual(viewModel.restTimer.state?.remaining(at: clock), 180, "Recommencer repart de la durée initiale")
    }

    func testPauseResumeAndOvertime() throws {
        let viewModel = try startWith("barbell-curl")   // repos 1 min 30
        validate(viewModel)
        viewModel.startRest()
        clock += 30
        viewModel.restTimer.togglePause()
        XCTAssertEqual(viewModel.restTimer.phase(at: clock), .paused)
        clock += 300
        XCTAssertEqual(viewModel.restTimer.state?.remaining(at: clock), 60)
        viewModel.restTimer.togglePause()
        clock += 102
        XCTAssertEqual(viewModel.restTimer.phase(at: clock), .overtime)
        XCTAssertEqual(viewModel.restTimer.state?.overtime(at: clock), 42)

        viewModel.stopRest()
        XCTAssertNil(viewModel.restTimer.state)
        XCTAssertEqual(try store.count(RestTimer.self), 0)
    }

    func testRestTimerSurvivesExerciseChange() throws {
        let viewModel = try startWith("barbell-bench-press")
        viewModel.addExercise(try store.builtIn("pull-up"))
        viewModel.select(try XCTUnwrap(viewModel.entries.first))
        validate(viewModel)
        viewModel.startRest()
        viewModel.goToNextExercise()
        XCTAssertEqual(viewModel.currentEntry?.displayName, "Tractions pronation")
        XCTAssertNotNil(viewModel.restTimer.state)
    }

    // MARK: Séance

    func testSwitchingExerciseLoadsItsOwnValues() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        viewModel.addExercise(try store.builtIn("plank"))

        XCTAssertEqual(viewModel.tracking, .duration)
        XCTAssertEqual(viewModel.draftDuration, 30)
        XCTAssertFalse(viewModel.hasNextExercise)

        viewModel.select(try XCTUnwrap(viewModel.entries.first))
        XCTAssertEqual(viewModel.tracking, .weightReps)
        XCTAssertEqual(viewModel.nextEntry?.displayName, "Gainage planche")
    }

    func testFinishArchivesSessionAndStopsRest() throws {
        let viewModel = try startWith("barbell-bench-press")
        validate(viewModel)
        viewModel.startRest()

        XCTAssertTrue(viewModel.finishSession())

        XCTAssertFalse(viewModel.isActive)
        XCTAssertNil(viewModel.restTimer.state)
        XCTAssertEqual(try store.count(RestTimer.self), 0)
        let sessions = try store.context.fetch(FetchDescriptor<WorkoutSession>())
        XCTAssertEqual(sessions.count, 1)
        XCTAssertNotNil(sessions.first?.endedAt)
    }

    func testSessionResumesAfterRelaunch() throws {
        let first = try startWith("barbell-bench-press")
        first.addExercise(try store.builtIn("pull-up"))
        first.select(try XCTUnwrap(first.entries.first))
        validate(first)
        first.startRest()

        let relaunched = makeViewModel()

        XCTAssertTrue(relaunched.isActive)
        XCTAssertEqual(relaunched.session?.id, first.session?.id)
        XCTAssertEqual(relaunched.currentEntry?.displayName, "Développé couché (barre)")
        XCTAssertEqual(relaunched.currentEntry?.completedSets.count, 1)
        XCTAssertNotNil(relaunched.restTimer.state, "Le repos en cours est repris")
        first.restTimer.cancel()
        relaunched.restTimer.cancel()
    }

    func testLastPerformanceAndPreviousColumn() throws {
        let viewModel = try startWith("barbell-bench-press")
        viewModel.toggleRIR(2)
        validate(viewModel)
        validate(viewModel)
        viewModel.finishSession()

        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))
        XCTAssertEqual(viewModel.lastPerformance?.sets.count, 2)
        XCTAssertEqual(viewModel.previousSummary(rank: 1), "20 × 10 @2")
        XCTAssertNil(viewModel.previousSummary(rank: 3))
        XCTAssertEqual(viewModel.draftRIR, 2, "Première série préremplie depuis la dernière séance")
        viewModel.discardSession()
    }

    // MARK: Répéter une séance

    func testRepeatSessionKeepsOriginalAndCopiesNoSets() throws {
        let viewModel = try startWith("barbell-bench-press")
        viewModel.addExercise(try store.builtIn("pull-up"))
        viewModel.select(try XCTUnwrap(viewModel.entries.first))
        validate(viewModel)
        validate(viewModel)
        viewModel.goToNextExercise()
        validate(viewModel)
        let source = try XCTUnwrap(viewModel.session)
        viewModel.finishSession()
        let sourceSetIDs = source.completedSets.map(\.id)

        XCTAssertTrue(viewModel.repeatSession(source))

        let copy = try XCTUnwrap(viewModel.session)
        XCTAssertNotEqual(copy.id, source.id)
        XCTAssertEqual(copy.orderedEntries.map(\.displayName), ["Développé couché (barre)", "Tractions pronation"])
        XCTAssertEqual(copy.completedSetCount, 0, "Les séries passées ne sont pas recopiées")
        XCTAssertEqual(viewModel.nextSetNumber, 1)
        XCTAssertEqual(viewModel.lastPerformance?.sets.count, 2, "Elles servent de référence")
        XCTAssertEqual(source.completedSets.map(\.id), sourceSetIDs, "Séance d'origine inchangée")
        XCTAssertNotNil(source.endedAt)
        XCTAssertFalse(viewModel.repeatSession(source), "Refusé pendant une séance en cours")
        viewModel.discardSession()
    }
}
