import Foundation
import UserNotifications

/// Notifications locales (fin du repos quand l'app est en arrière-plan).
final class NotificationService {
    static let restEndIdentifier = "rest-timer-end"

    private let center = UNUserNotificationCenter.current()

    func requestAuthorizationIfNeeded() async {
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func scheduleRestEnd(at date: Date, exerciseName: String) {
        cancelRestEnd()
        let interval = date.timeIntervalSinceNow
        guard interval > 0.5 else { return }

        let content = UNMutableNotificationContent()
        content.title = "Repos terminé"
        content.body = exerciseName.isEmpty ? "C'est reparti !" : "\(exerciseName) — c'est reparti !"
        content.sound = .default
        // `.timeSensitive` nécessite la capacité « Time Sensitive Notifications » ; sans elle, iOS applique `.active`.
        content.interruptionLevel = .timeSensitive

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: Self.restEndIdentifier, content: content, trigger: trigger)
        center.add(request)
    }

    func cancelRestEnd() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.restEndIdentifier])
        center.removeDeliveredNotifications(withIdentifiers: [Self.restEndIdentifier])
    }
}
