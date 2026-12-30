# Use the system `git` for every repository operation

Vein runs the user's installed `git` for both reads and writes, behind a single module, instead of using Blood's `pkg/git`. This keeps Vein in agreement with the user's terminal and honours their configuration, hooks and credentials. The cost is that `git` must be installed.

## Considered Options

- **`pkg/git` for reads, `git` for writes**: rejected. At 0.0.28 `pkg/git` is read-only, reported an unchanged CRLF file as modified, refused reftable and split-index repositories, and walked a 30,000-commit history more slowly (0.7–1.1 s) than streaming and parsing `git log` (0.15–0.28 s).
- **Our own Git engine**: rejected. It would repeat years of work to reach behaviour `git` already has.
