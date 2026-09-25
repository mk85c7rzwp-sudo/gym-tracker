import SwiftUI

struct RootView: View {
    var storeError: Error?
    @Environment(AppServices.self) private var services
    @State private var selectedTab: AppTab = .workout
    @State private var isShowingStoreError = false

    enum AppTab: Hashable {
        case workout, history, stats, exercises
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            WorkoutTabView()
                .tabItem { Label("Séance", systemImage: "dumbbell.fill") }
                .tag(AppTab.workout)
            HistoryView()
                .safeAreaInset(edge: .bottom) { returnToWorkoutTimer }
                .tabItem { Label("Historique", systemImage: "calendar") }
                .tag(AppTab.history)
            StatsView()
                .safeAreaInset(edge: .bottom) { returnToWorkoutTimer }
                .tabItem { Label("Stats", systemImage: "chart.xyaxis.line") }
                .tag(AppTab.stats)
            ExerciseLibraryView()
                .safeAreaInset(edge: .bottom) { returnToWorkoutTimer }
                .tabItem { Label("Exercices", systemImage: "list.bullet.rectangle") }
                .tag(AppTab.exercises)
        }
        .onChange(of: selectedTab) { _, _ in Haptics.tick() }
        .onChange(of: services.activeWorkout.isActive) { _, isActive in
            // Séance démarrée depuis un autre onglet (« Répéter ») : on y va ; fin de séance : veille rétablie.
            if isActive { selectedTab = .workout }
            services.refreshScreenAwake()
        }
        .onAppear {
            isShowingStoreError = storeError != nil
            services.refreshScreenAwake()
        }
        .alert("Données indisponibles", isPresented: $isShowingStoreError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("La base de données n'a pas pu être ouverte. Les séances de cette session ne seront pas enregistrées.")
        }
    }

    /// Mini-chrono des onglets hors séance ; un tap ramène à la séance.
    private var returnToWorkoutTimer: some View {
        MiniRestTimer { selectedTab = .workout }
    }
}

#Preview {
    let services = AppServices.preview()
    return RootView()
        .environment(services)
        .modelContainer(services.container)
        .preferredColorScheme(.dark)
}
