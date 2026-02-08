import SwiftUI
import SwiftData

struct TransferView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var session: GameSession

    @State private var fromIdx = 0
    @State private var toIdx = 1
    @State private var amount = 100

    var body: some View {
        NavigationStack {
            Form {
                Section("De / Para") {
                    Picker("De", selection: $fromIdx) {
                        ForEach(session.players.indices, id: \.self) { i in
                            Text(session.players[i].name).tag(i)
                        }
                    }
                    Picker("Para", selection: $toIdx) {
                        ForEach(session.players.indices, id: \.self) { i in
                            Text(session.players[i].name).tag(i)
                        }
                    }
                    if fromIdx == toIdx {
                        Text("De y Para no pueden ser el mismo jugador.")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }

                Section("Monto") {
                    Stepper("$\(amount)", value: $amount, in: 1...100_000, step: 10)
                }
            }
            .navigationTitle("Transferencia")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirmar") {
                        let from = session.players[fromIdx]
                        let to = session.players[toIdx]
                        from.balance -= amount
                        to.balance += amount

                        let tx = Transaction(type: .transfer,
                                             amount: amount,
                                             fromName: from.name,
                                             toName: to.name)
                        session.transactions.append(tx)
                        modelContext.insert(tx)

                        dismiss()
                    }
                    .disabled(session.players.count < 2 || fromIdx == toIdx)
                }
            }
        }
        .onAppear {
            // asegurar indices válidos
            if session.players.count >= 2 {
                fromIdx = 0
                toIdx = 1
            }
        }
    }
}