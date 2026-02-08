import SwiftUI
import SwiftData

@main
struct BoardBankApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabsView()
        }
        .modelContainer(for: [GameSession.self, Player.self, Transaction.self])
    }
}

struct RootTabsView: View {
    var body: some View {
        TabView {
            SessionsListView()
                .tabItem { Label("Banco", systemImage: "banknote") }

            DiceView()
                .tabItem { Label("Dados", systemImage: "die.face.5") }

            CoinView()
                .tabItem { Label("Moneda", systemImage: "circle.lefthalf.filled") }
        }
    }
}