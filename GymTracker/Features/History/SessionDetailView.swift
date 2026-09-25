import SwiftUI
import GymCore

/// Détail d'une séance archivée.
struct SessionDetailView: View {
    @Bindable var session: WorkoutSession
    @Environment(\.modelContext) private var context
    @Environment(AppServices.self) private var services
    @State private var isRenaming = false
    @State private var draftTitle = ""

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        let summary = session.summary

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(session.startedAt.formatted(.dateTime.weekday(.wide).day().month(.wide).year().hour().minute()))
                    .font(.rounded(.subheadline))
                    .foregroundStyle(Theme.textSecondary)

                LazyVGrid(columns: columns, spacing: 10) {
                    StatTile(title: "Durée", value: DurationFormatter.short(summary.duration), systemImage: "clock")
                    StatTile(title: "Volume total", value: WeightFormatter.volume(summary.totalVolume), systemImage: "scalemass")
                    StatTile(title: "Séries", value: "\(summary.setCount)", systemImage: "square.stack")
                    StatTile(title: "Répétitions", value: "\(summary.totalReps)", systemImage: "repeat")
                }

                ForEach(session.orderedEntries.filter(\.hasCompletedSets)) { entry in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(entry.displayName)
                                .font(.rounded(.headline, weight: .bold))
                            Spacer()
                            Text(WeightFormatter.volume(entry.volume))
                                .font(.rounded(.subheadline, weight: .semibold))
                                .foregroundStyle(Theme.accentBright)
                        }
                        ForEach(Array(entry.completedSets.enumerated()), id: \.element.id) { index, set in
                            HStack {
                                Text("Série \(index + 1)")
                                    .foregroundStyle(Theme.textSecondary)
                                Spacer()
                                Text(set.displayComponents.joined(separator: "  |  "))
                                    .font(.number(16, weight: .semibold))
                            }
                            .font(.rounded(.subheadline))
                        }
                    }
                    .card()
                }

                if !session.notes.isEmpty {
                    Text(session.notes)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .card()
                }
            }
            .padding(Theme.Metrics.horizontalPadding)
        }
        .appBackground()
        .navigationTitle(session.title)
        .navigationBarTitleDisplayMode(.large)
        .safeAreaInset(edge: .bottom) {
            Button {
                services.activeWorkout.repeatSession(session)
            } label: {
                Label(services.activeWorkout.isActive ? "Une séance est déjà en cours" : "Répéter cette séance",
                      systemImage: "arrow.clockwise")
            }
            .buttonStyle(PrimaryButtonStyle(color: services.activeWorkout.isActive ? Theme.surfaceElevated : Theme.accent))
            .disabled(services.activeWorkout.isActive)
            .padding(.horizontal, Theme.Metrics.horizontalPadding)
            .padding(.bottom, 8)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    draftTitle = session.title
                    isRenaming = true
                } label: {
                    Image(systemName: "pencil")
                }
                .accessibilityLabel("Renommer la séance")
            }
        }
        .alert("Renommer la séance", isPresented: $isRenaming) {
            TextField("Titre", text: $draftTitle)
            Button("Annuler", role: .cancel) {}
            Button("Enregistrer") {
                let title = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !title.isEmpty else { return }
                session.title = title
                session.isTitleCustom = true
                try? context.save()
            }
        }
    }
}
