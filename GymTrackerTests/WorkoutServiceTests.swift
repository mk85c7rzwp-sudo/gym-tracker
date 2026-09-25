import XCTest
import SwiftData
import GymCore
@testable import GymTracker

@MainActor
final class WorkoutServiceTests: XCTestCase {
    private var store: TestStore!
    private var workouts: WorkoutService!
    private var records: PersonalRecordService!

    override func setUp() async throws {
        store = try TestStore()
        workouts = WorkoutService(context: store.context)
        records = PersonalRecordService(context: store.context)
    }

    override func tearDown() async throws {
        workouts = nil
        records = nil
        store = nil
    }

    func testStartSessionReusesActiveSession() {
        let first = workouts.startSession()
        let second = workouts.startSession()
        XCTAssertEqual(first.id, second.id)
        XCTAssertEqual(workouts.activeSession()?.id, first.id)
    }

    func testCompleteSetFillsPlannedSetFirst() throws {
        let bench = try store.builtIn("barbell-bench-press")
        let entry = workouts.addExercise(bench, to: workouts.startSession())

        workouts.addPlannedSet(to: entry, reps: 8, weight: 80)
        workouts.addPlannedSet(to: entry, reps: 8, weight: 80)
        workouts.completeSet(in: entry, reps: 7, weight: 82.5)

        let sets = entry.orderedSets
        XCTAssertEqual(sets.count, 2)
        XCTAssertTrue(sets[0].isCompleted)
        XCTAssertEqual(sets[0].reps, 7)
        XCTAssertEqual(sets[0].weight, 82.5)
        XCTAssertFalse(sets[1].isCompleted)
    }

    func testDurationSets() throws {
        let plank = try store.builtIn("plank")
        let entry = workouts.addExercise(plank, to: workouts.startSession())
        workouts.completeSet(in: entry, reps: 0, weight: 0, durationSeconds: 60)
        XCTAssertEqual(entry.tracking, .duration)
        XCTAssertEqual(entry.completedSets.first?.durationSeconds, 60)
        XCTAssertEqual(entry.completedSets.first?.displayComponents, ["1:00"])
    }

    func testDeleteAndMoveSetsRenumber() throws {
        let bench = try store.builtIn("barbell-bench-press")
        let entry = workouts.addExercise(bench, to: workouts.startSession())
        for reps in [10, 9, 8] { workouts.completeSet(in: entry, reps: reps, weight: 60) }

        workouts.moveSets(in: entry, from: IndexSet(integer: 2), to: 0)
        XCTAssertEqual(entry.orderedSets.map(\.reps), [8, 10, 9])

        workouts.deleteSet(entry.orderedSets[1])
        XCTAssertEqual(entry.orderedSets.map(\.reps), [8, 9])
        XCTAssertEqual(entry.orderedSets.map(\.order), [0, 1])
    }

    func testFinishSessionArchivesAndTitles() throws {
        let bench = try store.builtIn("barbell-bench-press")
        let dips = try store.builtIn("triceps-dips")
        let curl = try store.builtIn("barbell-curl")
        let bike = try store.builtIn("stationary-bike")
        let session = workouts.startSession()
        let bikeEntry = workouts.addExercise(bike, to: session)
        let benchEntry = workouts.addExercise(bench, to: session)
        let dipsEntry = workouts.addExercise(dips, to: session)
        _ = workouts.addExercise(curl, to: session) // aucune série : doit disparaître
        workouts.completeSet(in: bikeEntry, reps: 0, weight: 0, durationSeconds: 600)
        workouts.completeSet(in: bikeEntry, reps: 0, weight: 0, durationSeconds: 600)
        workouts.completeSet(in: bikeEntry, reps: 0, weight: 0, durationSeconds: 600)
        for _ in 0..<3 { workouts.completeSet(in: benchEntry, reps: 8, weight: 80) }
        workouts.completeSet(in: dipsEntry, reps: 10, weight: 0)
        workouts.addPlannedSet(to: dipsEntry, reps: 10, weight: 0)

        XCTAssertTrue(workouts.finishSession(session))
        XCTAssertNotNil(session.endedAt)
        XCTAssertEqual(session.title, "Pectoraux & Triceps", "Le cardio ne compte pas dans le titre")
        XCTAssertEqual(session.orderedEntries.count, 3)
        XCTAssertEqual(session.completedSetCount, 7)
        XCTAssertEqual(session.totalVolume, 1_920)
        XCTAssertNil(workouts.activeSession())
    }

    func testFinishingEmptySessionDeletesIt() throws {
        let session = workouts.startSession()
        XCTAssertFalse(workouts.finishSession(session))
        XCTAssertEqual(try store.count(WorkoutSession.self), 0)
    }

    func testLastPerformanceIgnoresCurrentSession() throws {
        let bench = try store.builtIn("barbell-bench-press")
        let past = workouts.startSession(at: Date(timeIntervalSinceNow: -86_400 * 3))
        let pastEntry = workouts.addExercise(bench, to: past)
        for reps in [8, 8, 7, 6] { workouts.completeSet(in: pastEntry, reps: reps, weight: 80) }
        workouts.finishSession(past)

        let current = workouts.startSession()
        let currentEntry = workouts.addExercise(bench, to: current)
        workouts.completeSet(in: currentEntry, reps: 5, weight: 100)

        let last = try XCTUnwrap(workouts.lastPerformance(for: bench, excluding: current))
        XCTAssertEqual(last.sets.map(\.reps), [8, 8, 7, 6])
        XCTAssertEqual(last.sets.map(\.weight), [80, 80, 80, 80])
        XCTAssertEqual(last.date, past.startedAt)
    }

    func testPersonalRecordsDetectImprovementAndRecompute() throws {
        let bench = try store.builtIn("barbell-bench-press")
        let entry = workouts.addExercise(bench, to: workouts.startSession())

        workouts.completeSet(in: entry, reps: 8, weight: 80)
        XCTAssertTrue(records.refresh(for: bench).isEmpty, "Pas de célébration sans historique")
        XCTAssertEqual(bench.record(.maxWeight)?.value, 80)
        XCTAssertNil(bench.record(.maxReps), "Records non pertinents pour charge × reps")

        let heavier = workouts.completeSet(in: entry, reps: 6, weight: 85)
        XCTAssertTrue(records.refresh(for: bench).contains(.maxWeight))
        XCTAssertEqual(bench.record(.maxWeight)?.value, 85)

        workouts.deleteSet(heavier)
        records.refresh(for: bench)
        XCTAssertEqual(bench.record(.maxWeight)?.value, 80)
    }

    func testRenamingExerciseDoesNotAlterHistory() throws {
        let bench = try store.builtIn("barbell-bench-press")
        let session = workouts.startSession()
        let entry = workouts.addExercise(bench, to: session)
        workouts.completeSet(in: entry, reps: 5, weight: 100)
        workouts.finishSession(session)

        bench.name = "Mon développé"
        bench.tracking = .reps
        try store.context.save()

        XCTAssertEqual(entry.displayName, "Développé couché (barre)")
        XCTAssertEqual(entry.tracking, .weightReps)
    }
}
