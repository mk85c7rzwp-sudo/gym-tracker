import Foundation

/// Cadence d'un bouton maintenu appuyé : le rythme s'accélère puis le pas se multiplie.
public struct RepeatAccelerator: Sendable {
    public struct Stage: Sendable, Hashable {
        /// Premier tick concerné par ce palier.
        public var fromTick: Int
        /// Intervalle entre deux répétitions.
        public var interval: TimeInterval
        /// Multiplicateur appliqué au pas.
        public var multiplier: Int

        public init(fromTick: Int, interval: TimeInterval, multiplier: Int) {
            self.fromTick = fromTick
            self.interval = interval
            self.multiplier = multiplier
        }
    }

    /// Délai avant la première répétition après l'appui initial.
    public var initialDelay: TimeInterval
    public var stages: [Stage]

    public init(
        initialDelay: TimeInterval = 0.4,
        stages: [Stage] = [
            Stage(fromTick: 0, interval: 0.18, multiplier: 1),
            Stage(fromTick: 6, interval: 0.10, multiplier: 1),
            Stage(fromTick: 20, interval: 0.07, multiplier: 1),
            Stage(fromTick: 35, interval: 0.07, multiplier: 2),
            Stage(fromTick: 60, interval: 0.06, multiplier: 5)
        ]
    ) {
        self.initialDelay = initialDelay
        self.stages = stages.sorted { $0.fromTick < $1.fromTick }
    }

    public static let standard = RepeatAccelerator()

    private func stage(forTick tick: Int) -> Stage {
        stages.last { tick >= $0.fromTick } ?? Stage(fromTick: 0, interval: 0.18, multiplier: 1)
    }

    /// Intervalle à attendre après le tick `tick` (0 = première répétition automatique).
    public func interval(afterTick tick: Int) -> TimeInterval {
        stage(forTick: tick).interval
    }

    /// Multiplicateur du pas pour le tick `tick`.
    public func multiplier(forTick tick: Int) -> Int {
        stage(forTick: tick).multiplier
    }
}
