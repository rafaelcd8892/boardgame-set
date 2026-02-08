import SwiftUI

struct CoinView: View {
    @State private var last: String?
    @State private var history: [String] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Big centered result
                VStack(spacing: 16) {
                    if let last {
                        Text(last == "Cara" ? "🪙" : "⭐️")
                            .font(.system(size: 80))
                        Text(last)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                    } else {
                        Text("Toca Lanzar")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 220)

                // Flip button
                Button {
                    let result = Bool.random() ? "Cara" : "Sello"
                    last = result
                    history = Array(([result] + history).prefix(10))
                } label: {
                    Label("Lanzar", systemImage: "circle.lefthalf.filled")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                // History
                Form {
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
            }
            .navigationTitle("Moneda")
        }
    }
}
