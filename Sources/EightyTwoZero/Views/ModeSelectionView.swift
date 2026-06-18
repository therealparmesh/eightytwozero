import SwiftUI

struct ModeSelectionView: View {
    let session: GameSession
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                ScrollView {
                    content(accessible: true)
                        .padding(.bottom, StormLayout.largeSpacing)
                }
                .scrollIndicators(.hidden)
            } else {
                content(accessible: false)
            }
        }
        .frame(maxWidth: 480, maxHeight: .infinity, alignment: .top)
    }

    private func content(accessible: Bool) -> some View {
        VStack(spacing: 0) {
            Image("BrandMark")
                .resizable()
                .scaledToFit()
                .frame(width: accessible ? 72 : 92, height: accessible ? 72 : 92)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityHidden(true)

            Text("Can you go 82-0?")
                .font(.system(size: 30, weight: .black, design: .rounded))
                .foregroundStyle(Storm.text)
                .padding(.top, StormLayout.spacing)

            VStack(spacing: 3) {
                Text("Choose Your Mode")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Storm.text)
                Text("How do you want to build your all-time team?")
                    .font(.caption)
                    .foregroundStyle(Storm.muted)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, StormLayout.largeSpacing)
            .accessibilityElement(children: .combine)

            Group {
                if accessible {
                    VStack(spacing: StormLayout.sectionSpacing) {
                        modeCards(accessible: true)
                    }
                } else {
                    HStack(alignment: .top, spacing: StormLayout.sectionSpacing) {
                        modeCards(accessible: false)
                    }
                }
            }
            .padding(.top, accessible ? StormLayout.largeSpacing : 22)

            if !accessible {
                Spacer(minLength: StormLayout.sectionSpacing)
            }
        }
        .padding(.top, 10)
    }

    @ViewBuilder
    private func modeCards(accessible: Bool) -> some View {
        ModeCard(mode: .classic, systemImage: "basketball.fill", fixedHeight: !accessible) {
            session.start(.classic)
        }
        ModeCard(mode: .hoopIQ, systemImage: "brain.head.profile", fixedHeight: !accessible) {
            session.start(.hoopIQ)
        }
    }
}

private struct ModeCard: View {
    let mode: GameMode
    let systemImage: String
    let fixedHeight: Bool
    let action: () -> Void

    private var accent: Color {
        mode == .hoopIQ ? Storm.orange : Storm.lavender
    }

    var body: some View {
        Button(action: action) {
            cardContent
                .frame(
                    maxWidth: .infinity,
                    minHeight: fixedHeight ? 164 : nil,
                    maxHeight: fixedHeight ? 164 : nil,
                    alignment: .top
                )
                .padding(12)
                .stormGlass(interactive: true, tint: Storm.panel.opacity(0.42))
                .overlay {
                    RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous)
                        .stroke(accent.opacity(0.38), lineWidth: 1)
                }
                .contentShape(RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(mode.rawValue) mode")
        .accessibilityValue(mode.subtitle)
        .accessibilityHint("Starts \(mode.rawValue).")
        .accessibilityIdentifier("mode_\(mode.id.lowercased())")
    }

    private var cardContent: some View {
        VStack(alignment: .center, spacing: 0) {
            Label(mode.rawValue, systemImage: systemImage)
                .font(.headline.weight(.bold))
                .foregroundStyle(accent)

            Text(modeDescription)
                .font(.caption)
                .foregroundStyle(Storm.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, StormLayout.spacing)

            Spacer(minLength: StormLayout.spacing)

            Text("Play \(mode.rawValue)")
                .frame(maxWidth: .infinity)
                .frame(minHeight: StormLayout.primaryControlHeight)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(Storm.crust)
                .background(accent, in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous))
        }
    }

    private var modeDescription: String {
        switch mode {
        case .classic:
            "Full stats visible. Make informed picks."
        case .hoopIQ:
            "Stats hidden. Draft from memory and feel."
        }
    }
}
