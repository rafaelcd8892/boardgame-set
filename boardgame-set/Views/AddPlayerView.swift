import SwiftUI
import SwiftData

struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var session: GameSession

    @State private var name = ""
    @State private var initialBalance = 1500
    @State private var colorHex = "3B82F6" // blue-ish

    var body: some View {
        NavigationStack {
            Form {
                Section("Jugador") {
                    TextField("Nombre", text: $name)
                    Stepper("Saldo inicial: $\(initialBalance)", value: $initialBalance, in: 0...100_000, step: 50)
                }

                Section("Color (hex)") {
                    TextField("Ej: FF0000", text: $colorHex)
                        .autocorrectionDisabled()
                    #if os(iOS)
                        .keyboardType(.asciiCapable)
                        .textInputAutocapitalization(.characters)
                    #endif
                        .onChange(of: colorHex) { _, newValue in
                            // Keep only 0-9, A-F, a-f and uppercase the value
                            let filtered = newValue.filter { ch in
                                ("0"..."9").contains(String(ch)) || ("A"..."F").contains(String(ch.uppercased()))
                            }
                            let upper = filtered.uppercased()
                            if upper != colorHex {
                                colorHex = upper
                            }
                        }
                    HStack {
                        Text("Preview")
                        Spacer()
                        Circle().fill(Color(hex: colorHex)).frame(width: 20, height: 20)
                    }
                }
            }
            .navigationTitle("Agregar jugador")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        let p = Player(name: n, colorHex: colorHex, balance: initialBalance)
                        session.players.append(p)
                        modelContext.insert(p)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

