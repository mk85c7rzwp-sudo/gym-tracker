import Foundation

/// Représentation immuable d'une série réalisée, indépendante de la persistance.
public struct SetSnapshot: Hashable, Sendable {
    public var reps: Int
    /// Charge en kg (lest pour un exercice au poids du corps).
    public var weight: Double
    /// Durée en secondes (exercices chronométrés).
    public var duration: TimeInterval
    /// Répétitions en réserve (`nil` = non renseigné).
    public var rir: Int?
    public var date: Date

    public init(reps: Int, weight: Double, duration: TimeInterval = 0, rir: Int? = nil, date: Date = Date()) {
        self.reps = reps
        self.weight = weight
        self.duration = duration
        self.rir = rir
        self.date = date
    }

    /// Volume de la série (reps × charge).
    public var volume: Double { Double(reps) * weight }

    /// 1RM estimé (formule d'Epley). 0 si aucune répétition.
    public var estimatedOneRepMax: Double {
        OneRepMax.epley(weight: weight, reps: reps)
    }
}

public enum OneRepMax {
    /// Formule d'Epley : charge × (1 + reps / 30). Une seule répétition = la charge.
    public static func epley(weight: Double, reps: Int) -> Double {
        guard reps > 0, weight > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (1 + Double(reps) / 30)
    }
}
