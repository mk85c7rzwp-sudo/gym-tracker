import SwiftUI
import SwiftData

@main
struct GymTrackerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var services: AppServices
    private let storeError: Error?

    init() {
        let container: ModelContainer
        var storeError: Error?
        do {
            container = try ModelSchema.makeContainer()
        } catch {
            // Base illisible : l'app reste utilisable en mémoire et l'utilisateur est prévenu.
            storeError = error
            do {
                container = try ModelSchema.makeContainer(inMemory: true)
            } catch {
                fatalError("Impossible de créer le stockage SwiftData, même en mémoire : \(error)")
            }
        }
        self.storeError = storeError
        _services = State(initialValue: AppServices(container: container))
    }

    var body: some Scene {
        WindowGroup {
            RootView(storeError: storeError)
                .environment(services)
                .modelContainer(services.container)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
        .onChange(of: scenePhase) { _, phase in
            services.handleScenePhase(phase)
        }
    }
}
