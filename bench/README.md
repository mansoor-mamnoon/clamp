# Speed

The median of ten runs each, on a GitHub runner (`ubuntu-24.04`, x86-64), from [this CI run](https://github.com/mansoor-mamnoon/clamp/actions/runs/53045655366). The archives are in [`archives.txt`](archives.txt), and each CI run measures again.

| Archive | clamp | bsdtar | unzip or GNU tar |
| :- | -: | -: | -: |
| cpython.zip | 268 ms | 372 ms | 603 ms |
| gh.zip | 111 ms | 131 ms | 245 ms |
| git.tar.gz | 135 ms | 183 ms | 253 ms |
| git.zip | 145 ms | 214 ms | 309 ms |
| redis.tar.gz | 45 ms | 64 ms | 77 ms |
| ripgrep.zip | 14 ms | 22 ms | 35 ms |
| sqlite.zip | 18 ms | 30 ms | 54 ms |
| tar.tar.gz | 49 ms | 68 ms | 94 ms |
| typescript.tgz | 36 ms | 50 ms | 92 ms |
| zlib.tar.gz | 13 ms | 17 ms | 22 ms |
| zlib.zip | 14 ms | 19 ms | 27 ms |

The race isn't quite even:

- Clamp keeps the whole archive and each unpacked entry in memory. The others need far less, and can read from a pipe.
- Clamp doesn't restore times or owners. The others do more work there.
- The files are in the disk cache, so this says little about a slow disk.

```sh
tools/target/release/trial time target/prove/bin/clamp FILE...
```
