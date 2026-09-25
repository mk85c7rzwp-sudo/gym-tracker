import Foundation

/// Section d'historique : un mois et ses éléments (ordre décroissant).
public struct HistorySection<Item>: Identifiable {
    public var monthStart: Date
    public var items: [Item]
    public var id: Date { monthStart }

    public init(monthStart: Date, items: [Item]) {
        self.monthStart = monthStart
        self.items = items
    }
}

public enum HistoryGrouping {
    /// Regroupe des éléments par mois, du plus récent au plus ancien.
    public static func byMonth<Item>(
        _ items: [Item],
        date: (Item) -> Date,
        calendar: Calendar = .current
    ) -> [HistorySection<Item>] {
        let grouped = Dictionary(grouping: items) { item -> Date in
            let components = calendar.dateComponents([.year, .month], from: date(item))
            return calendar.date(from: components) ?? date(item)
        }
        return grouped
            .map { key, value in
                HistorySection(monthStart: key, items: value.sorted { date($0) > date($1) })
            }
            .sorted { $0.monthStart > $1.monthStart }
    }
}
