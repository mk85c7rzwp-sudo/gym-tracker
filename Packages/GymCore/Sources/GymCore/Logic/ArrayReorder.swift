import Foundation

extension Array {
    /// Déplace les éléments aux positions `source` avant la position `destination`
    /// (mêmes conventions que `onMove` de SwiftUI), sans dépendre de SwiftUI.
    public mutating func reorder(fromOffsets source: IndexSet, toOffset destination: Int) {
        let moving = source.map { self[$0] }
        let shift = source.filter { $0 < destination }.count
        for index in source.sorted(by: >) {
            remove(at: index)
        }
        insert(contentsOf: moving, at: Swift.min(destination - shift, count))
    }
}
