import SwiftUI

@main
struct GymTrackerWatchApp: App {
    @State private var store = WatchSessionStore()

    var body: some Scene {
        WindowGroup {
            WorkoutWatchView()
                .environment(store)
                .tint(WatchTheme.accent)
        }
    }
}

enum WatchTheme {
    static let accent = Color(red: 0.12, green: 0.46, blue: 1.0)
    static let success = Color(red: 0.19, green: 0.84, blue: 0.52)
}
