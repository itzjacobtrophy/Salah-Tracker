import SwiftUI
import WidgetKit

struct TodayView: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.scenePhase) private var phase

    @State private var dayKey = DayKey.today
    @State private var completed: Set<Prayer> = []

    private let store = PrayerStore()
    private let refreshTimer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text("Today")
                    .font(.system(.largeTitle, design: .serif).weight(.semibold))
                    .foregroundStyle(Palette.ink(scheme))
                Text(Date(), format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted(scheme))

                progressCard

                VStack(spacing: 10) {
                    ForEach(Prayer.allCases) { prayer in
                        prayerRow(prayer)
                    }
                }

                Text("Tick a prayer here or on your Home Screen widget. Both always show the same thing.")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Palette.muted(scheme))
                    .padding(.horizontal)
            }
            .padding()
        }
        .background(Palette.background(scheme).ignoresSafeArea())
        .onAppear(perform: refresh)
        .onReceive(refreshTimer) { _ in refresh() }
        .onChange(of: phase) { _, newPhase in
            if newPhase == .active { refresh() }
        }
    }

    private var progressCard: some View {
        HStack(spacing: 18) {
            ZStack {
                ProgressRing(fraction: Double(completed.count) / 5.0, lineWidth: 10)
                    .frame(width: 84, height: 84)
                Text("\(completed.count)/5")
                    .font(.headline)
                    .foregroundStyle(Palette.ink(scheme))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Today's progress")
                    .font(.headline)
                    .foregroundStyle(Palette.ink(scheme))
                Text("\(completed.count * 100 / 5)% complete")
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted(scheme))
            }
            Spacer()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 22).fill(Palette.card(scheme)))
    }

    private func prayerRow(_ prayer: Prayer) -> some View {
        let done = completed.contains(prayer)
        return Button {
            toggle(prayer)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(done ? Palette.gold : Palette.muted(scheme))
                Text(prayer.name)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(Palette.ink(scheme))
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Palette.card(scheme))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(done ? Palette.gold : .clear, lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
        .animation(.spring(duration: 0.3), value: done)
    }

    private func refresh() {
        dayKey = DayKey.today
        completed = store.completed(on: dayKey)
    }

    private func toggle(_ prayer: Prayer) {
        let nowDone = !completed.contains(prayer)
        store.setCompleted(prayer, nowDone, on: dayKey)
        refresh()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
