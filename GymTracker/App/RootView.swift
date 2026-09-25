import SwiftUI

struct RootView: View {
    var storeError: Error?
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
                .tabItem { Label("Historique", systemImage: "calendar") }
                .tag(AppTab.history)
            StatsView()
                .tabItem { Label("Stats", systemImage: "chart.xyaxis.line") }
                .tag(AppTab.stats)
            ExerciseLibraryView()
                .tabItem { Label("Exercices", systemImage: "list.bullet.rectangle") }
                .tag(AppTab.exercises)
        }
        .onChange(of: selectedTab) { _, _ in Haptics.tick() }
        .onAppear { isShowingStoreError = storeError != nil }
        .alert("Données indisponibles", isPresented: $isShowingStoreError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("La base de données n'a pas pu être ouverte. Les séances de cette session ne seront pas enregistrées.")
        }
    }
}

#Preview {
    let services = AppServices.preview()
    return RootView()
        .environment(services)
        .modelContainer(services.container)
        .preferredColorScheme(.dark)
}
