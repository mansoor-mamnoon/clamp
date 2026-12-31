- `clamp-x86_64-linux` is the program that the proving compiler made. `proof.txt` is what it said.
- `clamp-x86_64-windows-unproved.exe` is the same source, built **without proofs**, because Rattle can't prove Windows programs yet. It passes the attack corpus on Windows.
- `SHA256SUMS` has their checksums. `gh attestation verify FILE --repo mansoor-mamnoon/clamp` shows that CI built a file from this source.

[What is proved, and what is not](https://github.com/mansoor-mamnoon/clamp#what-is-proved)
