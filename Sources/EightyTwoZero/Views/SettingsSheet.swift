import SwiftUI

struct SettingsSheet: View {
    @Bindable var session: GameSession
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Storm.background.ignoresSafeArea()
            VStack(alignment: .leading, spacing: StormLayout.sectionSpacing) {
                Text("Settings")
                    .font(.title.bold())
                    .foregroundStyle(Storm.text)

                HardModeRow(isOn: $session.settings.hardMode)
                .padding(12)
                .stormSurface()

                VStack(alignment: .leading, spacing: StormLayout.spacing) {
                        Label("Nostr ready", systemImage: "bolt.horizontal.circle.fill")
                            .font(.headline)
                            .foregroundStyle(Storm.orange)
                        Text("Final results use a Nostr-friendly note in the native share sheet.")
                            .font(.subheadline)
                            .foregroundStyle(Storm.muted)
                }
                .padding(12)
                .stormSurface()
                .accessibilityElement(children: .combine)

                Text("82-0 Storm is an independent native recreation and is not affiliated with, endorsed by, or sponsored by the NBA.")
                    .font(.caption)
                    .foregroundStyle(Storm.muted)

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Text("Done")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(StormFilledButtonStyle(tint: Storm.lavender))
                .accessibilityLabel("Done")
                .accessibilityHint("Closes settings.")
            }
            .padding(StormLayout.pageInset)
        }
    }
}

private struct HardModeRow: View {
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HStack(spacing: StormLayout.sectionSpacing) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hard Mode")
                        .font(.headline)
                        .foregroundStyle(Storm.text)
                    Text("Disables the one-time team and decade skips.")
                        .font(.subheadline)
                        .foregroundStyle(Storm.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: StormLayout.spacing)

                SwitchGlyph(isOn: isOn)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hard Mode")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityHint("Disables the one-time team and decade skips.")
    }
}

private struct SwitchGlyph: View {
    let isOn: Bool

    var body: some View {
        Capsule()
            .fill(isOn ? Storm.pink : Storm.border.opacity(0.85))
            .frame(width: 52, height: 32)
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle()
                    .fill(Storm.text)
                    .frame(width: 26, height: 26)
                    .padding(3)
            }
            .animation(.snappy(duration: 0.18), value: isOn)
    }
}
