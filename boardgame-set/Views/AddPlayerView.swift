import SwiftUI
import SwiftData

let playerColors: [(name: String, hex: String)] = [
    ("Azul", "3B82F6"),
    ("Rojo", "EF4444"),
    ("Verde", "22C55E"),
    ("Amarillo", "EAB308"),
    ("Morado", "A855F7"),
    ("Naranja", "F97316"),
    ("Rosa", "EC4899"),
    ("Cyan", "06B6D4"),
]

struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Bindable var session: GameSession

    @State private var name = ""
    @State private var initialBalance = 1500
    @State private var colorHex = "3B82F6"

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isDuplicateName: Bool {
        !trimmedName.isEmpty &&
        session.players.contains(where: { $0.name.lowercased() == trimmedName.lowercased() })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Jugador") {
                    TextField("Nombre", text: $name)
                    if isDuplicateName {
                        Text("Ya existe un jugador con ese nombre.")
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                    Stepper("Saldo inicial: $\(initialBalance)", value: $initialBalance, in: 0...100_000, step: 1)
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
            .navigationTitle("Agregar jugador")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        let p = Player(name: trimmedName, colorHex: colorHex, balance: initialBalance)
                        session.players.append(p)
                        modelContext.insert(p)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty || isDuplicateName)
                }
            }
        }
    }
}

