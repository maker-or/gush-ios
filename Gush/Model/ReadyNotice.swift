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
    /** the request identifier of each scheduled notice, kept after its task finishes so a later
     * `cancel` can still remove it; every submission gets a unique identifier */
    private static var pendingIDs: [Int: String] = [:]

    static func schedule(id: Int, at date: Date) {
        inFlight[id]?.task.cancel()
        if let superseded = pendingIDs[id] {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [superseded])
        }
        let token = UUID()
        let requestID = key(id, token: token)
        pendingIDs[id] = requestID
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
                try await centre.add(UNNotificationRequest(identifier: requestID, content: content, trigger: trigger))
            } catch {
                log.error("Scheduling the ready notification failed: \(error.localizedDescription, privacy: .public)")
                return
            }
            // `add` was already submitting when we were cancelled: the request may have landed anyway,
            // so reconcile by removing this submission's own identifier after the fact
            if Task.isCancelled {
                centre.removePendingNotificationRequests(withIdentifiers: [requestID])
            }
        }
        inFlight[id] = (token, task)
    }

    static func cancel(id: Int) {
        inFlight[id]?.task.cancel()
        inFlight[id] = nil
        var identifiers = [key(id)] // the plain identifier used before submissions were uniquified
        if let pending = pendingIDs[id] { identifiers.append(pending) }
        pendingIDs[id] = nil
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: identifiers)
    }

    private static func key(_ id: Int) -> String { "ready-\(id)" }
    private static func key(_ id: Int, token: UUID) -> String { "ready-\(id)-\(token.uuidString)" }
}
