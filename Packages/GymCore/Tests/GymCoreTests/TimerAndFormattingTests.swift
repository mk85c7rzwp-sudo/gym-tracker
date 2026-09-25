import XCTest
@testable import GymCore

final class TimerAndFormattingTests: XCTestCase {
    private let t0 = Date(timeIntervalSince1970: 1_700_000_000)

    func testTimerRemainingAndProgress() {
        let timer = RestTimerState.started(duration: 90, at: t0)
        XCTAssertEqual(timer.remaining(at: t0), 90)
        XCTAssertEqual(timer.remaining(at: t0 + 30), 60)
        XCTAssertEqual(timer.progress(at: t0 + 45), 0.5, accuracy: 0.0001)
        XCTAssertFalse(timer.isFinished(at: t0 + 89))
        XCTAssertTrue(timer.isFinished(at: t0 + 90))
        XCTAssertEqual(timer.remaining(at: t0 + 500), 0)
    }

    func testTimerAddAndRemoveTime() {
        let timer = RestTimerState.started(duration: 60, at: t0)
        let longer = timer.adding(15, at: t0 + 10)
        XCTAssertEqual(longer.remaining(at: t0 + 10), 65)
        XCTAssertEqual(longer.duration, 75)
        let shorter = timer.adding(-100, at: t0 + 10)
        XCTAssertEqual(shorter.remaining(at: t0 + 10), 0)
        XCTAssertTrue(shorter.isFinished(at: t0 + 10))
    }

    func testTimerPauseResume() {
        let paused = RestTimerState.started(duration: 60, at: t0).paused(at: t0 + 20)
        XCTAssertTrue(paused.isPaused)
        XCTAssertEqual(paused.remaining(at: t0 + 1_000), 40)
        let resumed = paused.resumed(at: t0 + 100)
        XCTAssertFalse(resumed.isPaused)
        XCTAssertEqual(resumed.remaining(at: t0 + 110), 30)
        XCTAssertEqual(paused.adding(10, at: t0 + 500).remaining(at: t0 + 900), 50)
    }

    func testAcceleratorSpeedsUpThenMultiplies() {
        let accelerator = RepeatAccelerator.standard
        XCTAssertGreaterThan(accelerator.interval(afterTick: 0), accelerator.interval(afterTick: 10))
        XCTAssertGreaterThan(accelerator.interval(afterTick: 10), accelerator.interval(afterTick: 25))
        XCTAssertEqual(accelerator.multiplier(forTick: 0), 1)
        XCTAssertEqual(accelerator.multiplier(forTick: 40), 2)
        XCTAssertEqual(accelerator.multiplier(forTick: 100), 5)
    }

    func testWeightFormatting() {
        let fr = Locale(identifier: "fr_FR")
        XCTAssertEqual(WeightFormatter.string(80, locale: fr), "80")
        XCTAssertEqual(WeightFormatter.string(82.5, locale: fr), "82,5")
        XCTAssertEqual(WeightFormatter.string(81.25, locale: fr), "81,25")
        XCTAssertEqual(WeightFormatter.withUnit(1_200, locale: fr), "1200 kg")
        XCTAssertEqual(WeightFormatter.volume(850, locale: fr), "850 kg")
        XCTAssertEqual(WeightFormatter.volume(8_440, locale: fr), "8,4 t")
        XCTAssertEqual(WeightFormatter.set(reps: 8, weight: 80, locale: fr), "8 × 80 kg")
    }

    func testDurationFormatting() {
        XCTAssertEqual(DurationFormatter.clock(90), "1:30")
        XCTAssertEqual(DurationFormatter.clock(0.2), "0:01")
        XCTAssertEqual(DurationFormatter.clock(0), "0:00")
        XCTAssertEqual(DurationFormatter.elapsed(312), "05:12")
        XCTAssertEqual(DurationFormatter.elapsed(3_849), "1:04:09")
        XCTAssertEqual(DurationFormatter.short(42 * 60), "42 min")
        XCTAssertEqual(DurationFormatter.short(64 * 60), "1 h 04")
        XCTAssertEqual(DurationFormatter.short(120 * 60), "2 h")
    }

    func testWatchPayloadRoundTrip() throws {
        let snapshot = WatchSnapshot(
            isSessionActive: true,
            exerciseName: "Développé couché",
            nextSetNumber: 3,
            completedSetCount: 2,
            suggestedReps: 8,
            suggestedWeight: 80,
            timer: .started(duration: 120, at: t0),
            hasNextExercise: true,
            sentAt: t0
        )
        XCTAssertEqual(WatchPayloadCodec.snapshot(from: try WatchPayloadCodec.encode(snapshot)), snapshot)

        let command = WatchCommand.completeSet(reps: 8, weight: 82.5)
        XCTAssertEqual(WatchPayloadCodec.command(from: try WatchPayloadCodec.encode(command)), command)
        XCTAssertNil(WatchPayloadCodec.command(from: [:]))
    }
}
