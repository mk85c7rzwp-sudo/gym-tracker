import XCTest
@testable import GymCore

final class TrackingTests: XCTestCase {
    private let fr = Locale(identifier: "fr_FR")

    func testTrackingFlags() {
        XCTAssertTrue(TrackingMode.weightReps.usesWeight && TrackingMode.weightReps.usesReps)
        XCTAssertFalse(TrackingMode.reps.usesWeight)
        XCTAssertTrue(TrackingMode.duration.usesDuration && !TrackingMode.duration.usesReps)
        XCTAssertTrue(TrackingMode.bodyweightReps.weightIsAddedLoad)
    }

    func testSetFormatting() {
        XCTAssertEqual(SetFormatter.components(reps: 8, weight: 80, durationSeconds: 0, tracking: .weightReps, locale: fr), ["8 reps", "80 kg"])
        XCTAssertEqual(SetFormatter.components(reps: 12, weight: 0, durationSeconds: 0, tracking: .bodyweightReps, locale: fr), ["12 reps", "PDC"])
        XCTAssertEqual(SetFormatter.components(reps: 8, weight: 10, durationSeconds: 0, tracking: .bodyweightReps, locale: fr), ["8 reps", "+10 kg"])
        XCTAssertEqual(SetFormatter.components(reps: 0, weight: 0, durationSeconds: 45, tracking: .duration, locale: fr), ["0:45"])
        XCTAssertEqual(SetFormatter.summary(SetSnapshot(reps: 0, weight: 32, duration: 60), tracking: .weightDuration, locale: fr), "32 kg × 1:00")
    }

    func testDurationStepping() {
        XCTAssertEqual(SetValueRules.steppingDuration(30, step: 5, direction: 1), 35)
        XCTAssertEqual(SetValueRules.steppingDuration(32, step: 5, direction: 1), 35)
        XCTAssertEqual(SetValueRules.steppingDuration(32, step: 5, direction: -1), 30)
        XCTAssertEqual(SetValueRules.steppingDuration(0, step: 60, direction: -1), 0)
        XCTAssertEqual(SetValueRules.durationStep(for: .cardio), 60)
    }

    func testApplicableRecords() {
        XCTAssertEqual(RecordKind.applicable(to: .duration), [.longestDuration])
        XCTAssertEqual(RecordKind.applicable(to: .bodyweightReps), [.maxReps, .maxWeight])
        let bests = PersonalRecordCalculator.bests(from: [
            SetSnapshot(reps: 0, weight: 0, duration: 60),
            SetSnapshot(reps: 0, weight: 0, duration: 90)
        ])
        XCTAssertEqual(bests[.longestDuration]?.value, 90)
        XCTAssertNil(bests[.maxWeight])
        XCTAssertEqual(RecordKind.longestDuration.formatted(90), "1:30")
        XCTAssertEqual(RecordKind.maxReps.formatted(12), "12 reps")
    }

    func testProgressIncludesDurations() {
        let points = StatsCalculator.progress(for: [
            ExerciseSessionSets(date: Date(timeIntervalSince1970: 0), sets: [SetSnapshot(reps: 0, weight: 0, duration: 45)])
        ])
        XCTAssertEqual(points.first?.bestDuration, 45)
    }
}

final class ArrayReorderTests: XCTestCase {
    func testReorderMatchesSwiftUIOnMoveSemantics() {
        var values = ["a", "b", "c", "d"]
        values.reorder(fromOffsets: IndexSet(integer: 3), toOffset: 0)
        XCTAssertEqual(values, ["d", "a", "b", "c"])

        values = ["a", "b", "c", "d"]
        values.reorder(fromOffsets: IndexSet(integer: 0), toOffset: 4)
        XCTAssertEqual(values, ["b", "c", "d", "a"])

        values = ["a", "b", "c", "d"]
        values.reorder(fromOffsets: IndexSet([0, 2]), toOffset: 2)
        XCTAssertEqual(values, ["b", "a", "c", "d"])
    }
}
