import XCTest
@testable import GymCore

final class SessionFlowTests: XCTestCase {
    private let fr = Locale(identifier: "fr_FR")

    func testRIRLabelsClampAndToggle() {
        XCTAssertEqual(RIR.values, [0, 1, 2, 3, 4, 5])
        XCTAssertEqual(RIR.label(2), "2")
        XCTAssertEqual(RIR.label(5), "5+")
        XCTAssertEqual(RIR.clamped(9), 5)
        XCTAssertEqual(RIR.clamped(-1), 0)
        XCTAssertNil(RIR.clamped(nil))
        XCTAssertEqual(RIR.toggled(current: nil, tapped: 2), 2)
        XCTAssertEqual(RIR.toggled(current: 1, tapped: 2), 2)
        XCTAssertNil(RIR.toggled(current: 2, tapped: 2), "Toucher la pastille sélectionnée efface le RIR")
    }

    func testRIRApplicability() {
        XCTAssertTrue(RIR.isApplicable(tracking: .weightReps, movement: .horizontalPush))
        XCTAssertTrue(RIR.isApplicable(tracking: .bodyweightReps, movement: .verticalPull))
        XCTAssertFalse(RIR.isApplicable(tracking: .duration, movement: .core))
        XCTAssertFalse(RIR.isApplicable(tracking: .weightDuration, movement: .locomotion))
        XCTAssertFalse(RIR.isApplicable(tracking: .reps, movement: .mobility))
        XCTAssertFalse(RIR.isApplicable(tracking: .reps, movement: .cardio))
    }

    func testPrefillCarriesRIR() {
        let fallback = SetSuggestion(reps: 10, weight: 20)
        let current = SetPrefill.suggestion(
            currentSets: [SetSnapshot(reps: 8, weight: 80, rir: 2)],
            lastSessionSets: [],
            fallback: fallback
        )
        XCTAssertEqual(current, SetSuggestion(reps: 8, weight: 80, rir: 2))

        let fromLastSession = SetPrefill.suggestion(
            currentSets: [],
            lastSessionSets: [SetSnapshot(reps: 8, weight: 80, rir: 3)],
            fallback: fallback
        )
        XCTAssertEqual(fromLastSession.rir, 3)
        XCTAssertNil(SetPrefill.suggestion(currentSets: [], lastSessionSets: [], fallback: fallback).rir)
    }

    func testFormattingWithRIR() {
        XCTAssertEqual(
            SetFormatter.components(reps: 8, weight: 80, durationSeconds: 0, rir: 2, tracking: .weightReps, locale: fr),
            ["8 reps", "80 kg", "RIR 2"]
        )
        XCTAssertEqual(
            SetFormatter.components(reps: 0, weight: 0, durationSeconds: 45, rir: 2, tracking: .duration, locale: fr),
            ["0:45"], "Pas de RIR pour une série en durée"
        )
        XCTAssertEqual(
            SetFormatter.validationSummary(reps: 8, weight: 80, durationSeconds: 0, rir: 2, tracking: .weightReps, locale: fr),
            "80 kg × 8 · RIR 2"
        )
        XCTAssertEqual(
            SetFormatter.validationSummary(reps: 12, weight: 0, durationSeconds: 0, rir: nil, tracking: .bodyweightReps, locale: fr),
            "PDC × 12"
        )
        XCTAssertEqual(
            SetFormatter.validationSummary(reps: 0, weight: 32, durationSeconds: 60, rir: 1, tracking: .weightDuration, locale: fr),
            "32 kg × 1:00"
        )
        XCTAssertEqual(SetFormatter.compact(SetSnapshot(reps: 8, weight: 82.5, rir: 5), tracking: .weightReps, locale: fr), "82,5 × 8 @5+")
        XCTAssertEqual(SetFormatter.compact(SetSnapshot(reps: 10, weight: 10), tracking: .bodyweightReps, locale: fr), "+10 × 10")
        XCTAssertEqual(SetFormatter.summary(SetSnapshot(reps: 8, weight: 80, rir: 1), tracking: .weightReps, locale: fr), "8 reps × 80 kg · RIR 1")
    }

    func testRestOvertime() {
        let t0 = Date(timeIntervalSince1970: 1_700_000_000)
        let timer = RestTimerState.started(duration: 60, at: t0)
        XCTAssertEqual(timer.overtime(at: t0 + 30), 0)
        XCTAssertEqual(timer.overtime(at: t0 + 102), 42)
        XCTAssertEqual(DurationFormatter.overtime(42), "+0:42")
        XCTAssertEqual(timer.paused(at: t0 + 10).overtime(at: t0 + 500), 0)
    }

    func testScreenAwakePolicy() {
        XCTAssertTrue(ScreenAwakePolicy.shouldKeepAwake(sessionActive: true, settingEnabled: true, appActive: true))
        XCTAssertFalse(ScreenAwakePolicy.shouldKeepAwake(sessionActive: false, settingEnabled: true, appActive: true))
        XCTAssertFalse(ScreenAwakePolicy.shouldKeepAwake(sessionActive: true, settingEnabled: false, appActive: true))
        XCTAssertFalse(ScreenAwakePolicy.shouldKeepAwake(sessionActive: true, settingEnabled: true, appActive: false))
    }
}
