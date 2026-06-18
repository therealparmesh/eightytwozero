import Foundation

enum Position: String, CaseIterable, Codable, Identifiable, Hashable {
    case pg = "PG"
    case sg = "SG"
    case sf = "SF"
    case pf = "PF"
    case c = "C"

    var id: String { rawValue }
}

enum PlayerSort: String, CaseIterable, Identifiable {
    case ppg = "PPG"
    case rpg = "RPG"
    case apg = "APG"
    case alphabetical = "A-Z"

    var id: String { rawValue }
}

enum PositionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case guards = "G"
    case forwards = "F"
    case centers = "C"

    var id: String { rawValue }
}

struct Player: Identifiable, Codable, Hashable {
    let id: String
    let team: String
    let name: String
    let positions: [Position]
    let ppg: Double?
    let rpg: Double?
    let apg: Double?
    let spg: Double?
    let bpg: Double?
    let decade: String

    var displayName: String {
        switch name {
        case "Wilt Chamberlain": "Wilt"
        case "Giannis Antetokounmpo": "Giannis"
        case "Shai Gilgeous-Alexander": "SGA"
        case "Kareem Abdul-Jabbar": "Kareem"
        default: name
        }
    }

    func canPlay(_ position: Position) -> Bool {
        positions.contains(position)
    }
}

struct Team: Identifiable, Hashable {
    let id: Int
    let abbreviation: String
    let decades: [String: [Player]]

    func players(in decade: String) -> [Player] {
        decades[Decades.normalize(decade)] ?? []
    }
}

enum Decades {
    static let playable = ["1960s", "1970s", "1980s", "1990s", "2000s", "2010s", "2020s"]

    static func normalize(_ value: String) -> String {
        switch value {
        case "60's": "1960s"
        case "70's": "1970s"
        case "80's": "1980s"
        case "90's": "1990s"
        case "00's": "2000s"
        case "10's": "2010s"
        case "20's": "2020s"
        default: value
        }
    }

    static func label(for decade: String) -> String {
        switch decade {
        case "1960s": "60's"
        case "1970s": "70's"
        case "1980s": "80's"
        case "1990s": "90's"
        case "2000s": "00's"
        case "2010s": "10's"
        case "2020s": "20's"
        default: decade
        }
    }
}

struct TeamResult: Equatable {
    let teamOvr: Double
    let wins: Int
    let losses: Int
    let grade: String
    let label: String
    let colorHex: String
}

struct WinGradeBand: Equatable {
    let minimumWins: Int
    let grade: String
    let label: String
    let colorHex: String
}
