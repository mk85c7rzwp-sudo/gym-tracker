import SwiftUI

/// Réglages de séance.
struct SettingsView: View {
    @Environment(AppServices.self) private var services
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppSettings.rirEnabledKey) private var rirEnabled = true
    @AppStorage(AppSettings.keepScreenAwakeKey) private var keepScreenAwake = true

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Suivre le RIR", isOn: $rirEnabled)
                } footer: {
                    Text("Répétitions en réserve, saisies par pastilles 0 à 5+ sous les répétitions. Désactivé : les pastilles sont masquées et le RIR n'est pas enregistré.")
                }
                Section {
                    Toggle("Garder l'écran allumé", isOn: $keepScreenAwake)
                } footer: {
                    Text("Uniquement pendant une séance en cours. L'écran retrouve sa mise en veille normale à la fin de la séance.")
                }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .navigationTitle("Réglages")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
            .onChange(of: keepScreenAwake) { _, _ in services.refreshScreenAwake() }
        }
    }
}
