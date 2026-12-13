import OSLog
import UserNotifications

/**
 * The nudge when a waiting sticker is ready, for anyone not in the app at that moment. Asks quietly
 * (provisional: it lands in Notification Centre without a prompt) unless notifications are already on.
 */
enum ReadyNotice {
    private nonisolated static let log = Logger(subsystem: "dev.pipper.gush", category: "ReadyNotice")
    /** in-flight schedules, so `cancel` can stop one that hasn't added its request yet */
    private static var inFlight: [Int: (token: UUID, task: Task<Void, Never>)] = [:]
    /** the request identifier of each scheduled notice, kept after its task finishes so a later
     * `cancel` can still remove it; every submission gets a unique identifier */
    private static var pendingIDs: [Int: String] = [:]

    static func schedule(id: Int, at date: Date) -> Task<Void, Never> {
        inFlight[id]?.task.cancel()
        let superseded = pendingIDs[id]
        let token = UUID()
        let requestID = key(id, token: token)
        pendingIDs[id] = requestID
        let task = Task {
            defer {
                if inFlight[id]?.token == token { inFlight[id] = nil }
            }
            await submit(requestID, at: date, replacing: superseded)
        }
        inFlight[id] = (token, task)
        return task
    }

    @concurrent private static func submit(_ requestID: String, at date: Date, replacing superseded: String?) async {
        let centre = UNUserNotificationCenter.current()
        if let superseded {
            centre.removePendingNotificationRequests(withIdentifiers: [superseded])
        }
        guard !Task.isCancelled else { return }
        let settings = await centre.notificationSettings()
        guard !Task.isCancelled else { return }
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
        let seconds = date.timeIntervalSinceNow
        let trigger = seconds > 0 ? UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false) : nil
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

    static func cancel(id: Int) {
        inFlight[id]?.task.cancel()
        inFlight[id] = nil
        var identifiers = [key(id)] // the plain identifier used before submissions were uniquified
        if let pending = pendingIDs[id] { identifiers.append(pending) }
        pendingIDs[id] = nil
        // The first connection to the notification service can stall the peel.
        // Only remove the IDs captured here. New schedules have their own token.
        Task.detached(priority: .utility) { [identifiers] in
            let center = UNUserNotificationCenter.current()
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
            center.removeDeliveredNotifications(withIdentifiers: identifiers)
        }
    }

    private static func key(_ id: Int) -> String { "ready-\(id)" }
    private static func key(_ id: Int, token: UUID) -> String { "ready-\(id)-\(token.uuidString)" }
}
