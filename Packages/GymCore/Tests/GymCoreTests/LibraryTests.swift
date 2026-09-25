import XCTest
@testable import GymCore

final class LibraryTests: XCTestCase {
    private let catalog = ExerciseCatalog.all

    func testCatalogIsLarge() {
        XCTAssertGreaterThanOrEqual(catalog.count, 200)
    }

    func testIdentifiersAreUniqueAndStable() {
        let ids = catalog.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "Identifiants en double : \(duplicates(ids))")
        for id in ids {
            XCTAssertNotNil(id.range(of: "^[a-z0-9]+(-[a-z0-9]+)*$", options: .regularExpression), "Identifiant invalide : \(id)")
        }
    }

    func testNamesAreUnique() {
        let names = catalog.map { ExerciseSearch.normalize($0.name) }
        XCTAssertEqual(Set(names).count, names.count, "Noms en double : \(duplicates(names))")
    }

    func testEveryMuscleGroupIsCovered() {
        for muscle in MuscleGroup.allCases {
            let count = catalog.filter { $0.primaryMuscle == muscle }.count
            XCTAssertGreaterThanOrEqual(count, muscle == .neck ? 3 : 4, "\(muscle.name) : \(count) exercices")
        }
    }

    func testEveryEquipmentIsCovered() {
        for equipment in Equipment.allCases {
            XCTAssertGreaterThanOrEqual(catalog.filter { $0.equipment == equipment }.count, 3, equipment.name)
        }
    }

    func testEveryMovementPatternIsCovered() {
        for movement in MovementPattern.allCases {
            XCTAssertFalse(catalog.filter { $0.movement == movement }.isEmpty, movement.name)
        }
    }

    func testDefinitionsAreConsistent() {
        for definition in catalog {
            XCTAssertFalse(definition.secondaryMuscles.contains(definition.primaryMuscle), definition.id)
            XCTAssertEqual(Set(definition.secondaryMuscles).count, definition.secondaryMuscles.count, definition.id)
            XCTAssertTrue(WeightIncrement.presets.contains(definition.weightIncrement), "\(definition.id) : \(definition.weightIncrement)")
            XCTAssertFalse(definition.name.trimmingCharacters(in: .whitespaces).isEmpty)
            if definition.movement == .cardio && definition.tracking == .duration {
                XCTAssertFalse(definition.tracking.usesWeight)
            }
        }
    }

    func testDefaultsAreSensible() {
        let bench = ExerciseCatalog.definition(id: "barbell-bench-press")!
        XCTAssertEqual(bench.tracking, .weightReps)
        XCTAssertEqual(bench.restDuration, .minutes3)
        XCTAssertEqual(bench.weightIncrement, 2.5)

        let pullUp = ExerciseCatalog.definition(id: "pull-up")!
        XCTAssertEqual(pullUp.tracking, .bodyweightReps)

        let plank = ExerciseCatalog.definition(id: "plank")!
        XCTAssertEqual(plank.tracking, .duration)

        let run = ExerciseCatalog.definition(id: "treadmill-run")!
        XCTAssertEqual(run.tracking, .duration)

        let bandRow = ExerciseCatalog.definition(id: "band-row")!
        XCTAssertEqual(bandRow.tracking, .reps)

        let lateralRaise = ExerciseCatalog.definition(id: "dumbbell-lateral-raise")!
        XCTAssertEqual(lateralRaise.restDuration, .minute1_30)
        XCTAssertEqual(lateralRaise.weightIncrement, 2)
    }

    // MARK: Synchronisation

    private func defs(_ ids: String...) -> [ExerciseDefinition] {
        ids.map { ExerciseDefinition(id: $0, name: $0, primaryMuscle: .chest, equipment: .barbell, movement: .horizontalPush) }
    }

    func testFirstLaunchInsertsEverything() {
        let plan = CatalogSync.plan(definitions: defs("a", "b"), existing: [:], storedVersion: nil, currentVersion: 1)
        XCTAssertEqual(plan.toInsert.map(\.id), ["a", "b"])
        XCTAssertTrue(plan.toRefresh.isEmpty)
    }

    func testSameVersionDoesNothing() {
        let plan = CatalogSync.plan(definitions: defs("a", "b"), existing: ["a": false, "b": true], storedVersion: 1, currentVersion: 1)
        XCTAssertTrue(plan.isEmpty)
    }

    func testMissingBuiltInIsReinsertedEvenWithoutVersionChange() {
        let plan = CatalogSync.plan(definitions: defs("a", "b"), existing: ["a": false], storedVersion: 1, currentVersion: 1)
        XCTAssertEqual(plan.toInsert.map(\.id), ["b"])
    }

    func testUpdateInsertsNewAndRefreshesOnlyUncustomized() {
        let plan = CatalogSync.plan(
            definitions: defs("a", "b", "c"),
            existing: ["a": false, "b": true],
            storedVersion: 1,
            currentVersion: 2
        )
        XCTAssertEqual(plan.toInsert.map(\.id), ["c"])
        XCTAssertEqual(plan.toRefresh.map(\.id), ["a"])
    }

    // MARK: Recherche

    func testSearchIgnoresAccentsCaseAndUsesAliases() {
        XCTAssertTrue(ExerciseSearch.matches(query: "developpe incline", name: "Développé incliné (haltères)"))
        XCTAssertTrue(ExerciseSearch.matches(query: "HALTERES dev", name: "Développé incliné (haltères)"))
        XCTAssertTrue(ExerciseSearch.matches(query: "bench", name: "Développé couché (barre)", aliases: ["bench press"]))
        XCTAssertFalse(ExerciseSearch.matches(query: "squat", name: "Développé couché (barre)", aliases: ["bench press"]))
        XCTAssertTrue(ExerciseSearch.matches(query: "  ", name: "Curl"))
        XCTAssertEqual(ExerciseSearch.normalize("Pull-over à la poulie (bras tendus)"), "pull over a la poulie bras tendus")
    }

    func testSearchFindsClassicsInCatalog() {
        for query in ["squat", "rdl", "pompes", "tractions", "hip thrust", "curl marteau", "gainage"] {
            XCTAssertTrue(catalog.contains { ExerciseSearch.matches(query: query, name: $0.name, aliases: $0.aliases) }, query)
        }
    }

    private func duplicates(_ values: [String]) -> [String] {
        Dictionary(grouping: values, by: { $0 }).filter { $0.value.count > 1 }.map(\.key)
    }
}
