# AquaPal — Water Tracker & Drink Reminder

> **App Name**: AquaPal
> **Subtitle**: Water Tracker & Drink Reminder
> **Bundle ID**: com.zzoutuo.AquaPal
> **Min iOS**: 17.0
> **Category**: Health & Fitness
> **Target Market**: United States (Primary) → Global
> **Platform**: iOS 17+ / watchOS 10+
> **Date**: 2026-04-23

---

## Executive Summary

AquaPal is a companion-style water tracking app that combines hydration monitoring with a virtual pet buddy system. Unlike existing water trackers that feel cold and data-driven, AquaPal creates an emotional bond between the user and their AquaBuddy — a water-themed companion that grows, evolves, and reacts to the user's hydration habits.

**Core Differentiator**: "Finch × Waterllama ÷ Complexity" — Taking Finch's proven companion mechanics ($30M+ ARR validated) and Waterllama's hydration tracking expertise, while stripping away feature bloat to create a minimalist companion-style water tracker.

**Key Value Propositions**:
- Free core experience with no ads — ever
- Emotional companion (AquaBuddy) that grows with your hydration habits
- Smart reminders that adapt to time, progress, activity, and weather
- 12 drink types with scientifically-backed hydration ratios
- HealthKit integration for seamless Apple Health sync
- Apple Watch quick-logging from the wrist

---

## Competitive Analysis

| Feature | AquaPal | WaterMinder | Hydro Coach | Waterllama | Plant Nanny |
|---------|---------|-------------|-------------|------------|-------------|
| **Rating** | New | 4.7 | 4.7 | 4.9 | 4.7 |
| **Companion System** | Full buddy with evolution | None | None | Weak (animals) | Plant growing |
| **Smart Reminders** | Context-aware (time/progress/weather/activity) | Fixed interval | Basic | Basic | Basic |
| **Drink Types** | 12 with hydration ratios | Basic | Basic | 40+ | Water only |
| **HealthKit** | Full read/write | Full | Full | Full | Partial |
| **Apple Watch** | Full quick-log | Paid ($4.99/mo) | Yes | Yes | Yes |
| **Widgets** | Free | Paid | Yes | Yes | Yes |
| **Ads** | None | Yes | Yes | Yes | Yes |
| **Price** | Free + $9.99/yr or $24.99 lifetime | $2.99/mo or $29.99/yr | $4.99/mo or $19.99/yr | $6.99 one-time or $0.99/mo | $3.99/mo or $29.99/yr |
| **Dark Mode** | Full | Yes | Yes | Yes | Yes |
| **Evolution System** | 5 stages (Baby→Legendary) | None | None | Collectible animals | Plant growth |

**Market Gap**: No existing app combines a full companion evolution system + smart context-aware reminders + free ad-free core experience in the water tracking category.

---

## Apple Design Guidelines Compliance

### HIG Core Principles

| Principle | Implementation |
|-----------|---------------|
| **Clarity** | Clean single-purpose screens, SF Pro typography, generous white space, 16pt card radius |
| **Deference** | Content-first layout, translucent backgrounds, water wave animations that don't distract |
| **Depth** | Layered cards with subtle shadows, modal sheets for drink selection, parallax buddy area |
| **Consistency** | Standard TabView navigation, system ShareSheet, native alert/sheet patterns |

### Accessibility Requirements

| Requirement | Implementation |
|-------------|---------------|
| Dynamic Type | All text supports Dynamic Type scaling |
| VoiceOver | All controls have accessibilityLabel and accessibilityHint |
| Contrast | WCAG AA 4.5:1 minimum for all text, semantic colors for dark mode |
| Reduce Motion | Alternative static states for all animations |
| Color Independence | Never rely on color alone — always pair with icons/labels |

### Health & Fitness App Specific Guidelines

| Guideline | Implementation |
|-----------|---------------|
| HealthKit authorization | Request only during onboarding, explain why each type is needed |
| Privacy | Zero third-party data sharing, CloudKit only with Apple ID |
| Medical disclaimer | App is for general hydration tracking, not medical advice |
| Works with Apple Health badge | Display on App Store and marketing materials |

---

## Technical Architecture

### Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| UI | SwiftUI | Declarative UI, native performance |
| Data | SwiftData | Local persistence with CloudKit sync |
| Health | HealthKit | Read/write dietary water data |
| Notifications | UserNotifications | Smart hydration reminders |
| Widgets | WidgetKit | Home screen quick-log + progress |
| Watch | WatchConnectivity | iPhone ↔ Apple Watch sync |
| Charts | Swift Charts | Hydration history visualization |
| Shortcuts | App Intents | Siri voice logging |
| IAP | StoreKit 2 | Subscription + one-time purchase |

### Architecture Pattern: MVVM + Repository

```
View → ViewModel → Repository → SwiftData / HealthKit
```

- **View**: SwiftUI views, bind to ViewModel via @Observable
- **ViewModel**: Business logic, state management, @Observable macro
- **Repository**: Data access abstraction, handles SwiftData + HealthKit
- **Model**: SwiftData @Model classes

### Data Flow

```
User Action (Tap "Log Water")
  → View calls ViewModel.logWater(amount, drinkType)
  → ViewModel calculates effectiveHydration (amount × hydrationRatio)
  → ViewModel calls WaterLogRepository.create()
  → Repository saves to SwiftData
  → Repository writes to HealthKit
  → ViewModel updates buddy mood + XP
  → ViewModel schedules next smart reminder
  → View re-renders with new state
```

---

## Module Structure & File Organization

```
AquaPal/
├── AquaPalApp.swift                    # App entry point + SwiftData container
├── Models/
│   ├── WaterLog.swift                  # @Model water log entry
│   ├── AquaBuddy.swift                 # @Model companion pet
│   ├── DailyGoal.swift                 # @Model daily hydration goal
│   ├── UserProfile.swift               # @Model user preferences
│   ├── DrinkType.swift                 # Enum: 12 drink types + hydration ratios
│   ├── BuddyMood.swift                 # Enum: 5 mood states
│   └── BuddyAppearance.swift           # Enum: 5 evolution stages
├── Repositories/
│   ├── WaterLogRepository.swift        # SwiftData CRUD for WaterLog
│   ├── BuddyRepository.swift           # SwiftData CRUD for AquaBuddy
│   ├── GoalRepository.swift            # SwiftData CRUD for DailyGoal
│   └── HealthKitRepository.swift       # HealthKit read/write
├── ViewModels/
│   ├── HomeViewModel.swift             # Main screen state + logic
│   ├── BuddyViewModel.swift            # Companion state + evolution
│   ├── HistoryViewModel.swift          # Chart data + statistics
│   ├── ReminderViewModel.swift         # Smart reminder configuration
│   ├── SettingsViewModel.swift         # User preferences management
│   └── OnboardingViewModel.swift       # First-launch setup flow
├── Views/
│   ├── Home/
│   │   ├── HomeView.swift              # Main screen layout
│   │   ├── ProgressRingView.swift      # Circular hydration progress
│   │   ├── BuddyAreaView.swift         # Companion display + animation
│   │   ├── QuickLogView.swift          # 3 quick-log preset buttons
│   │   └── DrinkPickerView.swift       # 12 drink type selector
│   ├── Buddy/
│   │   ├── BuddyDetailView.swift       # Full companion page
│   │   ├── LevelProgressView.swift     # XP bar + level display
│   │   ├── MoodCardView.swift          # Current mood status
│   │   └── EvolutionView.swift         # Evolution animation
│   ├── History/
│   │   ├── HistoryView.swift           # Charts + statistics
│   │   ├── WeeklyChartView.swift       # 7-day bar chart
│   │   ├── MonthlyChartView.swift      # 30-day trend chart
│   │   └── DrinkBreakdownView.swift    # Drink type distribution
│   ├── Achievements/
│   │   ├── AchievementsView.swift      # Badge grid
│   │   └── AchievementCardView.swift   # Individual badge
│   ├── Settings/
│   │   ├── SettingsView.swift          # Settings list
│   │   ├── GoalSettingView.swift       # Daily target configuration
│   │   ├── ReminderSettingView.swift   # Reminder preferences
│   │   ├── ContactSupportView.swift    # Feedback form
│   │   └── PaywallView.swift           # Premium subscription
│   └── Onboarding/
│       ├── OnboardingView.swift        # Multi-step setup
│       ├── ProfileSetupView.swift      # Weight/gender/activity
│       ├── BuddyNamingView.swift       # Name your companion
│       └── HealthKitAuthView.swift     # HealthKit permission
├── Services/
│   ├── SmartReminderEngine.swift       # Context-aware reminder logic
│   ├── HydrationCalculator.swift       # Daily target calculator
│   ├── NotificationService.swift       # UNUserNotification wrapper
│   └── PurchaseManager.swift           # StoreKit 2 IAP
├── Extensions/
│   ├── Color+Theme.swift               # App color palette
│   ├── Date+Helpers.swift              # Date formatting utilities
│   └── Double+Formatting.swift         # ml/oz conversion
└── Resources/
    └── Assets.xcassets/                # Colors, icons, images
```

---

## Implementation Flow

### Step 1: Data Models (SwiftData)
Create all @Model classes with proper relationships and default values. All attributes must be optional or have defaults for CloudKit compatibility.

### Step 2: Repositories
Implement data access layer with SwiftData CRUD operations and HealthKit read/write.

### Step 3: ViewModels
Create @Observable ViewModels with business logic, connecting Repositories to Views.

### Step 4: Services
Build SmartReminderEngine, HydrationCalculator, NotificationService, PurchaseManager.

### Step 5: Views — Onboarding
Multi-step onboarding: profile setup → buddy naming → reminder config → HealthKit auth.

### Step 6: Views — Home Screen
Main screen with buddy area, progress ring, quick-log buttons, drink picker.

### Step 7: Views — Buddy Detail
Full companion page with level progress, mood card, evolution preview.

### Step 8: Views — History
Swift Charts integration for weekly/monthly hydration history.

### Step 9: Views — Achievements
Badge grid with unlock states and streak tracking.

### Step 10: Views — Settings
Settings list with goal, reminder, support, premium, and policy links.

### Step 11: IAP & Paywall
StoreKit 2 subscription + one-time purchase with compliant paywall UI.

### Step 12: Policy Pages & Contact Support
Privacy policy, terms of use, support page HTML + in-app contact form.

### Step 13: App Entry & Navigation
TabView with 5 tabs: Home, History, Buddy, Achievements, Settings.

---

## UI/UX Design Specifications

### Color System

| Purpose | Color | Hex | Light Mode | Dark Mode |
|---------|-------|-----|-----------|-----------|
| Primary | Water Blue | #4FC3F7 | ✅ | ✅ |
| Secondary | Coral Pink | #FF8A80 | ✅ | ✅ |
| Success | Mint Green | #69F0AE | ✅ | ✅ |
| Warning | Warm Orange | #FFB74D | ✅ | ✅ |
| Background | Ice Blue | #F0F8FF | ✅ | #1A2332 |
| Text Primary | Dark Gray | #2C3E50 | ✅ | #E8ECF0 |
| Text Secondary | Medium Gray | #7F8C8D | ✅ | #95A5A6 |

### Typography

| Style | Font | Size | Weight |
|-------|------|------|--------|
| Large Title | SF Pro Rounded | 28pt | Bold |
| Medium Title | SF Pro Rounded | 22pt | Semibold |
| Body | SF Pro | 17pt | Regular |
| Caption | SF Pro | 14pt | Regular |
| Stat Number | SF Pro Rounded | 34pt | Bold |

### Layout Spacing

| Element | Value |
|---------|-------|
| Card corner radius | 16pt |
| Large card corner radius | 24pt |
| Inter-component spacing | 16pt |
| Intra-component spacing | 8pt |
| Standard animation duration | 0.3s |
| Evolution animation duration | 0.5s |
| Spring damping fraction | 0.7 |
| Tab bar height | 49pt |

### Screen Specifications

#### Home Screen
- Greeting header with time-based message
- Buddy area (top third) with mood animation
- Circular progress ring with water wave fill animation
- 3 quick-log preset buttons (customizable amounts)
- "More Drinks" expandable section for 12 drink types
- Tab bar: Home | History | Buddy | Achievements | Settings

#### Buddy Detail Screen
- Full buddy display with interactive tap/drag
- Level progress bar with XP counter
- Next evolution preview
- Mood status card with last water time
- Sub-tabs: Outfit | Room | Goals (Premium features)

#### History Screen
- Day/Week/Month toggle
- Swift Charts bar chart (blue=goal met, gray=below goal)
- Streak counter with fire emoji
- Stats cards: Average, Best, Streak, Total
- Drink type breakdown with percentage bars

#### Settings Screen
- Daily goal configuration
- Reminder preferences (time range, interval)
- Unit preference (ml/oz)
- Contact Support
- Restore Purchases
- Upgrade to Pro
- Privacy Policy link
- Terms of Use link

### Buddy Animation States

| State | Animation | Duration | Loop |
|-------|-----------|----------|------|
| Idle | Gentle float | 2s | Loop |
| Happy | Bounce up/down | 0.5s | 3x |
| Drinking | Sip animation | 1s | 1x |
| Thirsty | Pant/fan | 1.5s | Loop |
| Evolving | Glow + transform | 2s | 1x |
| Level Up | Stars orbit | 1.5s | 1x |

---

## Code Generation Rules

1. **Architecture**: MVVM + Repository Pattern, ViewModels use @Observable macro
2. **Data Flow**: View → ViewModel → Repository → SwiftData/HealthKit
3. **Naming**: PascalCase types, camelCase variables, verb+noun functions
4. **No Comments**: Do not add any comments in code unless explicitly asked
5. **Error Handling**: Use Result type for async operations, never use try!
6. **Concurrency**: Use async/await + Actor for async tasks, avoid data races
7. **Localization**: All user-visible strings use String(localized:)
8. **Accessibility**: All controls must have accessibilityLabel and accessibilityHint
9. **CoreData/SwiftData**: All attributes MUST be optional OR have a default value; all relationships MUST have inverse relationships
10. **iPad Layout**: For main content in ScrollView, ALWAYS add `.frame(maxWidth: 720).frame(maxWidth: .infinity)`
11. **Never use `.tabViewStyle(.sidebarAdaptable)`** or similar restrictive styles
12. **Do NOT use `ObservableObject`** conformance on views already marked with `@Observable`
13. **Do NOT use iOS 18+ only APIs** when targeting iOS 17+
14. **Use `Color.accentColor`** instead of `ShapeStyle.accent`
15. **Use `NSPersistentContainer`** first during development; switch to `NSPersistentCloudKitContainer` only when CloudKit is fully configured
16. **No hardcoded prices** — always use StoreKit dynamic pricing

---

## Testing & Validation Standards

### Build Verification
- Must compile with zero errors on both iPhone and iPad simulators
- Must support iOS 17.0+ deployment target
- Must pass Xcode build analyzer with zero warnings

### Simulator Testing
- iPhone XS Max (primary phone testing)
- iPad Pro 13-inch M4 (primary tablet testing)
- Verify no narrow sidebar layout issues on iPad

### Feature Testing Checklist
- [ ] Onboarding flow completes successfully
- [ ] Water logging with all 12 drink types
- [ ] Hydration ratio calculation accuracy
- [ ] Buddy mood updates correctly based on water intake
- [ ] XP and level-up system works
- [ ] Smart reminder scheduling works
- [ ] HealthKit read/write syncs correctly
- [ ] Tab navigation works across all 5 tabs
- [ ] Dark mode renders correctly on all screens
- [ ] Dynamic Type scales properly
- [ ] IAP purchase flow completes
- [ ] Restore purchases works

---

## Build & Deployment Checklist

### Pre-Build
- [ ] Bundle ID set to com.zzoutuo.AquaPal
- [ ] iOS deployment target set to 17.0
- [ ] All capabilities configured (HealthKit, Push Notifications)
- [ ] Info.plist privacy descriptions added
- [ ] App icon configured (1024x1024)

### Build
- [ ] Clean build folder
- [ ] Build for iPhone simulator — SUCCEEDED
- [ ] Build for iPad simulator — SUCCEEDED

### Post-Build
- [ ] Push to GitHub repository
- [ ] Policy pages deployed to GitHub Pages
- [ ] App Store Connect metadata prepared
- [ ] Screenshots captured (6.7" + 6.5" + 5.5")
