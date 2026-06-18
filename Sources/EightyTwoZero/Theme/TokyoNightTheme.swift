import SwiftUI

enum Storm {
    static let ink = Color(hex: "#24283B")
    static let mantle = Color(hex: "#1F2335")
    static let crust = Color(hex: "#16161E")
    static let panel = Color(hex: "#292E42")
    static let text = Color(hex: "#C0CAF5")
    static let muted = Color(hex: "#9AA5CE")
    static let lavender = Color(hex: "#BB9AF7")
    static let pink = Color(hex: "#F7768E")
    static let orange = Color(hex: "#FF9E64")
    static let green = Color(hex: "#9ECE6A")
    static let border = Color(hex: "#414868")

    static let background = LinearGradient(
        colors: [crust, ink, mantle],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

enum StormLayout {
    static let pageInset: CGFloat = 16
    static let compactSpacing: CGFloat = 6
    static let spacing: CGFloat = 8
    static let sectionSpacing: CGFloat = 12
    static let largeSpacing: CGFloat = 16
    static let panelRadius: CGFloat = 8
    static let controlRadius: CGFloat = 6
    static let compactControlHeight: CGFloat = 36
    static let primaryControlHeight: CGFloat = 44
    static let minimumTouchTarget: CGFloat = 44
}

extension Color {
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&value)

        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

extension View {
    @ViewBuilder
    func stormGlass(cornerRadius: CGFloat = StormLayout.panelRadius, interactive: Bool = false, tint: Color = Storm.panel.opacity(0.5)) -> some View {
        if interactive {
            self
                .background(tint.opacity(0.42), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .glassEffect(.regular.tint(tint).interactive(), in: .rect(cornerRadius: cornerRadius))
        } else {
            self
                .background(tint.opacity(0.42), in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .glassEffect(.regular.tint(tint), in: .rect(cornerRadius: cornerRadius))
        }
    }

    func stormSurface(cornerRadius: CGFloat = StormLayout.panelRadius, tint: Color = Storm.panel.opacity(0.72)) -> some View {
        self
            .background(tint, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Storm.border.opacity(0.72), lineWidth: 1)
            }
    }
}

struct GlassPanel<Content: View>: View {
    var cornerRadius: CGFloat = StormLayout.panelRadius
    var padding: CGFloat = 12
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .stormGlass(cornerRadius: cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Storm.border.opacity(0.72), lineWidth: 1)
            )
    }
}

struct StormFilledButtonStyle: ButtonStyle {
    let tint: Color
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Storm.crust)
            .frame(minHeight: dynamicTypeSize.isAccessibilitySize ? 52 : StormLayout.primaryControlHeight)
            .background(
                tint.opacity(configuration.isPressed ? 0.78 : 1),
                in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.snappy(duration: 0.16), value: configuration.isPressed)
    }
}

struct StormOutlineButtonStyle: ButtonStyle {
    let tint: Color
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(tint)
            .frame(minHeight: dynamicTypeSize.isAccessibilitySize ? 52 : StormLayout.primaryControlHeight)
            .background(
                tint.opacity(configuration.isPressed ? 0.16 : 0.07),
                in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                    .stroke(tint.opacity(0.65), lineWidth: 1)
            }
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.snappy(duration: 0.16), value: configuration.isPressed)
    }
}

struct StormIconButtonStyle: ButtonStyle {
    var tint: Color = Storm.text

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(tint)
            .frame(width: StormLayout.minimumTouchTarget, height: StormLayout.minimumTouchTarget)
            .background {
                RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                    .fill(Storm.panel.opacity(configuration.isPressed ? 0.95 : 0.72))
                    .frame(width: StormLayout.compactControlHeight, height: StormLayout.compactControlHeight)
            }
            .overlay {
                RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                    .stroke(Storm.border.opacity(0.72), lineWidth: 1)
                    .frame(width: StormLayout.compactControlHeight, height: StormLayout.compactControlHeight)
            }
    }
}
