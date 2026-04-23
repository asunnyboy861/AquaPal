import SwiftUI
import SwiftData
import Charts

struct HistoryView: View {
    @State private var viewModel: HistoryViewModel

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: HistoryViewModel(modelContext: modelContext))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    periodPicker

                    weeklyChart

                    statsGrid

                    drinkBreakdownSection
                }
                .padding()
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle(String(localized: "History"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { viewModel.load() }
        }
    }

    private var periodPicker: some View {
        Picker(String(localized: "Period"), selection: $viewModel.selectedPeriod) {
            ForEach(HistoryViewModel.Period.allCases, id: \.self) { period in
                Text(period.rawValue).tag(period)
            }
        }
        .pickerStyle(.segmented)
    }

    private var weeklyChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "This Week"))
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            Chart {
                ForEach(viewModel.weekGoals, id: \.id) { goal in
                    BarMark(
                        x: .value(String(localized: "Day"), goal.date, unit: .day),
                        y: .value(String(localized: "Amount"), goal.consumedAmount)
                    )
                    .foregroundStyle(goal.isCompleted ? Color.waterBlue : Color.gray.opacity(0.3))
                    .cornerRadius(4)

                    RuleMark(y: .value(String(localized: "Goal"), goal.targetAmount))
                        .foregroundStyle(Color.coralPink.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [4]))
                }
            }
            .frame(height: 200)
            .chartYAxisLabel("ml")

            if viewModel.currentStreak > 0 {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color.warmOrange)
                    Text("\(viewModel.currentStreak)-day streak!")
                        .font(.subheadline.bold())
                        .foregroundStyle(Color.textPrimary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(title: String(localized: "Average"), value: viewModel.averageDaily.mlString, icon: "chart.bar.fill", color: Color.waterBlue)
            StatCard(title: String(localized: "Best"), value: viewModel.bestDay.mlString, icon: "trophy.fill", color: Color.warmOrange)
            StatCard(title: String(localized: "Streak"), value: "\(viewModel.currentStreak) days", icon: "flame.fill", color: Color.coralPink)
            StatCard(title: String(localized: "Total"), value: "\(viewModel.totalDays) days", icon: "calendar", color: Color.mintGreen)
        }
    }

    private var drinkBreakdownSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "Drink Breakdown"))
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            let total = viewModel.drinkBreakdown.values.reduce(0, +)

            ForEach(DrinkType.allCases.filter { viewModel.drinkBreakdown[$0] != nil }, id: \.self) { drink in
                if let amount = viewModel.drinkBreakdown[drink], total > 0 {
                    HStack {
                        Image(systemName: drink.iconName)
                            .foregroundStyle(Color.waterBlue)
                            .frame(width: 24)

                        Text(drink.rawValue)
                            .font(.subheadline)
                            .foregroundStyle(Color.textPrimary)

                        Spacer()

                        Text("\(Int((amount / total) * 100))%")
                            .font(.subheadline)
                            .foregroundStyle(Color.textSecondary)

                        ProgressView(value: amount / total)
                            .tint(Color.waterBlue)
                            .frame(width: 80)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            Text(title)
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}
