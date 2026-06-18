import SwiftUI

struct RootView: View {
    @State private var session = GameSession()

    var body: some View {
        NavigationStack {
            ZStack {
                Storm.background.ignoresSafeArea()

                switch session.phase {
                case .loading:
                    ProgressView("Loading player data...")
                        .tint(Storm.lavender)
                        .foregroundStyle(Storm.text)
                        .accessibilityLabel("Loading player data")
                default:
                    if let error = session.errorMessage {
                        ErrorView(message: error) {
                            session.phase = .loading
                            session.errorMessage = nil
                            session.load()
                        }
                    } else {
                        GameShell(session: session)
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .tint(Storm.lavender)
        .task {
            if session.phase == .loading {
                session.load()
            }
        }
    }
}

private struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: StormLayout.sectionSpacing) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle)
                .foregroundStyle(Storm.orange)
                .accessibilityHidden(true)
            Text("Data failed to load")
                .font(.title2.bold())
                .foregroundStyle(Storm.text)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(Storm.muted)
            Button(action: retry) {
                Text("Retry")
                    .frame(maxWidth: .infinity)
            }
                .buttonStyle(StormFilledButtonStyle(tint: Storm.lavender))
                .accessibilityHint("Attempts to load player data again.")
        }
        .padding(16)
        .stormGlass()
        .padding(StormLayout.pageInset)
    }
}
