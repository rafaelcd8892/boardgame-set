import SwiftUI

struct CoinView: View {
    @State private var last: String = "—"
    @State private var history: [String] = []

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button("Lanzar moneda") {
                        let result = Bool.random() ? "Cara" : "Sello"
                        last = result
                        history = Array(([result] + history).prefix(10))
                    }
                    .buttonStyle(.borderedProminent)

                    Text("Resultado: \(last)")
                        .font(.title3)
                }

                Section("Historial") {
                    if history.isEmpty {
                        Text("Nada todavía.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(history.indices, id: \.self) { i in
                            Text(history[i])
                        }
                    }
                }
            }
            .navigationTitle("Moneda")
        }
    }
}