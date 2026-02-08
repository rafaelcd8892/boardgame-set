import SwiftUI

struct DiceView: View {
    @State private var sides = 6
    @State private var count = 2
    @State private var currentResults: [Int] = []
    @State private var history: [[Int]] = []

    private let sideOptions = [4, 6, 8, 10, 12, 20, 100]
    private let countOptions = [1, 2, 3, 4, 5, 6]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Big centered results
                VStack(spacing: 16) {
                    if currentResults.isEmpty {
                        Text("Toca Lanzar")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    } else {
                        HStack(spacing: 16) {
                            ForEach(currentResults.indices, id: \.self) { i in
                                Text("\(currentResults[i])")
                                    .font(.system(size: 48, weight: .bold, design: .rounded))
                                    .frame(minWidth: 60, minHeight: 60)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.ultraThinMaterial)
                                    )
                            }
                        }

                        if currentResults.count > 1 {
                            Text("Total: \(currentResults.reduce(0, +))")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 200)

                // Roll button
                Button {
                    currentResults = (0..<count).map { _ in Int.random(in: 1...sides) }
                    history = Array(([currentResults] + history).prefix(10))
                } label: {
                    Label("Lanzar", systemImage: "die.face.5")
                        .font(.title3.bold())
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal)

                // Config & history
                Form {
                    Section("Config") {
                        Picker("Caras", selection: $sides) {
                            ForEach(sideOptions, id: \.self) { n in
                                Text("d\(n)").tag(n)
                            }
                        }
                        HStack {
                            Text("Dados")
                            Spacer()
                            ForEach(countOptions, id: \.self) { n in
                                Button("\(n)") { count = n }
                                    .buttonStyle(.bordered)
                                    .tint(count == n ? .accentColor : .secondary)
                            }
                        }
                    }

                    Section("Historial") {
                        if history.isEmpty {
                            Text("Nada todavía.")
                                .foregroundStyle(.secondary)
                        } else {
                            ForEach(history.indices, id: \.self) { i in
                                let roll = history[i]
                                HStack {
                                    Text(roll.map(String.init).joined(separator: ", "))
                                    if roll.count > 1 {
                                        Spacer()
                                        Text("= \(roll.reduce(0, +))")
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Dados")
        }
    }
}
