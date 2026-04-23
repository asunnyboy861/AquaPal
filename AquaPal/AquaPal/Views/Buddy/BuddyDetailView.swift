import SwiftUI
import SwiftData

struct BuddyDetailView: View {
    @State private var viewModel: BuddyViewModel
    @State private var isEditingName = false
    @State private var nameText = ""

    init(modelContext: ModelContext) {
        _viewModel = State(initialValue: BuddyViewModel(modelContext: modelContext))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if let buddy = viewModel.buddy {
                        buddyHeader(buddy)
                        levelProgress(buddy)
                        moodCard(buddy)
                        evolutionPreview(buddy)
                    }
                }
                .padding()
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle(String(localized: "My Buddy"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { viewModel.load() }
        }
    }

    private func buddyHeader(_ buddy: AquaBuddy) -> some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.waterBlue.opacity(0.3), Color.waterBlue.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 160, height: 160)

                Image(systemName: buddy.appearance.iconName)
                    .font(.system(size: 70))
                    .foregroundStyle(Color.waterBlue)
            }

            HStack(spacing: 4) {
                Text(buddy.name)
                    .font(.title2.bold())
                    .foregroundStyle(Color.textPrimary)

                Button {
                    nameText = buddy.name
                    isEditingName = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Text(buddy.appearance.displayName)
                .font(.subheadline)
                .foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.waterBlue.opacity(0.15))
                .clipShape(Capsule())
        }
        .alert(String(localized: "Rename Buddy"), isPresented: $isEditingName) {
            TextField(String(localized: "Name"), text: $nameText)
            Button(String(localized: "Save")) { viewModel.renameBuddy(nameText) }
            Button(String(localized: "Cancel"), role: .cancel) {}
        }
    }

    private func levelProgress(_ buddy: AquaBuddy) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text("Level \(buddy.level)")
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                Spacer()

                Text("\(buddy.xp) / \(buddy.xpToNextLevel) XP")
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
            }

            ProgressView(value: buddy.xpProgress)
                .tint(Color.waterBlue)
                .scaleEffect(y: 2)

            Text(String(localized: "Next: \(viewModel.nextEvolutionName) (Lv.\(viewModel.nextEvolutionLevel))"))
                .font(.caption)
                .foregroundStyle(Color.textSecondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private func moodCard(_ buddy: AquaBuddy) -> some View {
        HStack {
            Text(buddy.mood.emoji)
                .font(.largeTitle)

            VStack(alignment: .leading, spacing: 4) {
                Text(String(localized: "Mood: \(buddy.mood.rawValue)"))
                    .font(.headline)
                    .foregroundStyle(Color.textPrimary)

                Text(buddy.mood.message)
                    .font(.subheadline)
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(2)

                if let lastWater = buddy.lastWaterTime {
                    Text(String(localized: "Last water: \(lastWater.minutesAgoText)"))
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)
                }
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }

    private func evolutionPreview(_ buddy: AquaBuddy) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "Evolution Stages"))
                .font(.headline)
                .foregroundStyle(Color.textPrimary)

            ForEach(BuddyAppearance.allCases, id: \.self) { stage in
                HStack {
                    Image(systemName: stage.iconName)
                        .foregroundStyle(buddy.appearance == stage ? Color.waterBlue : Color.textSecondary)
                        .frame(width: 30)

                    Text(stage.displayName)
                        .font(.subheadline)
                        .foregroundStyle(buddy.appearance == stage ? Color.textPrimary : Color.textSecondary)

                    Spacer()

                    Text("Lv.\(stage.minLevel)")
                        .font(.caption)
                        .foregroundStyle(Color.textSecondary)

                    if buddy.appearance == stage {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color.mintGreen)
                    } else if buddy.appearance.minLevel > stage.minLevel {
                        Image(systemName: "checkmark.circle")
                            .foregroundStyle(Color.mintGreen.opacity(0.5))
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
