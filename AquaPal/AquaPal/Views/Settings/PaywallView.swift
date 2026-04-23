import SwiftUI
import StoreKit

struct PaywallView: View {
    @ObservedObject var purchaseManager: PurchaseManager
    @Binding var isPro: Bool
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: PlanType?

    enum PlanType: String, CaseIterable {
        case monthly
        case yearly
        case lifetime
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerSection
                    featuresSection
                    plansSection
                    legalSection
                    actionButtons
                }
                .padding()
            }
            .navigationTitle(String(localized: "AquaPal Pro"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(String(localized: "Close")) { dismiss() }
                }
            }
        }
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.warmOrange)

            Text(String(localized: "Unlock AquaPal Pro"))
                .font(.title2.bold())
                .foregroundStyle(Color.textPrimary)

            Text(String(localized: "Get the full hydration companion experience"))
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
                .multilineTextAlignment(.center)
        }
    }

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            FeatureRow(icon: "drop.fill", text: String(localized: "All 12 drink types with hydration ratios"))
            FeatureRow(icon: "bell.fill", text: String(localized: "Smart context-aware reminders"))
            FeatureRow(icon: "star.fill", text: String(localized: "Full buddy evolution system"))
            FeatureRow(icon: "chart.bar.fill", text: String(localized: "Complete history and analytics"))
            FeatureRow(icon: "trophy.fill", text: String(localized: "Achievement badges and streaks"))
            FeatureRow(icon: "hand.raised.fill", text: String(localized: "No ads, ever"))
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private var plansSection: some View {
        VStack(spacing: 12) {
            if let product = purchaseManager.monthlyProduct {
                PlanCard(
                    planType: .monthly,
                    title: String(localized: "Monthly"),
                    price: product.displayPrice,
                    period: String(localized: "/month"),
                    isSelected: selectedPlan == .monthly,
                    onSelect: { selectedPlan = .monthly }
                )
            }

            if let product = purchaseManager.yearlyProduct {
                PlanCard(
                    planType: .yearly,
                    title: String(localized: "Yearly"),
                    price: product.displayPrice,
                    period: String(localized: "/year"),
                    badge: String(localized: "Best Value"),
                    isSelected: selectedPlan == .yearly,
                    onSelect: { selectedPlan = .yearly }
                )
            }

            if let product = purchaseManager.lifetimeProduct {
                PlanCard(
                    planType: .lifetime,
                    title: String(localized: "Lifetime"),
                    price: product.displayPrice,
                    period: String(localized: "one-time"),
                    isSelected: selectedPlan == .lifetime,
                    onSelect: { selectedPlan = .lifetime }
                )
            }
        }
    }

    private var legalSection: some View {
        VStack(spacing: 8) {
            Text(String(localized: "Payment will be charged to your Apple ID account at confirmation of purchase."))
                .font(.caption2)
                .foregroundStyle(Color.textSecondary)

            Text(String(localized: "Subscription automatically renews unless it is canceled at least 24 hours before the end of the current period."))
                .font(.caption2)
                .foregroundStyle(Color.textSecondary)

            Text(String(localized: "You can manage and cancel your subscriptions by going to your account settings on the App Store after purchase."))
                .font(.caption2)
                .foregroundStyle(Color.textSecondary)

            HStack(spacing: 4) {
                Link(String(localized: "Privacy Policy"), destination: URL(string: "https://asunnyboy861.github.io/AquaPal-privacy/")!)
                Text("|")
                Link(String(localized: "Terms of Use"), destination: URL(string: "https://asunnyboy861.github.io/AquaPal-terms/")!)
            }
            .font(.caption2)
        }
        .multilineTextAlignment(.center)
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            Button {
                purchaseSelectedPlan()
            } label: {
                if purchaseManager.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text(String(localized: "Subscribe"))
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedPlan == nil ? Color.gray : Color.waterBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
            .disabled(selectedPlan == nil || purchaseManager.isLoading)

            Button {
                Task {
                    await purchaseManager.restorePurchases()
                    if purchaseManager.isPro {
                        isPro = true
                        dismiss()
                    }
                }
            } label: {
                Text(String(localized: "Restore Purchases"))
                    .font(.subheadline)
                    .foregroundStyle(Color.waterBlue)
            }
        }
    }

    private func purchaseSelectedPlan() {
        guard let plan = selectedPlan else { return }
        let product: Product?
        switch plan {
        case .monthly: product = purchaseManager.monthlyProduct
        case .yearly: product = purchaseManager.yearlyProduct
        case .lifetime: product = purchaseManager.lifetimeProduct
        }

        guard let product else { return }

        Task {
            let success = await purchaseManager.purchase(product)
            if success {
                isPro = true
                dismiss()
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.waterBlue)
                .frame(width: 24)

            Text(text)
                .font(.subheadline)
                .foregroundStyle(Color.textPrimary)

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(Color.mintGreen)
        }
    }
}

struct PlanCard: View {
    let planType: PaywallView.PlanType
    let title: String
    let price: String
    let period: String
    var badge: String? = nil
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(Color.textPrimary)

                        if let badge {
                            Text(badge)
                                .font(.caption2.bold())
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.waterBlue)
                                .clipShape(Capsule())
                        }
                    }

                    Text("\(price)\(period)")
                        .font(.subheadline)
                        .foregroundStyle(Color.textSecondary)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.waterBlue : Color.gray)
                    .font(.title3)
            }
            .padding()
            .background(isSelected ? Color.waterBlue.opacity(0.1) : Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.waterBlue : Color.gray.opacity(0.3), lineWidth: isSelected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}
