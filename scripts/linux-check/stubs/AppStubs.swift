// Stubs minimalistes pour typer la couche non-UI hors d'Apple.
import Foundation

protocol PersistentModel: AnyObject, Hashable, Identifiable {}
extension PersistentModel {
    var isDeleted: Bool { FakeRegistry.deleted.contains(ObjectIdentifier(self)) }
    static func == (lhs: Self, rhs: Self) -> Bool { lhs === rhs }
    func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

/// Émulation minimale de SwiftData pour exécuter les tests hors Apple.
enum FakeRegistry {
    nonisolated(unsafe) static var deleted = Set<ObjectIdentifier>()
    /// Les objets supprimés restent en vie : un ObjectIdentifier libéré pourrait être réutilisé par un nouvel objet.
    nonisolated(unsafe) static var graveyard: [AnyObject] = []
}

/// Implémenté par chaque modèle (fake_graph.swift) : règles de suppression et nettoyage des relations.
protocol FakeGraphNode: AnyObject {
    func fakeCascadeTargets() -> [AnyObject]
    func fakePurgeDeleted()
}

#if FAKE_PREDICATE
/// Exécution des tests : prédicat évalué comme une closure (Foundation Linux ne sait pas évaluer #Predicate sur des classes).
struct FakePredicate<T> {
    let test: (T) -> Bool
    init(_ test: @escaping (T) -> Bool) { self.test = test }
    func evaluate(_ value: T) throws -> Bool { test(value) }
}
typealias AppPredicate<T> = FakePredicate<T>
#else
typealias AppPredicate<T> = Predicate<T>
#endif

struct FetchDescriptor<T> {
    var predicate: AppPredicate<T>?
    var sortBy: [SortDescriptor<T>]
    var fetchLimit: Int?
    init(predicate: AppPredicate<T>? = nil, sortBy: [SortDescriptor<T>] = []) {
        self.predicate = predicate
        self.sortBy = sortBy
    }
}

final class ModelContext {
    private(set) var objects: [AnyObject] = []
    var hasChanges = false

    func insert<T: PersistentModel>(_ model: T) {
        if !objects.contains(where: { $0 === model }) { objects.append(model) }
        hasChanges = true
    }

    func delete<T: PersistentModel>(_ model: T) { markDeleted(model) }

    private func markDeleted(_ model: AnyObject) {
        let id = ObjectIdentifier(model)
        guard !FakeRegistry.deleted.contains(id) else { return }
        FakeRegistry.deleted.insert(id)
        FakeRegistry.graveyard.append(model)
        hasChanges = true
        for child in (model as? FakeGraphNode)?.fakeCascadeTargets() ?? [] { markDeleted(child) }
    }

    func save() throws {
        objects.removeAll { FakeRegistry.deleted.contains(ObjectIdentifier($0)) }
        for object in objects { (object as? FakeGraphNode)?.fakePurgeDeleted() }
        hasChanges = false
    }

    func fetch<T>(_ descriptor: FetchDescriptor<T>) throws -> [T] {
        var result = try objects
            .filter { !FakeRegistry.deleted.contains(ObjectIdentifier($0)) }
            .compactMap { $0 as? T }
            .filter { try descriptor.predicate?.evaluate($0) ?? true }
        if !descriptor.sortBy.isEmpty { result.sort(using: descriptor.sortBy) }
        if let limit = descriptor.fetchLimit { result = Array(result.prefix(limit)) }
        return result
    }

    func fetchCount<T>(_ descriptor: FetchDescriptor<T>) throws -> Int { try fetch(descriptor).count }
}

final class ModelContainer {
    let mainContext = ModelContext()
    init(for schema: Schema, configurations: [ModelConfiguration]) throws {}
}
struct Schema { init(_ models: [any PersistentModel.Type]) {} }
struct ModelConfiguration { init(_ name: String?, schema: Schema?, isStoredInMemoryOnly: Bool) {} }

@MainActor enum Haptics {
    static func tick() {}
    static func tap() {}
    static func setCompleted() {}
    static func success() {}
    static func warning() {}
    static func record() {}
    static func restFinished() {}
}

@MainActor final class ScreenAwakeService {
    private(set) var isKeepingAwake = false
    func update(sessionActive: Bool, settingEnabled: Bool, appActive: Bool) {
        isKeepingAwake = sessionActive && settingEnabled && appActive
    }
}

final class NotificationService {
    static let restEndIdentifier = "rest-timer-end"
    func requestAuthorizationIfNeeded() async {}
    func scheduleRestEnd(at date: Date, exerciseName: String) {}
    func cancelRestEnd() {}
}

// Compléments SwiftData côté vues.
import SwiftUI
extension EnvironmentValues { var modelContext: ModelContext { ModelContext() } }
@propertyWrapper struct Query<Element> {
    init(filter: AppPredicate<Element>? = nil, sort: PartialKeyPath<Element>, order: SortOrder = .forward) {}
    init(_ descriptor: FetchDescriptor<Element>) {}
    var wrappedValue: [Element] { [] }
}
