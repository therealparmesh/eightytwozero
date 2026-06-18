import SwiftUI

struct TeamPalette {
    let background: Color
    let text: Color
    let accent: Color

    static func colors(for team: String) -> TeamPalette {
        let colors = raw[team] ?? ["#F59E0B", "#000000"]
        return TeamPalette(
            background: Color(hex: colors[0]),
            text: Color(hex: colors[1]),
            accent: Color(hex: colors.count > 2 ? colors[2] : colors[0])
        )
    }

    private static let raw: [String: [String]] = [
        "ATL": ["#E03A3E", "#FFFFFF"],
        "BOS": ["#007A33", "#FFFFFF", "#00A846"],
        "BKN": ["#000000", "#FFFFFF", "#777777"],
        "CHA": ["#00788C", "#FFFFFF", "#00788C", "#00ADCB"],
        "CHI": ["#CE1141", "#FFFFFF"],
        "CLE": ["#6F263D", "#FFB81C", "#6F263D", "#FFB81C"],
        "DAL": ["#002B5E", "#C4CED4", "#0053BC"],
        "DEN": ["#0E2240", "#FEC524", "#0E2240", "#FEC524"],
        "DET": ["#C8102E", "#FFFFFF", "#C8102E", "#F11438"],
        "GSW": ["#1D428A", "#FDB927", "#1D428A", "#FDB927"],
        "HOU": ["#CE1141", "#FFFFFF"],
        "IND": ["#041E42", "#FFC72C", "#041E42", "#FFC72C"],
        "LAC": ["#1D428A", "#FFFFFF", "#4169C8"],
        "LAL": ["#552583", "#FDB927", "#552583", "#FDB927"],
        "MEM": ["#5D76A9", "#FFFFFF", "#5D76A9", "#88B0FF"],
        "MIA": ["#000000", "#F9423A"],
        "MIL": ["#00471B", "#EEE1C6", "#00813A", "#EEE1C6"],
        "MIN": ["#0C2340", "#78BE20", "#78BE20"],
        "NOP": ["#0C2340", "#B4975A", "#0C2340", "#B4975A"],
        "NYK": ["#006BB6", "#F58426", "#006BB6", "#F58426"],
        "OKC": ["#002D62", "#EF3B24", "#EF3B24"],
        "ORL": ["#0077C0", "#C4CED4", "#0077C0", "#C4CED4"],
        "PHI": ["#006BB6", "#FFFFFF", "#006BB6", "#FFFFFF"],
        "PHX": ["#1D1160", "#E56020"],
        "POR": ["#000000", "#E03A3E"],
        "SAC": ["#5A2D81", "#FFFFFF", "#9B5DD5", "#AF68F1"],
        "SAS": ["#000000", "#C4CED4", "#000000", "#FFFFFF"],
        "TOR": ["#CE1141", "#FFFFFF"],
        "UTA": ["#002B5C", "#F9A01B", "#002B5C", "#F9A01B"],
        "WAS": ["#002B5C", "#FFFFFF", "#0053BC"]
    ]
}
