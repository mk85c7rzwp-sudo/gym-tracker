import SwiftUI
import GymCore

/// Séance en cours : barre des exercices + écran de l'exercice affiché.
struct ActiveWorkoutView: View {
    @Environment(AppServices.self) private var services
    @State private var isConfirmingFinish = false
    @State private var isShowingEmptyAlert = false

    var body: some View {
        @Bindable var viewModel = services.activeWorkout

        NavigationStack {
            VStack(spacing: 0) {
                ExerciseChipsBar(viewModel: viewModel)
                if let entry = viewModel.currentEntry {
                    ExerciseLogView(entry: entry, viewModel: viewModel)
                        .id(entry.id)
                } else {
                    emptyState(viewModel: viewModel)
                }
            }
            .appBackground()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if let session = viewModel.session {
                        ElapsedTimeLabel(since: session.startedAt)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Terminer") {
                        Haptics.tap()
                        isConfirmingFinish = true
                    }
                    .font(.rounded(.headline, weight: .bold))
                    .foregroundStyle(Theme.accentBright)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .confirmationDialog("Terminer la séance ?", isPresented: $isConfirmingFinish, titleVisibility: .visible) {
                Button("Terminer la séance") {
                    if !viewModel.finishSession() { isShowingEmptyAlert = true }
                }
                Button("Abandonner la séance", role: .destructive) {
                    viewModel.discardSession()
                }
                Button("Continuer", role: .cancel) {}
            } message: {
                Text("La séance sera archivée dans l'historique. Les séries non validées sont ignorées.")
            }
            .alert("Séance vide", isPresented: $isShowingEmptyAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Aucune série n'a été validée : la séance n'a pas été enregistrée.")
            }
            .sheet(isPresented: $viewModel.isPickerPresented) {
                ExercisePickerView(
                    alreadyInSession: Set(viewModel.entries.compactMap { $0.exercise?.id })
                ) { exercise in
                    viewModel.addExercise(exercise)
                }
            }
            .overlay(alignment: .top) {
                if let celebration = viewModel.celebration {
                    RecordBanner(celebration: celebration)
                        .padding(.horizontal, Theme.Metrics.horizontalPadding)
                        .padding(.top, 4)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .onTapGesture { viewModel.dismissCelebration() }
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.celebration)
        }
    }

    private func emptyState(viewModel: ActiveWorkoutViewModel) -> some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "dumbbell.fill")
                .font(.system(size: 48))
                .foregroundStyle(Theme.accent)
            Text("Ajoute ton premier exercice")
                .font(.rounded(.title3, weight: .bold))
            Spacer()
            Button {
                viewModel.isPickerPresented = true
            } label: {
                Label("Ajouter un exercice", systemImage: "plus")
            }
            .buttonStyle(PrimaryButtonStyle(height: 72))
            .padding(.horizontal, Theme.Metrics.horizontalPadding)
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Durée écoulée de la séance, mise à jour chaque seconde.
struct ElapsedTimeLabel: View {
    let since: Date

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            Label(DurationFormatter.elapsed(context.date.timeIntervalSince(since)), systemImage: "timer")
                .font(.number(17, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
                .labelStyle(.titleAndIcon)
        }
    }
}

/// Bannière de nouveau record.
struct RecordBanner: View {
    let celebration: RecordCelebration

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title2)
                .foregroundStyle(Theme.record)
            VStack(alignment: .leading, spacing: 2) {
                Text("Nouveau record !")
                    .font(.rounded(.headline, weight: .bold))
                Text(celebration.kinds.map(\.title).joined(separator: " · "))
                    .font(.rounded(.subheadline, weight: .medium))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
        }
        .padding(14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .strokeBorder(Theme.record.opacity(0.5))
        )
        .shadow(color: Theme.record.opacity(0.25), radius: 16)
    }
}
