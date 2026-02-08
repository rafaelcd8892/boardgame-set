import SwiftUI
import SwiftData

struct SessionDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var session: GameSession

    @State private var showingAddPlayer = false
    @State private var showingTransfer = false
    @State private var playerToEdit: Player?
    @State private var playerToDelete: Player?

    private let quickAmounts = [1, 5, 10, 50, 100, 500]

    var body: some View {
        List {
            Section("Jugadores") {
                if session.players.isEmpty {
                    Text("Agrega jugadores para empezar.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(session.players) { p in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Circle()
                                    .fill(Color(hex: p.colorHex))
                                    .frame(width: 12, height: 12)
                                Text(p.name).font(.headline)
                                Spacer()
                                Text("$\(p.balance)")
                                    .font(.headline)
                                Button {
                                    playerToEdit = p
                                } label: {
                                    Image(systemName: "pencil.circle")
                                }
                                .buttonStyle(.borderless)
                            }

                            HStack {
                                ForEach(quickAmounts, id: \.self) { amt in
                                    Button("+\(amt)") { apply(p, delta: amt) }
                                        .buttonStyle(.bordered)
                                }
                            }
                            HStack {
                                ForEach(quickAmounts, id: \.self) { amt in
                                    Button("-\(amt)") { apply(p, delta: -amt) }
                                        .buttonStyle(.bordered)
                                }
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    .onDelete { offsets in
                        if let i = offsets.first {
                            playerToDelete = session.players[i]
                        }
                    }
                }
            }

            Section("Acciones") {
                Button {
                    showingTransfer = true
                } label: {
                    Label("Transferencia", systemImage: "arrow.left.arrow.right")
                }
                .disabled(session.players.count < 2)

                Button(role: .destructive) {
                    undoLastTransaction()
                } label: {
                    Label("Deshacer última transacción", systemImage: "arrow.uturn.backward")
                }
                .disabled(session.transactions.isEmpty)
            }

            Section("Historial") {
                if session.transactions.isEmpty {
                    Text("Sin transacciones todavía.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(session.transactions.sorted(by: { $0.date > $1.date })) { tx in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(txTitle(tx))
                            Text(tx.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle(session.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showingAddPlayer = true
                } label: {
                    Label("Agregar", systemImage: "person.badge.plus")
                }
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView(session: session)
        }
        .sheet(isPresented: $showingTransfer) {
            TransferView(session: session)
        }
        .sheet(item: $playerToEdit) { player in
            EditPlayerView(player: player)
        }
        .alert("Eliminar jugador", isPresented: Binding(
            get: { playerToDelete != nil },
            set: { if !$0 { playerToDelete = nil } }
        )) {
            Button("Cancelar", role: .cancel) { playerToDelete = nil }
            Button("Eliminar", role: .destructive) {
                if let p = playerToDelete {
                    session.players.removeAll { $0.id == p.id }
                    modelContext.delete(p)
                    playerToDelete = nil
                }
            }
        } message: {
            Text("¿Eliminar a \(playerToDelete?.name ?? "")? Esta acción no se puede deshacer.")
        }
    }

    private func apply(_ player: Player, delta: Int) {
        player.balance += delta

        let type: TxType = (delta >= 0) ? .credit : .debit
        let tx = Transaction(type: type,
                             amount: abs(delta),
                             fromName: (delta < 0) ? player.name : nil,
                             toName: (delta >= 0) ? player.name : nil,
                             note: nil)
        session.transactions.append(tx)
        modelContext.insert(tx)
    }

    private func undoLastTransaction() {
        let sorted = session.transactions.sorted(by: { $0.date > $1.date })
        guard let last = sorted.first else { return }

        switch last.type {
        case .credit:
            if let name = last.toName,
               let player = session.players.first(where: { $0.name == name }) {
                player.balance -= last.amount
            }
        case .debit:
            if let name = last.fromName,
               let player = session.players.first(where: { $0.name == name }) {
                player.balance += last.amount
            }
        case .transfer:
            if let fromName = last.fromName,
               let toName = last.toName,
               let from = session.players.first(where: { $0.name == fromName }),
               let to = session.players.first(where: { $0.name == toName }) {
                from.balance += last.amount
                to.balance -= last.amount
            }
        }

        session.transactions.removeAll { $0.id == last.id }
        modelContext.delete(last)
    }

    private func txTitle(_ tx: Transaction) -> String {
        switch tx.type {
        case .credit:
            return "+ $\(tx.amount) → \(tx.toName ?? "Jugador")"
        case .debit:
            return "- $\(tx.amount) ← \(tx.fromName ?? "Jugador")"
        case .transfer:
            return "$\(tx.amount): \(tx.fromName ?? "A") → \(tx.toName ?? "B")"
        }
    }
}

// Simple hex color helper
extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch cleaned.count {
        case 6: (a, r, g, b) = (255, (int >> 16) & 255, (int >> 8) & 255, int & 255)
        case 8: (a, r, g, b) = ((int >> 24) & 255, (int >> 16) & 255, (int >> 8) & 255, int & 255)
        default: (a, r, g, b) = (255, 200, 200, 200)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}
