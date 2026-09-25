import XCTest
@testable import GymCore

final class DomainTests: XCTestCase {
    func testRestDurationLabels() {
        XCTAssertEqual(RestDuration.allCases.map(\.seconds), [30, 60, 90, 120, 150, 180, 210, 240])
        XCTAssertEqual(RestDuration.seconds30.label, "30 s")
        XCTAssertEqual(RestDuration.minute1.label, "1 min")
        XCTAssertEqual(RestDuration.minute1_30.label, "1 min 30")
        XCTAssertEqual(RestDuration.minutes4.compactLabel, "4'")
        XCTAssertEqual(RestDuration.minutes2_30.compactLabel, "2'30")
    }

    func testRestDurationClosest() {
        XCTAssertEqual(RestDuration(closestTo: 100), .minute1_30)
        XCTAssertEqual(RestDuration(closestTo: 0), .seconds30)
        XCTAssertEqual(RestDuration(closestTo: 1_000), .minutes4)
    }

    func testRepsStepping() {
        XCTAssertEqual(SetValueRules.steppingReps(8, by: 1), 9)
        XCTAssertEqual(SetValueRules.steppingReps(0, by: -1), 0)
        XCTAssertEqual(SetValueRules.steppingReps(998, by: 5), 999)
    }

    func testWeightSteppingAlignedValues() {
        XCTAssertEqual(SetValueRules.steppingWeight(80, step: 2.5, direction: 1), 82.5)
        XCTAssertEqual(SetValueRules.steppingWeight(80, step: 2.5, direction: -1), 77.5)
        XCTAssertEqual(SetValueRules.steppingWeight(80, step: 1.25, direction: 1), 81.25)
        XCTAssertEqual(SetValueRules.steppingWeight(0, step: 2.5, direction: -1), 0)
    }

    func testWeightSteppingAlignsOffGridValues() {
        XCTAssertEqual(SetValueRules.steppingWeight(81, step: 2.5, direction: 1), 82.5)
        XCTAssertEqual(SetValueRules.steppingWeight(81, step: 2.5, direction: -1), 80)
    }

    func testWeightSteppingHasNoFloatingDrift() {
        var weight = 0.0
        for _ in 0..<100 { weight = SetValueRules.steppingWeight(weight, step: 0.5, direction: 1) }
        XCTAssertEqual(weight, 50)
        for _ in 0..<37 { weight = SetValueRules.steppingWeight(weight, step: 1.25, direction: 1) }
        XCTAssertEqual(weight, 96.25)
    }

    func testOneRepMax() {
        XCTAssertEqual(OneRepMax.epley(weight: 100, reps: 1), 100)
        XCTAssertEqual(OneRepMax.epley(weight: 100, reps: 0), 0)
        XCTAssertEqual(OneRepMax.epley(weight: 90, reps: 10), 120, accuracy: 0.0001)
    }

    func testRecordValues() {
        let set = SetSnapshot(reps: 8, weight: 80)
        XCTAssertEqual(RecordKind.maxWeight.value(for: set), 80)
        XCTAssertEqual(RecordKind.maxSetVolume.value(for: set), 640)
        XCTAssertEqual(RecordKind.maxWeight.value(for: SetSnapshot(reps: 0, weight: 100)), 0)
    }
}
