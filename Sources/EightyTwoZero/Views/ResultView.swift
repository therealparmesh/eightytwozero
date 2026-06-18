import SwiftUI

struct ResultView: View {
    let session: GameSession

    var body: some View {
        let result = session.result

        ViewThatFits(in: .vertical) {
            resultContent(result)

            ScrollView {
                resultContent(result)
                    .padding(.bottom, StormLayout.largeSpacing)
            }
            .scrollIndicators(.hidden)
        }
    }

    private func resultContent(_ result: TeamResult) -> some View {
        VStack(spacing: StormLayout.spacing) {
            GlassPanel(padding: 12) {
                VStack(spacing: StormLayout.spacing) {
                    Text(session.mode.rawValue)
                        .font(.caption.bold())
                        .foregroundStyle(session.mode == .hoopIQ ? Storm.orange : Storm.lavender)
                        .padding(.horizontal, 8)
                        .frame(height: 24)
                        .background((session.mode == .hoopIQ ? Storm.orange : Storm.lavender).opacity(0.12), in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous))

                    Text("Projected Record")
                        .font(.caption.bold())
                        .foregroundStyle(Storm.muted)
                        .textCase(.uppercase)

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(result.wins)")
                            .foregroundStyle(Storm.text)
                        Text("-")
                            .foregroundStyle(Storm.muted.opacity(0.6))
                        Text("\(result.losses)")
                            .foregroundStyle(Storm.text)
                    }
                    .font(.system(size: 64, weight: .black, design: .rounded).monospacedDigit())
                    .minimumScaleFactor(0.7)

                    HStack(spacing: 8) {
                        Text(result.grade)
                            .font(.title2.bold())
                            .foregroundStyle(Color(hex: result.colorHex))
                        Text(result.label)
                            .font(.headline.bold())
                            .foregroundStyle(Color(hex: result.colorHex))
                        Text("· \(result.teamOvr, specifier: "%.1f") pts")
                            .font(.caption.bold())
                            .foregroundStyle(Storm.muted)
                    }
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Projected record")
                .accessibilityValue("\(result.wins) wins, \(result.losses) losses. Grade \(result.grade), \(result.label), \(String(format: "%.1f", result.teamOvr)) points.")
            }

            ResultLineup(session: session)

            HStack(spacing: 10) {
                ShareLink(item: session.shareText) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(StormFilledButtonStyle(tint: Storm.lavender))
                .accessibilityLabel("Share result")
                .accessibilityHint("Opens the native share sheet with your result.")

                Button {
                    session.copyNostrNote()
                } label: {
                    Label("Nostr", systemImage: "bolt.horizontal.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(StormOutlineButtonStyle(tint: Storm.orange))
                .accessibilityLabel("Copy Nostr note")
                .accessibilityHint("Copies your result as Nostr-friendly text.")
            }

            Button {
                session.start(session.mode)
            } label: {
                Label("Build Another", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(StormOutlineButtonStyle(tint: Storm.lavender))
            .accessibilityHint("Starts a new draft in \(session.mode.rawValue) mode.")
        }
    }
}

private struct ResultLineup: View {
    let session: GameSession

    var body: some View {
        VStack(spacing: 6) {
            ForEach(Position.allCases) { position in
                if let player = session.roster[position] {
                    let palette = TeamPalette.colors(for: player.team)
                    HStack(spacing: 8) {
                        Text(position.rawValue)
                            .font(.caption.bold())
                            .foregroundStyle(Storm.orange)
                            .frame(width: 34)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(player.name)
                                .font(.callout.bold())
                                .foregroundStyle(Storm.text)
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                            Text("\(player.team) · \(Decades.label(for: player.decade)) · \(player.positions.map(\.rawValue).joined(separator: "/"))")
                                .font(.caption2.bold())
                                .foregroundStyle(Storm.muted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.78)
                        }

                        Spacer()

                        if !session.mode.hidesStats {
                            Text("\(player.ppg ?? 0, specifier: "%.1f")")
                                .font(.headline.monospacedDigit().bold())
                                .foregroundStyle(Storm.green)
                        }
                    }
                    .padding(.horizontal, 8)
                    .frame(minHeight: 54)
                    .background(palette.background.opacity(0.18), in: RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous)
                            .stroke(palette.accent.opacity(0.45), lineWidth: 1)
                    )
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(position.rawValue), \(player.name)")
                    .accessibilityValue(accessibilityValue(for: player, hidesStats: session.mode.hidesStats))
                }
            }
        }
    }

    private func accessibilityValue(for player: Player, hidesStats: Bool) -> String {
        let identity = "\(player.team) \(Decades.label(for: player.decade)), positions \(player.positions.map(\.rawValue).joined(separator: ", "))"
        if hidesStats {
            return "\(identity). Stats hidden."
        }
        return "\(identity). \(String(format: "%.1f", player.ppg ?? 0)) points per game."
    }
}
