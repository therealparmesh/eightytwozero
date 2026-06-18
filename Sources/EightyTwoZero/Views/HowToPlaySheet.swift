import SwiftUI

struct HowToPlaySheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Storm.background.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: StormLayout.sectionSpacing) {
                    HStack {
                        Text("How to Play")
                            .font(.title.bold())
                            .foregroundStyle(Storm.text)
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(StormIconButtonStyle())
                        .accessibilityLabel("Close")
                        .accessibilityHint("Closes how to play.")
                    }

                    InstructionBlock(title: "The Draft", icon: "sparkles") {
                        Text("Each round, spin to get a random NBA team and decade. Select one player from that era, then place them into your starting five.")
                    }

                    InstructionBlock(title: "Lineup", icon: "figure.basketball") {
                        Text("Fill PG, SG, SF, PF, and C. A player can only be placed in a listed eligible position. Filled slots can be removed or moved from the slot menu.")
                    }

                    InstructionBlock(title: "Scoring", icon: "chart.bar.xaxis") {
                        Text("The projected record uses the recovered 82-0 formula for PPG, RPG, APG, SPG, and BPG. Older-era missing defensive stats are handled the same way as the source game.")
                    }

                    InstructionBlock(title: "Modes", icon: "switch.2") {
                        Text("Classic shows stats. HoopIQ hides stats so you draft from memory.")
                    }

                    InstructionBlock(title: "Skips", icon: "arrow.triangle.2.circlepath") {
                        Text("You get one team skip and one decade skip. Hard Mode disables both.")
                    }
                }
                .padding(StormLayout.pageInset)
            }
        }
    }
}

private struct InstructionBlock<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundStyle(Storm.orange)
                .frame(width: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(Storm.text)
                content
                    .font(.subheadline)
                    .foregroundStyle(Storm.muted)
            }
        }
        .padding(12)
        .stormSurface()
        .accessibilityElement(children: .combine)
    }
}
