import SwiftUI
import SwiftData
import GymCore

/// Onglet Historique : séances terminées, regroupées par mois.
struct HistoryView: View {
    @Environment(AppServices.self) private var services
    @Query(filter: #Predicate<WorkoutSession> { $0.endedAt != nil }, sort: \WorkoutSession.startedAt, order: .reverse)
    private var sessions: [WorkoutSession]

    @State private var pendingDeletion: WorkoutSession?

    private var sections: [HistorySection<WorkoutSession>] {
        HistoryGrouping.byMonth(sessions, date: \.startedAt)
    }

    var body: some View {
        NavigationStack {
            List {
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "Aucune séance",
                        systemImage: "calendar.badge.clock",
                        description: Text("Tes séances terminées apparaîtront ici.")
                    )
                    .listRowBackground(Color.clear)
                }
                ForEach(sections) { section in
                    Section {
                        ForEach(section.items) { session in
                            NavigationLink(value: session) {
                                HistoryRow(session: session)
                            }
                            .listRowBackground(Theme.surface)
                            .swipeActions {
                                Button("Supprimer", systemImage: "trash", role: .destructive) {
                                    pendingDeletion = session
                                }
                            }
                        }
                    } header: {
                        Text(section.monthStart.formatted(.dateTime.month(.wide).year()).capitalized)
                            .font(.rounded(.subheadline, weight: .bold))
                            .foregroundStyle(Theme.textSecondary)
                            .textCase(nil)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .navigationTitle("Historique")
            .navigationDestination(for: WorkoutSession.self) { session in
                SessionDetailView(session: session)
            }
            .confirmationDialog(
                "Supprimer cette séance ?",
                isPresented: Binding(get: { pendingDeletion != nil }, set: { if !$0 { pendingDeletion = nil } }),
                titleVisibility: .visible,
                presenting: pendingDeletion
            ) { session in
                Button("Supprimer", role: .destructive) {
                    let exercises = services.workouts.deleteSession(session)
                    services.records.refresh(for: exercises)
                    pendingDeletion = nil
                }
            } message: { _ in
                Text("Cette action est définitive. Les records seront recalculés.")
            }
        }
    }
}

struct HistoryRow: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(session.title)
                .font(.rounded(.headline))
                .foregroundStyle(Theme.textPrimary)
            Text(session.startedAt.formatted(.dateTime.weekday(.wide).day().month(.wide).year()))
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            HStack(spacing: 12) {
                Label(DurationFormatter.short(session.duration), systemImage: "clock")
                Label(WeightFormatter.volume(session.totalVolume), systemImage: "scalemass")
                Label("\(session.completedSetCount)", systemImage: "square.stack")
            }
            .font(.rounded(.caption, weight: .medium))
            .foregroundStyle(Theme.textTertiary)
        }
        .padding(.vertical, 4)
    }
}
