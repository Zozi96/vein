# Handoff

Written 2026-12-30 16:27 CST. Everything here was true then; check branches, issues and versions before relying on it.

Vein is at the end of planning. Scope, UX and look are agreed, no product code exists, and the risk prototype is half done: it passes on macOS and has never been built on Linux.

## Next steps

1. Finish the Linux half of the prototype (below).
2. Have a person try the prototype's window on macOS (below).
3. Write the spec from "Agreed decisions" and file it in GitHub Issues, then one set of tickets per milestone. Delete this file once the spec replaces it.

Already recorded, not repeated here: `docs/adr/0001` to `0003`, `GLOSSARY.md`, and `docs/agents/`.

## The prototype

Branch `prototype/text-risks`, folder `prototype/text-risks/`. It is throwaway and must not be merged. It asks whether a multi-line commit editor and a selectable diff can be built on `pkg/ui` 0.0.28 without forking it.

```sh
blood build spike.main -o spike
./spike                        # the window
mkdir -p out && ./spike --check out/check.png   # scripted, no window
```

**macOS arm64: yes, so far.** The scripted check passes all seven steps: multi-line typing with wrapping, keyboard selection, dead-key composition, dead-key commit, dragging across diff lines and copying, rendering, and scrolling 5,000 selected lines. Each scroll step took about 1.7 ms, including redraw and offscreen submission. The real window opened and stayed up for three seconds.

**Not tried on macOS:** nobody has typed in the real window. Dead keys (á, ñ), Cmd+C, Cmd+V and the mouse need a person. The clipboard code in `main.blood` has never run.

**Linux: unknown.** `linux.sh` installs everything on Ubuntu 24.04, builds, runs the scripted check, then drives a real X11 window under Xvfb. Two runs were made in an arm64 container:

1. Every install step worked, but the build was refused. Blood 0.0.28 rejects a fetched package's headers outside its own folder, so the `wgpu-clang` wrapper that `pkg/ui`'s README suggests does not work for an app.
2. The script now puts wgpu-native in `/usr/local`, which `pkg/ui` already searches. This run was stopped while downloading Blood, so **the fix is untested**, as is everything after the build step.

x86-64, the architecture Vein will support, has not been tried. The owner has a headless Ubuntu 24.04 x86-64 VM (AVX2, no GPU, Xvfb) that only they can reach, so give them commands to run.

**Known faults in the prototype:**

- Slow trackpad scrolling does nothing downwards: `on` drops the fraction of a row on every event.
- Clicks assume every character is one cell wide, so emoji and CJK select the wrong place.
- Dragging past the edge does not scroll.
- Painted text has no accessibility labels.

## What `pkg/ui` and friends offer at 0.0.28

- `v.on_input` delivers typed text, dead-key composition, keys and the mouse to any node. The prototype uses it instead of `v.editor`, which does not edit by itself.
- `ui.app.Runner.with_window` reaches the clipboard. `on` cannot, so it leaves a request for the main loop.
- `Scene.step_host_with` measures with real fonts in headless runs. `step_with` does not accept the host's text system.
- `ui.VList` with canvas lanes handled 200,000 rows at about 1.3 ms per scroll step on macOS, offscreen.
- Missing: custom macOS menus, dropping files from the OS, tree, split-pane and scrollbar widgets. `ui.kit` ignores custom colours.
- Linux also lacks file dialogs, horizontal scrolling and screen reader support. Dead keys are handled in the source, but not tested.
- `pkg/diff` has no word-level diff. `pkg/watch` works recursively on macOS.
- `blood build` makes a bare executable; the `.app`, icon and signature are ours to make.
- `git` runs well as a child process: streaming, two-way pipes and cancelling all worked.

## Agreed decisions

The owner agreed to all of this on 2026-12-30.

**Audience:** open source, MIT, with the owner as first user. Fork's speed and density with a graph as readable as GitKraken's; no Vein account, cloud or telemetry.

**Milestones.** 1.0 needs all of them; daily use starts after 2.

| | Contents |
|---|---|
| 0 | Risk prototype |
| 1 Read | Open, clone, graph, diffs, blame |
| 2 Daily use | Stage by file, hunk and line; commit, amend, branches, tags, fetch, pull, push, merge, stash, cherry-pick, revert, simple conflicts |
| 3 Rewrite | Interactive rebase, three-pane conflict editor |
| 4 GitHub | Pull requests: list, create, check out, checks, line review, approve, merge. Issues: list, view, create, comment, branch from one. No other host for now |
| 5 Large repos | Submodules, worktrees, LFS |

**Platforms:** macOS 15+ on arm64, and Linux x86-64 as "beta" until someone uses it on a real desktop with a GPU, which 1.0 requires. Git 2.43 or newer; with an older one, Vein says so and does not open the repository.

**Window**

- Branches left, Graph centre, diff below the Graph, commit details or Pending Changes right.
- Repositories open in tabs that are restored on launch. Submodules and worktrees get their own tab.
- Unified diff by default, with a side-by-side switch. Line staging works in both.
- Syntax colours only for the languages `pkg/syntax` covers.
- Command palette on Cmd/Ctrl+K, `vein .` from a terminal, recent repositories with a path field, and the native folder picker on macOS.
- "Open in Terminal" instead of a built-in terminal.

**Behaviour**

- Undo instead of confirmations for local operations, with a Snapshot before discarding. Confirm only what changes the remote: force push (always with lease), deleting a remote branch, merging a pull request.
- Dropping one branch on another opens a menu and never acts by itself. Interactive rebase is a reorderable list with pick, reword, squash, fixup and drop. Everything draggable is also a command.
- Pull follows the user's git settings. With none, it asks for merge or rebase and offers to remember the answer for that repository.
- When git asks for a password or passphrase, Vein shows a dialog, passes the answer on and never stores it.
- Background fetch every 10 minutes, active tab only, can be turned off. Never an unasked pull or push.

**Language:** repository and interface in English, interface also in Spanish, following the system with a setting to change it. Git objects and commands stay in English in Spanish too ("Crear branch").

**Speed goals**, on the owner's Mac with 100,000 commits: first rows within 300 ms, full history within 2 s, scrolling at 60 fps. None has been measured yet.

**Look:** dark only. Git's own words stay; the vein theme is visual.

- Crimson `#B3132F` for the main action, `#E8304F` for the current Lane, which is thicker and glows. Every other Lane has its own colour.
- Removed is orange `#FF9466` with "−", added is teal `#5CC8B0` with "+", so neither is confused with the brand.
- IBM Plex Sans and IBM Plex Mono.
- Icon: two veins joining at a commit to form a V.
- The approved mockup is <https://claude.ai/artifact/CdJP8wAogZUQ34aQuH63KK>, which only the owner can open until they share it.

**Releases:** GitHub Releases, with an un-notarised `.app` and a Linux archive. No automatic updates.

## Suggested skills

- `blood` before touching any `.blood` file.
- `prototype` to finish the prototype.
- `domain-modeling` when a new term or a hard-to-reverse decision comes up.
- `to-spec`, then `to-tickets`, for step 3. The owner starts these by typing them.
