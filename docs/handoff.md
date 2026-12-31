# Handoff

Updated 2026-12-30 (after headless implementation on Ubuntu 24.04 x86-64). Everything here was true then; check branches, issues and versions before relying on it.

Vein now has its Master Spec and Milestone 0–5 tickets in GitHub Issues (`#1`–`#26`), a pinned Blood `0.0.28` workspace (`core/` + `app/`) covering Milestones 1–5, packaging scripts, and the V-icon asset. All core unit tests, real `git` integration tests, `gh` JSON parser tests, and headless `pkg/ui` tests compile and pass on Ubuntu 24.04 x86-64 without `wgpu-native`. **Live GPU window rendering, macOS interactive checks, mockup comparison, live `gh` E2E, and the 100k-commit benchmark still require a person on macOS / Linux GPU.**

## What is done and verified

### 1. Spec and tickets in GitHub Issues (`Zozi96/vein`)
All linked with native `--parent` sub-issues and `--blocked-by` edges:
- **Master Spec:** `#1` (`Spec: Vein 1.0 — Desktop Git Client`)
- **Milestone 0 (Risk Prototype Verification):** `#2` (`#3` Linux VM prototype, `#4` macOS prototype)
- **Milestone 1 (Read):** `#5` (`#6` git module, `#7` Graph/Lanes, `#8` Diff/syntax/blame, `#9` UI shell/tabs/palette/i18n)
- **Milestone 2 (Daily use):** `#10` (`#11` Pending Changes/staging, `#12` Commit editor/amend, `#13` Branches/tags/drag/merge/stash/cherry-pick/revert, `#14` Fetch/pull/push/askpass/bg-fetch, `#15` Snapshot & Undo)
- **Milestone 3 (Rewrite):** `#16` (`#17` Interactive rebase, `#18` 3-pane conflict editor)
- **Milestone 4 (GitHub):** `#19` (`#20` `gh` wrapper, `#21` PRs, `#22` Issues)
- **Milestone 5 (Large repos & 1.0):** `#23` (`#24` Submodules/worktrees/LFS, `#25` Packaging/icon, `#26` GPU/mockup/100k-commit sign-off)

Status comments have been posted on `#5`, `#10`, `#16`, `#19`, and `#23`.

### 2. Blood `0.0.28` workspace (`core/` + `app/`)
- `workspace.blood` pinned to `toolchain: "0.0.28"`, `package.lock` locking 15 verified deps (`syntax`, `fuzzy`, `diff`, `ui`, `ui.app`, `ui.desktop` and transitive packages). Zero forks of `pkg/ui` (ADR-0001).
- `core/` (`vein_core`):
  - `model.blood`: domain types using `GLOSSARY.md` vocabulary (**Graph**, **Lane**, **Branch**, **Pending Changes**, **Snapshot**).
  - `i18n.blood`: EN/ES localization following system locale with override; Git nouns/commands stay in English in Spanish (`"Crear branch"`, `"Hacer commit"`, `"Merge branch"`, `"Force push (with lease)"`, `"Stage líneas"`).
  - `config.blood`: JSON persistence (`std.json.Writer` / `Cursor`) for tabs (including submodule/worktree tabs), recent repos, locale, diff mode, and 10-minute background fetch toggle.
  - `buffer.blood`: evolved UTF-8 text buffer fixing the prototype's faults (fractional `ScrollState`, CJK/emoji display-width & pixel hit-testing, `drag_scroll_step`, undo/redo).
  - `diff_model.blood`: multi-file unified diff parser, side-by-side projector preserving `(hunk_idx, line_idx)` back-references, and forward/reverse hunk & line patch builders.
  - `highlight.blood`: `pkg/syntax` highlighting restricted to languages `pkg/syntax` supports; unknown languages stay plain.
  - `graph.blood`: **Graph** and persistent **Lane** layout engine marking `HEAD` lineage `is_current: true` (`#E8304F` thicker + glow) and retaining **Lane** colours even without **Branch** labels.
  - `commands.blood`: full command catalog (every draggable action is also a command) with `pkg/fuzzy` ranking.
  - `git.blood`, `git_read.blood`, `git_write.blood`: system `git` runner (ADR-0002), `>= 2.43` version gate, `GIT_TERMINAL_PROMPT=0`, ephemeral `0700` `GIT_ASKPASS` script (never stored), stdin piping for `git apply --cached`, `open`/`clone`/`log`/`for-each-ref` (fixed `%1f` separator)/`status --porcelain=v2 -z`/`diff`/`blame`, staging (file/hunk/line), commit/amend, branches/tags/merge/stash/cherry-pick/revert, pull strategy read/remember, push (always `--force-with-lease`).
  - `snapshot.blood`: recoverable **Snapshots** under `<git-dir>/vein-snapshots/<id>/` (never touches `git stash`) + `UndoStack`.
  - `conflict.blood`: `:1:`/`:2:`/`:3:` loader, conflict marker parser (standard + diff3), hunk resolver, save + stage.
  - `rebase.blood`: interactive rebase engine (`pick`, `reword`, `squash`, `fixup`, `drop`, reorderable, ephemeral `GIT_SEQUENCE_EDITOR`/`GIT_EDITOR`, continue/abort/skip).
  - `large_repos.blood`: submodules, worktrees (open in own tab), and Git LFS status/fetch/pull.
  - `gh.blood`: optional `gh` CLI wrapper (ADR-0003) with `GhStatus` detection, PRs, Issues, JSON parsers, and branch-from-issue slug generator.
- `app/` (`vein`):
  - `theme.blood`: dark-only palette (`#150C0E`, `#1D1215`, `#26181C`, `#382126`, `#B3132F`, `#E8304F` + glow, `#FF9466` `"−"`, `#5CC8B0` `"+"`, 10-colour **Lane** palette) and canvas V-logo.
  - `platform.blood`: macOS native folder picker via `ui.desktop` (graceful fallback on Linux), Open in Terminal launcher, Linux beta badge.
  - `state.blood`, `update.blood`: multi-tab state machine enforcing Undo + **Snapshot** for local discard (no confirmation), remote-only confirmations (force push with lease, delete remote branch, merge PR), **Branch** drag-and-drop -> action menu (never auto-executes), AskPass secret cleared immediately, 10-min active-tab background fetch.
  - `view_shell.blood`, `view_sidebar.blood`, `view_graph.blood`, `view_diff.blood`, `view_right.blood`, `view_modals.blood`: 4-pane layout, virtualized canvas **Graph**, Unified & Side-by-Side Diff with line/hunk staging in both modes + Blame, Commit Details / **Pending Changes** with accessible multi-line editor, Command Palette (`Cmd/Ctrl+K`), Branch Drop Menu, Interactive Rebase list, 3-Pane Conflict Editor, GitHub PRs/Issues panel, Remote Confirmation, Pull Strategy, AskPass, Clone, Worktree, and Settings modals.
  - `main.blood`: `vein .` / `vein <path>`, tab restore, `ui.app.Runner` clipboard bridge, periodic background fetch check, and headless `vein --check`.
- **Assets & scripts:** `assets/icon.svg`, `scripts/package-macos.sh` (un-notarised `.app`), `scripts/package-linux.sh` (x86-64 `.tar.gz`), `scripts/bench-100k.sh`.

### 3. Prototype faults fixed in `vein`
1. Fractional scroll accumulator (`core/buffer.blood:ScrollState`) so slow trackpad deltas scroll smoothly downwards.
2. Unicode display-width & pixel hit-testing (`char_display_width`, `byte_at_x`, `Buffer.at_pixel`) for CJK and emoji.
3. Drag-past-edge auto-scroll (`drag_scroll_step` wired in `app/view_diff.blood` / `app/update.blood`).
4. Accessible label (`v.label(...)`) on the custom painted commit editor (`app/view_right.blood`).

### 4. Headless verification results (Ubuntu 24.04.5 x86-64, Blood `0.0.28`, Git `2.56.1`)
- `blood check` -> `ok: check`
- `blood test` -> `ok listed=0 picked=26 executed=8 passed=26 failed=0 skipped=0 refused=0 cached=18`
  - Includes real `git` integration tests (version gate, line-level staging, **Snapshot** + Undo restoring modified & untracked files with 0 `git stash` entries, pull strategy persistence, commit/amend, branch/tag/blame, 3-pane merge conflict resolution, interactive rebase drop + reword, worktree add/list/remove), `gh` JSON parser tests, and headless `ui.Scene` tests.
- `blood build vein.main -o target/vein` -> `ok: built vein.main -> target/vein`
- `./target/vein --check` -> `PASS  vein --check (headless pkg/ui + core self-check)` (exit `0`)
- `blood lint` -> 0 errors, 0 `unwired_export`, 0 `assertless_test`, 0 `unused_fails` (only style warnings/advice on optional catch fallbacks and `swappable_str_params`).

## Next steps (require human / macOS / GPU hardware)

Branch `prototype/text-risks` was left untouched (throwaway, never merged). Current work is committed and pushed on `main`.

### 1. Run `prototype/text-risks` on Ubuntu 24.04 x86-64 VM (root + Xvfb + `wgpu-native`) — `#3`
```sh
git fetch origin prototype/text-risks
git worktree add ../vein-proto origin/prototype/text-risks
cd ../vein-proto/prototype/text-risks
bash linux.sh
```
Check `out/linux.log`, `out/linux-check.png`, and `out/linux-window.png`.

### 2. Try `prototype/text-risks` window interactively on macOS arm64 — `#4`
```sh
cd ../vein-proto/prototype/text-risks
blood build spike.main -o spike
./spike
```
Verify typing, dead keys (`á`, `ñ`), `Cmd+C`/`Cmd+V`, and mouse selection.

### 3. Verify `vein` live GPU window on macOS 15+ arm64 — `#26`
```sh
export PATH="$HOME/.blood/bin:$PATH"
blood check && blood test
blood build vein.main -o target/vein
./target/vein .
# Optional: package un-notarised .app
./scripts/package-macos.sh
# Optional: synthetic 100k-commit timing check (targets: <=300 ms first rows, <=2 s full history)
./scripts/bench-100k.sh 100000
```
Check visually against the approved mockup (<https://claude.ai/artifact/CdJP8wAogZUQ34aQuH63KK>), IBM Plex Sans/Mono rendering, glowing current **Lane** `#E8304F`, live `Cmd+C`/`Cmd+V`, dead keys (`á`, `ñ`), native folder picker (`ui.desktop`), 60 fps scrolling, and real `gh` PR/Issue flows.

### 4. Verify `vein` live GPU window on Linux x86-64 (to exit beta) — `#26`
On a Linux x86-64 desktop with Vulkan GPU and `wgpu-native` v29 in `/usr/local`:
```sh
export PATH="$HOME/.blood/bin:/usr/lib/llvm-19/bin:$PATH" BLOOD_CC=/usr/lib/llvm-19/bin/clang
./scripts/package-linux.sh
./target/vein .
```

## Notes for future sessions
- `pkg/ui` 0.0.28 compiles and runs headless `ui.Scene` tests on Linux **without** `wgpu-native` in `/usr/local` (desktop libs are `optional=...` via ELF `.deplibs`). Only opening a live GPU window or capturing GPU screenshots requires `wgpu-native` v29 in `/usr/local`.
- Real `git` test lesson: `git for-each-ref` uses `%1f` (not `%x1f`, which is `git log`'s syntax).
- Already recorded, not repeated here: `docs/adr/0001` to `0003`, `GLOSSARY.md`, and `docs/agents/`.
- Delete this file once the owner signs off on `#26`.
