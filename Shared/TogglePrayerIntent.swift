import AppIntents
import WidgetKit

/// Runs when a prayer checkbox is tapped on the widget (or in the app).
/// It always works on today's date, so it is correct even if the widget is out of date.
struct TogglePrayerIntent: AppIntent {
    static var title: LocalizedStringResource = "Tick prayer"
    static var description = IntentDescription("Tick or untick one of today's prayers.")

    @Parameter(title: "Prayer")
    var prayer: String

    init() {
        prayer = ""
    }

    init(prayer: Prayer) {
        self.prayer = prayer.rawValue
    }

    func perform() async throws -> some IntentResult {
        guard let item = Prayer(rawValue: prayer) else {
            return .result()
        }
        let store = PrayerStore()
        let today = DayKey.today
        let isDone = store.completed(on: today).contains(item)
        store.setCompleted(item, !isDone, on: today)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
