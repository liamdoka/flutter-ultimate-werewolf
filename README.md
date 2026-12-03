# Ultimate Werewolf

A multiplayer social-deduction game: everyone is dealt a hidden card, players
take turns in card order during the night, then discuss and vote for who they
think is the Blu Spy.

Flutter client + Dart WebSocket server, sharing the game models in one workspace.

> **Status: revival in progress.** The game loop currently stops at the
> discussion phase and votes are never collected. See
> [REVIVAL_PLAN.md](REVIVAL_PLAN.md) for the current state, known issues and the
> plan to finish it. The rules live in [game.md](game.md).

## Layout

```
packages/
  ultimate_shared/   models + protocol (freezed, json_serializable)
  ultimate_server/   shelf WebSocket server, game rules, in-memory services
  ultimate_client/   Flutter app (web, Android, iOS)
tool/                helper scripts
```

`pubspec.yaml` at the root is a [pub workspace](https://dart.dev/tools/pub/workspaces);
one `dart pub get` resolves every package.

## Requirements

- Flutter 3.50.1 (Dart 3.14)

## Running

```bash
flutter pub get

# terminal 1 — server on ws://localhost:8080
dart run packages/ultimate_server/bin/ultimate_server.dart

# terminal 2 — client
cd packages/ultimate_client
flutter run -d chrome        # or: -d <android-device>
```

Open the app in two or more windows, create a lobby in one, join with the code
in the others, and ready up. Everyone must be ready for the countdown to start.

## Codegen

Models, providers and routes are generated. After changing any `@freezed`
class, `@riverpod` provider, or `@RoutePage`:

```bash
./tool/gen.sh
```

Do **not** run `dart run build_runner build` from the repo root — it resolves to
the workspace root package, which has no builders, and silently writes nothing.
Generated files are committed, so codegen should produce a clean `git status`.

## Checks

```bash
dart analyze --fatal-warnings
dart format --output=none --set-exit-if-changed packages

cd packages/ultimate_server && dart test
cd packages/ultimate_client && flutter test   # once there are tests
```

These are exactly what CI runs (`.github/workflows/ci.yml`).
