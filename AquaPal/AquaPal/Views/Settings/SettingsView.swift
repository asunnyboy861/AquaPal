import SwiftUI
import SwiftData

struct SettingsView: View {
    @State private var viewModel: SettingsViewModel
    @State private var showPaywall = false
    @State private var showContact = false
    @Binding var isPro: Bool
    let purchaseManager: PurchaseManager

    init(modelContext: ModelContext, isPro: Binding<Bool>, purchaseManager: PurchaseManager) {
        _viewModel = State(initialValue: SettingsViewModel(modelContext: modelContext))
        _isPro = isPro
        self.purchaseManager = purchaseManager
    }

    var body: some View {
        NavigationStack {
            List {
                goalSection
                reminderSection
                unitsSection
                iCloudSection
                premiumSection
                supportSection
                legalSection
            }
            .navigationTitle(String(localized: "Settings"))
            .onAppear { viewModel.load() }
            .sheet(isPresented: $showPaywall) {
                PaywallView(purchaseManager: purchaseManager, isPro: $isPro)
            }
            .sheet(isPresented: $showContact) {
                ContactSupportView()
            }
            .alert("iCloud Sync", isPresented: $viewModel.showSyncAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.syncAlertMessage)
            }
        }
    }

    private var goalSection: some View {
        Section {
            HStack {
                Text(String(localized: "Daily Goal"))
                Spacer()
                Text(viewModel.profile?.dailyTarget.mlString ?? "2500 ml")
                    .foregroundStyle(Color.textSecondary)
            }

            if let profile = viewModel.profile {
                Stepper(
                    "",
                    value: Binding(
                        get: { profile.dailyTarget },
                        set: { viewModel.updateDailyTarget($0) }
                    ),
                    in: 500...5000,
                    step: 100
                )
                .labelsHidden()
            }
        } header: {
            Text(String(localized: "Hydration Goal"))
        }
    }

    private var reminderSection: some View {
        Section {
            Toggle(String(localized: "Smart Reminders"), isOn: Binding(
                get: { viewModel.profile?.reminderEnabled ?? true },
                set: { _ in viewModel.toggleReminder() }
            ))

            if viewModel.profile?.reminderEnabled == true {
                HStack {
                    Text(String(localized: "Start Time"))
                    Spacer()
                    Text("\(viewModel.profile?.reminderStartHour ?? 7):00")
                        .foregroundStyle(Color.textSecondary)
                }

                HStack {
                    Text(String(localized: "End Time"))
                    Spacer()
                    Text("\(viewModel.profile?.reminderEndHour ?? 21):00")
                        .foregroundStyle(Color.textSecondary)
                }
            }
        } header: {
            Text(String(localized: "Reminders"))
        }
    }

    private var unitsSection: some View {
        Section {
            Toggle(String(localized: "Use Ounces"), isOn: Binding(
                get: { viewModel.profile?.useOunces ?? false },
                set: { _ in viewModel.toggleUnits() }
            ))
        } header: {
            Text(String(localized: "Units"))
        }
    }

    private var iCloudSection: some View {
        Section {
            Toggle(String(localized: "iCloud Sync"), isOn: Binding(
                get: { viewModel.iCloudSyncEnabled },
                set: { _ in viewModel.toggleICloudSync() }
            ))
            
            HStack {
                Text(String(localized: "Status"))
                Spacer()
                Text(viewModel.getSyncStatusDescription())
                    .foregroundStyle(viewModel.isICloudAvailable() ? Color.mintGreen : Color.textSecondary)
                    .font(.caption)
            }
        } header: {
            Text(String(localized: "Cloud Sync"))
        } footer: {
            Text("When enabled, your water logs, buddy progress, and settings will sync across all your devices signed in with the same Apple ID. Restart the app after changing this setting.")
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
        }
    }

    private var premiumSection: some View {
        Section {
            if !isPro {
                Button {
                    showPaywall = true
                } label: {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(Color.warmOrange)
                        Text(String(localized: "Upgrade to Pro"))
                            .foregroundStyle(Color.textPrimary)
                    }
                }
            } else {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundStyle(Color.warmOrange)
                    Text(String(localized: "Pro Member"))
                        .foregroundStyle(Color.mintGreen)
                }
            }

            Button {
                Task { await purchaseManager.restorePurchases() }
            } label: {
                Text(String(localized: "Restore Purchases"))
            }
        } header: {
            Text(String(localized: "Premium"))
        }
    }

    private var supportSection: some View {
        Section {
            Button {
                showContact = true
            } label: {
                HStack {
                    Image(systemName: "envelope.fill")
                    Text(String(localized: "Contact Support"))
                }
            }
        } header: {
            Text(String(localized: "Support"))
        }
    }

    private var legalSection: some View {
        Section {
            Link(String(localized: "Privacy Policy"), destination: URL(string: "https://asunnyboy861.github.io/AquaPal-privacy/")!)
            Link(String(localized: "Terms of Use"), destination: URL(string: "https://asunnyboy861.github.io/AquaPal-terms/")!)
        } header: {
            Text(String(localized: "Legal"))
        }
    }
}
