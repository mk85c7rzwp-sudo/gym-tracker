import SwiftUI
import GymCore

/// Les 8 durées de repos, pour un `Menu` ou un `contextMenu`. Le choix est enregistré sur l'exercice.
struct RestDurationMenuItems: View {
    let current: RestDuration
    let onSelect: (RestDuration) -> Void

    var body: some View {
        Section("Repos de l'exercice") {
            ForEach(RestDuration.allCases) { duration in
                Button {
                    onSelect(duration)
                } label: {
                    if duration == current {
                        Label(duration.label, systemImage: "checkmark")
                    } else {
                        Text(duration.label)
                    }
                }
            }
        }
    }
}
