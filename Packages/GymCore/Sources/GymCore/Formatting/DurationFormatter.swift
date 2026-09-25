import Foundation

public enum DurationFormatter {
    /// Chrono : « 0:45 », « 2:00 », « 12:03 ». Arrondi à la seconde supérieure pour ne jamais afficher 0:00 trop tôt.
    public static func clock(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval.rounded(.up)))
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    /// Dépassement : « +0:42 ».
    public static func overtime(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval))
        return String(format: "+%d:%02d", total / 60, total % 60)
    }

    /// Durée écoulée d'une séance : « 05:12 », « 1:04:09 ».
    public static func elapsed(_ interval: TimeInterval) -> String {
        let total = max(0, Int(interval))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Durée lisible : « 42 min », « 1 h 04 », « 2 h ».
    public static func short(_ interval: TimeInterval) -> String {
        let totalMinutes = max(0, Int((interval / 60).rounded()))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 { return "\(minutes) min" }
        if minutes == 0 { return "\(hours) h" }
        return String(format: "%d h %02d", hours, minutes)
    }
}
