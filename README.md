# BoardBank

A companion app for board game nights. BoardBank replaces paper money, physical dice, and coins with a single iOS app.

## Features

### Banco (Bank)
- Create game sessions (e.g. "Monopoly Friday Night")
- Add players with a name, color (8 preset colors), and starting balance
- Edit existing players (name, color, balance)
- Quick credit/debit buttons (+1, +5, +10, +50, +100, +500) per player
- Negative balance prevention — debit buttons and transfers are disabled when funds are insufficient
- Player-to-player transfers with quick amount selection
- Undo last transaction — reverses balances automatically (blocked if it would cause a negative balance)
- Per-player transaction history — tap a player to see only their transactions
- Delete players and sessions with confirmation alerts
- Duplicate player name validation
- Full transaction history per session
- SwiftData persistence — sessions survive app restarts

### Dados (Dice)
- Configurable dice: d4, d6, d8, d10, d12, d20, d100
- Quick dice count selector (1–6), defaults to 2 for Monopoly
- Big centered results with total for multi-dice rolls
- Rolling history (last 10 rolls)

### Moneda (Coin Flip)
- Heads or tails (Cara / Sello) with large centered result
- Flip history (last 10 results)

## Tech Stack

- **SwiftUI** — declarative UI
- **SwiftData** — on-device persistence
- **iOS 17+** / macOS 14+

## Project Structure

```
boardgame-set/
├── BoardBankApp.swift          # App entry point & tab navigation
└── Views/
    ├── Models.swift            # SwiftData models (GameSession, Player, Transaction)
    ├── SessionsListView.swift  # List & create game sessions
    ├── SessionDetailView.swift # Player balances, quick actions, per-player history
    ├── AddPlayerView.swift     # Add player form with color picker
    ├── EditPlayerView.swift    # Edit existing player
    ├── TransferView.swift      # Player-to-player transfer
    ├── DiceView.swift          # Dice roller with big results
    └── CoinView.swift          # Coin flipper with big results
```

## Getting Started

1. Open `boardgame-set.xcodeproj` in Xcode 15+
2. Select an iOS 17+ simulator or device
3. Build & Run
