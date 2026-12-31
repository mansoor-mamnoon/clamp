# JSON output

With `--json`, `x`, `check` and `ls` print one JSON object on each line: one for each entry, and a summary at the end. Text for people goes to standard error only, for errors such as a missing file.

`schema` is 1. New fields and new codes may appear without a new number. Anything else that changes gets a new one.

## An entry

```json
{"schema":1,"type":"entry","name":"../../x","kind":"file","size":10,"packed":10,"status":"refused","code":"leaves-folder","reason":"leaves the target folder","guarantee":"G1"}
```

| Field | |
| :- | :- |
| `name` | As in the archive. Bytes that are no UTF-8 are U+FFFD. |
| `kind` | `file`, `folder`, `symlink`, `hardlink`, `special` or `unknown` |
| `size`, `packed` | Bytes, as the archive says |
| `target` | Where a link of a tar points |
| `status` | `ok`, `refused`, or `stopped` if the rest of the archive wasn't looked at |
| `code` | Why it was refused. This is stable. |
| `reason` | The same for people. This may change. |
| `guarantee` | `G1` to `G5`, if one is behind it |

Links are made last, so their lines come last.

## The summary

```json
{"schema":1,"type":"summary","job":"extract","ok":3,"refused":2,"bytes":15,"complete":true}
```

`job` is `extract`, `check` or `list`. `complete` is false if Clamp stopped early or refused the whole archive, and `code` then says why.

## Codes

| Guarantee | Codes |
| :- | :- |
| G1 | `empty-name` `name-too-long` `absolute-path` `leaves-folder` `backslash` `colon` `nul-byte` |
| G2 | `max-size` `max-ratio` `max-files` `wrong-size` `damaged` (entries overlap or are too large) |
| G3 | `damaged` |
| G4 | `link` `link-target` `link-to-nothing` `special-file` `not-a-folder` |
| G5 | `trailing-dot` `trailing-space` `windows-device` `name-clash` |
| none | `encrypted` `unknown-packing` `unknown-kind` `exists` `system` |
