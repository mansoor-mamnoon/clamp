# The video

[`demo.gif`](demo.gif) and [`demo.mp4`](demo.mp4) show a real terminal. [VHS](https://github.com/charmbracelet/vhs) types what is in [`demo.tape`](demo.tape), and each command runs: the installer downloads the released program, and Clamp reads the real [`holiday-photos.zip`](holiday-photos.zip). To record it again:

```sh
docker build --platform linux/amd64 -t clamp-demo docs/demo
docker run --rm --platform linux/amd64 -v "$PWD/docs/demo:/vhs" clamp-demo demo.tape
```

`corpus demo FILE` in [`tools/corpus`](../../tools/corpus) writes the archive. Its pictures are random bytes. It also has a `../../.bashrc` and a link to `/etc/passwd`. Both are harmless.
