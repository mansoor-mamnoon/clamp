# Vendored: a proved inflate

The five crates here (`format`, `lemmas`, `bytes`, `common`, `inflate`) are the decompression half of
[`rattle/examples/zlib`](https://github.com/rattle-foundation/rattle/tree/8daa83109d30d9ced846248bc12fa9a2cc5f8225/rattle/examples/zlib)
at commit `8daa831`. They are copied without changes, and only the Bazel files are left out.

They are Copyright 2026 Anthropic PBC under the Apache License 2.0 (`LICENSE-APACHE`). `NOTICE-RATTLE` is the
notice of the whole project, `NOTICE` is the one of its `rattle/` folder,
`LICENSE-ZLIB` is the licence of the zlib code that one file adapts, and `LICENSE-ZLIB-NG.md` the one of zlib-ng,
which `common/src/output.rt` is close to. Clamp's MIT licence does not cover this folder.

What Clamp relies on is the contract of `inflate::inflate`: it is total, it never writes past the buffer that
it is given, and what it writes is what a 500-line reference decoder of RFC 1951 would write.
`cargo-rattle prove` checks these proofs again, together with Clamp's own.
