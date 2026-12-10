import OSLog
import UserNotifications

/**
 * The nudge when a waiting sticker is ready, for anyone not in the app at that moment. Asks quietly
 * (provisional: it lands in Notification Centre without a prompt) unless notifications are already on.
 */
enum ReadyNotice {
    private static let log = Logger(subsystem: "dev.pipper.gush", category: "ReadyNotice")
    /** in-flight schedules, so `cancel` can stop one that hasn't added its request yet */
    private static var inFlight: [Int: (token: UUID, task: Task<Void, Never>)] = [:]

    static func schedule(id: Int, at date: Date) {
        inFlight[id]?.task.cancel()
        let token = UUID()
        let task = Task {
            defer {
                if inFlight[id]?.token == token { inFlight[id] = nil }
            }
            let centre = UNUserNotificationCenter.current()
            let settings = await centre.notificationSettings()
            switch settings.authorizationStatus {
            case .denied: return
            case .notDetermined:
                do {
                    guard try await centre.requestAuthorization(options: [.alert, .sound, .provisional]) else { return }
                } catch {
                    log.error("Notification authorization failed: \(error.localizedDescription, privacy: .public)")
                    return
                }
            default: break
            }
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = "it's ready"
            content.body = "something's waiting for you on your sheet."
            content.sound = .default
            let seconds = max(1, date.timeIntervalSinceNow)
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
            do {
                try await centre.add(UNNotificationRequest(identifier: key(id), content: content, trigger: trigger))
            } catch {
                log.error("Scheduling the ready notification failed: \(error.localizedDescription, privacy: .public)")
            }
        }
        inFlight[id] = (token, task)
    }

    static func cancel(id: Int) {
        inFlight[id]?.task.cancel()
        inFlight[id] = nil
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [key(id)])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [key(id)])
    }

    private static func key(_ id: Int) -> String { "ready-\(id)" }
}
