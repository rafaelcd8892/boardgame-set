import SwiftUI
import SwiftData

struct SessionsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \GameSession.createdAt, order: .reverse) private var sessions: [GameSession]

    @State private var showingNew = false
    @State private var newName = ""
    @State private var sessionToDelete: GameSession?

    var body: some View {
        NavigationStack {
            List {
                if sessions.isEmpty {
                    ContentUnavailableView("Sin partidas",
                                          systemImage: "tray",
                                          description: Text("Crea una sesión para empezar."))
                } else {
                    ForEach(sessions) { s in
                        NavigationLink {
                            SessionDetailView(session: s)
                        } label: {
                            VStack(alignment: .leading) {
                                Text(s.name).font(.headline)
                                Text(s.createdAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete { offsets in
                        if let i = offsets.first {
                            sessionToDelete = sessions[i]
                        }
                    }
                }
            }
            .navigationTitle("Partidas")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        newName = "Partida \(sessions.count + 1)"
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #elseif os(macOS)
                ToolbarItem(placement: .automatic) {
                    Button {
                        newName = "Partida \(sessions.count + 1)"
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        newName = "Partida \(sessions.count + 1)"
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #endif
            }
            .alert("Eliminar partida", isPresented: Binding(
                get: { sessionToDelete != nil },
                set: { if !$0 { sessionToDelete = nil } }
            )) {
                Button("Cancelar", role: .cancel) { sessionToDelete = nil }
                Button("Eliminar", role: .destructive) {
                    if let s = sessionToDelete {
                        modelContext.delete(s)
                        sessionToDelete = nil
                    }
                }
            } message: {
                Text("¿Eliminar \"\(sessionToDelete?.name ?? "")\"? Se perderán todos los jugadores y transacciones.")
            }
            .sheet(isPresented: $showingNew) {
                NavigationStack {
                    Form {
                        Section("Nombre") {
                            TextField("Ej: Monopoly noche", text: $newName)
                        }
                    }
                    .navigationTitle("Nueva partida")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancelar") { showingNew = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Crear") {
                                let s = GameSession(name: newName.trimmingCharacters(in: .whitespacesAndNewlines))
                                modelContext.insert(s)
                                showingNew = false
                            }
                            .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                }
            }
        }
    }

}

