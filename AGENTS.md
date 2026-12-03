# AGENTS.md

## Commands

All commands run from the repo root unless stated otherwise.

- **Get dependencies**: `flutter pub get` (one call resolves the whole workspace)
- **Run server**: `dart run packages/ultimate_server/bin/ultimate_server.dart` (serves `ws://localhost:8080`)
- **Run client**: `cd packages/ultimate_client && flutter run -d chrome` (or `-d <android-device>`)
- **Codegen**: `./tool/gen.sh`
- **Lint**: `dart analyze --fatal-warnings`
- **Format check**: `dart format --output=none --set-exit-if-changed packages`
- **Test**: run per package — `cd packages/ultimate_server && dart test`,
  `cd packages/ultimate_client && flutter test`

### Codegen gotchas

`build_runner` builds the package it is invoked from. Running
`dart run build_runner build` at the repo root silently writes **0 outputs**,
because the workspace root package has no builders. Always use `./tool/gen.sh`,
or `cd` into a package first. `--delete-conflicting-outputs` no longer exists in
build_runner 2.16+; it is ignored with a warning.

Generated output (`*.g.dart`, `*.freezed.dart`, `router.gr.dart`) is committed.
If codegen produces a diff, commit it with the source change.

## Architecture

- **Monorepo**: Dart pub workspace, 3 packages in `packages/`:
  - `ultimate_client` — Flutter app (entrypoint: `lib/main.dart`)
  - `ultimate_server` — shelf HTTP/WebSocket server (entrypoint: `lib/handlers.dart`)
  - `ultimate_shared` — models, protocol and constants used by both
- **State management**: Riverpod with codegen (`riverpod_annotation` + `riverpod_generator`).
  `clientProvider`, `lobbyProvider` and `gameProvider` are `keepAlive` because they
  hold session state for the app's lifetime.
- **Routing**: auto_route (generated to `router.gr.dart`)
- **Models**: freezed + json_serializable
- **Server**: one `ServerHandler` per app; dependencies are injected through
  Riverpod. Every `I*Service` currently has an in-memory `Mock*` implementation, so
  state is lost on restart.
- **Wire protocol**: `ActionModel` (type: server / client / game) wraps
  `ServerAction`, `ClientAction`, `GameAction`. Both sides decode with
  `ActionModel.fromDynamic`.

## Server authority rules

The game is a hidden-information game, so the server — never the client — decides
what each player can see:

- Each player receives a `PlayerGameModel` projection built by
  `GameHelpers.getInitialPlayerGameModel`; other players' cards are `GameCard.unknown`
  unless the rules grant visibility for that action.
- Do not trust values sent by the client to reveal information (see
  `_handleCheckCard`, which currently does — tracked in `REVIVAL_PLAN.md`).
- Validate `game.state`, the acting player's turn, and the target before mutating
  game state.

## Lint rules

Each package has its own `analysis_options.yaml` (the root `lints.yaml` was
removed as inert — the analyzer only reads `analysis_options.yaml`). Key rules:

- `always_use_package_imports` — use `package:` imports, not relative
- `strict-casts`, `strict-inference`, `strict-raw-types`
- `riverpod_lint`, configured as a top-level `plugins:` entry

The client still imports `package:flutter/material.dart`, which Flutter 3.50
deprecates in favour of `package:material_ui/material_ui.dart`. That migration is
deliberately deferred; see `REVIVAL_PLAN.md`.

## Testing

Tests live in `test/` inside each package and must run from that package
(`dart test` at the repo root does not work — the root package has no tests).

- Server: `packages/ultimate_server/test/game_helpers/turn_order_test.dart`
- Planned: pure rule tests, handler tests with fake services, a full-game
  integration test. See `TESTING_METHODOLOGY.md`.
