# Local setup

- **Test only what you touched.** Run `cargo test -p <crate> --locked` for the crates you changed and any whose behaviour the change affects. Never run `cargo test --workspace` or `cargo nextest run --workspace` here: the docked PC runs both CI and every session's tests, and a full run holds up all of them. CI runs the whole workspace on every PR, so call a PR done only once CI is green. This overrides the full test run `TESTING.md` and older handoff specs ask for before pushing.
