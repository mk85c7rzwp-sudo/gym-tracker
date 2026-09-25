import SwiftUI
import GymCore

/// Bouton qui se répète tant qu'il est maintenu, avec accélération progressive.
/// `action` reçoit le multiplicateur de pas (1 au début, plus grand après un long appui).
struct RepeatButton<Label: View>: View {
    var accelerator: RepeatAccelerator = .standard
    let action: (_ multiplier: Int) -> Void
    @ViewBuilder let label: () -> Label

    @State private var isPressed = false
    @State private var repeatTask: Task<Void, Never>?

    var body: some View {
        label()
            .scaleEffect(isPressed ? 0.9 : 1)
            .brightness(isPressed ? 0.08 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isPressed)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed { begin() }
                    }
                    .onEnded { _ in end() }
            )
            .onDisappear { end() }
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { action(1) }
    }

    private func begin() {
        isPressed = true
        action(1)
        Haptics.tick()
        repeatTask?.cancel()
        repeatTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(accelerator.initialDelay))
            var tick = 0
            while !Task.isCancelled {
                action(accelerator.multiplier(forTick: tick))
                Haptics.tick()
                try? await Task.sleep(for: .seconds(accelerator.interval(afterTick: tick)))
                tick += 1
            }
        }
    }

    private func end() {
        isPressed = false
        repeatTask?.cancel()
        repeatTask = nil
    }
}
