import XCTest
@testable import GymCore

final class LogicTests: XCTestCase {
    private func date(_ offset: TimeInterval) -> Date { Date(timeIntervalSince1970: 1_700_000_000 + offset) }

    // MARK: Records

    func testBestsKeepHighestValuePerKind() {
        let sets = [
            SetSnapshot(reps: 10, weight: 70, date: date(0)),
            SetSnapshot(reps: 5, weight: 85, date: date(10)),
            SetSnapshot(reps: 8, weight: 80, date: date(20))
        ]
        let bests = PersonalRecordCalculator.bests(from: sets)
        XCTAssertEqual(bests[.maxWeight]?.value, 85)
        XCTAssertEqual(bests[.maxSetVolume]?.value, 700)
        XCTAssertEqual(bests[.estimatedOneRepMax]?.set.weight, 80) // 80×(1+8/30)=101.3 > 85×(1+5/30)=99.2
    }

    func testBestsKeepOldestOnTie() {
        let sets = [
            SetSnapshot(reps: 5, weight: 100, date: date(50)),
            SetSnapshot(reps: 5, weight: 100, date: date(0))
        ]
        XCTAssertEqual(PersonalRecordCalculator.bests(from: sets)[.maxWeight]?.set.date, date(0))
    }

    func testImprovedKinds() {
        let weightReps = RecordKind.applicable(to: .weightReps)
        let previous: [RecordKind: Double] = [.maxWeight: 80, .estimatedOneRepMax: 102, .maxSetVolume: 640]
        XCTAssertEqual(PersonalRecordCalculator.improvedKinds(previous: previous, candidate: SetSnapshot(reps: 8, weight: 82.5), kinds: weightReps),
                       [.maxWeight, .estimatedOneRepMax, .maxSetVolume])
        XCTAssertEqual(PersonalRecordCalculator.improvedKinds(previous: previous, candidate: SetSnapshot(reps: 12, weight: 60), kinds: weightReps),
                       [.maxSetVolume])
        XCTAssertTrue(PersonalRecordCalculator.improvedKinds(previous: previous, candidate: SetSnapshot(reps: 8, weight: 80), kinds: weightReps).isEmpty)
        XCTAssertTrue(PersonalRecordCalculator.improvedKinds(previous: [:], candidate: SetSnapshot(reps: 8, weight: 200)).isEmpty)
    }

    // MARK: Préremplissage

    func testPrefillUsesLastCurrentSet() {
        let suggestion = SetPrefill.suggestion(
            currentSets: [SetSnapshot(reps: 8, weight: 80), SetSnapshot(reps: 7, weight: 82.5)],
            lastSessionSets: [SetSnapshot(reps: 10, weight: 60)],
            fallback: SetSuggestion(reps: 1, weight: 1)
        )
        XCTAssertEqual(suggestion, SetSuggestion(reps: 7, weight: 82.5))
    }

    private var fallback: SetSuggestion { .fallback(for: .weightReps, movement: .horizontalPush) }

    func testPrefillUsesFirstSetOfLastSession() {
        let last = [SetSnapshot(reps: 8, weight: 80), SetSnapshot(reps: 6, weight: 80)]
        XCTAssertEqual(SetPrefill.suggestion(currentSets: [], lastSessionSets: last, fallback: fallback), SetSuggestion(reps: 8, weight: 80))
    }

    func testPrefillFallback() {
        XCTAssertEqual(SetPrefill.suggestion(currentSets: [], lastSessionSets: [], fallback: fallback), SetSuggestion(reps: 10, weight: 20))
        XCTAssertEqual(SetSuggestion.fallback(for: .duration, movement: .cardio).durationSeconds, 600)
        XCTAssertEqual(SetSuggestion.fallback(for: .duration, movement: .core).durationSeconds, 30)
        XCTAssertEqual(SetSuggestion.fallback(for: .bodyweightReps, movement: .verticalPull).weight, 0)
    }

    // MARK: Titre

    func testSessionTitle() {
        XCTAssertEqual(SessionTitleBuilder.title(forMuscles: []), SessionTitleBuilder.defaultTitle)
        XCTAssertEqual(SessionTitleBuilder.title(forMuscles: ["Pectoraux", "Pectoraux", "Triceps", "Épaules", "Triceps", "Pectoraux"]),
                       "Pectoraux & Triceps")
        XCTAssertEqual(SessionTitleBuilder.title(forMuscles: ["Dos", "Biceps"]), "Dos & Biceps")
        XCTAssertEqual(SessionTitleBuilder.title(forMuscles: ["Quadriceps"]), "Quadriceps")
    }

    // MARK: Statistiques

    func testProgressPoints() {
        let points = StatsCalculator.progress(for: [
            ExerciseSessionSets(date: date(100), sets: [SetSnapshot(reps: 8, weight: 82.5), SetSnapshot(reps: 6, weight: 82.5)]),
            ExerciseSessionSets(date: date(0), sets: [SetSnapshot(reps: 8, weight: 80), SetSnapshot(reps: 10, weight: 70)]),
            ExerciseSessionSets(date: date(50), sets: [])
        ])
        XCTAssertEqual(points.count, 2)
        XCTAssertEqual(points[0].date, date(0))
        XCTAssertEqual(points[0].maxWeight, 80)
        XCTAssertEqual(points[0].bestReps, 10)
        XCTAssertEqual(points[0].totalReps, 18)
        XCTAssertEqual(points[0].volume, 1_340)
        XCTAssertEqual(points[1].repsAtMaxWeight, 8)
    }

    func testSummary() {
        let summary = StatsCalculator.summary(
            start: date(0),
            end: date(3_600),
            exercises: [[SetSnapshot(reps: 8, weight: 80), SetSnapshot(reps: 8, weight: 80)], [], [SetSnapshot(reps: 10, weight: 20)]]
        )
        XCTAssertEqual(summary.duration, 3_600)
        XCTAssertEqual(summary.exerciseCount, 2)
        XCTAssertEqual(summary.setCount, 3)
        XCTAssertEqual(summary.totalReps, 26)
        XCTAssertEqual(summary.totalVolume, 1_480)
    }

    func testPercentChange() {
        XCTAssertEqual(StatsCalculator.percentChange(from: 80, to: 88)!, 10, accuracy: 0.0001)
        XCTAssertNil(StatsCalculator.percentChange(from: 0, to: 10))
    }

    // MARK: Historique

    func testHistoryGroupingByMonth() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        func day(_ y: Int, _ m: Int, _ d: Int) -> Date {
            calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
        }
        let dates = [day(2026, 9, 22), day(2026, 8, 30), day(2026, 9, 25)]
        let sections = HistoryGrouping.byMonth(dates, date: { $0 }, calendar: calendar)
        XCTAssertEqual(sections.count, 2)
        XCTAssertEqual(sections[0].items, [day(2026, 9, 25), day(2026, 9, 22)])
        XCTAssertEqual(sections[1].items, [day(2026, 8, 30)])
    }
}
