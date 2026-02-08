import SwiftUI
import SwiftData

struct EditPlayerView: View {
    @Environment(\.dismiss) private var dismiss

    @Bindable var player: Player

    @State private var name: String
    @State private var colorHex: String
    @State private var balance: Int

    init(player: Player) {
        self.player = player
        _name = State(initialValue: player.name)
        _colorHex = State(initialValue: player.colorHex)
        _balance = State(initialValue: player.balance)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Jugador") {
                    TextField("Nombre", text: $name)
                    Stepper("Saldo: $\(balance)", value: $balance, in: 0...100_000, step: 1)
                }

                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(playerColors, id: \.hex) { color in
                            Circle()
                                .fill(Color(hex: color.hex))
                                .frame(width: 36, height: 36)
                                .overlay(
                                    Circle().stroke(Color.primary, lineWidth: colorHex == color.hex ? 3 : 0)
                                )
                                .onTapGesture { colorHex = color.hex }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Editar jugador")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        player.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        player.colorHex = colorHex
                        player.balance = balance
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
