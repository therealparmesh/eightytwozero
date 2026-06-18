import SwiftUI

struct DraftDashboardView: View {
    @Bindable var session: GameSession

    var body: some View {
        VStack(spacing: StormLayout.spacing) {
            DraftSummaryRow(session: session)

            if session.phase == .needsMatchup {
                MatchupCard(session: session)
                LineupBoard(session: session)
                Spacer(minLength: 0)
            } else {
                CurrentMatchupCard(session: session)
                LineupBoard(session: session)
                PlayerBrowser(session: session)
            }
        }
    }
}

private struct DraftSummaryRow: View {
    let session: GameSession

    var body: some View {
        HStack(spacing: StormLayout.spacing) {
            Label(session.mode.rawValue, systemImage: session.mode == .hoopIQ ? "brain.head.profile" : "basketball.fill")
                .foregroundStyle(session.mode == .hoopIQ ? Storm.orange : Storm.lavender)

            if session.settings.hardMode {
                Label("Hard", systemImage: "lock.fill")
                    .foregroundStyle(Storm.pink)
            }

            Spacer()

            Text("\(session.roster.count)/5 filled")
                .foregroundStyle(Storm.muted)
                .accessibilityLabel("\(session.roster.count) of 5 lineup slots filled")
        }
        .font(.caption.weight(.bold))
        .frame(height: 20)
    }
}

private struct MatchupCard: View {
    @Bindable var session: GameSession

    var body: some View {
        VStack(spacing: StormLayout.sectionSpacing) {
            HStack(spacing: 0) {
                PoolValue(title: "TEAM", value: "--")
                Divider()
                    .overlay(Storm.border)
                    .padding(.vertical, 4)
                PoolValue(title: "ERA", value: "--")
            }
            .frame(height: 62)

            Button {
                session.spin()
            } label: {
                Label("Spin", systemImage: "sparkles")
                    .frame(width: 120)
            }
            .buttonStyle(StormFilledButtonStyle(tint: Storm.lavender))
            .accessibilityLabel("Spin team and decade")
            .accessibilityHint("Generates a valid player pool for round \(session.round).")
        }
        .padding(12)
        .stormGlass(tint: Storm.panel.opacity(0.6))
    }
}

private struct CurrentMatchupCard: View {
    let session: GameSession

    var body: some View {
        HStack(spacing: 0) {
            PoolValue(
                title: "TEAM",
                value: session.currentTeam?.abbreviation ?? "--",
                palette: TeamPalette.colors(for: session.currentTeam?.abbreviation ?? ""),
                action: session.skipTeam,
                actionSystemImage: "arrow.triangle.2.circlepath",
                actionDisabled: session.settings.hardMode || session.skipState.team,
                actionLabel: "Skip team",
                actionValue: skipAccessibilityValue(used: session.skipState.team)
            )

            Divider()
                .overlay(Storm.border)
                .padding(.vertical, 10)

            PoolValue(
                title: "ERA",
                value: Decades.label(for: session.currentDecade ?? ""),
                action: session.skipDecade,
                actionSystemImage: "clock.arrow.circlepath",
                actionDisabled: session.settings.hardMode || session.skipState.decade,
                actionLabel: "Skip decade",
                actionValue: skipAccessibilityValue(used: session.skipState.decade)
            )
        }
        .padding(.horizontal, 8)
        .frame(height: 82)
        .stormGlass(tint: Storm.panel.opacity(0.6))
        .accessibilityElement(children: .contain)
    }

    private func skipAccessibilityValue(used: Bool) -> String {
        if session.settings.hardMode { return "Unavailable in Hard Mode" }
        return used ? "Used" : "Available"
    }
}

private struct PoolValue: View {
    let title: String
    let value: String
    var palette: TeamPalette?
    var action: (() -> Void)?
    var actionSystemImage: String?
    var actionDisabled = false
    var actionLabel: String?
    var actionValue: String?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 8) {
                Text(title)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(Storm.muted)
                    .tracking(0.4)

                Text(value)
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(palette?.text ?? Storm.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.68)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            if let action, let actionSystemImage {
                Button(action: action) {
                    Image(systemName: actionSystemImage)
                        .font(.caption.weight(.bold))
                        .frame(width: StormLayout.minimumTouchTarget, height: StormLayout.minimumTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(Storm.lavender)
                .disabled(actionDisabled)
                .accessibilityLabel(actionLabel ?? title)
                .accessibilityValue(actionValue ?? "")
            }
        }
        .frame(maxWidth: .infinity)
    }
}
