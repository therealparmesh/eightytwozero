import SwiftUI

struct LineupBoard: View {
    let session: GameSession

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 6) {
            ForEach(Position.allCases) { position in
                LineupSlot(position: position, session: session)
            }
        }
    }
}

private struct LineupSlot: View {
    let position: Position
    let session: GameSession
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var player: Player? { session.roster[position] }

    @ViewBuilder
    var body: some View {
        let slotButton = Button {
            if player == nil {
                session.placeSelected(at: position)
            }
        } label: {
            VStack(spacing: 3) {
                Text(position.rawValue)
                    .font(.caption2.bold())
                    .foregroundStyle(Storm.orange)

                if let player {
                    Text(player.displayName)
                        .font(.system(size: 11, weight: .heavy))
                        .lineLimit(1)
                        .minimumScaleFactor(0.48)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Storm.text)

                    Text(player.team)
                        .font(.caption2.bold())
                        .foregroundStyle(Storm.muted)
                } else if let selected = session.selectedPlayer, selected.canPlay(position) {
                    Image(systemName: "plus")
                        .font(.caption.bold())
                        .foregroundStyle(Storm.green)
                } else {
                    Image(systemName: "plus")
                        .font(.caption2.bold())
                        .foregroundStyle(Storm.muted.opacity(0.8))
                }
            }
            .frame(
                maxWidth: .infinity,
                minHeight: dynamicTypeSize.isAccessibilitySize ? 78 : 66,
                maxHeight: dynamicTypeSize.isAccessibilitySize ? 78 : 66
            )
            .padding(4)
            .background(slotBackground, in: RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: StormLayout.panelRadius, style: .continuous)
                    .stroke(slotBorder, lineWidth: 1)
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(slotAccessibilityLabel))
            .accessibilityValue(Text(slotAccessibilityValue))
            .accessibilityHint(Text(slotAccessibilityHint))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("lineup_slot_\(position.rawValue.lowercased())")
        .contextMenu {
            if player != nil {
                Button("Remove \(position.rawValue)", role: .destructive) {
                    session.removePlayer(at: position)
                }
                ForEach(session.validMoveDestinations(from: position)) { destination in
                    Button("Move/Swap to \(destination.rawValue)") {
                        session.swap(position, destination)
                    }
                }
            }
        }

        if player != nil {
            slotButton.accessibilityAction(named: "Remove player") {
                session.removePlayer(at: position)
            }
        } else {
            slotButton
        }
    }

    private var slotBackground: Color {
        if let player {
            return TeamPalette.colors(for: player.team).background.opacity(0.28)
        }
        if let selected = session.selectedPlayer, selected.canPlay(position) {
            return Storm.green.opacity(0.16)
        }
        return Storm.panel.opacity(0.62)
    }

    private var slotBorder: Color {
        if let player {
            return TeamPalette.colors(for: player.team).accent.opacity(0.65)
        }
        if let selected = session.selectedPlayer, selected.canPlay(position) {
            return Storm.green.opacity(0.8)
        }
        return Storm.border.opacity(0.65)
    }

    private var slotAccessibilityLabel: String {
        if let player {
            return "\(position.rawValue), \(player.name)"
        }
        return "\(position.rawValue), open"
    }

    private var slotAccessibilityValue: String {
        if let player {
            return "\(player.team) \(Decades.label(for: player.decade)), positions \(player.positions.map(\.rawValue).joined(separator: ", "))"
        }
        if let selected = session.selectedPlayer, selected.canPlay(position) {
            return "Can place \(selected.name)"
        }
        if let selected = session.selectedPlayer {
            return "\(selected.name) is not eligible for \(position.rawValue)"
        }
        return "No player selected"
    }

    private var slotAccessibilityHint: String {
        if player != nil {
            return "Use actions to remove the player, or the slot menu to move or swap."
        }
        if let selected = session.selectedPlayer, selected.canPlay(position) {
            return "Places \(selected.name) at \(position.rawValue)."
        }
        return "Select an eligible player from the list first."
    }
}
