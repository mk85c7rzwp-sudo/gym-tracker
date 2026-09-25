// Règles de suppression de l'émulation, calquées sur les @Relationship des modèles.
import Foundation

private func alive<T: AnyObject>(_ items: [T]) -> [T] { items.filter { !FakeRegistry.deleted.contains(ObjectIdentifier($0)) } }
private func isDead(_ o: AnyObject?) -> Bool { o.map { FakeRegistry.deleted.contains(ObjectIdentifier($0)) } ?? false }

extension WorkoutSession: FakeGraphNode {
    func fakeCascadeTargets() -> [AnyObject] { entries + (restTimer.map { [$0] } ?? []) }   // .cascade
    func fakePurgeDeleted() { entries = alive(entries); if isDead(restTimer) { restTimer = nil } }
}
extension WorkoutExercise: FakeGraphNode {
    func fakeCascadeTargets() -> [AnyObject] { sets }                                        // .cascade
    func fakePurgeDeleted() { sets = alive(sets); if isDead(exercise) { exercise = nil }; if isDead(session) { session = nil } }
}
extension ExerciseSet: FakeGraphNode {
    func fakeCascadeTargets() -> [AnyObject] { [] }
    func fakePurgeDeleted() { if isDead(entry) { entry = nil } }
}
extension Exercise: FakeGraphNode {
    func fakeCascadeTargets() -> [AnyObject] { personalRecords }                             // records .cascade, entries .nullify
    func fakePurgeDeleted() { entries = alive(entries); personalRecords = alive(personalRecords) }
}
extension PersonalRecord: FakeGraphNode {
    func fakeCascadeTargets() -> [AnyObject] { [] }
    func fakePurgeDeleted() { if isDead(exercise) { exercise = nil } }
}
extension RestTimer: FakeGraphNode {
    func fakeCascadeTargets() -> [AnyObject] { [] }
    func fakePurgeDeleted() { if isDead(session) { session = nil } }
}
