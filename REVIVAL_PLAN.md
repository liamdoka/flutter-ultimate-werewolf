# Revival Plan

Status as of 2026-12-03. Last push to GitHub: 2026-12-03 (after an
8-month gap; the previous push was 2026-04-10).

## Progress log

**2026-12-03 — Phases 0-3 landed.**

- Phase 0: the uncommitted UI layer is on `main` (PR #11), PR #9 is closed as
  merged, the 9 stale branches are gone, README/CI/AGENTS.md added.
- Phase 1: Flutter 3.50.1 / Dart 3.14, riverpod 3.5, freezed 4.0.1, build_runner
  2.16, `custom_lint` removed in favour of the `riverpod_lint` plugin (PR #10).
- Phase 2: the game loop now runs `dealing -> playing -> discussing -> voting ->
  ended` with a winner, 2+ players, server-validated actions and votes, and a
  single end-of-game message that reveals the cards.
- Phase 2 follow-up: `ServerAction.error` means rejections now reach the player
  as a snack bar instead of only the server log.
- Phase 3: player identity is no longer the socket. The client identifies with a
  stable id (`ServerAction.identify`) persisted in `shared_preferences`, so a
  reload resumes too. A disconnect holds the seat for a grace period,
  reconnecting reattaches the socket and re-sends lobby + game state, and a turn
  nobody is connected for is skipped after `offlineTurnSkip`.
- Phase 3 host controls: the lobby creator is the host; the host can remove a
  player, end a game (everyone returns to the lobby, un-readied) and deal
  another one after a game ends. The host role passes to the next player when
  the host leaves. The end-of-game modal is replaced by an inline result with a
  "Play again" button, because a modal that could not be dismissed was
  impossible to reconcile with a live game.
- Android builds again: the wrapper was on Gradle 8.12 / AGP 8.9 / Kotlin 2.1,
  below Flutter 3.50's minimum (Gradle 9.5 / AGP 9.3 / Kotlin 2.4).
- Tests: 51 server tests, including a 3-client end-to-end game, reconnect,
  grace-period removal, offline turn skipping and host controls. CI now also
  builds a debug APK.

Phase 3 is done. Phases 4-5 below are unchanged.


## TL;DR

The revival is past the "does it even build" stage: the app builds on Flutter
3.50, CI is green, and a complete game — deal, turn order, discussion, voting,
winner — runs end to end with tests to prove it.

What is left is making it survive real players and shipping it:

1. **Reconnects.** Player identity is still the socket id, so a locked phone or a
   Wi-Fi blip removes that player from the game permanently. This is the biggest
   risk for a phone-based party game.
2. **Feedback.** Invalid nicknames, unknown lobbies and illegal actions are
   logged server-side and never reach the player; the protocol has no error
   message.
3. **Deployment.** The server binds `localhost` and the client hardcodes
   `ws://localhost:8080`; there is no hosted build.
4. **Coverage.** 30 server tests, no client tests.

Phases 3-5 cover exactly those. The progress log and the findings below record
what has already been fixed.

---

## Where it actually stands

### Repository

| | |
|---|---|
| Repo | `liamdoka/flutter-ultimate-werewolf` (public, 0 stars, no description beyond "rebuilding this in flutter") |
| Predecessor | `liamdoka/react-ultimate-werewolf` — still public; local sibling checkout at `../bun-ultimate` (React/TS/Vite + Bun, has chatbox, setup/card-picker, full game loop) |
| Branches | 8 stale local+remote branches, all merged except `feature/game-loop` |
| PRs | #9 open ("feat: game loop impl") with 10 unaddressed CodeRabbit comments; #6 closed unmerged |
| Issues | none |
| Tags / releases | none |
| CI | none (no `.github/`) |
| Docs | `game.md` (rules), `ui.md` (UI spec), `TESTING_METHODOLOGY.md` (aspirational), `AGENTS.md` (commands that no longer work, see below), no README |

### Git state of this checkout — the urgent bit

```
main is 2 commits ahead of origin/main:  60790ec "feat: game loop impl"  →  e54596a "Merge branch 'feature/game-loop'"
PR #9 is still OPEN on GitHub at 60790ec, mergeable/clean
23 modified + 6 untracked paths sitting on main, ~790 insertions
```

PR #9 was merged into local `main` but never pushed, and the PR was never closed.
The uncommitted tree then implements most of `ui.md` on top of that merge:
`game_screen.dart` (+501 lines, all five game states), four new components
(`card_reveal_widget`, `timer_widget`, `vote_widget`, `winner_dialog`) and the two
action dialogs. None of it exists anywhere but this working copy.

Separately, `packages/ultimate_client/custom_lint.log` is a 9.7 MB local artifact
(ignored, never committed — safe to delete).

### Build health (current checkout, current SDK)

Verified with Flutter 3.47.1 / Dart 3.13.1, after `dart pub get`:

| Command | Result |
|---|---|
| `dart analyze` | 8 issues, **all `info`** (7× `avoid_print`, 1× undeclared `uuid`) |
| `cd packages/ultimate_server && dart test` | 2 tests pass (turn order only) |
| `cd packages/ultimate_client && flutter build web --release` | **succeeds** |
| `dart run build_runner build` at repo root | **"wrote 0 outputs"** — silently does nothing |
| `dart run build_runner build` per package | works; 0 outputs → generated files are in sync |

So: it compiles, it runs, it is not bit-rotted. Test coverage is the real weakness —
2 tests over 3.8k lines, no client tests, no integration test, no test for the rules
engine.

### Feature status vs `game.md` / `ui.md`

| Area | State |
|---|---|
| Lobby create/join/ready/countdown | works |
| Deal, per-player card privacy | works (server projects a per-player `PlayerGameModel`) |
| Turn order (grouped by card) | works, 1 test |
| Card actions (swap/check/assume form) | implemented, server-side |
| Discussion phase | client-only 120s countdown widget; server never times it |
| Voting | **unreachable** — no transition into `GameState.voting` |
| Winner | computed, but with the wrong rule (see P1-1) |
| End-of-game reveal | does not reveal — other players' cards stay `unknown` |
| Play again / rematch | not implemented (`WinnerDialog.onPlayAgain` unset) |
| Reconnect after disconnect | not possible — identity *is* the socket id |
| Deployment | server binds `localhost` only; client hardcodes `ws://localhost:8080` |

---

## Findings, ranked

### P0 — blocks play or risks losing work

**P0-1. Unlanded work.** ✅ Fixed. 790 uncommitted insertions on `main` + an open PR that is
already merged locally. One `git checkout .` and the UI layer is gone.

**P0-2. No path out of `discussing`.** ✅ Fixed.
`packages/ultimate_server/lib/handlers/game_action_handlers.dart:381` `_advanceTurn`
goes `playing → discussing` and stops. `_handleVotingComplete` exists but is only
reachable from `_handleVote`, which the client can only send from the voting screen,
which is only shown in `GameState.voting`. The game can never end.

**P0-3. Deck math makes 3+ players impossible.** ✅ Fixed.
`packages/ultimate_server/lib/utils/game_helpers.dart:37`:

- `minCards = players.length + 3`, checked against `lobby.deck.length`, whose default
  is **5** (`lobby_model.dart`). A 3-player lobby needs 6 → `ArgumentError`.
- That error is thrown inside a `Timer` callback in `_startGame`, so it is swallowed:
  the lobby flips to `running`, clients navigate to `GameScreen`, `getGameById`
  returns null, and everyone sits on a blank screen.
- The river takes **every leftover card** rather than 3: `deck=8, players=2` deals
  6 river cards (verified). `game.md` says 3.
- `deck.sublist(1)..insert(0, GameCard.bluSpy)` ignores whatever `deck[0]` is and
  always injects a Blu Spy, so the lobby deck cannot be configured meaningfully.

**P0-4. The server trusts the client with hidden information.** ✅ Fixed.
- `_handleCheckCard(socket, card)` (`:120`) displays the *card the client claims*
  it has. Medic/Scout checks are client-asserted.
- No action is validated against `isPlayerTurn`, `state`, or the actor's card.
  Any player can swap another player's card, look at the river, or vote at any time.
- `_handleVote` (`:458`) doesn't check `GameState.voting`, doesn't check the target is
  in the game, and allows self-votes.
- `GameUpdateState` (`:84`) lets any client set the game state for its lobby.
- `_broadcastWinner` (`:537`) re-projects with `getInitialPlayerGameModel`, so
  `endCards` is never revealed, and `winner` arrives in a second message after the
  client has already rendered `ended` with `winner == null` (shows "Blu Spy Wins!"
  for a moment, and on any rebuild stacks another `WinnerDialog` —
  `game_screen.dart:42` fires `showDialog` from `build`).

### P1 — correctness and robustness

1. **Winner rule** — ✅ fixed. It used to return `Winner.team` if *any* vote
   targeted a Blu Spy. Now the majority-voted player decides; a tie or no votes
   means the Blu Spy wins (game.md's "otherwise").
2. **Identity is the socket id.** Still open. `PlayerModel.id = socket.id`, so a
   disconnect deletes the player, their cards go stale, and the turn waits
   forever. Phase 3.
3. **Self-selection** — ✅ fixed. `game_screen.dart` and `vote_widget.dart`
   compared `p.id` to a *nickname*, so the filter never matched and you could
   target and vote for yourself. Both compare player ids now.
4. **Discussion time sources** — ✅ the server now owns the deadline
   (`GameModel.discussionEndsAt`, projected as `discussionTimeRemaining`).
   `LobbyModel.discussionTime` is still unread and should be deleted or used.
5. **Dead fields** — partly fixed. `actionInProgress` is gone;
   `discussionTimeRemaining` and `hasVoted` are now set by the server.
   `IPlayerService.setPlayerGame` / `_playerGames` are still unused, and
   `LobbyState.ended` is still unreachable.
6. **Crash on unexpected server action.** Still open. `client_provider.dart`
   throws `UnimplementedError` for half the server→client actions, so one
   misrouted message kills the client session instead of logging it.
7. **No error channel.** Still open. Invalid nickname, duplicate nickname and
   lobby-not-found are logged server-side and silently dropped. There is no
   `error` message in `ActionModel`.
8. **`MockGameService.streamGameById`** passes `onListen: () => _games`
   (`mock_game_service.dart`) — a no-op expression, and the stream is unused.

### P2 — hygiene and developer experience

_✅ = fixed in the 2026-12-03 work._

- ✅ **`AGENTS.md` is actively wrong**: `dart run build_runner build
  --delete-conflicting-outputs` at the root writes **0 outputs** (build_runner
  builds the package you're in; a workspace root with no builders does nothing).
  The flag was also removed in build_runner 2.16.
- ✅ **`lints.yaml` at the root is inert** — the analyzer only reads
  `analysis_options.yaml`. Also, only `ultimate_client` has one; `ultimate_shared`
  and `ultimate_server` fall back to defaults, which is why generated files were
  flagged during analysis.
- ✅ `uuid` is used in `ultimate_shared/lib/utils/id.dart` but declared only in the
  client.
- ✅ 7 `print` calls in the client where the server uses `package:logging`.
- `AppScaffold` no longer scrolls (`SingleChildScrollView` removed) while screens are
  unbounded `Column`s — overflow on small phones / landscape.
- ✅ No `README.md`, no LICENSE, no CONTRIBUTING, no PR template.
- Generated files are committed (fine, keep it) but must be regenerated per package.

---

## Upgrade path (verified)

I ran the full upgrade in a throwaway copy. Landing it took **4 changes and one
regenerated tree**; `dart analyze` came back clean of errors, tests passed, and
`flutter build web --release` succeeded.

### The three traps

1. **`custom_lint` is the blocker for everything else.** `custom_lint ^0.8.0`
   (latest, Sep 2025) pins `analyzer ^8`. That blocks `riverpod_generator 4.0.10`
   (needs analyzer 13–15) and `freezed 4` (needs analyzer ≥14). `riverpod_lint
   ≥3.1.9` no longer depends on `custom_lint` — it moved to
   `analysis_server_plugin`, which is exactly how to escape. Drop `custom_lint`,
   use `riverpod_lint ^3.2.0`, and configure it the new way:

   ```yaml
   # analysis_options.yaml — top level, NOT under analyzer:
   plugins:
     riverpod_lint: ^3.2.0
   ```
   The old `analyzer: plugins: [- custom_lint]` block must go.
   `riverpod_lint 3.2.0` also requires Dart ≥3.13.

2. **`google_fonts 9.x` drags in `material_ui`** (the new standalone Material
   package). `GoogleFonts.grenzeTextTheme()` then wants `material_ui`'s `TextTheme`,
   which is a different type from Flutter's — `theme_extensions.dart:36` fails to
   compile. Either stay on `google_fonts ^8.2.1` (verified working) or, better,
   **self-host Grenze as a font asset** — this app fetches fonts from the network at
   first paint, which is bad for a party game on flaky Wi-Fi, and drops a dependency
   that will keep breaking.

3. **Codegen changed shape.** `build_runner 2.16` removed
   `--delete-conflicting-outputs` (it warns and ignores it), and stale freezed-3
   output is *invalid* under the new analyzer (54 errors) until regenerated. Wipe
   `.dart_tool/build` + generated files and regenerate **per package**.

### Target versions (resolved and built successfully)

```yaml
environment: { sdk: ^3.13.0 }        # Flutter 3.47.1 / Dart 3.13.1

# remove: custom_lint
freezed: ^4.0.1            # 4.0.3 available
riverpod: ^3.5.0           riverpod_annotation: ^4.0.8
riverpod_generator: ^4.0.10   riverpod_lint: ^3.2.0
auto_route: ^11.2.0        auto_route_generator: ^10.6.0
build_runner: ^2.16.1      json_serializable: ^6.15.2   json_annotation: ^4.12.0
shelf: ^1.4.3              shelf_web_socket: ^3.0.0     web_socket_channel: ^3.0.3
google_fonts: ^8.2.1       # or self-host the font and drop it
```

resolved: `analyzer 13.3.0`, `freezed 4.0.1`, `riverpod 3.5.0`, `riverpod_generator
4.0.10`, `auto_route 11.2.0`, `build_runner 2.16.1`.

### Mechanics

Add a script so nobody repeats the root-directory mistake:

```bash
# tool/gen.sh
for p in ultimate_shared ultimate_server ultimate_client; do
  (cd "packages/$p" && dart run build_runner build) || exit 1
done
```

Add `analysis_options.yaml` at the root (rename `lints.yaml`, add an `exclude:` for
`**/*.g.dart`, `**/*.freezed.dart`, `**/router.gr.dart`, `**/build/**`) and give
`ultimate_server` / `ultimate_shared` their own so generated code stops being
analyzed. Declare `uuid` in `ultimate_shared`.

**Gate for the upgrade PR:** `dart analyze` has zero errors, `flutter build web
--release` and `flutter build apk --debug` succeed, server boots and serves a
socket, and the 2 existing tests pass — before touching any game logic.

---

### CodeRabbit review on PR #9 — dispositions

The only substantive automated review in the repo's history is the one on PR #9
(10 inline comments). The later PRs were merged faster than the review ran, so
they only contain CodeRabbit's boilerplate comment. Status of each finding:

| # | Finding | Status |
|---|---------|--------|
| 1 | `_currentTurnCompletions` / `_dealingCompletions` are module-level and lost on restart | Moved onto `ServerHandler`; not persisted. The whole store is in-memory (`Mock*Service`), so persisting these two maps alone would gain nothing — revisit with Phase 4 persistence. |
| 2 | `_handleEndTurn` accepts players who are not in the current turn | Fixed — `_requireTurn` rejects anyone outside `turns[currentTurnIndex]`. |
| 3 | `_handleWakeUp` has an unused `playerIds` parameter | Fixed by deletion — wake/sleep is now a single projection broadcast. |
| 4 | `_handleVote` doesn't check state, target membership, or self-votes | Fixed — all three, plus idempotency. |
| 5 | `_broadcastStateUpdate` re-reads the game inside the player loop | Fixed by deletion — state changes are one `_broadcastGameUpdate(game)` call. |
| 6 | `_broadcastWinner` re-reads the game inside the player loop | Fixed by deletion — state, winner and revealed cards ship in one message. |
| 7 | `calculateWinner` returns `Winner?` but never returns null | Fixed — returns non-nullable `Winner`. |
| 8 | Default lobby deck is too small for 3+ players | Fixed differently: the lobby deck stays configurable, `createGameFromLobby` validates it and falls back to `deckForPlayers(n)`, and the lobby returns to `waiting` instead of throwing inside a timer. |
| 9 | `ui.md` headings missing a blank line (MD022) | Fixed. |
| 10 | `ui.md` missing a trailing newline (MD047) | Fixed. |


## The plan

### Phase 0 — Protect the work (do this first, ~1h)

1. `git switch -c wip/ui-game-loop`, commit the 23 modified + 6 new paths (drop
   `custom_lint.log`), push, open a PR. This is the `ui.md` implementation; it is
   good work and it is the riskiest thing in the repo.
2. Reconcile `main` with GitHub: local `main` already contains the merge commit
   `e54596a` for PR #9. Push `main`, then close PR #9 as "merged via e54596a" (or
   re-open/re-merge cleanly if you prefer the GitHub record) and delete the branch.
3. Delete the 7 stale merged branches (local + remote).
4. Add a root `README.md` (what the game is, how to run client+server) and a
   `CHANGELOG.md` seed. Archive `react-ultimate-werewolf` or state plainly in both
   READMEs that the Flutter version supersedes it.
5. Add `.github/workflows/ci.yml` (analyze + test + web build) — do this now, before
   the upgrade, so the upgrade lands against a green build.

**Exit:** nothing valuable exists only in a working copy; CI runs on `main`.

### Phase 1 — Upgrade (1–2 days)

Apply the verified path above, in one PR, in this order: SDK constraint → drop
`custom_lint`, add `riverpod_lint` new-style → bump everything → fix
`google_fonts` → regenerate per package → fix the 8 remaining infos (`uuid`,
`print`).

Also fix the two docs that will bite the next person: rewrite `AGENTS.md`'s codegen
and test commands to match reality (`dart test` must be run per package from the
package directory, not the root).

**Exit:** CI green on the new toolchain; app builds for web + Android; server boots.

### Phase 2 — Make one real game finish (3–5 days)

The goal is a single sentence: **four phones, one game, a winner, no manual
intervention.**

1. **Deal correctly** (`game_helpers.dart`)
   - Candidate deck from player count: exactly `players.length + 3` cards, exactly 3
     river cards, at least one Blu Spy, no duplicate specials unless intended.
   - Stop trusting `deck[0]`; make the lobby deck authoritative and validate it
     before the countdown (return an error instead of throwing inside `Timer`).
   - Surface the error: don't set the lobby to `running` unless a game exists.
2. **Authoritative state machine** (new `lib/utils/game_state_machine.dart`, pure and
   testable)
   - `dealing →(all initialized)→ playing →(all turns complete)→ discussing
     →(timer|all voted)→ voting →(all votes|timeout)→ ended →(rematch)→ dealing`
   - Server-owned discussion timer using `LobbyModel.discussionTime`; broadcast the
     remaining seconds in the player projection. Delete the client's independent
     `TimerWidget` countdown or drive it purely from server state.
   - One `advance()` function; no state written from anywhere else.
3. **Validate every action** in one guard used by all handlers:
   `player in game`, `game.state == action.requiredState`, `player.id` in the
   current turn (for card actions), target is a real participant, target != self
   for actions/votes where that applies.
4. **Fix the winner rule**: tally votes, most-voted player wins the vote; decide the
   tie rule explicitly (recommend: tie → Blu Spy wins, per `game.md`'s "otherwise").
5. **Reveal at the end**: broadcast a projection built from `endCards` with all
   cards visible when `state == ended`, and set `winner` in the same message. Move
   the `WinnerDialog` out of `build` (guard with a `_dialogShown` flag or show it
   from a listener).
6. **Add an error action** to the protocol (`ActionType.error` or
   `GameAction.error(message)`), and replace silent `return`s with it. Fix the
   client's `UnimplementedError` to log-and-ignore.
7. Fix the self-filter bugs, and pick one source of truth for the timer constants.
8. Remove or wire the dead `PlayerGameModel` fields — don't leave three fields that
   look load-bearing.

**Exit:** an integration test starts four simulated clients through a complete game
and asserts a winner (see below).

### Phase 3 — Survive real players (2–3 days)

1. **Stable identity.** Split `PlayerId` (UUID, persists) from the socket. On
   connect, send a resume token; on reconnect, rebind the socket to the existing
   player and re-send their projection. Keep the player record for a grace period
   after disconnect instead of deleting it.
2. **Disconnect handling in-game**: mark `isOnline: false`, broadcast it; a turn
   held by an offline player auto-passes after N seconds so the game never stalls.
3. **Host controls**: remove/kick a player, cancel a game, restart a game, and an
   explicit "play again" (the winner dialog already has the callback slot).
4. **Input validation everywhere** with user-facing errors (nickname, room code,
   duplicate nickname, join a running game, action out of turn).

**Exit:** kill a phone mid-game, bring it back, game continues.

### Phase 4 — Ship it (1–2 days)

1. **Configure**: `--port`/`--host` CLI args, `WS_URL` via `--dart-define` with a
   sane `ws://<current-host>` default instead of a hardcoded localhost.
2. **One origin**: serve the compiled Flutter web build from the same shelf server
   (`shelf_static`) so deployment is one container and there is no CORS story.
   Add a `/health` endpoint.
3. **Deploy**: Dockerfile (multi-stage: `flutter build web`, then `dart compile exe`
   or `dart run`) to Fly/Render/Railway. Alternatively Cloudflare (Durable Object
   per lobby is a genuinely good fit for this state) — decide before writing
   persistence, because it changes the shape of the store.
4. **Observability**: replace `print` with `logging`, structured per-connection
   logs (game id, player id, action type), and a request/message counter.
5. **Persistence**: the `I*Service` interfaces already exist, so start by keeping the
   in-memory `Mock*` implementations and adding a snapshot-on-change store (Redis or
   SQLite) only if restarts mid-game matter. Do not build a database before shipping.

**Exit:** a URL you can send to friends; server restart doesn't corrupt a lobby.

### Phase 5 — Keep it alive (ongoing)

1. **Tests that matter** (the existing `TESTING_METHODOLOGY.md` is roughly right):
   - Pure rules: deal composition, river size, turn grouping, winner tally incl. ties.
   - Handlers: fakes for `I*Service` + a fake `WebSocketChannel` that records sends.
     Start with one per card action; these are the only place privacy can be proven
     (assert player B's projection never contains player A's card, except when granted).
   - Integration: 4 clients, full game, deterministic shuffle injection.
   - A golden rule: **every projection the server sends is a test assertion**.
2. **Process**: PR template, `dart format --set-exit-if-changed` in CI, coverage
   target (start at 40% on `ultimate_server`, don't chase 100%), conventional commits,
   short ADRs for the state machine and identity model.
3. **Rewrite `AGENTS.md`** to match reality and add: "run codegen per package", "run
   tests per package", "server is authoritative, never trust a client card".
4. **Backlog, from the predecessor** (`../bun-ultimate`): in-game chat, lobby deck
   picker/setup screen, card set expansion (the `TODO: Sniper, Heavy` in
   `game_card.dart`), wake/sleep animation, spectator mode. Port behaviour from the
   React version rather than redesigning.

---

## Decisions needed before Phase 2

1. **Deck design.** Is the deck fixed per player count, or does the host pick cards
   (as the React version's setup screen does)? This determines the lobby model and
   the `game.md` contract.
2. **Win rule details.** Most-voted player, or "any Blu Spy voted out" (current
   code)? What happens on a tie or a no-vote? What if there are 2+ Blu Spies?
3. **Card semantics that are currently ambiguous in code**: `GameCard.scout` declares
   `action: GameCheckCard` but the client sends `checkRiver`; `spy` "assumes the
   identity" but the server reveals the true card. Clarify both.
4. **Deploy target** (Cloudflare DO vs a single Dart container) — it changes the
   persistence and identity design.
5. **`material_ui` migration.** If you want to stay on the leading edge of Flutter
   Material, `google_fonts 9` is already nudging you toward the standalone
   `material_ui` package. That is a bigger, separate migration; keep it out of the
   revival.

## Suggested first three commits

1. `chore: land game-loop merge and UI layer` — Phase 0.1–0.2.
2. `ci: add analyze/test/build workflow` — Phase 0.5.
3. `chore: upgrade to Flutter 3.47 / Dart 3.13 toolchain` — Phase 1.

Then `fix(server): 3+ player games and exactly three river cards` —
`feat(server): authoritative game state machine through voting` — `feat: reveal
cards and declare a winner`.
