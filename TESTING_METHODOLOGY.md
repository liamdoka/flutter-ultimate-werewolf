# Card Action Testing Methodology

## Overview

Testing card actions requires a layered approach:
1. **Unit tests** - Pure function logic (game helpers, state transitions)
2. **Service tests** - Action handlers with mocked dependencies
3. **Integration tests** - Full game flow with real services

## Test Structure

```
test/
├── unit/
│   ├── game_helpers/
│   │   ├── turn_order_test.dart
│   │   └── winner_calculation_test.dart
│   └── game_actions/
│       └── action_validation_test.dart
├── service/
│   └── handlers/
│       ├── swap_with_player_test.dart
│       ├── check_river_test.dart
│       └── vote_test.dart
└── integration/
    └── full_game_flow_test.dart
```

## Testing Layers

### 1. Unit Tests (Pure Functions)

Test game logic without external dependencies:

```dart
// Example: Test swap validation
test("swap with player: cards are exchanged", () {
  final cards = {"A": GameCard.soldier, "B": GameCard.spy};
  final result = applySwapWithPlayer(cards, "A", "B");
  expect(result["A"], GameCard.spy);
  expect(result["B"], GameCard.soldier);
});
```

**What to test:**
- `GameHelpers.calculateTurnOrder()` - ✅ existing
- `GameHelpers.calculateWinner()` - needs tests
- Card swap logic validation
- Vote counting logic

### 2. Service Tests (With Mocks)

Test handlers with mocked services:

```dart
class GameActionHandlerTest {
  late MockPlayerService playerService;
  late MockGameService gameService;
  late MockSocketService socketService;
  late TestServerHandler handler;

  setUp(() {
    playerService = MockPlayerService();
    gameService = MockGameService();
    socketService = MockSocketService();
    handler = TestServerHandler(
      playerService: playerService,
      gameService: gameService,
      socketService: socketService,
    );
  });
}
```

**What to test per action:**
- `GameSwapWithPlayer` - card exchange between players
- `GameSwapWithRiver` - card/river swap
- `GameSwapOtherPlayers` - blind swap of two players
- `GameCheckRiver` - visibility of river cards
- `GameAssumeForm` - spy sees other player's card
- `GameCheckCard` - medic check logic
- `GameVote` - vote recording

### 3. Key Test Scenarios

| Action | Happy Path | Edge Cases |
|--------|-----------|------------|
| SwapWithPlayer | Cards exchanged | Target not found, same player |
| SwapWithRiver | Cards swapped | Invalid index, empty river |
| SwapOtherPlayers | Two players swapped | < 2 players provided |
| CheckRiver | River cards shown | Invalid indices |
| AssumeForm | Target card visible | Target not in game |
| Vote | Vote recorded | Duplicate vote, game ended |

### 4. Mock Services Required

Create mocks for:
- `MockPlayerService` - player lookups
- `MockGameService` - game CRUD
- `MockSocketService` - WebSocket sends (capture, don't actually send)
- `MockWebSocketChannel` - for integration tests

### 5. Running Tests

```bash
# All tests
dart test

# Specific test file
dart test test/service/handlers/swap_with_player_test.dart

# With coverage
dart test --coverage && dart run coverage:report
```

## Implementation Priority

1. Add `GameHelpers.calculateWinner()` test (existing logic)
2. Create mock services in `test/mocks/`
3. Test each card action handler
4. Add integration test for full game flow