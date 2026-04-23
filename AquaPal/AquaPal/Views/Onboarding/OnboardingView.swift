import SwiftUI
import SwiftData

struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    let onComplete: () -> Void

    init(modelContext: ModelContext, onComplete: @escaping () -> Void) {
        _viewModel = State(initialValue: OnboardingViewModel(modelContext: modelContext))
        self.onComplete = onComplete
    }

    var body: some View {
        VStack(spacing: 0) {
            ProgressBar(currentStep: viewModel.step, totalSteps: viewModel.totalSteps)
                .padding(.horizontal)
                .padding(.top, 16)

            TabView(selection: $viewModel.step) {
                welcomeStep.tag(0)
                profileStep.tag(1)
                goalStep.tag(2)
                buddyStep.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: viewModel.step)

            bottomButtons
                .padding()
        }
        .background(Color(.systemBackground))
    }

    private var welcomeStep: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "drop.fill")
                .font(.system(size: 80))
                .foregroundStyle(Color.waterBlue)

            Text(String(localized: "Welcome to AquaPal"))
                .font(.largeTitle.bold())
                .foregroundStyle(Color.textPrimary)

            Text(String(localized: "Your personal hydration companion that makes drinking water fun and rewarding. Let's set up your profile!"))
                .font(.body)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()
        }
    }

    private var profileStep: some View {
        VStack(spacing: 24) {
            Text(String(localized: "Tell us about yourself"))
                .font(.title2.bold())
                .foregroundStyle(Color.textPrimary)

            VStack(spacing: 16) {
                HStack {
                    Text(String(localized: "Weight (kg)"))
                        .font(.subheadline)
                    TextField("70", text: $viewModel.weightText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                }

                HStack {
                    Text(String(localized: "Gender"))
                        .font(.subheadline)
                    Spacer()
                    Picker("", selection: $viewModel.isMale) {
                        Text(String(localized: "Male")).tag(true)
                        Text(String(localized: "Female")).tag(false)
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 200)
                }

                VStack(alignment: .leading) {
                    Text(String(localized: "Activity Level"))
                        .font(.subheadline)
                    Picker("", selection: $viewModel.activityLevel) {
                        ForEach(UserProfile.ActivityLevel.allCases, id: \.self) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()
        }
        .padding(.horizontal)
    }

    private var goalStep: some View {
        VStack(spacing: 24) {
            Text(String(localized: "Your Daily Goal"))
                .font(.title2.bold())
                .foregroundStyle(Color.textPrimary)

            ZStack {
                ProgressRingView(
                    progress: 0.7,
                    consumed: viewModel.calculatedTarget * 0.7,
                    target: viewModel.calculatedTarget,
                    useOunces: false
                )
                .frame(width: 160, height: 160)

                VStack(spacing: 4) {
                    Text(viewModel.calculatedTarget.mlString)
                        .font(.title3.bold())
                        .foregroundStyle(Color.textPrimary)

                    Text(String(localized: "Recommended"))
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Text(String(localized: "Based on your profile, we recommend this daily hydration target. You can always adjust it later in Settings."))
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            VStack(spacing: 12) {
                Toggle(String(localized: "Enable Smart Reminders"), isOn: $viewModel.reminderEnabled)

                if viewModel.reminderEnabled {
                    HStack {
                        Text(String(localized: "From"))
                        Picker("", selection: $viewModel.reminderStartHour) {
                            ForEach(5..<12) { Text("\($0):00").tag($0) }
                        }
                        .pickerStyle(.menu)

                        Text(String(localized: "To"))
                        Picker("", selection: $viewModel.reminderEndHour) {
                            ForEach(18..<24) { Text("\($0):00").tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Spacer()
        }
        .padding(.horizontal)
    }

    private var buddyStep: some View {
        VStack(spacing: 24) {
            Text(String(localized: "Meet Your Buddy"))
                .font(.title2.bold())
                .foregroundStyle(Color.textPrimary)

            ZStack {
                Circle()
                    .fill(Color.waterBlue.opacity(0.2))
                    .frame(width: 140, height: 140)

                Image(systemName: "drop.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(Color.waterBlue)
            }

            Text(String(localized: "Your AquaPal buddy will grow and evolve as you stay hydrated. Give it a name!"))
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            TextField(String(localized: "Buddy Name"), text: $viewModel.buddyName)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            Spacer()
        }
        .padding(.horizontal)
    }

    private var bottomButtons: some View {
        HStack {
            if viewModel.step > 0 {
                Button(String(localized: "Back")) {
                    viewModel.previousStep()
                }
                .foregroundStyle(Color.textSecondary)
            }

            Spacer()

            if viewModel.step < viewModel.totalSteps - 1 {
                Button {
                    viewModel.nextStep()
                } label: {
                    Text(String(localized: "Next"))
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.waterBlue)
                        .clipShape(Capsule())
                }
            } else {
                Button {
                    Task {
                        await viewModel.requestNotifications()
                        await viewModel.requestHealthKit()
                        viewModel.completeOnboarding()
                        onComplete()
                    }
                } label: {
                    Text(String(localized: "Get Started"))
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.waterBlue)
                        .clipShape(Capsule())
                }
            }
        }
    }
}

struct ProgressBar: View {
    let currentStep: Int
    let totalSteps: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<totalSteps, id: \.self) { step in
                RoundedRectangle(cornerRadius: 4)
                    .fill(step <= currentStep ? Color.waterBlue : Color.gray.opacity(0.3))
                    .frame(height: 4)
            }
        }
    }
}
