import Foundation

/// Types de records personnels suivis par exercice.
public enum RecordKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case maxWeight
    case estimatedOneRepMax
    case maxSetVolume
    case maxReps
    case longestDuration

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .maxWeight: return "Charge max"
        case .estimatedOneRepMax: return "1RM estimé"
        case .maxSetVolume: return "Volume / série"
        case .maxReps: return "Reps max"
        case .longestDuration: return "Durée max"
        }
    }

    public var symbolName: String {
        switch self {
        case .maxWeight: return "scalemass.fill"
        case .estimatedOneRepMax: return "bolt.fill"
        case .maxSetVolume: return "square.stack.3d.up.fill"
        case .maxReps: return "repeat"
        case .longestDuration: return "stopwatch.fill"
        }
    }

    /// Records pertinents selon ce qui est enregistré.
    public static func applicable(to tracking: TrackingMode) -> [RecordKind] {
        switch tracking {
        case .weightReps: return [.maxWeight, .estimatedOneRepMax, .maxSetVolume]
        case .bodyweightReps: return [.maxReps, .maxWeight]
        case .reps: return [.maxReps]
        case .duration: return [.longestDuration]
        case .weightDuration: return [.maxWeight, .longestDuration]
        }
    }

    /// Valeur du record pour une série donnée (0 = non applicable).
    public func value(for set: SetSnapshot) -> Double {
        switch self {
        case .maxWeight: return set.reps > 0 || set.duration > 0 ? set.weight : 0
        case .estimatedOneRepMax: return set.estimatedOneRepMax
        case .maxSetVolume: return set.volume
        case .maxReps: return Double(set.reps)
        case .longestDuration: return set.duration
        }
    }

    /// Valeur lisible : « 80 kg », « 12 reps », « 1:30 ».
    public func formatted(_ value: Double, locale: Locale = .current) -> String {
        switch self {
        case .maxWeight, .estimatedOneRepMax:
            return WeightFormatter.withUnit((value * 10).rounded() / 10, locale: locale)
        case .maxSetVolume:
            return WeightFormatter.volume(value, locale: locale)
        case .maxReps:
            return "\(Int(value)) reps"
        case .longestDuration:
            return DurationFormatter.clock(value)
        }
    }
}
