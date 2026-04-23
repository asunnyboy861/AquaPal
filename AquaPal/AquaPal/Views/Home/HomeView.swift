import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var viewModel: HomeViewModel
    @Environment(\.modelContext) private var modelContext
    @Binding var isPro: Bool

    init(modelContext: ModelContext, isPro: Binding<Bool>) {
        _viewModel = State(initialValue: HomeViewModel(modelContext: modelContext))
        _isPro = isPro
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    greetingSection

                    if let buddy = viewModel.buddy {
                        BuddyAreaView(
                            mood: buddy.mood,
                            appearance: buddy.appearance,
                            level: buddy.level,
                            buddyName: buddy.name
                        )
                    }

                    ProgressRingView(
                        progress: viewModel.dailyProgress,
                        consumed: viewModel.todayTotal,
                        target: viewModel.dailyGoal?.targetAmount ?? 2500,
                        useOunces: viewModel.profile?.useOunces ?? false
                    )

                    QuickLogView(
                        amounts: (
                            viewModel.profile?.quickLog1 ?? 250,
                            viewModel.profile?.quickLog2 ?? 500,
                            viewModel.profile?.quickLog3 ?? 350
                        ),
                        useOunces: viewModel.profile?.useOunces ?? false,
                        onLog: { amount in
                            viewModel.logWater(amount: amount, drinkType: .water)
                        }
                    )

                    Button {
                        viewModel.showDrinkPicker = true
                    } label: {
                        Label(String(localized: "More Drinks"), systemImage: "plus.circle.fill")
                            .font(.headline)
                            .foregroundStyle(Color.waterBlue)
                    }

                    if !viewModel.todayLogs.isEmpty {
                        todayLogsSection
                    }
                }
                .padding()
            }
            .navigationTitle(String(localized: "AquaPal"))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $viewModel.showDrinkPicker) {
                DrinkPickerView(isPro: isPro) { drinkType in
                    viewModel.showDrinkPicker = false
                    viewModel.showCustomInput = true
                }
            }
            .alert(String(localized: "Log Water"), isPresented: $viewModel.showCustomInput) {
                TextField(String(localized: "Amount (ml)"), text: $viewModel.customAmount)
                    .keyboardType(.decimalPad)
                Button(String(localized: "Log")) { viewModel.logCustomAmount() }
                Button(String(localized: "Cancel"), role: .cancel) { viewModel.customAmount = "" }
            } message: {
                Text(String(localized: "Enter the amount of water you drank"))
            }
            .onAppear { viewModel.load() }
        }
    }

    private var greetingSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.greeting)
                .font(.title2.bold())
                .foregroundStyle(Color.textPrimary)

            Text(viewModel.buddyMessage)
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var todayLogsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "Today's Log"))
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            ForEach(viewModel.todayLogs.prefix(5)) { log in
                HStack {
                    Image(systemName: log.drinkType.iconName)
                        .foregroundStyle(Color.waterBlue)
                        .frame(width: 24)

                    Text(log.drinkType.rawValue)
                        .font(.subheadline)
                        .foregroundStyle(Color.textPrimary)

                    Spacer()

                    Text(log.amount.volumeString(useOunces: viewModel.profile?.useOunces ?? false))
                        .font(.subheadline)
                        .foregroundStyle(Color.textSecondary)

                    Text(log.timestamp.minutesAgoText)
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}
