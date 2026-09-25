import SwiftUI
import GymCore

struct WorkoutWatchView: View {
    @Environment(WatchSessionStore.self) private var store

    var body: some View {
        NavigationStack {
            if store.snapshot.isSessionActive, let name = store.snapshot.exerciseName {
                activeView(name: name)
            } else if store.snapshot.isSessionActive {
                message(icon: "iphone", text: "Ajoute un exercice sur l'iPhone")
            } else {
                message(icon: "dumbbell.fill", text: "Démarre une séance sur l'iPhone")
            }
        }
        .onAppear { store.requestSnapshot() }
    }

    private func activeView(name: String) -> some View {
        let snapshot = store.snapshot
        return ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text(name)
                    .font(.headline)
                    .lineLimit(2)
                Text("Série \(snapshot.nextSetNumber) · \(WeightFormatter.set(reps: snapshot.suggestedReps, weight: snapshot.suggestedWeight))")
                    .font(.system(.footnote, design: .rounded).monospacedDigit())
                    .foregroundStyle(.secondary)

                if let timer = snapshot.timer {
                    restTimer(timer)
                }

                Button {
                    store.completeSet()
                } label: {
                    Label("Valider", systemImage: "checkmark")
                        .frame(maxWidth: .infinity)
                }
                .tint(WatchTheme.accent)
                .buttonStyle(.borderedProminent)

                if snapshot.hasNextExercise {
                    Button {
                        store.nextExercise()
                    } label: {
                        Label("Exercice suivant", systemImage: "arrow.right")
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .navigationTitle("Séance")
    }

    @ViewBuilder
    private func restTimer(_ timer: RestTimerState) -> some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            if timer.isFinished(at: context.date) {
                Label("C'est reparti !", systemImage: "bolt.fill")
                    .font(.headline)
                    .foregroundStyle(WatchTheme.success)
            } else {
                HStack {
                    Text(DurationFormatter.clock(timer.remaining(at: context.date)))
                        .font(.system(size: 34, weight: .heavy, design: .rounded).monospacedDigit())
                    Spacer()
                    Button {
                        store.skipRest()
                    } label: {
                        Image(systemName: "forward.end.fill")
                    }
                    .frame(width: 44)
                    .accessibilityLabel("Passer le repos")
                }
            }
        }
    }

    private func message(icon: String, text: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title)
                .foregroundStyle(WatchTheme.accent)
            Text(text)
                .font(.footnote)
                .multilineTextAlignment(.center)
            if !store.isPhoneReachable {
                Text("iPhone non joignable")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
