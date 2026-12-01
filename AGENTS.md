# Agent instructions

- One self-contained directory per template; keep a template's tooling inside it.
- The gate is `bash scripts/check.sh` (or `bash scripts/check.sh <template>`): it instantiates
  each template and runs its `nix flake check`. Run it on our own machines; there is no hosted CI,
  and templates ship no `.github/`.
- Every template's own gate is `nix flake check`, so any host can run it the same way.
- Owner items are GitHub issues, see `~/src/agents/docs/issue-tracking.md`.
- Conventional Commits.
