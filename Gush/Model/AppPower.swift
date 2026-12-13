import SwiftUI

extension EnvironmentValues {
    /// Scale back continuous effects without slowing gestures or changing the artwork.
    @Entry var conservePower = false
}

nonisolated struct AppPower: Equatable, Sendable {
    enum Heat: String, Codable, CodingKeyRepresentable, Sendable {
        case nominal, fair, serious, critical, unknown
    }

    let heat: Heat
    let lowPower: Bool
    var hot: Bool { heat == .serious || heat == .critical }

    static var current: Self {
        let process = ProcessInfo.processInfo
        let heat: Heat = switch process.thermalState {
        case .nominal: .nominal
        case .fair: .fair
        case .serious: .serious
        case .critical: .critical
        @unknown default: .unknown
        }
        return Self(heat: heat, lowPower: process.isLowPowerModeEnabled)
    }

    /// Saved recordings stay queued. Wait for a notification rather than retrying
    /// inference or polling the thermal state while the system is under pressure.
    @MainActor static func waitUntilCool(for request: StickerRequestTimer) async {
        guard current.hot else { return }
        let changes = NotificationCenter.default.notifications(named: ProcessInfo.thermalStateDidChangeNotification)
        guard current.hot else { return }
        let start = ContinuousClock.now
        defer { request.add(.thermalWait, milliseconds: Performance.finish(.thermalWait, since: start)) }
        for await _ in changes {
            if !current.hot || Task.isCancelled { return }
        }
    }
}
