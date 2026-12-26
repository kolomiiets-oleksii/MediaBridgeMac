# Contributing

1. Open an issue first for anything larger than a small fix.
2. Fork, then branch from `main`.
3. Run `swift test`, and `swift build` in `Example/`. Format with `swift format -i -r Sources Tests Example Package.swift`; CI checks it.
4. Open a pull request and add a line to `CHANGELOG.md` under `Unreleased`.

Public symbols need a doc comment. Unit tests cover logic (queries, caching, parsing) and use a stub engine, so they run without a Music library.
