import SwiftUI
import WidgetKit
import AppIntents

struct PrayerEntry: TimelineEntry {
    let date: Date
    let dayKey: String
    let completed: Set<Prayer>
    let week: [DaySummary]
}

struct PrayerProvider: TimelineProvider {
    func placeholder(in context: Context) -> PrayerEntry {
        makeEntry(at: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(makeEntry(at: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar.current
        // Ask for a refresh at the next midnight, so the new day appears on time.
        // The app also refreshes whenever it opens, so this never depends on one exact moment.
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now.addingTimeInterval(86_400)
        let nextMidnight = calendar.startOfDay(for: tomorrow)
        let entry = makeEntry(at: now)
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }

    private func makeEntry(at date: Date) -> PrayerEntry {
        let store = PrayerStore()
        let key = DayKey.string(for: date)
        return PrayerEntry(
            date: date,
            dayKey: key,
            completed: store.completed(on: key),
            week: store.summaries(lastDays: 7, endingAt: date)
        )
    }
}

struct SalahTrackerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme
    let entry: PrayerEntry

    private var count: Int { entry.completed.count }
    private var fraction: Double { Double(count) / 5.0 }

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemLarge:
            largeView
        default:
            mediumView
        }
    }

    // Small: just today's progress.
    private var smallView: some View {
        VStack(spacing: 6) {
            ZStack {
                ProgressRing(fraction: fraction, lineWidth: 9)
                VStack(spacing: 0) {
                    Text("\(count)/5")
                        .font(.system(size: 26, weight: .bold, design: .serif))
                        .foregroundStyle(Palette.ink(scheme))
                    Text("prayers")
                        .font(.caption2)
                        .foregroundStyle(Palette.muted(scheme))
                }
            }
            .frame(width: 96, height: 96)
            Text("Today")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Palette.gold)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Medium: all five prayers with tappable checkboxes.
    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Salah")
                    .font(.system(size: 15, weight: .semibold, design: .serif))
                    .foregroundStyle(Palette.ink(scheme))
                Spacer()
                Text("\(count)/5")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Palette.gold)
            }
            ForEach(Prayer.allCases) { prayer in
                prayerButton(prayer, compact: true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    // Large: checkboxes, progress and the last 7 days.
    private var largeView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    ProgressRing(fraction: fraction, lineWidth: 6)
                    Text("\(count * 100 / 5)%")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Palette.ink(scheme))
                }
                .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Salah")
                        .font(.system(size: 17, weight: .semibold, design: .serif))
                        .foregroundStyle(Palette.ink(scheme))
                    Text(entry.date, format: .dateTime.weekday(.wide).day().month(.abbreviated))
                        .font(.caption)
                        .foregroundStyle(Palette.muted(scheme))
                }
                Spacer()
            }

            ForEach(Prayer.allCases) { prayer in
                prayerButton(prayer, compact: false)
            }

            Spacer(minLength: 2)

            HStack(alignment: .bottom, spacing: 5) {
                ForEach(entry.week) { day in
                    VStack(spacing: 3) {
                        Capsule()
                            .fill(Palette.gold.opacity(day.count == 0 ? 0.2 : 1))
                            .frame(width: 14, height: max(4, CGFloat(day.count) * 6))
                        Text(day.date, format: .dateTime.weekday(.narrow))
                            .font(.system(size: 9))
                            .foregroundStyle(Palette.muted(scheme))
                    }
                }
                Spacer()
                Text("Last 7 days")
                    .font(.caption2)
                    .foregroundStyle(Palette.muted(scheme))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    // A checkbox row. Tapping it runs TogglePrayerIntent without opening the app.
    private func prayerButton(_ prayer: Prayer, compact: Bool) -> some View {
        let done = entry.completed.contains(prayer)
        return Button(intent: TogglePrayerIntent(prayer: prayer)) {
            HStack(spacing: 8) {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: compact ? 16 : 19))
                    .foregroundStyle(done ? Palette.gold : Palette.muted(scheme))
                Text(prayer.name)
                    .font(.system(size: compact ? 14 : 16, weight: .medium))
                    .foregroundStyle(Palette.ink(scheme))
                Spacer(minLength: 0)
            }
            .padding(.vertical, compact ? 3 : 5)
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(done ? Palette.gold.opacity(0.18) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

@main
struct SalahTrackerWidget: Widget {
    let kind = "SalahTrackerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerProvider()) { entry in
            SalahTrackerWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    Palette.forestDeep
                }
        }
        .configurationDisplayName("Salah Tracker")
        .description("Tick off your five daily prayers.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
