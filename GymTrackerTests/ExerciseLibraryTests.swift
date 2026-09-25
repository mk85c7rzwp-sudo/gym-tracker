import XCTest
import SwiftData
import GymCore
@testable import GymTracker

@MainActor
final class ExerciseLibraryTests: XCTestCase {
    // MARK: Seed versionné

    func testFirstLaunchInstallsWholeCatalog() throws {
        let store = try TestStore()
        XCTAssertEqual(try store.count(Exercise.self), ExerciseCatalog.all.count)
        XCTAssertEqual(store.defaults.integer(forKey: ExerciseLibrarySeeder.versionKey), ExerciseCatalog.version)
    }

    func testSyncIsIdempotent() throws {
        let store = try TestStore()
        let plan = ExerciseLibrarySeeder.sync(context: store.context, defaults: store.defaults)
        XCTAssertTrue(plan.isEmpty)
        // Même si la version stockée est perdue, aucun doublon n'est créé.
        store.defaults.removeObject(forKey: ExerciseLibrarySeeder.versionKey)
        ExerciseLibrarySeeder.sync(context: store.context, defaults: store.defaults)
        XCTAssertEqual(try store.count(Exercise.self), ExerciseCatalog.all.count)
    }

    func testLibraryUpdateAddsNewAndPreservesCustomizations() throws {
        let store = try TestStore(seed: false)
        let v1 = [
            ExerciseDefinition(id: "a", name: "A", primaryMuscle: .chest, equipment: .barbell, movement: .horizontalPush),
            ExerciseDefinition(id: "b", name: "B", primaryMuscle: .back, equipment: .cable, movement: .verticalPull)
        ]
        ExerciseLibrarySeeder.sync(context: store.context, defaults: store.defaults, definitions: v1, version: 1)
        let a = try store.builtIn("a")
        let b = try store.builtIn("b")
        b.name = "B perso"
        b.isCustomized = true
        b.notes = "Siège cran 4"
        a.isHidden = true
        try store.context.save()

        let v2 = [
            ExerciseDefinition(id: "a", name: "A v2", primaryMuscle: .chest, equipment: .barbell, movement: .horizontalPush),
            ExerciseDefinition(id: "b", name: "B v2", primaryMuscle: .back, equipment: .cable, movement: .verticalPull),
            ExerciseDefinition(id: "c", name: "C", primaryMuscle: .quads, equipment: .machine, movement: .squat)
        ]
        let plan = ExerciseLibrarySeeder.sync(context: store.context, defaults: store.defaults, definitions: v2, version: 2)

        XCTAssertEqual(plan.toInsert.map(\.id), ["c"])
        XCTAssertEqual(try store.count(Exercise.self), 3)
        XCTAssertEqual(a.name, "A v2", "Valeurs d'origine mises à jour")
        XCTAssertTrue(a.isHidden, "L'état masqué est conservé")
        XCTAssertEqual(b.name, "B perso", "La personnalisation est conservée")
        XCTAssertEqual(b.notes, "Siège cran 4")
    }

    func testLibraryUpdateKeepsCustomExercisesAndHistory() throws {
        let store = try TestStore(seed: false)
        let v1 = [ExerciseDefinition(id: "a", name: "A", primaryMuscle: .chest, equipment: .barbell, movement: .horizontalPush)]
        ExerciseLibrarySeeder.sync(context: store.context, defaults: store.defaults, definitions: v1, version: 1)

        let custom = Exercise(name: "Perso", primaryMuscle: .biceps, equipment: .cable, movement: .elbowFlexion, tracking: .weightReps)
        store.context.insert(custom)
        let workouts = WorkoutService(context: store.context)
        let session = workouts.startSession()
        workouts.completeSet(in: workouts.addExercise(try store.builtIn("a"), to: session), reps: 5, weight: 100)
        workouts.completeSet(in: workouts.addExercise(custom, to: session), reps: 12, weight: 20)
        workouts.finishSession(session)

        let v2 = v1 + [ExerciseDefinition(id: "b", name: "B", primaryMuscle: .back, equipment: .cable, movement: .verticalPull)]
        ExerciseLibrarySeeder.sync(context: store.context, defaults: store.defaults, definitions: v2, version: 2)

        XCTAssertEqual(try store.count(Exercise.self), 3)
        XCTAssertEqual(custom.name, "Perso")
        XCTAssertEqual(try store.count(WorkoutSession.self), 1)
        XCTAssertEqual(session.completedSetCount, 2)
    }

    // MARK: Personnalisation

    func testEditingBuiltInMarksCustomizedAndRestoreResets() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let bench = try store.builtIn("barbell-bench-press")

        let editor = ExerciseEditorViewModel(exercise: bench)
        editor.selectRest(.minutes2)
        editor.notes = "Prise 81 cm"
        editor.save(in: store.context, library: library)
        XCTAssertTrue(bench.isCustomized)
        XCTAssertEqual(bench.builtInID, "barbell-bench-press", "L'identifiant est conservé")

        library.restoreDefaults(bench)
        XCTAssertFalse(bench.isCustomized)
        XCTAssertEqual(bench.restDuration, .minutes3)
        XCTAssertEqual(bench.notes, "Prise 81 cm", "Les notes survivent à la restauration")
    }

    func testEditingOnlyNotesDoesNotMarkCustomized() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let squat = try store.builtIn("barbell-back-squat")
        let editor = ExerciseEditorViewModel(exercise: squat)
        editor.notes = "Chaussures d'haltéro"
        editor.save(in: store.context, library: library)
        XCTAssertFalse(squat.isCustomized)
    }

    func testCreateCustomExerciseWithSmartDefaults() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let editor = ExerciseEditorViewModel()
        editor.name = "Tirage Kelso"
        editor.selectPrimary(.traps)
        editor.selectEquipment(.dumbbell)
        editor.selectMovement(.horizontalPull)
        XCTAssertEqual(editor.weightIncrement, 2)
        XCTAssertEqual(editor.restDuration, .minutes2)
        XCTAssertEqual(editor.tracking, .weightReps)

        let exercise = try XCTUnwrap(editor.save(in: store.context, library: library))
        XCTAssertFalse(exercise.isBuiltIn)
        XCTAssertFalse(exercise.isCustomized)
    }

    // MARK: Masquer / supprimer / archiver

    func testRemovingBuiltInOnlyHidesIt() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let curl = try store.builtIn("barbell-curl")
        XCTAssertEqual(library.remove(curl), .hidden)
        XCTAssertTrue(curl.isHidden)
        XCTAssertEqual(try store.count(Exercise.self), ExerciseCatalog.all.count)
    }

    func testUnusedCustomExerciseIsDeleted() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let custom = Exercise(name: "Perso", primaryMuscle: .biceps, equipment: .cable, movement: .elbowFlexion, tracking: .weightReps)
        store.context.insert(custom)
        XCTAssertEqual(library.remove(custom), .deleted)
        XCTAssertEqual(try store.count(Exercise.self), ExerciseCatalog.all.count)
    }

    func testUsedCustomExerciseIsArchivedAndHistoryKept() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let workouts = WorkoutService(context: store.context)
        let custom = Exercise(name: "Perso", primaryMuscle: .biceps, equipment: .cable, movement: .elbowFlexion, tracking: .weightReps)
        store.context.insert(custom)
        let session = workouts.startSession()
        let entry = workouts.addExercise(custom, to: session)
        workouts.completeSet(in: entry, reps: 12, weight: 20)
        workouts.finishSession(session)

        XCTAssertEqual(library.remove(custom), .archived)
        XCTAssertTrue(custom.isArchived)
        XCTAssertEqual(session.completedSetCount, 1)
        XCTAssertEqual(entry.displayName, "Perso")
    }

    func testDuplicateCreatesCustomCopy() throws {
        let store = try TestStore()
        let library = ExerciseLibraryService(context: store.context)
        let row = try store.builtIn("barbell-row")
        let copy = library.duplicate(row)
        XCTAssertNil(copy.builtInID)
        XCTAssertEqual(copy.name, "Rowing barre pronation (copie)")
        XCTAssertEqual(copy.primaryMuscle, row.primaryMuscle)
        XCTAssertEqual(library.duplicate(row).name, "Rowing barre pronation (copie) 2")
    }
}
