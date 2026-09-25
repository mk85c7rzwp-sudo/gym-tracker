import Foundation

/// État d'un chrono de repos, basé sur des dates : il reste exact en arrière-plan
/// et peut être persisté tel quel.
public struct RestTimerState: Hashable, Sendable {
    public var duration: TimeInterval
    public var startedAt: Date
    public var endsAt: Date
    /// Temps restant figé quand le chrono est en pause, `nil` sinon.
    public var pausedRemaining: TimeInterval?

    public init(duration: TimeInterval, startedAt: Date, endsAt: Date, pausedRemaining: TimeInterval? = nil) {
        self.duration = duration
        self.startedAt = startedAt
        self.endsAt = endsAt
        self.pausedRemaining = pausedRemaining
    }

    public static func started(duration: TimeInterval, at date: Date = Date()) -> RestTimerState {
        RestTimerState(duration: duration, startedAt: date, endsAt: date.addingTimeInterval(duration))
    }

    public var isPaused: Bool { pausedRemaining != nil }

    public func remaining(at date: Date = Date()) -> TimeInterval {
        if let pausedRemaining { return max(0, pausedRemaining) }
        return max(0, endsAt.timeIntervalSince(date))
    }

    /// Temps écoulé depuis la fin du repos (0 tant que le repos n'est pas terminé ou s'il est en pause).
    public func overtime(at date: Date = Date()) -> TimeInterval {
        guard !isPaused else { return 0 }
        return max(0, date.timeIntervalSince(endsAt))
    }

    public func isFinished(at date: Date = Date()) -> Bool {
        remaining(at: date) <= 0
    }

    /// Progression écoulée entre 0 et 1.
    public func progress(at date: Date = Date()) -> Double {
        guard duration > 0 else { return 1 }
        return min(1, max(0, 1 - remaining(at: date) / duration))
    }

    /// Ajoute (ou retire) du temps. Le temps restant ne descend jamais sous zéro.
    public func adding(_ seconds: TimeInterval, at date: Date = Date()) -> RestTimerState {
        var copy = self
        let newRemaining = max(0, remaining(at: date) + seconds)
        copy.duration = max(0, duration + (newRemaining - remaining(at: date)))
        if isPaused {
            copy.pausedRemaining = newRemaining
        } else {
            copy.endsAt = date.addingTimeInterval(newRemaining)
        }
        return copy
    }

    public func paused(at date: Date = Date()) -> RestTimerState {
        guard !isPaused else { return self }
        var copy = self
        copy.pausedRemaining = remaining(at: date)
        return copy
    }

    public func resumed(at date: Date = Date()) -> RestTimerState {
        guard let pausedRemaining else { return self }
        var copy = self
        copy.endsAt = date.addingTimeInterval(pausedRemaining)
        copy.pausedRemaining = nil
        return copy
    }
}
