# Handoff

Updated 2026-12-30 (macOS 27.3 arm64, Blood `0.0.28`, after rewriting `app/` to the approved mockup). Everything here was true then; check branches, issues and versions before relying on it.

Vein has its Master Spec and Milestone 0–5 tickets in GitHub Issues (`#1`–`#26`) and a pinned Blood `0.0.28` workspace (`core/` + `app/`) covering Milestones 1–5. The window now runs on a real GPU on macOS, follows the mockup and meets the 100k-commit targets offscreen. **Still open: checks by hand on macOS (keyboard, clipboard, native picker, dragging, GitHub writes), a Linux GPU desktop, and the owner's sign-off on `#26`.**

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
  - `buffer.blood`: evolved UTF-8 text buffer fixing the prototype's faults (CJK/emoji display-width & pixel hit-testing, `drag_scroll_step`, undo/redo).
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
  - `repo.blood`: reads everything a tab shows in one go; the full history loads afterwards.
- `app/` (`vein`), rewritten to the mockup:
  - `theme.blood`, `layout.blood`, `icons.blood`: palette, IBM Plex Sans/Mono from `assets/fonts`, shared sizes and the mockup's icons drawn as strokes.
  - `state.blood`, `update.blood`: multi-tab state machine. Undo + **Snapshot** for local discard, confirmation only for remote operations, dropping a **Branch** only opens a menu, AskPass secret cleared at once.
  - `jobs.blood`: network, `gh` and history reads run on two worker threads. A worker cannot read the process environment, so `main.blood` gives each a fixed copy (`std.sys.Env.Fixed`).
  - `view_shell`, `view_sidebar`, `view_graph`, `view_diff` (+ `diff_rows`), `view_right`, `view_modals`: the panes and dialogs. The root is a stack, so dialogs lie over the content.
  - `gpu_check.blood`: `vein --check OUT_DIR REPO` draws the window offscreen on the GPU, measures it and saves 12 screenshots. It only reads `REPO`.
  - `platform.blood`: macOS folder picker via `ui.desktop`, Open in Terminal.
- **Assets & scripts:** `assets/icon.svg`, `assets/icon.icns` (made from it with `rsvg-convert` + `iconutil`), `assets/fonts/` (OFL), `scripts/package-macos.sh` (un-notarised `.app`), `scripts/package-linux.sh` (x86-64 `.tar.gz`, now `bin/` + `share/vein/fonts`), `scripts/bench-100k.sh`.

### 3. Prototype faults fixed in `vein`
1. Graph and diff scroll in points (`graph_y`, `diff_y` in `app/state.blood`), so slow trackpad deltas are not lost.
2. Unicode display-width & pixel hit-testing (`char_display_width`, `byte_at_x`, `Buffer.at_pixel`) for CJK and emoji.
3. Drag-past-edge auto-scroll (`drag_scroll_step` wired in `app/view_diff.blood` / `app/update.blood`).
4. Accessible label (`v.label(...)`) on the custom painted commit editor (`app/view_right.blood`).

### 4. Bugs found and fixed on macOS
- **Lost or damaged work:** "Discard all" discarded nothing; Snapshots damaged non-UTF-8 files, lost the working copy of staged edits and half of a rename; a failed Undo was forgotten; Undo of a commit could move another **Branch**.
- **Branches:** checking out a remote **Branch** detached HEAD, and its fallback could overwrite a file.
- **Crash:** a non-ASCII letter in a git error, a **Branch** name being filtered or a file extension stopped the program.
- **Diff:** hunk and line staging failed for CRLF, accented names and new or deleted files; `diff.noprefix`, `color.ui` and translated git messages broke the parsers.
- **Rebase:** interactive rebase from the first commit failed.
- **Network:** clone, fetch, pull and push were cut at 60 s and blocked the window.
- **App opened from Finder:** no Homebrew `PATH` (`gh`, `git-lfs`) and no `LANG`; the bundle icon was an SVG, which macOS does not use.

### 5. Verification results (macOS 27.3 arm64)
- `blood check` ok; `blood test` 39 passed, 0 failed; `blood build` ok; `./target/vein --check` PASS.
- `blood lint`: no errors. Warnings and advice remain, mostly `empty_catch_swallow` and `silent_catch`.
- `vein --check OUT REPO`, offscreen on the GPU, with 100,000 synthetic commits: first rows about 60 ms (target 300), full history about 550 ms (target 2 s), about 2.4 ms per frame while scrolling (60 fps allows 16.7). All its checks pass, including typing with a dead key sent as input events.
- The live window opened on the 100k repository, loaded the history through the worker threads and used about 200 MB.
- `package-macos.sh` builds a signed (ad hoc) `.app`. Its binary passes the GPU check with Finder's short `PATH`; it was not opened from Finder.
- `gh`: reading Issues and PRs of this repository works. Nothing that writes to GitHub was run.
- `prototype/text-risks` (`#4`): builds, and `./spike --check` passes all 7 checks. No one has typed in its window yet.
- `#3`: run on the Linux VM and commented on the issue; only 60 fps on real hardware is left.

The earlier Ubuntu 24.04 results are for the previous `app/`. **Linux has not been built or tested since the rewrite**, nor has the new layout of `package-linux.sh`.

## Next steps (require human / macOS / GPU hardware)

Branch `prototype/text-risks` is throwaway and never merged.

### 1. Type in the `prototype/text-risks` window on macOS arm64 — `#4`
```sh
git fetch origin prototype/text-risks
git worktree add ../vein-proto origin/prototype/text-risks
cd ../vein-proto/prototype/text-risks
blood build spike.main -o spike && ./spike
```
Typing, dead keys (`á`, `ñ`), `Cmd+C`/`Cmd+V` and mouse selection.

### 2. Try `vein` by hand on macOS arm64 — `#26`
Use a disposable repository: one click in the window can check out a **Branch**.
```sh
export PATH="$HOME/.blood/bin:$PATH"
blood build vein.main -o target/vein
./target/vein /path/to/disposable-repo
./scripts/package-macos.sh && open target/Vein.app
```
- Dead keys and `Cmd+C`/`Cmd+V` in the summary, the description and the diff.
- The native folder picker, and dragging a **Branch** onto another.
- Push, pull and the AskPass dialog against a real remote.
- `gh` writes: create a PR, review a line, merge, create an Issue and comment on it.
- Comparison with the approved mockup (<https://claude.ai/artifact/CdJP8wAogZUQ34aQuH63KK>). Known differences: Blame shares the switch with Unified and Side-by-side, and the description uses the mono font.

To repeat the measurements: `./target/vein --check OUT_DIR REPO` (`OUT_DIR` must exist).

### 3. Verify `vein` on a Linux x86-64 desktop (to exit beta) — `#26`
With a Vulkan GPU and `wgpu-native` v29 in `/usr/local`:
```sh
export PATH="$HOME/.blood/bin:/usr/lib/llvm-19/bin:$PATH" BLOOD_CC=/usr/lib/llvm-19/bin/clang
blood test
./scripts/package-linux.sh
./target/vein /path/to/disposable-repo
```

## Notes for future sessions
- `pkg/ui` 0.0.28 compiles and runs headless `ui.Scene` tests on Linux **without** `wgpu-native` in `/usr/local` (desktop libs are `optional=...` via ELF `.deplibs`). Only opening a live GPU window or capturing GPU screenshots requires `wgpu-native` v29 in `/usr/local`.
- Real `git` test lesson: `git for-each-ref` uses `%1f` (not `%x1f`, which is `git log`'s syntax).
- Already recorded, not repeated here: `docs/adr/0001` to `0003`, `GLOSSARY.md`, and `docs/agents/`.
- Delete this file once the owner signs off on `#26`.
