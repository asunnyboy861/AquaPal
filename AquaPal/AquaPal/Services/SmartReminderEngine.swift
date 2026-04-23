import UserNotifications
import Foundation

class SmartReminderEngine {
    struct ReminderConfig {
        var morningStart: Int = 7
        var eveningEnd: Int = 21
        var minIntervalMinutes: Int = 60
        var maxIntervalMinutes: Int = 180
    }

    private let config: ReminderConfig

    init(config: ReminderConfig = ReminderConfig()) {
        self.config = config
    }

    func calculateNextReminderInterval(
        lastWaterTime: Date,
        dailyProgress: Double,
        hourOfDay: Int,
        isWorkoutActive: Bool = false,
        weatherTemp: Double? = nil
    ) -> Int {
        let hoursSinceLastWater = Date().timeIntervalSince(lastWaterTime) / 3600

        var interval = config.maxIntervalMinutes

        if hourOfDay >= config.morningStart && hourOfDay < 12 {
            interval = 90
        } else if hourOfDay >= 12 && hourOfDay < 17 {
            interval = 120
        } else if hourOfDay >= 17 && hourOfDay < config.eveningEnd {
            interval = 150
        }

        if dailyProgress < 0.3 {
            interval = max(interval - 30, config.minIntervalMinutes)
        } else if dailyProgress < 0.5 {
            interval = max(interval - 15, config.minIntervalMinutes)
        } else if dailyProgress >= 0.8 {
            interval = min(interval + 30, config.maxIntervalMinutes)
        }

        if isWorkoutActive {
            interval = max(interval - 30, 45)
        }

        if let temp = weatherTemp, temp > 30 {
            interval = max(interval - 20, config.minIntervalMinutes)
        }

        if hoursSinceLastWater > 3 {
            interval = 15
        }

        return interval
    }

    func getBuddyReminderMessage(mood: BuddyMood) -> (title: String, body: String) {
        switch mood {
        case .thirsty:
            return ("AquaPal is thirsty!", "It's been a while - your buddy needs some water, and so do you!")
        case .worried:
            return ("AquaPal is worried", "You're behind on your goal today. A quick sip will help!")
        case .content:
            return ("Time for a sip!", "You're doing okay, but a little more water would be great.")
        case .happy:
            return ("Keep it up!", "You're crushing it! Another glass to stay on track?")
        case .ecstatic:
            return ("Amazing!", "You've hit your goal! Keep the momentum going.")
        }
    }

    func scheduleNextReminder(
        lastWaterTime: Date,
        dailyProgress: Double,
        buddyMood: BuddyMood,
        isWorkoutActive: Bool = false,
        weatherTemp: Double? = nil
    ) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let hourOfDay = Calendar.current.component(.hour, from: Date())

        guard hourOfDay >= config.morningStart && hourOfDay < config.eveningEnd else { return }

        let interval = calculateNextReminderInterval(
            lastWaterTime: lastWaterTime,
            dailyProgress: dailyProgress,
            hourOfDay: hourOfDay,
            isWorkoutActive: isWorkoutActive,
            weatherTemp: weatherTemp
        )

        let message = getBuddyReminderMessage(mood: buddyMood)

        let content = UNMutableNotificationContent()
        content.title = message.title
        content.body = message.body
        content.sound = .default
        content.categoryIdentifier = "WATER_REMINDER"

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(interval * 60),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: "water_reminder",
            content: content,
            trigger: trigger
        )

        center.add(request)
    }
}
