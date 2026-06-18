import CryptoKit
import XCTest
@testable import EightyTwoZero

final class EightyTwoZeroTests: XCTestCase {
    private let expectedDatasetSHA256 = "1ead2a0a5423c80ebd0abfc03d7c64b2858ef2ca844c2d158ec8b56d68ad8e39"

    func testDatasetSourceAndTransformStayStable() throws {
        let data = try loadRawPlayerData()
        let hash = SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
        XCTAssertEqual(hash, expectedDatasetSHA256)

        let teams = PlayerStore.transform(try loadRawPlayers())
        XCTAssertEqual(teams.count, 30)
        XCTAssertEqual(teams.first?.abbreviation, "ATL")
        XCTAssertEqual(teams.first?.players(in: "1960s").count, 45)
        XCTAssertEqual(teams.first?.players(in: "50's").count, 0)
    }

    func testRecordAlgorithmMatchesVerifiedSiteModes() throws {
        let lineup = try verifiedLineup()

        let classic = GameRules.calculateTeamResult(lineup)
        XCTAssertEqual(classic.teamOvr, 107.4, accuracy: 0.0001)
        XCTAssertEqual(classic.wins, 80)
        XCTAssertEqual(classic.losses, 2)
        XCTAssertEqual(classic.grade, "S")
        XCTAssertEqual(classic.label, "PERFECT")

        let hoopIQ = GameRules.calculateTeamResult(lineup, mode: .hoopIQ)
        XCTAssertEqual(hoopIQ.teamOvr, 110, accuracy: 0.0001)
        XCTAssertEqual(hoopIQ.wins, 82)
        XCTAssertEqual(hoopIQ.losses, 0)
        XCTAssertEqual(hoopIQ.grade, "S")
        XCTAssertEqual(hoopIQ.label, "PERFECT")

        let empty = GameRules.calculateTeamResult([])
        XCTAssertEqual(empty.wins, 0)
        XCTAssertEqual(empty.losses, 82)
        XCTAssertEqual(empty.grade, "F")
        XCTAssertEqual(empty.label, "TANKING")
    }

    @MainActor
    func testDraftPlacementAndMoveEligibilityProtectRoster() throws {
        let session = try configuredSession(team: "MIL", decade: "1960s")
        let center = try XCTUnwrap(session.currentPlayers.first { $0.name == "Wayne Embry" })

        session.select(center)
        session.placeSelected(at: .pg)
        XCTAssertTrue(session.roster.isEmpty)
        XCTAssertEqual(session.phase, .drafting)

        session.placeSelected(at: .c)
        XCTAssertEqual(session.roster[.c], center)
        XCTAssertEqual(session.round, 2)
        XCTAssertEqual(session.phase, .needsMatchup)
        XCTAssertNil(session.selectedPlayer)

        let players = try allPlayersById()
        let magic = try XCTUnwrap(players["magic_johnson_lal_1980s"])
        let duncan = try XCTUnwrap(players["tim_duncan_sas_2000s"])
        session.roster = [.pg: magic, .pf: duncan]

        XCTAssertEqual(session.validMoveDestinations(from: .pg), [.sg])
        XCTAssertFalse(session.canMovePlayer(from: .pg, to: .pf))

        session.swap(.pg, .pf)
        XCTAssertEqual(session.roster[.pg], magic)
        XCTAssertEqual(session.roster[.pf], duncan)

        session.swap(.pg, .sg)
        XCTAssertNil(session.roster[.pg])
        XCTAssertEqual(session.roster[.sg], magic)
        XCTAssertEqual(session.roster[.pf], duncan)
    }

    @MainActor
    func testSkipsRespectLimitsAndLockedSlots() throws {
        let session = try configuredSession(team: "ATL", decade: "1960s")
        let originalTeamId = try XCTUnwrap(session.currentTeamId)

        session.settings.hardMode = true
        session.skipTeam()
        XCTAssertEqual(session.currentTeamId, originalTeamId)
        XCTAssertFalse(session.skipState.team)

        session.settings.hardMode = false
        session.skipTeam()
        let skippedTeamId = try XCTUnwrap(session.currentTeamId)
        XCTAssertNotEqual(skippedTeamId, originalTeamId)
        XCTAssertEqual(session.currentDecade, "1960s")
        XCTAssertTrue(session.skipState.team)

        session.skipTeam()
        XCTAssertEqual(session.currentTeamId, skippedTeamId)

        session.skipDecade()
        XCTAssertEqual(session.currentTeamId, skippedTeamId)
        XCTAssertNotEqual(session.currentDecade, "1960s")
        XCTAssertTrue(session.skipState.decade)
    }

    @MainActor
    func testShareTextIsNostrReady() throws {
        let session = GameSession()
        session.mode = .hoopIQ
        let players = try allPlayersById()
        session.roster = [
            .pg: try XCTUnwrap(players["magic_johnson_lal_1980s"]),
            .sg: try XCTUnwrap(players["michael_jordan_chi_1990s"]),
            .sf: try XCTUnwrap(players["lebron_james_cle_2010s"]),
            .pf: try XCTUnwrap(players["tim_duncan_sas_2000s"]),
            .c: try XCTUnwrap(players["shaquille_oneal_lal_2000s"])
        ]

        XCTAssertTrue(session.shareText.contains("HoopIQ"))
        XCTAssertTrue(session.shareText.contains("#Nostr"))
        XCTAssertTrue(session.shareText.contains("PG: Magic Johnson"))
    }

    private func loadRawPlayers() throws -> [RawPlayer] {
        try JSONDecoder().decode([RawPlayer].self, from: loadRawPlayerData())
    }

    private func loadRawPlayerData() throws -> Data {
        let bundle = Bundle(for: Self.self)
        let url = try XCTUnwrap(bundle.url(forResource: "players_flat", withExtension: "json"))
        return try Data(contentsOf: url)
    }

    private func allPlayersById() throws -> [String: Player] {
        let teams = PlayerStore.transform(try loadRawPlayers())
        let players = teams.flatMap { $0.decades.values.flatMap { $0 } }
        return Dictionary(uniqueKeysWithValues: players.map { ($0.id, $0) })
    }

    private func verifiedLineup() throws -> [Player] {
        let players = try allPlayersById()
        return [
            try XCTUnwrap(players["magic_johnson_lal_1980s"]),
            try XCTUnwrap(players["michael_jordan_chi_1990s"]),
            try XCTUnwrap(players["lebron_james_cle_2010s"]),
            try XCTUnwrap(players["tim_duncan_sas_2000s"]),
            try XCTUnwrap(players["shaquille_oneal_lal_2000s"])
        ]
    }

    @MainActor
    private func configuredSession(team abbreviation: String, decade: String) throws -> GameSession {
        let teams = PlayerStore.transform(try loadRawPlayers())
        let team = try XCTUnwrap(teams.first { $0.abbreviation == abbreviation })
        let session = GameSession()
        session.teams = teams
        session.currentTeamId = team.id
        session.currentDecade = decade
        session.phase = .drafting
        return session
    }
}
