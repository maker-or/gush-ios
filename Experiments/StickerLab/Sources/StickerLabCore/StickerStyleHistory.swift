import Foundation

/** A user's displayed styles, keyed by material so all colours share the same history. */
public struct StickerStyleHistory: Codable, Sendable {
    private var daysByMaterial: [Material: Set<DateComponents>] = [:]
    // Optional so histories written before the order of displays was tracked still decode.
    private var recentMaterials: [Material]?

    public init() {}

    // Custom codec: decode through material names and drop unknown ones, so a history
    // mentioning a retired material still loads (the surviving materials keep their history).
    private enum CodingKeys: String, CodingKey { case daysByMaterial, recentMaterials }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let byName = try container.decodeIfPresent([String: Set<DateComponents>].self, forKey: .daysByMaterial) ?? [:]
        daysByMaterial = Dictionary(uniqueKeysWithValues: byName.compactMap { name, days in
            Material(rawValue: name).map { ($0, Set(days.map(Self.normalized))) }
        })
        let recentNames = try container.decodeIfPresent([String].self, forKey: .recentMaterials)
        if let recentNames {
            let mapped = recentNames.compactMap(Material.init(rawValue:))
            // an unknown material breaks the streak; dropping it would merge the entries either side into one
            recentMaterials = mapped.count == recentNames.count ? mapped : nil
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(
            Dictionary(uniqueKeysWithValues: daysByMaterial.map { ($0.key.rawValue, $0.value) }),
            forKey: .daysByMaterial)
        try container.encodeIfPresent(recentMaterials?.map(\.rawValue), forKey: .recentMaterials)
    }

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

    /** Forget the consecutive-use streak (an untracked or retired display breaks it rather than being skipped over). */
    public mutating func resetRecentStreak() {
        recentMaterials = nil
    }

    public func availableStyles(on date: Date, calendar: Calendar = .current) -> [StickerStyle] {
        Catalog.styles.filter { canShow($0.material, on: date, calendar: calendar) }
    }

    /** Rebuilt from fields only, with `isLeapMonth` always explicit (missing counts as false):
     * components from `dateComponents(_:from:)` carry it, decoded ones may not, and the mismatch
     * changes their hash — `Set` lookup would then miss. The flag itself is preserved: in a
     * lunisolar calendar a leap month shares year/month/day numbers with the month before it. */
    private func dayKey(_ date: Date, calendar: Calendar) -> DateComponents {
        Self.normalized(calendar.dateComponents([.era, .year, .month, .day, .isLeapMonth], from: date))
    }

    private static func normalized(_ component: DateComponents) -> DateComponents {
        var out = DateComponents(era: component.era, year: component.year, month: component.month, day: component.day)
        out.isLeapMonth = component.isLeapMonth ?? false
        return out
    }
}
