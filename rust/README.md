# rust-template

[![crates.io](https://img.shields.io/crates/v/rust-template.svg)](https://crates.io/crates/rust-template)
[![docs.rs](https://img.shields.io/docsrs/rust-template)](https://docs.rs/rust-template)
[![MSRV](https://img.shields.io/crates/msrv/rust-template)](Cargo.toml)
[![license](https://img.shields.io/crates/l/rust-template.svg)](#license)

A short description of rust-template.

```toml
[dependencies]
rust-template = "0.1"
```

```rust
use rust_template::stats;

assert_eq!(stats::mean(&[1.0, 2.0, 3.0]), Some(2.0));
```

## Development

Everything runs inside the nix dev shell (`nix develop`, or `direnv allow`
once), which provides the pinned toolchain from `rust-toolchain.toml` and
every tool the recipes below need. Without nix, rustup reads the same
`rust-toolchain.toml`; install the extra tools with cargo.

| command            | does                                                   |
|--------------------|--------------------------------------------------------|
| `just check`       | fmt, clippy, tests: the fast pre-push gate             |
| `just test`        | unit, integration, and doc tests                       |
| `just doc --open`  | docs with KaTeX math, as docs.rs renders them          |
| `just cov`         | line coverage via `cargo-llvm-cov` (`cov-html` to browse) |
| `just bench`       | criterion benchmarks                                   |
| `just deny`        | licenses, bans, sources, advisories                    |
| `just semver`      | public api breakage vs the last release                |
| `just ci`          | `nix flake check`: everything ci runs, hermetically    |

`nix flake check` is the single source of truth: fmt (rust, toml, nix),
clippy, tests, docs with `--deny warnings`, cargo-deny, cargo-audit, the
MSRV build, a no-default-features build, coverage, and a benchmark smoke
run. There is no hosted CI: run it on your own machines, before pushing
or as a merge gate on a build host.

### Math in docs

`katex-header.html` is injected into every rustdoc page, both locally
(`just doc`) and on docs.rs (`package.metadata.docs.rs`). Inline math uses
`$...$`, display math `$$...$$`. Rustdoc parses markdown before KaTeX
runs, so write `\\` as `\\\\` and avoid `*` inside math (use `\ast`).

### Releasing

Commits follow [Conventional Commits](https://www.conventionalcommits.org).
To publish a release by hand:

```sh
just ci                      # full gate
just semver                  # public api breakage vs the last release
# bump `version` in Cargo.toml, commit as `chore: release vX.Y.Z`
cargo publish
git tag vX.Y.Z && git push --tags
```

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE))
- MIT license ([LICENSE-MIT](LICENSE-MIT))

at your option.

Unless you explicitly state otherwise, any contribution intentionally
submitted for inclusion in the work by you, as defined in the Apache-2.0
license, shall be dual licensed as above, without any additional terms or
conditions.
