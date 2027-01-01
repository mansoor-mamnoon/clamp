# Architecture

![The program in src calls the rules in core, which use the vendored inflate. Only src/fs.rt makes the system calls that extraction changes the disk with.](docs/img/architecture.svg)

Clamp has two crates of its own:

- **`core`** has the rules. It is `#![total]`: the compiler wants a proof that each function ends and never panics, and it can do no input or output.
- **`src`** is the program. It reads the archive, asks `core`, and writes.

## How a rule reaches the disk

The functions in [`src/fs.rt`](src/fs.rt) can't be called with just any bytes:

| Type or proof | Only made by | Which proves | Wanted by |
| :- | :- | :- | :- |
| `SafePath`, `IsSegment` | `path::safe_path`, and for one name `path::check_segment` | It stays inside the target folder, and each part is one plain name (G1, G5) | `enter`, `create`, `symlink`, `hardlink` |
| `Paid` | `Budget::pay` | These bytes fit in what is left of `--max-size` (G2) | `write` |
| `Written` | `fs::open_target` | How many bytes `write` was given for this target folder (G2) | `write` |
| `Target` | `links::resolve` | From the link's folder, it leads to a place inside (G4) | `symlink` |

So `extract.rt` can't make up a safe name or a link target. It can make up paid bytes, with a budget of its own, so `Paid` alone doesn't prove G2. A count does:

- `fs::write` adds to a `Written` before it writes. `open_target` makes one for each target folder that it opens, and nothing else can make or change one.
- `write_file` says that this count grew by no more than what the caller's budget paid.
- `run` says that over all entries the count grew by no more than the `--max-size` it was given. A loop invariant carries that from entry to entry.

Rattle can't state in a contract what an `#[unconfined]` function does to the disk, and all of `src` that extracts is unconfined. So that `fs::write` counts what it writes is something to read, in its few lines.

What a mistake in `src` could still do, with every proof intact:

- `main` could pass on a wrong limit, or open a wrong target folder.
- `run` could pass a wrong `--max-ratio` to `unpack`.
- Code outside `fs.rt` could go around it, with `std::fs` or a system call of its own.
- It could call `make_target` or `open_target` again. Both take plain bytes, since the user names that folder. `make_target` would make a folder anywhere, and `open_target` gives a new count that starts at zero.
- `extract.rt` could put the right bytes under the wrong safe name, or give a link the target of another link. Each target is checked for the folder of its own link.
- It could make links before files. `O_NOFOLLOW` would then still refuse to go through them.

The tests are there for these.

`extract.rt` walks a path itself, with one call of `fs::enter` and so one `openat` with `O_NOFOLLOW` for each folder. Files are made with `O_EXCL`, so nothing that exists is opened for writing, not even a link.

## What happens to an entry

![Read the headers, judge the name, unpack, pay, write. Each step can refuse.](docs/img/entry.svg)

1. **Read.** `zip`, `tar` or `gzip` reads all headers. If any is damaged, Clamp stops before it writes. Zip has two headers for each entry, and they must agree.
2. **Judge.** `judge` applies the rules for names, links and kinds. `taken` refuses an entry that would be the same file as an earlier one on a system that ignores case or Unicode form.
3. **Unpack** into memory, with a limit that comes from the ratio and the budget. The CRC must be right.
4. **Pay.** `Budget::pay` counts the bytes. If they don't fit, Clamp stops, and the file isn't made.
5. **Write.** Files and folders come first, then links, so there is no link yet that a file could go through.

`clamp check` does the same without the last step.

## Files

| File | What it does |
| :- | :- |
| [`core/specs/Lib.antt`](core/specs/Lib.antt) | What "inside" and "a plain name" mean. **Read this first**: the proofs are worth what these say. |
| [`core/src/path.rt`](core/src/path.rt) | Names to paths (G1, G5) |
| [`core/src/links.rt`](core/src/links.rt) | Targets of links (G4) |
| [`core/src/budget.rt`](core/src/budget.rt), [`unpack.rt`](core/src/unpack.rt) | Sizes (G2) |
| [`core/src/zip.rt`](core/src/zip.rt), [`tar.rt`](core/src/tar.rt), [`gzip.rt`](core/src/gzip.rt) | Readers (G3) |
| [`core/src/taken.rt`](core/src/taken.rt), [`fold.rt`](core/src/fold.rt), `tables.rt` | Entries that clash (G5), with data from Unicode 17 |
| [`core/src/judge.rt`](core/src/judge.rt), [`why.rt`](core/src/why.rt) | One verdict for each entry, and its reason |
| [`core/proofs`](core/proofs) | Loop invariants, and proofs that the compiler doesn't find alone |
| [`src/fs.rt`](src/fs.rt) | Every system call that extraction makes on the disk |
| [`src/extract.rt`](src/extract.rt) | The steps above |
| [`src/report.rt`](src/report.rt), [`guarantees.rt`](src/guarantees.rt), [`hook.rt`](src/hook.rt), [`main.rt`](src/main.rt) | Output, `clamp guarantees`, the agent hook, the command line |
| [`tools/corpus`](tools/corpus) | Writes and runs the attack corpus. It shares no code with Clamp. |
| [`tools/trial`](tools/trial) | Compares with `bsdtar`, fuzzes, and times |
| [`tools/unicode`](tools/unicode) | Writes `core/src/tables.rt` |
| [`vendor`](vendor) | The Rattle project's proved DEFLATE decoder, unchanged |

## What the proofs rest on

- Rattle's proof checker, compiler, logic and standard library
- The definitions in `core/specs/Lib.antt`
- That Linux does what `openat`, `mkdirat`, `write`, `symlinkat` and `linkat` promise

What `core` is proved to do and what it isn't:

- The readers are proved to be safe, not to be right. That `zip.rt` finds the entries that `unzip` finds is tested.
- `Taken` has no contract, only a proof that it ends without a panic.
- `extract.rt` has contracts for how much is written, and `walk` asks for checked names. That links come last has none.

## Notes on the tools

- `cargo-rattle prove` says "this package is in the Rust dialect". That is because of `tools/`. No crate of the program is.
- In 0.1.0-preview.4, `cargo-rattle status` calls each function of `core` unproved, because it doesn't look into the parts that it splits a large crate's proof into. The proof has them all.
- The Windows program is built from the same source without proofs, since Rattle models only Linux. `std::os::linux` has the same calls there.
- There is no macOS build. Rattle makes no programs for it, and the community's port, rattle-mac, takes only programs of one crate.
