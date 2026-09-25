import Foundation

/// Équipement principal d'un exercice. Valeurs brutes stables (persistées).
public enum Equipment: String, CaseIterable, Codable, Identifiable, Sendable {
    case bodyweight
    case barbell
    case ezBar
    case dumbbell
    case kettlebell
    case cable
    case machine
    case smithMachine
    case band
    case suspension
    case bench
    case pullUpBar
    case medicineBall
    case cardioMachine
    case other

    public var id: String { rawValue }

    public var name: String {
        switch self {
        case .bodyweight: return "Poids du corps"
        case .barbell: return "Barre"
        case .ezBar: return "Barre EZ"
        case .dumbbell: return "Haltères"
        case .kettlebell: return "Kettlebell"
        case .cable: return "Poulie"
        case .machine: return "Machine guidée"
        case .smithMachine: return "Smith machine"
        case .band: return "Élastique"
        case .suspension: return "TRX / sangles"
        case .bench: return "Banc"
        case .pullUpBar: return "Barre de traction"
        case .medicineBall: return "Medicine ball"
        case .cardioMachine: return "Appareil cardio"
        case .other: return "Autre"
        }
    }

    /// Incrément de charge conseillé pour cet équipement (kg).
    public var defaultWeightIncrement: Double {
        switch self {
        case .barbell, .ezBar, .smithMachine, .cable: return 2.5
        case .dumbbell: return 2
        case .kettlebell: return 4
        case .machine: return 5
        case .medicineBall, .band, .cardioMachine: return 1
        case .bodyweight, .suspension, .bench, .pullUpBar, .other: return 2.5
        }
    }
}
