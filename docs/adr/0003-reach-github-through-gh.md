# Reach GitHub through the `gh` CLI

Vein has no account, cloud or telemetry of its own, but it does work with GitHub pull requests and issues. It does so by running the user's installed `gh` with whatever session is already signed in, so Vein never stores a token. GitHub is optional: without `gh`, everything local still works.

## Considered Options

- **Calling the GitHub API directly from Blood**: rejected. Vein would have to handle sign-in and store tokens, and would rely on Blood's TLS package, which its own documentation calls unaudited and not for production.
