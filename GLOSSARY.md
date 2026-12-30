# Vein

Vein is a desktop Git client. It keeps Git's own words for Git's own concepts (commit, branch, merge, stash); this glossary covers only the terms Vein adds or narrows.

## Language

**Graph**:
The drawing of a repository's commits and how they descend from one another, one commit per row.
_Avoid_: Tree, timeline, history view

**Lane**:
A coloured line in the **Graph** that joins a run of commits. It keeps its colour even after every **Branch** pointing at it is deleted.
_Avoid_: Branch, track, column, vein

**Branch**:
A Git branch: a named pointer to one commit, shown as a label on that commit. A **Lane** may have several, or none.
_Avoid_: Lane, line

**Pending Changes**:
Everything in the working folder or the index that is not yet in a commit, staged or not.
_Avoid_: Local changes, WIP, dirty files

**Snapshot**:
A recoverable copy of **Pending Changes** that Vein takes just before discarding them, so the discard can be undone.
_Avoid_: Backup, stash (a stash is made by the user, on purpose)
