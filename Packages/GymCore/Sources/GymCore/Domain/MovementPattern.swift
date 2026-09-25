import Foundation

/// Catégorie de mouvement. Valeurs brutes stables (persistées).
public enum MovementPattern: String, CaseIterable, Codable, Identifiable, Sendable {
    case horizontalPush
    case verticalPush
    case horizontalPull
    case verticalPull
    case squat
    case hinge
    case lunge
    case elbowFlexion
    case elbowExtension
    case shoulderRaise
    case isolation
    case core
    case locomotion
    case cardio
    case mobility

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .horizontalPush: return "Poussée horizontale"
        case .verticalPush: return "Poussée verticale"
        case .horizontalPull: return "Tirage horizontal"
        case .verticalPull: return "Tirage vertical"
        case .squat: return "Squat"
        case .hinge: return "Hip hinge"
        case .lunge: return "Fente"
        case .elbowFlexion: return "Flexion du coude"
        case .elbowExtension: return "Extension du coude"
        case .shoulderRaise: return "Élévation d'épaule"
        case .isolation: return "Isolation"
        case .core: return "Gainage"
        case .locomotion: return "Locomotion"
        case .cardio: return "Cardio"
        case .mobility: return "Mobilité"
        }
    }

    /// Mouvements polyarticulaires lourds.
    public var isCompound: Bool {
        switch self {
        case .horizontalPush, .verticalPush, .horizontalPull, .verticalPull, .squat, .hinge, .lunge: return true
        default: return false
        }
    }

    /// Cardio et mobilité ne comptent pas dans le titre automatique d'une séance.
    public var countsTowardSessionTitle: Bool {
        self != .cardio && self != .mobility
    }

    /// Temps de repos conseillé par défaut.
    public func defaultRest(for equipment: Equipment) -> RestDuration {
        switch self {
        case .squat, .hinge, .horizontalPush, .verticalPush, .horizontalPull, .verticalPull:
            switch equipment {
            case .barbell, .smithMachine: return .minutes2_30
            case .bodyweight, .band, .suspension, .bench: return .minute1_30
            default: return .minutes2
            }
        case .lunge, .locomotion: return .minute1_30
        case .elbowFlexion, .elbowExtension, .shoulderRaise, .isolation: return .minute1_30
        case .core, .cardio: return .minute1
        case .mobility: return .seconds30
        }
    }
}
