<p align="center"><picture><img src="docs/img/logo.svg" alt="clamp" width="300"></picture></p>

<p align="center"><b>A safe <code>unzip</code> and <code>untar</code> for files you don't trust.</b><br>Its safety rules are proofs you can read.</p>

<p align="center"><a href="docs/demo/demo.mp4"><img src="docs/demo/demo.gif" width="900" alt="A terminal: one curl command installs clamp. 'clamp check holiday-photos.zip' refuses a file that would replace .bashrc and a link that points outside. 'clamp x holiday-photos.zip' extracts the three photos and nothing else."></a></p>

```sh
curl -fsSL https://raw.githubusercontent.com/mansoor-mamnoon/clamp/main/install.sh | sh    # Linux
clamp x photos.zip                                                                         # extract
```

[Windows, Mac and Docker](#install)

Clamp extracts zip, tar, tar.gz and gz files from strangers, and from your AI agent. A malicious archive can't write outside the folder you chose (Zip Slip, path traversal), can't fill your disk (zip bombs), and can't crash the reader. The rules for names, link targets and sizes are proved, for every possible input. The steps that apply them are partly proved and partly tested, and [the table](#what-is-proved) says which.

Clamp is written in [Rattle](https://github.com/rattle-foundation/rattle), a language like Rust whose compiler checks proofs about the code. If you break one of the proved rules, `cargo-rattle prove` refuses the program.

> **Status: 0.1.2.** It is new. It runs on Linux and Windows, and on a Mac through Docker.

## Install

**Linux x86-64:** one file with no dependencies, into `~/.local/bin`:

```sh
curl -fsSL https://raw.githubusercontent.com/mansoor-mamnoon/clamp/main/install.sh | sh
```

**Windows:** take `clamp-x86_64-windows-unproved.exe` from [the releases](https://github.com/mansoor-mamnoon/clamp/releases/latest), and rename it to `clamp.exe`. It is built without proofs.

**Mac, or anything with Docker:** the image has the proved Linux program and its licenses, and nothing else.

```sh
docker run --rm --platform linux/amd64 -v "$PWD:/work" ghcr.io/mansoor-mamnoon/clamp x photos.zip
```

CI signs what it builds: `gh attestation verify FILE --repo mansoor-mamnoon/clamp`.

## What is proved

| | Guarantee | How |
| :- | :- | :- |
| **G1** | Every path that Clamp writes is inside the target folder. No `..`, absolute path, drive letter or `\\server\share`. | Proved for every name, and each call in `fs.rt` that makes something inside the target folder needs that proof |
| **G2** | The bytes written never exceed `--max-size` (1 GiB), and no entry unpacks to more than `--max-ratio` times its size (1000). | Counting and unpacking proved, and that all files of a run together stay under the limit that `run` is given. [What that rests on](ARCHITECTURE.md#how-a-rule-reaches-the-disk) |
| **G3** | The zip, tar and gzip readers never panic, never read outside their buffer, never overflow a number, and always end. | Proved for every input |
| **G4** | Links are refused. With `--links=inside`, a symlink is made only if its target is inside the target folder, and never written through. | The rule for targets proved. That each link gets its own target, and that links come last, tested |
| **G5** | Names that Windows or macOS would change are refused: `CON`, `nul.txt`, `a.`, `file:stream`, and two entries that differ only by case or Unicode form. | Single names proved, clashes tested |

`clamp guarantees G1` shows a guarantee with its contract, and the file and line it comes from.

### What is not proved

- **That the system does what a call says.** Clamp hands the kernel one checked name at a time, relative to an open folder, and never follows a link. If another program changes the target folder at the same moment, the proofs say nothing about it.
- **That the list of names in G5 is complete.** It has what we know of. The proof says that Clamp follows it.
- **That two entries never land on one file.** This check is tested, not proved.
- **That nothing goes around `src/fs.rt`.** The contracts are on its functions. Code elsewhere in `src` that called the system by itself would still prove. [The full list](ARCHITECTURE.md#how-a-rule-reaches-the-disk) of such mistakes is short.
- **That the command line hands on your options.** If `main` passed a wrong `--max-size`, the proofs would hold for that wrong number.
- **Memory.** Clamp keeps the archive and one unpacked entry in memory (for `.tar.gz`, the whole tar).
- **The output and the agent hook** have no contracts. `clamp hook install` writes the agent's settings file, which is the one file that Clamp changes outside of a target folder.
- **Any build but the proved one.** Only the Linux x86-64 program comes out of the proving compiler. The Windows program is the same source, built without proofs, and passes the same attack corpus.
- **The proof checker itself.** It's part of Rattle, which is young, and nobody independent has audited it.

## Use it

```sh
clamp x photos.zip              # into ./photos/, which must not exist yet
clamp x photos.zip -C there     # into ./there/
clamp check photos.zip          # say what would be refused, and write nothing
clamp ls photos.zip             # names, sizes, ratios
```

| Option | | Default |
| :- | :- | :- |
| `--max-size N` | Most bytes to write, such as `500m` or `4g` | `1g` |
| `--max-ratio N` | Most that an entry may expand | `1000` |
| `--max-files N` | Most entries | `250000` |
| `--links refuse\|inside` | Make no links, or those that stay inside | `refuse` |
| `--json` | A line of JSON for each entry ([format](docs/JSON.md)) | |

The exit status is 0 if everything was extracted, 2 if something was refused, and 1 for an error, such as a damaged archive. Of an archive whose list of entries is damaged, Clamp extracts nothing.

It reads `.zip` (stored and deflate, zip64), `.tar` (ustar, pax, GNU long names), `.tar.gz` and `.gz`. It doesn't read 7z, rar, xz, zstd, bzip2 or encrypted entries. It never writes over a file, and doesn't restore owners or times.

**Good archives that Clamp refuses parts of:** source trees with links (use `--links=inside`), names that differ only by case (the Linux kernel has 16 such files, and Clamp refuses the second of each pair), names with `:` such as `Foo::Bar.3pm`, and files that are almost all zeros, which can go over the ratio (raise `--max-ratio`).

## With a coding agent

```sh
clamp hook install claude       # writes .claude/settings.json in this folder
clamp hook install codex        # writes .codex/hooks.json
```

When the agent runs `unzip X` or `tar -xf X`, the hook checks X first. If it's bad, the command is blocked, and the agent is told why and to use `clamp x X`.

This catches mistakes. It is no firewall: it splits the command in the simplest way, and lets through what it doesn't understand. Codex asks you to trust a new hook first (`/hooks`). The Codex format comes from its documentation and hasn't been tried in Codex itself.

## Build it

You need [Rattle 0.1.0-preview.4](https://github.com/rattle-foundation/rattle/releases) on Linux x86-64, and about two minutes.

```sh
cargo-rattle prove              # proves everything, and makes target/prove/bin/clamp
```

`cargo-rattle build --release` is faster and proves nothing.

## Tested, too

Each push proves everything from nothing, then runs these on the program that the proof made:

- **Attacks.** [`corpus/evil`](corpus/evil) has 50 archives that try known attacks: Zip Slip, a write through a symlink, CVE-2025-8088, CVE-2025-62518, zip bombs, and broken headers. A tool extracts each one and compares the disk before and after.
- **Real archives.** Git, CPython, Redis and others, as zip and tar.gz, come out the same as from `bsdtar`, file by file.
- **Speed.** Faster than `bsdtar` and `unzip` on the 11 archives we time, at the cost of memory. [The numbers](bench/README.md).
- **Fuzzing.** Changed copies of the attack archives: no crash, and nothing outside the target folder.

```sh
cd tools && cargo-rattle build --release && cd ..
tools/target/release/corpus run target/prove/bin/clamp corpus/evil
```

**Please try to break it.** An archive that makes Clamp write outside its folder is the best bug report we can get. [Open an issue](https://github.com/mansoor-mamnoon/clamp/issues).

## More

- [ARCHITECTURE.md](ARCHITECTURE.md): how it's built, and what each proof rests on
- [docs/JSON.md](docs/JSON.md): the output for programs

[MIT](LICENSE). The DEFLATE decoder in [`vendor`](vendor) comes from the Rattle project, under Apache 2.0.
