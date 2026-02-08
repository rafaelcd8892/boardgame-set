import Foundation
import SwiftData

enum TxType: String, Codable {
    case credit, debit, transfer
}

@Model
final class GameSession {
    var name: String
    var createdAt: Date
    var transactionCount: Int = 0
    @Relationship(deleteRule: .cascade) var players: [Player] = []
    @Relationship(deleteRule: .cascade) var transactions: [Transaction] = []

    init(name: String) {
        self.name = name
        self.createdAt = Date()
    }
}

@Model
final class Player {
    var name: String
    var colorHex: String
    var balance: Int
    var createdAt: Date

    init(name: String, colorHex: String, balance: Int) {
        self.name = name
        self.colorHex = colorHex
        self.balance = balance
        self.createdAt = Date()
    }
}

@Model
final class Transaction {
    var typeRaw: String
    var amount: Int
    var note: String?

    // Archival snapshots — always valid even after player rename/delete
    var fromName: String?
    var toName: String?

    // Live references — nullified when the player is deleted
    @Relationship(deleteRule: .nullify) var fromPlayer: Player?
    @Relationship(deleteRule: .nullify) var toPlayer: Player?

    var date: Date
    var order: Int = 0

    var type: TxType { TxType(rawValue: typeRaw) ?? .credit }

    init(type: TxType,
         amount: Int,
         order: Int,
         from: Player? = nil,
         to: Player? = nil,
         note: String? = nil) {
        self.typeRaw = type.rawValue
        self.amount = amount
        self.order = order
        self.fromPlayer = from
        self.toPlayer = to
        self.fromName = from?.name
        self.toName = to?.name
        self.note = note
        self.date = Date()
    }
}
