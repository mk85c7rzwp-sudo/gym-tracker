import Foundation
import SwiftData
import GymCore
@testable import GymTracker

@MainActor
struct TestStore {
    let container: ModelContainer
    let context: ModelContext
    let defaults: UserDefaults

    init(seed: Bool = true) throws {
        container = try ModelSchema.makeContainer(inMemory: true)
        context = container.mainContext
        defaults = UserDefaults(suiteName: "tests-\(UUID().uuidString)")!
        if seed {
            ExerciseLibrarySeeder.sync(context: context, defaults: defaults)
        }
    }

    func builtIn(_ id: String) throws -> Exercise {
        let descriptor = FetchDescriptor<Exercise>(predicate: #Predicate { $0.builtInID == id })
        guard let exercise = try context.fetch(descriptor).first else {
            throw NSError(domain: "TestStore", code: 1, userInfo: [NSLocalizedDescriptionKey: "Exercice \(id) introuvable"])
        }
        return exercise
    }

    func count<T: PersistentModel>(_ type: T.Type) throws -> Int {
        try context.fetchCount(FetchDescriptor<T>())
    }
}
