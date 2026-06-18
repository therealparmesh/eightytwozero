import SwiftUI

struct GameShell: View {
    @Bindable var session: GameSession
    @State private var showHowTo = false
    @State private var showSettings = false

    var body: some View {
        VStack(spacing: 0) {
            if session.phase != .modeSelection {
                HeaderBar(
                    session: session,
                    showHowTo: { showHowTo = true },
                    showSettings: { showSettings = true }
                )
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }

            Group {
                switch session.phase {
                case .modeSelection:
                    ModeSelectionView(session: session)
                case .needsMatchup, .drafting:
                    DraftDashboardView(session: session)
                case .complete:
                    ResultView(session: session)
                case .loading:
                    EmptyView()
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .frame(maxWidth: 640, maxHeight: .infinity, alignment: .top)
            .padding(.horizontal, StormLayout.pageInset)
            .padding(.top, session.phase == .modeSelection ? 0 : StormLayout.sectionSpacing)
            .padding(.bottom, StormLayout.sectionSpacing)
        }
        .safeAreaPadding(.top, 4)
        .sheet(isPresented: $showHowTo) {
            HowToPlaySheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet(session: session)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
    }
}

private struct HeaderBar: View {
    let session: GameSession
    let showHowTo: () -> Void
    let showSettings: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        HStack(spacing: StormLayout.spacing) {
            Button {
                session.resetToModeSelection()
            } label: {
                HStack(spacing: 7) {
                    Image("BrandMark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    if !dynamicTypeSize.isAccessibilitySize {
                        Text("82-0")
                            .font(.system(.headline, design: .rounded, weight: .black))
                            .foregroundStyle(Storm.text)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("82-0 Storm")
            .accessibilityHint("Returns to mode selection.")

            Spacer(minLength: StormLayout.spacing)

            Text(dynamicTypeSize.isAccessibilitySize ? "\(session.round)/5" : "Round \(session.round)/5")
                .font(.caption.weight(.bold))
                .foregroundStyle(Storm.muted)
                .accessibilityLabel("Round \(session.round) of 5")

            Button(action: showHowTo) {
                Image(systemName: "questionmark")
            }
            .buttonStyle(StormIconButtonStyle())
            .accessibilityLabel("How to Play")
            .accessibilityHint("Opens drafting rules and scoring details.")

            Button(action: showSettings) {
                Image(systemName: "slider.horizontal.3")
            }
            .buttonStyle(StormIconButtonStyle())
            .accessibilityLabel("Settings")
            .accessibilityHint("Opens game settings.")
        }
        .frame(height: dynamicTypeSize.isAccessibilitySize ? 52 : 44)
        .padding(.horizontal, StormLayout.pageInset)
    }
}
