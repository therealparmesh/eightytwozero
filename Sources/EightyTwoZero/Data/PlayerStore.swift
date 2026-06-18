import Foundation

struct RawPlayer: Decodable {
    let team: String?
    let player: String
    let pos: String?
    let ppg: Double?
    let rpg: Double?
    let apg: Double?
    let spg: Double?
    let bpg: Double?
    let positions: [String]?
    let id: String
    let era: String?
}

enum PlayerStoreError: LocalizedError {
    case missingResource

    var errorDescription: String? {
        switch self {
        case .missingResource:
            "players_flat.json is missing from the app bundle."
        }
    }
}

struct PlayerStore {
    var bundle: Bundle = .main

    func loadTeams() throws -> [Team] {
        guard let url = bundle.url(forResource: "players_flat", withExtension: "json") else {
            throw PlayerStoreError.missingResource
        }
        let rawPlayers = try JSONDecoder().decode([RawPlayer].self, from: Data(contentsOf: url))
        return Self.transform(rawPlayers)
    }

    static func transform(_ rawPlayers: [RawPlayer]) -> [Team] {
        var teamOrder: [String] = []
        var grouped: [String: [String: [RawPlayer]]] = [:]

        for raw in rawPlayers {
            guard let team = raw.team, let era = raw.era else { continue }
            if grouped[team] == nil {
                teamOrder.append(team)
                grouped[team] = [:]
            }
            grouped[team, default: [:]][era, default: []].append(raw)
        }

        return teamOrder.enumerated().compactMap { index, abbreviation in
            guard let eras = grouped[abbreviation] else { return nil }
            var decades: [String: [Player]] = [:]

            for decade in Decades.playable {
                let players = eras[decade, default: []]
                    .map { raw in player(from: raw, team: abbreviation, decade: decade) }
                    .filter { player in
                        [player.ppg, player.rpg, player.apg, player.spg, player.bpg]
                            .allSatisfy { value in !(value?.isNaN ?? false) }
                    }
                if !players.isEmpty {
                    decades[decade] = players
                }
            }

            return decades.isEmpty ? nil : Team(id: index, abbreviation: abbreviation, decades: decades)
        }
    }

    private static func player(from raw: RawPlayer, team: String, decade: String) -> Player {
        let rawPositions: [String]
        if let positions = raw.positions {
            rawPositions = positions.filter { $0 != "nan" }
        } else if let pos = raw.pos, pos != "nan" {
            rawPositions = [pos]
        } else {
            rawPositions = []
        }

        let positions = rawPositions.compactMap(Position.init(rawValue:))

        return Player(
            id: raw.id,
            team: team,
            name: raw.player,
            positions: positions,
            ppg: raw.ppg,
            rpg: raw.rpg,
            apg: raw.apg,
            spg: raw.spg,
            bpg: raw.bpg,
            decade: decade
        )
    }
}
