import Foundation

/// The App Group shared by the app and the widget. Both must use the same ID.
let appGroupID = "group.com.jacobtrophy.salahtracker"

enum Prayer: String, CaseIterable, Identifiable {
    case fajr, dhuhr, asr, maghrib, isha

    var id: String { rawValue }

    var name: String {
        switch self {
        case .fajr: return "Fajr"
        case .dhuhr: return "Dhuhr"
        case .asr: return "Asr"
        case .maghrib: return "Maghrib"
        case .isha: return "Isha"
        }
    }
}

/// One day's result, used by the history screens and the widget.
struct DaySummary: Identifiable {
    let id: String        // "yyyy-MM-dd"
    let date: Date
    let count: Int        // prayers completed, 0...5

    var fraction: Double { Double(count) / 5.0 }
    var percent: Int { count * 100 / 5 }
}

/// Turns dates into "yyyy-MM-dd" keys using the iPhone's current time zone.
/// Each calendar day gets its own key, so a new day starts empty automatically.
enum DayKey {
    private static func formatter() -> DateFormatter {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }

    static func string(for date: Date) -> String {
        formatter().string(from: date)
    }

    static func date(from key: String) -> Date? {
        formatter().date(from: key)
    }

    static var today: String {
        string(for: Date())
    }
}

/// Saves every prayer tick in the App Group, so the app and widget always see the same data.
/// Records are never deleted when a new day starts; each day keeps its own entry.
struct PrayerStore {
    private let key = "prayerRecords.v1"
    private let defaults: UserDefaults

    init() {
        defaults = UserDefaults(suiteName: appGroupID) ?? .standard
    }

    private func allRecords() -> [String: [String]] {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([String: [String]].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveAll(_ records: [String: [String]]) {
        if let data = try? JSONEncoder().encode(records) {
            defaults.set(data, forKey: key)
        }
    }

    /// Which prayers are ticked on a given day.
    func completed(on dayKey: String) -> Set<Prayer> {
        let raw = allRecords()[dayKey] ?? []
        return Set(raw.compactMap { Prayer(rawValue: $0) })
    }

    /// Ticks or unticks one prayer for one day.
    func setCompleted(_ prayer: Prayer, _ done: Bool, on dayKey: String) {
        var records = allRecords()
        var list = Set(records[dayKey] ?? [])
        if done {
            list.insert(prayer.rawValue)
        } else {
            list.remove(prayer.rawValue)
        }
        records[dayKey] = list.sorted()
        saveAll(records)
    }

    /// The last `days` days, oldest first, ending on `date` (today by default).
    func summaries(lastDays days: Int, endingAt date: Date = Date()) -> [DaySummary] {
        let records = allRecords()
        let calendar = Calendar.current
        return (0..<days).reversed().map { offset in
            let day = calendar.date(byAdding: .day, value: -offset, to: date) ?? date
            let key = DayKey.string(for: day)
            let count = Set((records[key] ?? []).compactMap { Prayer(rawValue: $0) }).count
            return DaySummary(id: key, date: day, count: count)
        }
    }

    /// Average completion over the last `days` days, from 0.0 to 1.0.
    func averageFraction(lastDays days: Int) -> Double {
        let list = summaries(lastDays: days)
        guard !list.isEmpty else { return 0 }
        let total = list.reduce(0) { $0 + $1.count }
        return Double(total) / Double(list.count * 5)
    }

    /// Every day that has a record, newest first.
    func allRecordedDays() -> [DaySummary] {
        allRecords().compactMap { key, list -> DaySummary? in
            guard let date = DayKey.date(from: key) else { return nil }
            let count = Set(list.compactMap { Prayer(rawValue: $0) }).count
            return DaySummary(id: key, date: date, count: count)
        }
        .sorted { $0.date > $1.date }
    }
}
