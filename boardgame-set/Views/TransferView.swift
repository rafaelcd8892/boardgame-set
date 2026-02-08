import SwiftUI
import SwiftData

struct TransferView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var session: GameSession

    // Use optional PersistentIdentifier for stable identity in pickers
    @State private var fromID: PersistentIdentifier? = nil
    @State private var toID: PersistentIdentifier? = nil
    @State private var amount: Int = 100

    private var fromPlayer: Player? {
        guard let fromID else { return nil }
        return session.players.first(where: { $0.id == fromID })
    }

    private var toPlayer: Player? {
        guard let toID else { return nil }
        return session.players.first(where: { $0.id == toID })
    }

    private var selectionInvalid: Bool {
        fromID == nil || toID == nil || fromID == toID
    }

    private var insufficientFunds: Bool {
        guard let from = fromPlayer else { return false }
        return from.balance < amount
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("De / Para") {
                    Picker(selection: $fromID) {
                        ForEach(session.players, id: \.id) { (p: Player) in
                            Text(p.name).tag(Optional<PersistentIdentifier>(p.id))
                        }
                    } label: {
                        Text("De")
                    }
                    Picker(selection: $toID) {
                        ForEach(session.players, id: \.id) { (p: Player) in
                            Text(p.name).tag(Optional<PersistentIdentifier>(p.id))
                        }
                    } label: {
                        Text("Para")
                    }
                    if fromID == toID, fromID != nil {
                        Text("De y Para no pueden ser el mismo jugador.")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                    if insufficientFunds {
                        Text("Saldo insuficiente.")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }

                Section("Monto: $\(amount)") {
                    let quickAmounts = [1, 5, 10, 20, 50, 100, 500]
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                        ForEach(quickAmounts, id: \.self) { amt in
                            Button("$\(amt)") { amount = amt }
                                .buttonStyle(.bordered)
                                .tint(amount == amt ? .accentColor : .secondary)
                        }
                    }
                    Stepper("Ajustar: $\(amount)", value: $amount, in: 1...100_000, step: 1)
                }
            }
            .navigationTitle("Transferencia")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirmar") {
                        guard let from = fromPlayer, let to = toPlayer else { return }
                        let transferAmount = amount
                        from.balance -= transferAmount
                        to.balance += transferAmount

                        session.transactionCount += 1
                        let tx = Transaction(type: .transfer,
                                             amount: transferAmount,
                                             order: session.transactionCount,
                                             from: from,
                                             to: to)
                        session.transactions.append(tx)
                        modelContext.insert(tx)

                        dismiss()
                    }
                    .disabled(session.players.count < 2 || selectionInvalid || insufficientFunds)
                }
            }
        }
        .onAppear {
            if session.players.count >= 2 {
                fromID = session.players[0].id
                toID = session.players[1].id
            } else {
                fromID = nil
                toID = nil
            }
        }
    }
}
