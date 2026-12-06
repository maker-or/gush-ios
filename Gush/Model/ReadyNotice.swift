import UserNotifications

/**
 * The nudge when a waiting sticker is ready, for anyone not in the app at that moment. Asks quietly
 * (provisional: it lands in Notification Centre without a prompt) unless notifications are already on.
 */
enum ReadyNotice {
    static func schedule(id: Int, at date: Date) {
        let centre = UNUserNotificationCenter.current()
        Task {
            let settings = await centre.notificationSettings()
            switch settings.authorizationStatus {
            case .denied: return
            case .notDetermined:
                guard (try? await centre.requestAuthorization(options: [.alert, .sound, .provisional])) == true else { return }
            default: break
            }
            let content = UNMutableNotificationContent()
            content.title = "it's ready"
            content.body = "something's waiting for you on your sheet."
            content.sound = .default
            let seconds = max(1, date.timeIntervalSinceNow)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
            try? await centre.add(UNNotificationRequest(identifier: key(id), content: content, trigger: trigger))
        }
    }

    static func cancel(id: Int) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [key(id)])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [key(id)])
    }

    private static func key(_ id: Int) -> String { "ready-\(id)" }
}
