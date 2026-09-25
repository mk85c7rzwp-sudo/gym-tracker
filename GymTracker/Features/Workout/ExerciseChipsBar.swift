import SwiftUI

/// Exercices de la séance, en puces défilables. Appui long : retirer / réordonner.
struct ExerciseChipsBar: View {
    let viewModel: ActiveWorkoutViewModel
    @State private var isReordering = false

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(viewModel.entries) { entry in
                        chip(for: entry)
                            .id(entry.id)
                    }
                    Button {
                        Haptics.tap()
                        viewModel.isPickerPresented = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 17, weight: .bold))
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(Theme.accentSoft))
                            .foregroundStyle(Theme.accentBright)
                    }
                    .accessibilityLabel("Ajouter un exercice")
                    .id("add")
                }
                .padding(.horizontal, Theme.Metrics.horizontalPadding)
                .padding(.vertical, 8)
            }
            .scrollIndicators(.hidden)
            .onChange(of: viewModel.currentEntry?.id) { _, id in
                withAnimation(.snappy) {
                    if let id {
                        proxy.scrollTo(id, anchor: .center)
                    } else {
                        proxy.scrollTo("add", anchor: .center)
                    }
                }
            }
            .onAppear {
                if let id = viewModel.currentEntry?.id { proxy.scrollTo(id, anchor: .center) }
            }
        }
        .sheet(isPresented: $isReordering) {
            ReorderEntriesSheet(viewModel: viewModel)
        }
    }

    private func chip(for entry: WorkoutExercise) -> some View {
        let isSelected = entry.id == viewModel.currentEntry?.id
        let done = entry.completedSets.count
        return Button {
            viewModel.select(entry)
        } label: {
            HStack(spacing: 8) {
                Text(entry.displayName)
                    .font(.rounded(.subheadline, weight: .semibold))
                    .lineLimit(1)
                if done > 0 {
                    Text("\(done)")
                        .font(.number(12, weight: .bold))
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(isSelected ? Color.white.opacity(0.25) : Theme.accentSoft))
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .foregroundStyle(isSelected ? Color.white : Theme.textPrimary)
            .background(Capsule().fill(isSelected ? Theme.accent : Theme.surfaceElevated))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Réordonner les exercices", systemImage: "arrow.up.arrow.down") {
                isReordering = true
            }
            Button("Retirer de la séance", systemImage: "trash", role: .destructive) {
                viewModel.removeEntry(entry)
            }
        }
    }
}

/// Réordonnancement des exercices de la séance.
private struct ReorderEntriesSheet: View {
    let viewModel: ActiveWorkoutViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(viewModel.entries) { entry in
                    HStack {
                        Text(entry.displayName)
                        Spacer()
                        Text("\(entry.completedSets.count) séries")
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .frame(minHeight: 44)
                }
                .onMove { source, destination in
                    viewModel.moveEntries(from: source, to: destination)
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Ordre des exercices")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
