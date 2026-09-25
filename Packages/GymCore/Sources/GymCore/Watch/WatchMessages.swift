import Foundation

/// État de la séance envoyé de l'iPhone vers la montre.
public struct WatchSnapshot: Codable, Hashable, Sendable {
    public var isSessionActive: Bool
    public var exerciseName: String?
    public var muscles: String?
    /// Rang (1-based) de la prochaine série à valider.
    public var nextSetNumber: Int
    public var completedSetCount: Int
    public var suggestedReps: Int
    public var suggestedWeight: Double
    public var timer: RestTimerState?
    public var hasNextExercise: Bool
    public var sentAt: Date

    public init(
        isSessionActive: Bool,
        exerciseName: String? = nil,
        muscles: String? = nil,
        nextSetNumber: Int = 1,
        completedSetCount: Int = 0,
        suggestedReps: Int = 0,
        suggestedWeight: Double = 0,
        timer: RestTimerState? = nil,
        hasNextExercise: Bool = false,
        sentAt: Date = Date()
    ) {
        self.isSessionActive = isSessionActive
        self.exerciseName = exerciseName
        self.muscles = muscles
        self.nextSetNumber = nextSetNumber
        self.completedSetCount = completedSetCount
        self.suggestedReps = suggestedReps
        self.suggestedWeight = suggestedWeight
        self.timer = timer
        self.hasNextExercise = hasNextExercise
        self.sentAt = sentAt
    }

    public static let idle = WatchSnapshot(isSessionActive: false)
}

/// Action demandée par la montre à l'iPhone.
public enum WatchCommand: Codable, Hashable, Sendable {
    case completeSet(reps: Int, weight: Double)
    case nextExercise
    case skipRest
    case addRest(seconds: Int)
    case requestSnapshot
}

/// Encodage des messages dans les dictionnaires `[String: Any]` de WatchConnectivity.
public enum WatchPayloadCodec {
    public static let snapshotKey = "snapshot"
    public static let commandKey = "command"

    public static func encode(_ snapshot: WatchSnapshot) throws -> [String: Any] {
        [snapshotKey: try JSONEncoder().encode(snapshot)]
    }

    public static func encode(_ command: WatchCommand) throws -> [String: Any] {
        [commandKey: try JSONEncoder().encode(command)]
    }

    public static func snapshot(from payload: [String: Any]) -> WatchSnapshot? {
        guard let data = payload[snapshotKey] as? Data else { return nil }
        return try? JSONDecoder().decode(WatchSnapshot.self, from: data)
    }

    public static func command(from payload: [String: Any]) -> WatchCommand? {
        guard let data = payload[commandKey] as? Data else { return nil }
        return try? JSONDecoder().decode(WatchCommand.self, from: data)
    }
}
