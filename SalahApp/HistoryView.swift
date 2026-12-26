import SwiftUI

struct HistoryView: View {
    @Environment(\.colorScheme) private var scheme

    @State private var days: [DaySummary] = []
    @State private var weekAverage: Double = 0
    @State private var monthAverage: Double = 0

    private let store = PrayerStore()
    private let refreshTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("History")
                    .font(.system(.largeTitle, design: .serif).weight(.semibold))
                    .foregroundStyle(Palette.ink(scheme))

                HStack(spacing: 12) {
                    statCard(title: "Last 7 days", fraction: weekAverage)
                    statCard(title: "Last 30 days", fraction: monthAverage)
                }

                if days.isEmpty {
                    Text("Your history will show here once you tick a prayer. Past days are never deleted.")
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Palette.muted(scheme))
                        .padding()
                } else {
                    VStack(spacing: 10) {
                        ForEach(days) { day in
                            dayRow(day)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Palette.background(scheme).ignoresSafeArea())
        .onAppear(perform: load)
        .onReceive(refreshTimer) { _ in load() }
    }

    private func statCard(title: String, fraction: Double) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(Palette.muted(scheme))
            Text("\(Int((fraction * 100).rounded()))%")
                .font(.system(size: 34, weight: .bold, design: .serif))
                .foregroundStyle(Palette.gold)
            ProgressBar(fraction: fraction)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20).fill(Palette.card(scheme)))
    }

    private func dayRow(_ day: DaySummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(day.date, format: .dateTime.weekday(.wide).day().month(.abbreviated))
                    .font(.headline)
                    .foregroundStyle(Palette.ink(scheme))
                Spacer()
                Text("\(day.count)/5 • \(day.percent)%")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.gold)
            }
            ProgressBar(fraction: day.fraction)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Palette.card(scheme)))
    }

    private func load() {
        days = store.allRecordedDays()
        weekAverage = store.averageFraction(lastDays: 7)
        monthAverage = store.averageFraction(lastDays: 30)
    }
}

struct ProgressBar: View {
    @Environment(\.colorScheme) private var scheme
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.gold.opacity(0.2))
                Capsule()
                    .fill(Palette.gold)
                    .frame(width: geo.size.width * CGFloat(min(max(fraction, 0), 1)))
            }
        }
        .frame(height: 8)
    }
}
