import Foundation

/// Temps de repos proposés pour un exercice.
public enum RestDuration: Int, CaseIterable, Codable, Identifiable, Sendable {
    case seconds30 = 30
    case minute1 = 60
    case minute1_30 = 90
    case minutes2 = 120
    case minutes2_30 = 150
    case minutes3 = 180
    case minutes3_30 = 210
    case minutes4 = 240

    public static let `default`: RestDuration = .minutes2

    public var id: Int { rawValue }
    public var seconds: Int { rawValue }
    public var timeInterval: TimeInterval { TimeInterval(rawValue) }

    /// Libellé court : « 30 s », « 1 min », « 1 min 30 ».
    public var label: String {
        let minutes = rawValue / 60
        let seconds = rawValue % 60
        switch (minutes, seconds) {
        case (0, let s): return "\(s) s"
        case (let m, 0): return "\(m) min"
        case (let m, let s): return "\(m) min \(s)"
        }
    }

    /// Libellé compact pour les puces : « 30" », « 1' », « 1'30 ».
    public var compactLabel: String {
        let minutes = rawValue / 60
        let seconds = rawValue % 60
        switch (minutes, seconds) {
        case (0, let s): return "\(s)\""
        case (let m, 0): return "\(m)'"
        case (let m, let s): return "\(m)'\(s)"
        }
    }

    /// Valeur la plus proche d'un nombre de secondes arbitraire.
    public init(closestTo seconds: Int) {
        self = RestDuration.allCases.min { abs($0.rawValue - seconds) < abs($1.rawValue - seconds) } ?? .default
    }
}
