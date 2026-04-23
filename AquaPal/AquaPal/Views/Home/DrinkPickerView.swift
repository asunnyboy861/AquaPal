import SwiftUI

struct DrinkPickerView: View {
    let isPro: Bool
    let onSelect: (DrinkType) -> Void

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 16) {
                    ForEach(DrinkType.allCases, id: \.self) { drink in
                        DrinkTypeCard(
                            drinkType: drink,
                            isLocked: drink.isPremium && !isPro,
                            onSelect: { onSelect(drink) }
                        )
                    }
                }
                .padding()
            }
            .navigationTitle(String(localized: "Choose Drink"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DrinkTypeCard: View {
    let drinkType: DrinkType
    let isLocked: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(Color.waterBlue.opacity(0.15))
                        .frame(width: 56, height: 56)

                    Image(systemName: drinkType.iconName)
                        .font(.title3)
                        .foregroundStyle(Color.waterBlue)

                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.caption)
                            .foregroundStyle(Color.warmOrange)
                            .offset(x: 16, y: -16)
                    }
                }

                Text(drinkType.rawValue)
                    .font(.caption2)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)

                Text("\(Int(drinkType.hydrationRatio * 100))%")
                    .font(.caption2)
                    .foregroundStyle(Color.textSecondary)
            }
        }
        .buttonStyle(.plain)
        .disabled(isLocked)
        .opacity(isLocked ? 0.5 : 1.0)
    }
}
