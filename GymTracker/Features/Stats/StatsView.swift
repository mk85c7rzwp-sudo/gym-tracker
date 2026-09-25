import SwiftUI
import SwiftData
import Charts
import GymCore

/// Onglet Statistiques : progression par exercice et volume par séance.
struct StatsView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case exercise = "Exercice"
        case sessions = "Séances"
        var id: String { rawValue }
    }

    @Environment(AppServices.self) private var services
    @State private var mode: Mode = .exercise

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Picker("Vue", selection: $mode) {
                        ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    switch mode {
                    case .exercise:
                        ExerciseStatsSection(workouts: services.workouts)
                    case .sessions:
                        SessionStatsSection()
                    }
                }
                .padding(Theme.Metrics.horizontalPadding)
            }
            .appBackground()
            .navigationTitle("Statistiques")
        }
    }
}

// MARK: - Exercice

private struct ExerciseStatsSection: View {
    @Query(sort: \Exercise.name) private var allExercises: [Exercise]
    @State private var viewModel: StatsViewModel

    init(workouts: WorkoutService) {
        _viewModel = State(initialValue: StatsViewModel(workouts: workouts))
    }

    /// Exercices ayant au moins une séance terminée.
    private var exercises: [Exercise] {
        allExercises.filter { $0.lastPerformedAt != nil }
    }

    private var selected: Exercise? {
        exercises.first { $0.id == viewModel.selectedExerciseID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if exercises.isEmpty {
                ContentUnavailableView(
                    "Pas encore de données",
                    systemImage: "chart.xyaxis.line",
                    description: Text("Termine une séance pour voir ta progression.")
                )
            } else {
                exerciseMenu
                if let selected {
                    recordTiles(for: selected)
                }
                if viewModel.points.count < 2 {
                    Text("Encore une séance sur cet exercice pour afficher les courbes.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                        .card()
                }
                if let tracking = selected?.tracking {
                    charts(for: tracking)
                }
            }
        }
        .onAppear { viewModel.load(exercises: exercises) }
        .onChange(of: viewModel.selectedExerciseID) { _, _ in viewModel.load(exercises: exercises) }
        .onChange(of: exercises.count) { _, _ in viewModel.load(exercises: exercises) }
    }

    private var exerciseMenu: some View {
        Menu {
            Picker("Exercice", selection: $viewModel.selectedExerciseID) {
                ForEach(exercises) { exercise in
                    Text(exercise.name).tag(Optional(exercise.id))
                }
            }
        } label: {
            HStack {
                Text(selected?.name ?? "Choisir un exercice")
                    .font(.rounded(.title3, weight: .bold))
                    .foregroundStyle(Theme.textPrimary)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Theme.accentBright)
                Spacer()
            }
            .frame(minHeight: 44)
        }
    }

    /// Courbes pertinentes selon ce que l'exercice enregistre.
    @ViewBuilder
    private func charts(for tracking: TrackingMode) -> some View {
        let points = viewModel.points
        if tracking == .weightReps {
            ProgressChart(title: "Charge max", unit: "kg", points: points, value: \.maxWeight, badge: viewModel.weightProgress)
        }
        if tracking.usesReps {
            ProgressChart(title: "Meilleure série (reps)", unit: "reps", points: points, value: { Double($0.bestReps) })
        }
        if tracking == .weightReps {
            ProgressChart(title: "1RM estimé", unit: "kg", points: points, value: \.estimatedOneRepMax)
            ProgressChart(title: "Volume sur l'exercice", unit: "kg", points: points, value: \.volume, style: .bar)
        }
        if tracking == .bodyweightReps || tracking == .reps {
            ProgressChart(title: "Répétitions totales", unit: "reps", points: points, value: { Double($0.totalReps) }, style: .bar)
        }
        if tracking == .weightDuration {
            ProgressChart(title: "Charge max", unit: "kg", points: points, value: \.maxWeight, badge: viewModel.weightProgress)
        }
        if tracking.usesDuration {
            ProgressChart(title: "Meilleure durée", unit: "s", points: points, value: \.bestDuration)
        }
    }

    private func recordTiles(for exercise: Exercise) -> some View {
        let kinds = RecordKind.applicable(to: exercise.tracking)
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: kinds.count), spacing: 10) {
            ForEach(kinds) { kind in
                StatTile(
                    title: kind.title,
                    value: exercise.record(kind).map { kind.formatted($0.value) } ?? "—",
                    systemImage: kind.symbolName,
                    tint: Theme.record
                )
            }
        }
    }
}

/// Courbe (ou barres) de progression d'un indicateur.
private struct ProgressChart: View {
    enum Style { case line, bar }

    let title: String
    let unit: String
    let points: [ExerciseProgressPoint]
    let value: (ExerciseProgressPoint) -> Double
    var badge: Double?
    var style: Style = .line

    init(title: String, unit: String, points: [ExerciseProgressPoint], value: @escaping (ExerciseProgressPoint) -> Double, badge: Double? = nil, style: Style = .line) {
        self.title = title
        self.unit = unit
        self.points = points
        self.value = value
        self.badge = badge
        self.style = style
    }

    var body: some View {
        if points.count >= 2 {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(title)
                        .font(.rounded(.headline, weight: .bold))
                    Spacer()
                    if let last = points.last {
                        Text("\(WeightFormatter.string(value(last).rounded(toPlaces: 1))) \(unit)")
                            .font(.number(15, weight: .semibold))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    if let badge {
                        Text(String(format: "%+.0f %%", badge))
                            .font(.number(13, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill((badge >= 0 ? Theme.success : Theme.danger).opacity(0.18)))
                            .foregroundStyle(badge >= 0 ? Theme.success : Theme.danger)
                    }
                }
                Chart(points) { point in
                    switch style {
                    case .line:
                        AreaMark(x: .value("Date", point.date), y: .value(title, value(point)))
                            .foregroundStyle(LinearGradient(colors: [Theme.accent.opacity(0.35), Theme.accent.opacity(0)], startPoint: .top, endPoint: .bottom))
                            .interpolationMethod(.monotone)
                        LineMark(x: .value("Date", point.date), y: .value(title, value(point)))
                            .foregroundStyle(Theme.accent)
                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                            .interpolationMethod(.monotone)
                        PointMark(x: .value("Date", point.date), y: .value(title, value(point)))
                            .foregroundStyle(Theme.accentBright)
                            .symbolSize(30)
                    case .bar:
                        BarMark(x: .value("Date", point.date, unit: .day), y: .value(title, value(point)))
                            .foregroundStyle(Theme.accent.gradient)
                            .cornerRadius(4)
                    }
                }
                .chartYScale(domain: .automatic(includesZero: style == .bar))
                .frame(height: 180)
            }
            .card()
        }
    }
}

// MARK: - Séances

private struct SessionStatsSection: View {
    @Query(filter: #Predicate<WorkoutSession> { $0.endedAt != nil }, sort: \WorkoutSession.startedAt)
    private var sessions: [WorkoutSession]

    private var recent: [WorkoutSession] { Array(sessions.suffix(20)) }

    private var thisMonthCount: Int {
        let calendar = Calendar.current
        return sessions.filter { calendar.isDate($0.startedAt, equalTo: .now, toGranularity: .month) }.count
    }

    private var averageDuration: TimeInterval {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.duration } / Double(sessions.count)
    }

    private var averageVolume: Double {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.totalVolume } / Double(sessions.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if sessions.isEmpty {
                ContentUnavailableView(
                    "Pas encore de séance",
                    systemImage: "chart.bar",
                    description: Text("Termine une séance pour voir tes statistiques.")
                )
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                    StatTile(title: "Séances", value: "\(sessions.count)", systemImage: "number")
                    StatTile(title: "Ce mois-ci", value: "\(thisMonthCount)", systemImage: "calendar")
                    StatTile(title: "Durée moy.", value: DurationFormatter.short(averageDuration), systemImage: "clock")
                    StatTile(title: "Volume moy.", value: WeightFormatter.volume(averageVolume), systemImage: "scalemass")
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Volume total par séance")
                        .font(.rounded(.headline, weight: .bold))
                    Chart(recent) { session in
                        BarMark(
                            x: .value("Séance", session.startedAt, unit: .day),
                            y: .value("Volume (kg)", session.totalVolume)
                        )
                        .foregroundStyle(Theme.accent.gradient)
                        .cornerRadius(4)
                    }
                    .frame(height: 220)
                }
                .card()
            }
        }
    }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let factor = pow(10, Double(places))
        return (self * factor).rounded() / factor
    }
}
