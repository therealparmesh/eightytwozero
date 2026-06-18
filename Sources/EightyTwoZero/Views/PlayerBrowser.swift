import SwiftUI

struct PlayerBrowser: View {
    let session: GameSession
    @State private var search = ""
    @State private var filter: PositionFilter = .all
    @State private var sort: PlayerSort = .ppg

    var body: some View {
        VStack(spacing: StormLayout.spacing) {
            controls

            if let selected = session.selectedPlayer {
                HStack(spacing: StormLayout.spacing) {
                    Image(systemName: "scope")
                        .foregroundStyle(Storm.orange)
                        .accessibilityHidden(true)
                    Text(selected.name)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Storm.text)
                        .lineLimit(1)
                    Spacer()
                    Text(selected.positions.map(\.rawValue).joined(separator: "/"))
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Storm.muted)
                }
                .padding(.horizontal, 10)
                .frame(height: 32)
                .background(Storm.orange.opacity(0.11), in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                        .stroke(Storm.orange.opacity(0.35), lineWidth: 1)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Selected player")
                .accessibilityValue("\(selected.name), eligible at \(selected.positions.map(\.rawValue).joined(separator: ", "))")
            }

            ScrollView {
                LazyVStack(spacing: 6) {
                    if players.isEmpty {
                        Text("No players found")
                            .font(.callout.weight(.bold))
                            .foregroundStyle(Storm.muted)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 24)
                            .accessibilityLabel("No players found")
                    } else {
                        ForEach(players) { player in
                            PlayerRow(player: player, hideStats: session.mode.hidesStats, selected: session.selectedPlayer == player) {
                                session.select(player)
                            }
                        }
                    }
                }
                .padding(.bottom, 2)
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxHeight: .infinity)
    }

    private var players: [Player] {
        session.availablePlayers(search: search, filter: filter, sort: sort)
    }

    private var controls: some View {
        VStack(spacing: StormLayout.spacing) {
            HStack(spacing: StormLayout.spacing) {
                HStack(spacing: 7) {
                    Image(systemName: "magnifyingglass")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Storm.muted)
                    TextField("Search players", text: $search)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .font(.subheadline)
                        .foregroundStyle(Storm.text)
                }
                .padding(.horizontal, 10)
                .frame(height: StormLayout.compactControlHeight)
                .background(Storm.crust.opacity(0.48), in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                        .stroke(Storm.border.opacity(0.68), lineWidth: 1)
                }
                .accessibilityElement(children: .contain)

                if !session.mode.hidesStats {
                    Button {
                        sort = nextSort(after: sort)
                    } label: {
                        Text(sort.rawValue)
                            .font(.caption2.weight(.black))
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.caption.weight(.bold))
                    }
                    .foregroundStyle(Storm.lavender)
                    .frame(width: 52, height: StormLayout.minimumTouchTarget)
                    .background {
                        RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                            .fill(Storm.panel.opacity(0.72))
                            .frame(width: 52, height: StormLayout.compactControlHeight)
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous)
                            .stroke(Storm.border.opacity(0.72), lineWidth: 1)
                            .frame(width: 52, height: StormLayout.compactControlHeight)
                    }
                    .accessibilityLabel("Sort players")
                    .accessibilityValue(sort.rawValue)
                    .accessibilityHint("Cycles the player sort order.")
                }
            }

            Picker("Position filter", selection: $filter) {
                ForEach(PositionFilter.allCases) { item in
                    Text(positionFilterLabel(item)).tag(item)
                }
            }
            .pickerStyle(.segmented)
            .frame(height: 32)
            .accessibilityLabel("Position filter")
        }
        .padding(8)
        .stormSurface()
    }

    private func positionFilterLabel(_ filter: PositionFilter) -> String {
        switch filter {
        case .all: "All"
        case .guards: "Guards"
        case .forwards: "Forwards"
        case .centers: "Centers"
        }
    }

    private func nextSort(after current: PlayerSort) -> PlayerSort {
        let all = PlayerSort.allCases
        guard let index = all.firstIndex(of: current) else { return .ppg }
        return all[(index + 1) % all.count]
    }
}

private struct PlayerRow: View {
    let player: Player
    let hideStats: Bool
    let selected: Bool
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let palette = TeamPalette.colors(for: player.team)

        Button(action: action) {
            HStack(spacing: 9) {
                VStack(spacing: 1) {
                    Text(player.team)
                        .font(.caption.weight(.bold))
                    Text(Decades.label(for: player.decade))
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundStyle(palette.text)
                .frame(width: 48, height: 40)
                .background(palette.background, in: RoundedRectangle(cornerRadius: StormLayout.controlRadius, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(player.name)
                        .font(.subheadline.weight(.bold))
                        .lineLimit(1)
                        .foregroundStyle(Storm.text)
                    Text(player.positions.map(\.rawValue).joined(separator: " / "))
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Storm.muted)
                }

                Spacer(minLength: 4)

                if hideStats {
                    Image(systemName: "eye.slash.fill")
                        .font(.caption)
                        .foregroundStyle(Storm.orange)
                } else {
                    VStack(alignment: .trailing, spacing: 0) {
                        Text("\(player.ppg ?? 0, specifier: "%.1f")")
                            .font(.subheadline.monospacedDigit().weight(.heavy))
                            .foregroundStyle(Storm.green)
                        Text("PPG")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(Storm.muted)
                    }
                }
            }
            .padding(.horizontal, 8)
            .frame(height: dynamicTypeSize.isAccessibilitySize ? 74 : 56)
            .background(
                selected ? Storm.lavender.opacity(0.16) : Storm.panel.opacity(0.58),
                in: RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous)
                    .stroke(selected ? Storm.lavender : Storm.border.opacity(0.58), lineWidth: 1)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(rowAccessibilityLabel))
            .accessibilityValue(Text(rowAccessibilityValue))
        }
        .buttonStyle(.plain)
        .accessibilityHint(selected ? "Selected for placement." : "Selects \(player.name) for placement.")
        .accessibilityIdentifier("player_\(player.id)")
    }

    private var rowAccessibilityLabel: String {
        "\(player.name), \(player.team) \(Decades.label(for: player.decade)), positions \(player.positions.map(\.rawValue).joined(separator: ", "))"
    }

    private var rowAccessibilityValue: String {
        if hideStats {
            return "Stats hidden"
        }
        return "\(formatted(player.ppg)) points, \(formatted(player.rpg)) rebounds, \(formatted(player.apg)) assists per game"
    }

    private func formatted(_ value: Double?) -> String {
        String(format: "%.1f", value ?? 0)
    }
}
