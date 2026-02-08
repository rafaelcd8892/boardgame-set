import SwiftUI

struct DiceView: View {
    @State private var sides = 6
    @State private var count = 1
    @State private var lastResults: [Int] = []

    private let options = [4,6,8,10,12,20,100]

    var body: some View {
        NavigationStack {
            Form {
                Section("Config") {
                    Picker("Caras", selection: $sides) {
                        ForEach(options, id: \.self) { n in
                            Text("d\(n)").tag(n)
                        }
                    }
                    Stepper("Cantidad: \(count)", value: $count, in: 1...10)
                }

                Section {
                    Button("Roll") {
                        let results = (0..<count).map { _ in Int.random(in: 1...sides) }
                        lastResults = Array((results + lastResults).prefix(10))
                    }
                    .buttonStyle(.borderedProminent)

                    if !lastResults.isEmpty {
                        Text("Últimos: " + lastResults.map(String.init).joined(separator: ", "))
                            .font(.callout)
                    }
                }
            }
            .navigationTitle("Dados")
        }
    }
}