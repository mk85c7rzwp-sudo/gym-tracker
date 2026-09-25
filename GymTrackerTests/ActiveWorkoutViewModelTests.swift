import XCTest
import SwiftData
import GymCore
@testable import GymTracker

/// Déroulé d'une séance tel que l'utilisateur le vit, à travers le ViewModel.
@MainActor
final class ActiveWorkoutViewModelTests: XCTestCase {
    private var store: TestStore!

    override func setUp() async throws {
        store = try TestStore()
    }

    override func tearDown() async throws {
        store = nil
    }

    /// Nouveau ViewModel sur le même stockage : équivaut à un redémarrage de l'app.
    private func makeViewModel() -> ActiveWorkoutViewModel {
        let notifications = NotificationService()
        let viewModel = ActiveWorkoutViewModel(
            workouts: WorkoutService(context: store.context),
            records: PersonalRecordService(context: store.context),
            restTimer: RestTimerController(context: store.context, notifications: notifications),
            notifications: notifications
        )
        viewModel.restore()
        return viewModel
    }

    func testValidatedSetIsSavedAndStartsRestTimer() throws {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))

        viewModel.validateSet()

        XCTAssertEqual(try store.count(ExerciseSet.self), 1, "La série est enregistrée immédiatement")
        XCTAssertEqual(viewModel.currentEntry?.completedSets.count, 1)
        let timer = try XCTUnwrap(viewModel.restTimer.state, "Le chrono démarre automatiquement")
        XCTAssertEqual(timer.duration, RestDuration.minutes3.timeInterval, "Repos de l'exercice")
        XCTAssertEqual(try store.count(RestTimer.self), 1, "Le chrono est persisté")
        viewModel.restTimer.cancel()
    }

    func testNextSetReusesPreviousValues() throws {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))
        viewModel.stepReps(-1, multiplier: 2)     // 10 → 8
        viewModel.stepWeight(1, multiplier: 4)    // 20 → 30 kg
        viewModel.validateSet()

        XCTAssertEqual(viewModel.draftReps, 8)
        XCTAssertEqual(viewModel.draftWeight, 30)
        XCTAssertEqual(viewModel.nextSetNumber, 2)
        viewModel.restTimer.cancel()
    }

    func testEmptySetCannotBeValidatedOrPlanned() throws {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-curl"))
        viewModel.stepReps(-1, multiplier: 50)
        XCTAssertEqual(viewModel.draftReps, 0)
        XCTAssertFalse(viewModel.canValidate)

        viewModel.validateSet()
        viewModel.addPlannedSet()
        XCTAssertEqual(try store.count(ExerciseSet.self), 0)
    }

    func testSwitchingExerciseLoadsItsOwnValues() throws {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))
        viewModel.validateSet()
        viewModel.addExercise(try store.builtIn("plank"))

        XCTAssertEqual(viewModel.tracking, .duration)
        XCTAssertEqual(viewModel.draftDuration, 30)
        XCTAssertFalse(viewModel.hasNextExercise)

        viewModel.select(try XCTUnwrap(viewModel.entries.first))
        XCTAssertEqual(viewModel.tracking, .weightReps)
        XCTAssertTrue(viewModel.hasNextExercise)
        viewModel.restTimer.cancel()
    }

    func testFinishRemovesPlannedSetsAndArchivesSession() throws {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))
        viewModel.validateSet()
        viewModel.addPlannedSet()
        XCTAssertEqual(try store.count(ExerciseSet.self), 2)

        XCTAssertTrue(viewModel.finishSession())

        XCTAssertFalse(viewModel.isActive)
        XCTAssertEqual(try store.count(ExerciseSet.self), 1, "La série prévue non faite n'est pas conservée")
        XCTAssertEqual(try store.count(RestTimer.self), 0)
        let sessions = try store.context.fetch(FetchDescriptor<WorkoutSession>())
        XCTAssertEqual(sessions.count, 1)
        XCTAssertNotNil(sessions.first?.endedAt)
    }

    func testSessionResumesAfterRelaunch() throws {
        let first = makeViewModel()
        first.startSession()
        first.addExercise(try store.builtIn("barbell-bench-press"))
        first.addExercise(try store.builtIn("pull-up"))
        first.select(try XCTUnwrap(first.entries.first))
        first.validateSet()

        // Fermeture accidentelle : un nouveau ViewModel relit l'état persisté.
        let relaunched = makeViewModel()

        XCTAssertTrue(relaunched.isActive)
        XCTAssertEqual(relaunched.session?.id, first.session?.id)
        XCTAssertEqual(relaunched.currentEntry?.displayName, "Développé couché (barre)")
        XCTAssertEqual(relaunched.currentEntry?.completedSets.count, 1)
        XCTAssertNotNil(relaunched.restTimer.state, "Le repos en cours est repris")
        first.restTimer.cancel()
        relaunched.restTimer.cancel()
    }

    func testLastPerformanceShownForNextSession() throws {
        let viewModel = makeViewModel()
        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))
        viewModel.validateSet()
        viewModel.validateSet()
        viewModel.finishSession()

        viewModel.startSession()
        viewModel.addExercise(try store.builtIn("barbell-bench-press"))
        XCTAssertEqual(viewModel.lastPerformance?.sets.count, 2)
        XCTAssertEqual(viewModel.draftReps, 10, "Première série préremplie depuis la dernière séance")
        XCTAssertEqual(viewModel.draftWeight, 20)
        viewModel.discardSession()
    }
}
