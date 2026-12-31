---
name: clamp
description: Extract or inspect zip, tar, tar.gz and gz archives safely. Use this instead of unzip, tar -x or bsdtar for any archive that the user didn't make, such as a download, an attachment or a dependency.
---

# Extracting archives with clamp

- `clamp check FILE` says what is wrong with an archive, and writes nothing.
- `clamp x FILE` extracts into a new folder named after the archive. `clamp x FILE -C DIR` extracts into DIR.
- `clamp ls FILE` lists the entries.
- Add `--json` for one JSON object on each line.

Exit status: 0 everything was extracted, 2 something was refused, 1 error.

## When something is refused

Clamp refuses entries that would leave the folder, fill the disk, or turn into another file on another system. The other entries are still extracted.

1. Tell the user which entries were refused, and why. The output says both.
2. Don't get the refused entries out with another tool unless the user, who has seen the reason, asks for that.
3. If the reason is `is a link`, the archive may be fine. `--links=inside` makes the links that stay in the folder.
4. If the reason is `expands too much` or `over the size limit`, and the user trusts the archive, raise `--max-ratio` or `--max-size`.
