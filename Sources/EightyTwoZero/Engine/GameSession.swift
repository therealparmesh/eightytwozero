import Foundation
import Observation
import UIKit

enum GameMode: String, CaseIterable, Identifiable {
    case classic = "Classic"
    case hoopIQ = "HoopIQ"

    var id: String { rawValue }

    var hidesStats: Bool {
        self == .hoopIQ
    }

    var subtitle: String {
        switch self {
        case .classic:
            "Spin for team and decade, then draft by the numbers."
        case .hoopIQ:
            "Stats hidden. Draft from memory and feel."
        }
    }
}

enum GamePhase: Equatable {
    case loading
    case modeSelection
    case needsMatchup
    case drafting
    case complete
}

struct GameSettings: Equatable {
    var hardMode = false
}

struct SkipState: Equatable {
    var team = false
    var decade = false
}

@MainActor
@Observable
final class GameSession {
    var teams: [Team] = []
    var phase: GamePhase = .loading
    var errorMessage: String?
    var mode: GameMode = .classic
    var settings = GameSettings()
    var round = 1
    var currentTeamId: Int?
    var currentDecade: String?
    var roster: [Position: Player] = [:]
    var selectedPlayer: Player?
    var skipState = SkipState()

    @ObservationIgnored private var random = SystemRandomNumberGenerator()

    var currentTeam: Team? {
        guard let currentTeamId else { return nil }
        return teams.first { $0.id == currentTeamId }
    }

    var currentPlayers: [Player] {
        guard let currentTeam, let currentDecade else { return [] }
        return currentTeam.players(in: currentDecade)
    }

    var result: TeamResult {
        GameRules.calculateTeamResult(Position.allCases.compactMap { roster[$0] }, mode: mode)
    }

    func load() {
        do {
            teams = try PlayerStore().loadTeams()
            phase = .modeSelection
        } catch {
            errorMessage = error.localizedDescription
            phase = .modeSelection
        }
    }

    func start(_ selectedMode: GameMode) {
        mode = selectedMode
        round = 1
        currentTeamId = nil
        currentDecade = nil
        roster = [:]
        selectedPlayer = nil
        skipState = SkipState()
        phase = .needsMatchup
    }

    func resetToModeSelection() {
        start(.classic)
        phase = .modeSelection
    }

    func spin() {
        guard let combo = randomValidCombination() else { return }
        currentTeamId = combo.team.id
        currentDecade = combo.decade
        selectedPlayer = nil
        phase = .drafting
    }

    func skipTeam() {
        guard !settings.hardMode, !skipState.team, let currentTeamId, let currentDecade else { return }
        guard let combo = randomValidCombination(lockedDecade: currentDecade, excludedTeamId: currentTeamId) else { return }
        skipState.team = true
        self.currentTeamId = combo.team.id
        self.currentDecade = combo.decade
        selectedPlayer = nil
    }

    func skipDecade() {
        guard !settings.hardMode, !skipState.decade, let currentTeamId, let currentDecade else { return }
        guard let combo = randomValidCombination(lockedTeamId: currentTeamId, excludedDecade: currentDecade) else { return }
        skipState.decade = true
        self.currentTeamId = combo.team.id
        self.currentDecade = combo.decade
        selectedPlayer = nil
    }

    func select(_ player: Player) {
        selectedPlayer = player
    }

    func placeSelected(at position: Position) {
        guard let selectedPlayer, selectedPlayer.canPlay(position), roster[position] == nil else { return }
        roster[position] = selectedPlayer
        self.selectedPlayer = nil
        currentTeamId = nil
        currentDecade = nil

        if roster.count == Position.allCases.count {
            phase = .complete
        } else {
            round += 1
            phase = .needsMatchup
        }
    }

    func removePlayer(at position: Position) {
        roster.removeValue(forKey: position)
        if phase == .complete {
            phase = .needsMatchup
            round = max(1, roster.count + 1)
        }
    }

    func swap(_ source: Position, _ destination: Position) {
        guard canMovePlayer(from: source, to: destination) else { return }
        let sourcePlayer = roster[source]
        let destinationPlayer = roster[destination]
        roster[source] = destinationPlayer
        roster[destination] = sourcePlayer
    }

    func validMoveDestinations(from source: Position) -> [Position] {
        Position.allCases.filter { canMovePlayer(from: source, to: $0) }
    }

    func canMovePlayer(from source: Position, to destination: Position) -> Bool {
        guard source != destination, let sourcePlayer = roster[source] else { return false }
        guard sourcePlayer.canPlay(destination) else { return false }
        guard roster[destination]?.canPlay(source) ?? true else { return false }
        return true
    }

    func availablePlayers(search: String, filter: PositionFilter, sort: PlayerSort) -> [Player] {
        let draftedNames = Set(roster.values.map(\.name))
        return currentPlayers
            .filter { !draftedNames.contains($0.name) }
            .filter { player in
                search.isEmpty || player.name.localizedCaseInsensitiveContains(search)
            }
            .filter { player in
                switch filter {
                case .all:
                    true
                case .guards:
                    player.positions.contains(.pg) || player.positions.contains(.sg)
                case .forwards:
                    player.positions.contains(.sf) || player.positions.contains(.pf)
                case .centers:
                    player.positions.contains(.c)
                }
            }
            .sorted { lhs, rhs in
                switch mode.hidesStats ? .alphabetical : sort {
                case .ppg:
                    compare(lhs, rhs, by: \.ppg)
                case .rpg:
                    compare(lhs, rhs, by: \.rpg)
                case .apg:
                    compare(lhs, rhs, by: \.apg)
                case .alphabetical:
                    lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
                }
            }
    }

    var shareText: String {
        let result = result
        let lineup = Position.allCases.map { position -> String in
            guard let player = roster[position] else { return "\(position.rawValue): --" }
            return "\(position.rawValue): \(player.name) (\(player.team) \(player.decade))"
        }.joined(separator: "\n")

        return """
        82-0 Storm: \(result.wins)-\(result.losses) in \(mode.rawValue)
        \(result.grade) \(result.label) · \(String(format: "%.1f", result.teamOvr)) pts

        \(lineup)

        #NBA #82and0 #Nostr
        """
    }

    func copyNostrNote() {
        UIPasteboard.general.string = shareText
    }

    private func randomValidCombination(
        lockedTeamId: Int? = nil,
        lockedDecade: String? = nil,
        excludedTeamId: Int? = nil,
        excludedDecade: String? = nil
    ) -> (team: Team, decade: String)? {
        let availableTeams = teams.filter { team in
            excludedTeamId == nil || team.id != excludedTeamId
        }
        let availableDecades = Decades.playable.filter { decade in
            excludedDecade == nil || decade != excludedDecade
        }

        if let lockedTeamId, let lockedDecade,
           let team = teams.first(where: { $0.id == lockedTeamId }),
           !team.players(in: lockedDecade).isEmpty {
            return (team, lockedDecade)
        }

        if let lockedTeamId, let team = teams.first(where: { $0.id == lockedTeamId }) {
            let decades = availableDecades.filter { !team.players(in: $0).isEmpty }
            return decades.randomElement(using: &random).map { (team, $0) }
        }

        if let lockedDecade {
            let teams = availableTeams.filter { !($0.players(in: lockedDecade).isEmpty) }
            return teams.randomElement(using: &random).map { ($0, lockedDecade) }
        }

        let combos = availableTeams.flatMap { team in
            availableDecades.compactMap { decade in
                team.players(in: decade).isEmpty ? nil : (team, decade)
            }
        }
        return combos.randomElement(using: &random)
    }

    private func compare(_ lhs: Player, _ rhs: Player, by keyPath: KeyPath<Player, Double?>) -> Bool {
        let left = lhs[keyPath: keyPath] ?? 0
        let right = rhs[keyPath: keyPath] ?? 0
        if left == right {
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
        return left > right
    }
}
