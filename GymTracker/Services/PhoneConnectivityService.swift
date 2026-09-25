import Foundation
import WatchConnectivity
import GymCore

/// Pont iPhone ↔ Apple Watch. L'iPhone est la source de vérité :
/// il envoie un `WatchSnapshot` et reçoit des `WatchCommand`.
@MainActor
final class PhoneConnectivityService: NSObject {
    var commandHandler: ((WatchCommand) -> Void)?
    var snapshotProvider: (() -> WatchSnapshot)?

    private var session: WCSession? {
        WCSession.isSupported() ? WCSession.default : nil
    }

    func activate() {
        guard let session else { return }
        session.delegate = self
        session.activate()
    }

    func send(_ snapshot: WatchSnapshot) {
        guard let session,
              session.activationState == .activated,
              session.isPaired,
              session.isWatchAppInstalled,
              let payload = try? WatchPayloadCodec.encode(snapshot) else { return }
        // Le contexte d'application est livré même si la montre est inactive ;
        // le message immédiat assure la fluidité quand l'app montre est ouverte.
        try? session.updateApplicationContext(payload)
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil, errorHandler: nil)
        }
    }

    func sendCurrentSnapshot() {
        guard let snapshot = snapshotProvider?() else { return }
        send(snapshot)
    }

    private func handle(_ message: [String: Any]) {
        guard let command = WatchPayloadCodec.command(from: message) else { return }
        if command == .requestSnapshot {
            sendCurrentSnapshot()
        } else {
            commandHandler?(command)
        }
    }
}

extension PhoneConnectivityService: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        Task { @MainActor in self.sendCurrentSnapshot() }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        // Changement de montre appairée : on réactive la session.
        session.activate()
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor in self.handle(message) }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        replyHandler([:])
        Task { @MainActor in self.handle(message) }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any]) {
        Task { @MainActor in self.handle(userInfo) }
    }
}
