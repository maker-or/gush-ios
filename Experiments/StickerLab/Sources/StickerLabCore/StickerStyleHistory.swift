import Foundation

/** A user's displayed styles, keyed by material so all colours share the same history. */
public struct StickerStyleHistory: Codable, Sendable {
    private var daysByMaterial: [Material: Set<DateComponents>] = [:]
    // Optional so histories written before the order of displays was tracked still decode.
    private var recentMaterials: [Material]?

    public init() {}

    public func canShow(_ material: Material, on date: Date, calendar: Calendar = .current) -> Bool {
        if let recentMaterials, recentMaterials.count == 2,
           recentMaterials.allSatisfy({ $0 == material }) {
            return false
        }

        // The rolling week includes today and the previous six local calendar days.
        // This also prevents three consecutive calendar days of the same material.
        let usedDays = daysByMaterial[material] ?? []
        let today = calendar.startOfDay(for: date)
        let recentDays = (0...6).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
        return !recentDays.contains { usedDays.contains(dayKey($0, calendar: calendar)) }
    }

    /** Returns false for ineligible materials unless the app had to reuse a style. */
    @discardableResult
    public mutating func record(_ material: Material, on date: Date, calendar: Calendar = .current, allowingRepeat: Bool = false) -> Bool {
        guard allowingRepeat || canShow(material, on: date, calendar: calendar) else { return false }
        daysByMaterial[material, default: []].insert(dayKey(date, calendar: calendar))
        recentMaterials = Array(((recentMaterials ?? []) + [material]).suffix(2))
        return true
    }

    public func availableStyles(on date: Date, calendar: Calendar = .current) -> [StickerStyle] {
        Catalog.styles.filter { canShow($0.material, on: date, calendar: calendar) }
    }

    private func dayKey(_ date: Date, calendar: Calendar) -> DateComponents {
        calendar.dateComponents([.era, .year, .month, .day], from: date)
    }
}
