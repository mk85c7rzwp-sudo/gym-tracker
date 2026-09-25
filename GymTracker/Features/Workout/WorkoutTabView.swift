import SwiftUI

/// Onglet Séance : écran de démarrage ou séance en cours.
struct WorkoutTabView: View {
    @Environment(AppServices.self) private var services

    var body: some View {
        Group {
            if services.activeWorkout.isActive {
                ActiveWorkoutView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                StartWorkoutView()
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: services.activeWorkout.isActive)
    }
}
