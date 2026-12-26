import SwiftUI

struct SettingsView: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Settings")
                    .font(.system(.largeTitle, design: .serif).weight(.semibold))
                    .foregroundStyle(Palette.ink(scheme))

                card(title: "Add the widget") {
                    step("1", "Long-press an empty spot on your Home Screen until the apps jiggle.")
                    step("2", "Tap the + button in the top corner.")
                    step("3", "Search for Salah Tracker and tap it.")
                    step("4", "Pick a size (Small, Medium or Large) and tap Add Widget.")
                }

                card(title: "How the widget works") {
                    bullet("Tap a prayer's circle on the widget to tick it. Tap again to untick.")
                    bullet("You never need to open the app to tick a prayer.")
                    bullet("Small shows today's progress. Medium shows the five prayers. Large adds progress and the last 7 days.")
                }

                card(title: "Midnight reset") {
                    bullet("Each day is saved on its own. At midnight a new, empty day starts automatically.")
                    bullet("Your earlier days are kept and are never deleted. You can see them in History.")
                    bullet("The widget can take a few minutes to refresh after midnight. Opening the app updates it straight away.")
                }

                card(title: "Your data") {
                    bullet("Everything is stored only on this iPhone.")
                    bullet("There is no account, no login, no ads and no subscription.")
                    bullet("It works without internet.")
                }

                Text("Salah Tracker 1.0")
                    .font(.footnote)
                    .foregroundStyle(Palette.muted(scheme))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
            }
            .padding()
        }
        .background(Palette.background(scheme).ignoresSafeArea())
    }

    private func card<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(Palette.gold)
            content()
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 20).fill(Palette.card(scheme)))
    }

    private func step(_ number: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Palette.forestDeep)
                .frame(width: 24, height: 24)
                .background(Circle().fill(Palette.gold))
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Palette.ink(scheme))
            Spacer(minLength: 0)
        }
    }

    private func bullet(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("•")
                .foregroundStyle(Palette.gold)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Palette.ink(scheme))
        }
    }
}
