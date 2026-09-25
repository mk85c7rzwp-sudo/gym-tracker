import Foundation

/// Groupes musculaires. Les valeurs brutes sont des identifiants stables (persistés).
public enum MuscleGroup: String, CaseIterable, Codable, Identifiable, Sendable {
    case chest
    case back
    case shoulders
    case biceps
    case triceps
    case forearms
    case traps
    case neck
    case abs
    case obliques
    case lowerBack
    case quads
    case hamstrings
    case glutes
    case adductors
    case abductors
    case calves
    case fullBody
    case cardio

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .chest: return "Pectoraux"
        case .back: return "Dos"
        case .shoulders: return "Épaules"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .forearms: return "Avant-bras"
        case .traps: return "Trapèzes"
        case .neck: return "Cou"
        case .abs: return "Abdominaux"
        case .obliques: return "Obliques"
        case .lowerBack: return "Lombaires"
        case .quads: return "Quadriceps"
        case .hamstrings: return "Ischio-jambiers"
        case .glutes: return "Fessiers"
        case .adductors: return "Adducteurs"
        case .abductors: return "Abducteurs"
        case .calves: return "Mollets"
        case .fullBody: return "Corps entier"
        case .cardio: return "Cardio"
        }
    }

    /// Ordre d'affichage (ordre de déclaration).
    public var sortOrder: Int { Self.allCases.firstIndex(of: self) ?? 0 }
}
