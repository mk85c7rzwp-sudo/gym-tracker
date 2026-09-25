import Foundation
import Observation
import WatchConnectivity
import WatchKit
import GymCore

/// État de la séance côté montre, alimenté par l'iPhone.
@MainActor
@Observable
final class WatchSessionStore: NSObject {
    private(set) var snapshot: WatchSnapshot = .idle
    private(set) var isPhoneReachable = false

    @ObservationIgnored private var restEndTask: Task<Void, Never>?

    override init() {
        super.init()
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: Commandes

    func completeSet() {
        send(.completeSet(reps: snapshot.suggestedReps, weight: snapshot.suggestedWeight))
        WKInterfaceDevice.current().play(.success)
    }

    func nextExercise() {
        send(.nextExercise)
        WKInterfaceDevice.current().play(.click)
    }

    func skipRest() {
        send(.skipRest)
        WKInterfaceDevice.current().play(.click)
    }

    func addRest(seconds: Int) {
        send(.addRest(seconds: seconds))
        WKInterfaceDevice.current().play(.click)
    }

    func requestSnapshot() {
        send(.requestSnapshot)
    }

    private func send(_ command: WatchCommand) {
        guard let payload = try? WatchPayloadCodec.encode(command) else { return }
        let session = WCSession.default
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil) { _ in
                // Repli : file d'attente garantie si le message immédiat échoue.
                session.transferUserInfo(payload)
            }
        } else {
            session.transferUserInfo(payload)
        }
    }

    // MARK: Réception

    fileprivate func apply(_ payload: [String: Any]) {
        guard let snapshot = WatchPayloadCodec.snapshot(from: payload) else { return }
        self.snapshot = snapshot
        scheduleRestEndHaptic()
    }

    fileprivate func updateReachability(_ reachable: Bool) {
        isPhoneReachable = reachable
        if reachable { requestSnapshot() }
    }

    /// Vibration de fin de repos quand l'app montre est au premier plan.
    /// (App en arrière-plan : la notification de l'iPhone est relayée sur la montre.)
    private func scheduleRestEndHaptic() {
        restEndTask?.cancel()
        guard let timer = snapshot.timer, !timer.isPaused, !timer.isFinished() else { return }
        let delay = timer.remaining()
        restEndTask = Task {
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            WKInterfaceDevice.current().play(.notification)
            try? await Task.sleep(for: .seconds(0.6))
            WKInterfaceDevice.current().play(.notification)
        }
    }
}

extension WatchSessionStore: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        let context = session.receivedApplicationContext
        let reachable = session.isReachable
        Task { @MainActor in
            self.apply(context)
            self.updateReachability(reachable)
        }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        let reachable = session.isReachable
        Task { @MainActor in self.updateReachability(reachable) }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        Task { @MainActor in self.apply(applicationContext) }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        Task { @MainActor in self.apply(message) }
    }
}
