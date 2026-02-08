import Foundation
import SwiftData

enum TxType: String, Codable {
    case credit, debit, transfer
}

@Model
final class GameSession {
    var name: String
    var createdAt: Date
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
    var fromName: String?
    var toName: String?
    var date: Date

    var type: TxType { TxType(rawValue: typeRaw) ?? .credit }

    init(type: TxType, amount: Int, fromName: String? = nil, toName: String? = nil, note: String? = nil) {
        self.typeRaw = type.rawValue
        self.amount = amount
        self.fromName = fromName
        self.toName = toName
        self.note = note
        self.date = Date()
    }
}