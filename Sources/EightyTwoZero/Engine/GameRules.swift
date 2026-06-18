import Foundation

enum GameRules {
    static let teamGrades: [WinGradeBand] = [
        .init(minimumWins: 80, grade: "S", label: "PERFECT", colorHex: "#BB9AF7"),
        .init(minimumWins: 72, grade: "A+", label: "HISTORIC", colorHex: "#9ECE6A"),
        .init(minimumWins: 62, grade: "A", label: "DYNASTY", colorHex: "#9ECE6A"),
        .init(minimumWins: 57, grade: "B", label: "CONTENDER", colorHex: "#E0AF68"),
        .init(minimumWins: 50, grade: "C", label: "PLAYOFF", colorHex: "#FF9E64"),
        .init(minimumWins: 40, grade: "D", label: "LOTTERY", colorHex: "#9AA5CE"),
        .init(minimumWins: 0, grade: "F", label: "TANKING", colorHex: "#F7768E")
    ]

    private static let ppgWeight = 0.46
    private static let rpgWeight = 0.25
    private static let apgWeight = 0.18
    private static let spgWeight = 0.07
    private static let bpgWeight = 0.04
    private static let maxPpg = 133.4
    private static let maxRpg = 39.7
    private static let maxApg = 29.3
    private static let maxSpg = 6.1
    private static let maxBpg = 3.2

    private static let hoopIQEraBenchmarks: [String: StatLine] = [
        "1960s": .init(ppg: 30, rpg: 18, apg: 8, spg: 1.8, bpg: 1.8),
        "1970s": .init(ppg: 28, rpg: 13, apg: 9, spg: 2, bpg: 2),
        "1980s": .init(ppg: 28, rpg: 11, apg: 11, spg: 2.2, bpg: 2),
        "1990s": .init(ppg: 27, rpg: 11, apg: 9, spg: 2, bpg: 2),
        "2000s": .init(ppg: 27, rpg: 11, apg: 9, spg: 2, bpg: 2),
        "2010s": .init(ppg: 28, rpg: 11, apg: 9, spg: 1.8, bpg: 1.8),
        "2020s": .init(ppg: 28, rpg: 11, apg: 9, spg: 1.8, bpg: 1.8)
    ]

    private static let hoopIQPositionWeights: [Position: StatLine] = [
        .pg: .init(ppg: 0.4, rpg: 0.1, apg: 0.35, spg: 0.1, bpg: 0.05),
        .sg: .init(ppg: 0.45, rpg: 0.1, apg: 0.2, spg: 0.2, bpg: 0.05),
        .sf: .init(ppg: 0.45, rpg: 0.15, apg: 0.2, spg: 0.15, bpg: 0.05),
        .pf: .init(ppg: 0.4, rpg: 0.3, apg: 0.1, spg: 0.1, bpg: 0.1),
        .c: .init(ppg: 0.4, rpg: 0.35, apg: 0.1, spg: 0.05, bpg: 0.1)
    ]

    private static let hoopIQBonusPlayers: Set<String> = [
        "larry bird",
        "tim duncan",
        "kevin durant",
        "magic johnson",
        "shaquille o'neal",
        "hakeem olajuwon",
        "bill russell",
        "kobe bryant",
        "oscar robertson",
        "karl malone",
        "kevin garnett",
        "isiah thomas",
        "tony parker",
        "manu ginobili",
        "draymond green",
        "scottie pippen",
        "dennis rodman",
        "stephen curry",
        "nikola jokic",
        "dirk nowitzki"
    ]

    static func calculateTeamResult(_ players: [Player], mode: GameMode = .classic) -> TeamResult {
        switch mode {
        case .classic:
            calculateClassicTeamResult(players)
        case .hoopIQ:
            calculateHoopIQTeamResult(players)
        }
    }

    private static func calculateClassicTeamResult(_ players: [Player]) -> TeamResult {
        guard !players.isEmpty else {
            return .init(teamOvr: 0, wins: 0, losses: 82, grade: "F", label: "TANKING", colorHex: "#F7768E")
        }

        let adjusted = adjustSpgBpg(players)
        let ppg = players.reduce(0) { $0 + ($1.ppg ?? 0) }
        let rpg = players.reduce(0) { $0 + ($1.rpg ?? 0) }
        let apg = players.reduce(0) { $0 + ($1.apg ?? 0) }

        let teamOvr = round1(100 * (
            ppg / maxPpg * ppgWeight +
            rpg / maxRpg * rpgWeight +
            apg / maxApg * apgWeight +
            adjusted.spg / maxSpg * spgWeight +
            adjusted.bpg / maxBpg * bpgWeight
        ))
        let wins = projectedWins(teamOvr)
        let band = getTeamGrade(fromWins: wins)
        return .init(teamOvr: teamOvr, wins: wins, losses: 82 - wins, grade: band.grade, label: band.label, colorHex: band.colorHex)
    }

    private static func calculateHoopIQTeamResult(_ players: [Player]) -> TeamResult {
        guard !players.isEmpty else {
            return .init(teamOvr: 0, wins: 0, losses: 82, grade: "F", label: "TANKING", colorHex: "#F7768E")
        }

        let ratings = players.map(hoopIQPlayerRating)
        let product = ratings.reduce(1, *)
        let teamOvr = round1(1.1 * pow(product, 1 / Double(ratings.count)))
        let wins = Int((82 * pow(min(teamOvr / 110, 1), 2.2)).rounded())
        let band = getTeamGrade(fromWins: wins)
        return .init(teamOvr: teamOvr, wins: wins, losses: 82 - wins, grade: band.grade, label: band.label, colorHex: band.colorHex)
    }

    static func projectedWins(_ teamOvr: Double) -> Int {
        Int((82 * pow(min(teamOvr / 110, 1), 1.15)).rounded())
    }

    static func getTeamGrade(fromWins wins: Int) -> WinGradeBand {
        teamGrades.first { wins >= $0.minimumWins } ?? teamGrades[teamGrades.count - 1]
    }

    static func adjustSpgBpg(_ players: [Player]) -> (spg: Double, bpg: Double) {
        let steals = players.compactMap(\.spg).filter { $0 > 0 }
        let blocks = players.compactMap(\.bpg).filter { $0 > 0 }
        let adjustedSpg = steals.reduce(0, +) * (steals.isEmpty ? 1 : 5 / Double(steals.count))
        let adjustedBpg = blocks.reduce(0, +) * (blocks.isEmpty ? 1 : 5 / Double(blocks.count))
        return (adjustedSpg, adjustedBpg)
    }

    private static func round1(_ value: Double) -> Double {
        (value * 10).rounded() / 10
    }

    private static func hoopIQPlayerRating(_ player: Player) -> Double {
        let benchmark = hoopIQEraBenchmarks[player.decade] ?? hoopIQEraBenchmarks["2020s"]!
        let primaryPosition = player.positions.first ?? .sf
        var weights = hoopIQPositionWeights[primaryPosition] ?? hoopIQPositionWeights[.sf]!
        let missingDefense = [
            player.spg == nil ? StatKey.spg : nil,
            player.bpg == nil ? StatKey.bpg : nil
        ].compactMap { $0 }

        if !missingDefense.isEmpty {
            let denominator = StatKey.allCases
                .filter { !missingDefense.contains($0) }
                .reduce(0) { $0 + weights.value(for: $1) }
            let scale = denominator > 0 ? 1 / denominator : 1
            weights.ppg *= scale
            weights.rpg *= scale
            weights.apg *= scale
            for key in missingDefense {
                weights.setValue(0, for: key)
            }
        }

        let exponent = 1.25
        let weightedScore = StatKey.allCases.reduce(0) { score, key in
            guard let value = player.value(for: key) else { return score }
            var ratio = value / benchmark.value(for: key)
            if ratio > 1 {
                ratio = pow(ratio, exponent)
            }
            return score + weights.value(for: key) * ratio
        }

        let baseRating = 60 + 40 * weightedScore
        let positionBonus = Double(max(player.positions.count - 1, 0)) * 3
        let playerBonus = hoopIQBonusPlayers.contains(player.name.lowercased()) ? 2.5 : 0
        return min(100, round1(baseRating + positionBonus + playerBonus))
    }
}

private enum StatKey: CaseIterable {
    case ppg
    case rpg
    case apg
    case spg
    case bpg
}

private struct StatLine {
    var ppg: Double
    var rpg: Double
    var apg: Double
    var spg: Double
    var bpg: Double

    func value(for key: StatKey) -> Double {
        switch key {
        case .ppg: ppg
        case .rpg: rpg
        case .apg: apg
        case .spg: spg
        case .bpg: bpg
        }
    }

    mutating func setValue(_ value: Double, for key: StatKey) {
        switch key {
        case .ppg:
            ppg = value
        case .rpg:
            rpg = value
        case .apg:
            apg = value
        case .spg:
            spg = value
        case .bpg:
            bpg = value
        }
    }
}

private extension Player {
    func value(for key: StatKey) -> Double? {
        switch key {
        case .ppg: ppg
        case .rpg: rpg
        case .apg: apg
        case .spg: spg
        case .bpg: bpg
        }
    }
}
