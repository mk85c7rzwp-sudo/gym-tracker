import SwiftUI
import SwiftData
import GymCore

struct StartWorkoutView: View {
    @Environment(AppServices.self) private var services
    @Query(StartWorkoutView.recentDescriptor) private var recentSessions: [WorkoutSession]
    @State private var isShowingSettings = false

    static var recentDescriptor: FetchDescriptor<WorkoutSession> {
        var descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.endedAt != nil },
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 3
        return descriptor
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    if recentSessions.isEmpty {
                        firstLaunchCard
                    } else {
                        Text("Dernières séances")
                            .font(.rounded(.headline))
                            .foregroundStyle(Theme.textSecondary)
                        ForEach(recentSessions) { session in
                            RecentSessionCard(session: session, isLatest: session.id == recentSessions.first?.id) {
                                services.activeWorkout.repeatSession(session)
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Metrics.horizontalPadding)
                .padding(.top, 8)
            }
            .scrollIndicators(.hidden)
            .safeAreaInset(edge: .bottom) {
                Button {
                    services.activeWorkout.startSession()
                } label: {
                    Label("Démarrer une séance", systemImage: "play.fill")
                        .font(.rounded(.title3, weight: .bold))
                }
                .buttonStyle(PrimaryButtonStyle(height: 72))
                .padding(.horizontal, Theme.Metrics.horizontalPadding)
                .padding(.bottom, 12)
            }
            .appBackground()
            .navigationTitle("Séance")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isShowingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Réglages")
                }
            }
            .sheet(isPresented: $isShowingSettings) {
                SettingsView()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)).capitalized)
                .font(.rounded(.subheadline))
                .foregroundStyle(Theme.accentBright)
            Text("Prêt à t'entraîner ?")
                .font(.rounded(.title2, weight: .bold))
                .foregroundStyle(Theme.textPrimary)
        }
    }

    private var firstLaunchCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: "bolt.heart.fill")
                .font(.title)
                .foregroundStyle(Theme.accent)
            Text("Ta première séance")
                .font(.rounded(.headline))
            Text("Démarre une séance puis ajoute tes exercices au fur et à mesure. Tes performances seront mémorisées pour la prochaine fois.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
        }
        .card()
    }
}

private struct RecentSessionCard: View {
    let session: WorkoutSession
    var isLatest = false
    var onRepeat: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(session.title)
                .font(.rounded(.headline))
                .foregroundStyle(Theme.textPrimary)
            Text(session.startedAt.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            HStack(spacing: 14) {
                Label(DurationFormatter.short(session.duration), systemImage: "clock")
                Label(WeightFormatter.volume(session.totalVolume), systemImage: "scalemass")
                Label("\(session.completedSetCount) séries", systemImage: "square.stack")
            }
            .font(.rounded(.caption, weight: .medium))
            .foregroundStyle(Theme.textSecondary)
            if isLatest {
                Button(action: onRepeat) {
                    Label("Répéter cette séance", systemImage: "arrow.clockwise")
                }
                .buttonStyle(SecondaryButtonStyle(height: 48, foreground: Theme.accentBright))
                .padding(.top, 6)
            }
        }
        .card()
    }
}
