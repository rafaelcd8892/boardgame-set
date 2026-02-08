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
                        NavigationLink {
                            PlayerHistoryView(player: p, session: session)
                        } label: {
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
                                            .disabled(p.balance < amt)
                                    }
                                }
                            }
                            .padding(.vertical, 6)
                        }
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
                    ForEach(session.transactions.sorted(by: { $0.order > $1.order })) { tx in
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
        guard player.balance + delta >= 0 else { return }
        player.balance += delta

        let type: TxType = (delta >= 0) ? .credit : .debit
        session.transactionCount += 1
        let tx = Transaction(type: type,
                             amount: abs(delta),
                             order: session.transactionCount,
                             from: (delta < 0) ? player : nil,
                             to: (delta >= 0) ? player : nil)
        session.transactions.append(tx)
        modelContext.insert(tx)
    }

    private func undoLastTransaction() {
        let sorted = session.transactions.sorted(by: { $0.order > $1.order })
        guard let last = sorted.first else { return }

        switch last.type {
        case .credit:
            let player = last.toPlayer
                ?? session.players.first(where: { $0.name == last.toName })
            guard (player?.balance ?? 0) >= last.amount else { return }
            player?.balance -= last.amount
        case .debit:
            let player = last.fromPlayer
                ?? session.players.first(where: { $0.name == last.fromName })
            player?.balance += last.amount
        case .transfer:
            let from = last.fromPlayer
                ?? session.players.first(where: { $0.name == last.fromName })
            let to = last.toPlayer
                ?? session.players.first(where: { $0.name == last.toName })
            guard (to?.balance ?? 0) >= last.amount else { return }
            from?.balance += last.amount
            to?.balance -= last.amount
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

// MARK: - Per-player transaction history

struct PlayerHistoryView: View {
    let player: Player
    let session: GameSession

    private var playerTransactions: [Transaction] {
        session.transactions
            .filter { tx in
                tx.fromPlayer?.id == player.id ||
                tx.toPlayer?.id == player.id ||
                tx.fromName == player.name ||
                tx.toName == player.name
            }
            .sorted { $0.order > $1.order }
    }

    var body: some View {
        List {
            if playerTransactions.isEmpty {
                Text("Sin transacciones para este jugador.")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(playerTransactions) { tx in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(txTitle(tx))
                        Text(tx.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .navigationTitle(player.name)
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
