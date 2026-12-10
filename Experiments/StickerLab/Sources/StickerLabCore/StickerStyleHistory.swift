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
        recentMaterials = try container.decodeIfPresent([String].self, forKey: .recentMaterials)?
            .compactMap(Material.init(rawValue:))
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

    public func availableStyles(on date: Date, calendar: Calendar = .current) -> [StickerStyle] {
        Catalog.styles.filter { canShow($0.material, on: date, calendar: calendar) }
    }

    /** Rebuilt from fields only: components from `dateComponents(_:from:)` carry `isLeapMonth: false`,
     * decoded ones don't, and the mismatch changes their hash — `Set` lookup would then miss. */
    private func dayKey(_ date: Date, calendar: Calendar) -> DateComponents {
        let c = calendar.dateComponents([.era, .year, .month, .day], from: date)
        return DateComponents(era: c.era, year: c.year, month: c.month, day: c.day)
    }

    private static func normalized(_ component: DateComponents) -> DateComponents {
        DateComponents(era: component.era, year: component.year, month: component.month, day: component.day)
    }
}
