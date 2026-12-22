# Changes from upstream

This is the Asciiverse packaging of [nyancat](https://github.com/klange/nyancat)
by K. Lange: Nyan Cat flying through the terminal on its rainbow (one C99
file on the C library alone). Upstream is the `upstream` remote; the
`asciiverse` branch carries the changes below. University of
Illinois/NCSA Open Source License; upstream keeps the notice at the top of
`src/nyancat.c`, and `LICENSE` here repeats it word for word so the
binary archives carry it.

Built from upstream `master` at `32fd2eb` (2024-04-19, "truetype
support"), which is the 1.5.2 tag (`19f7dca`) plus a refresh-rate option
(`-d`), a 24-bit colour palette (`TERM=truecolor`) and README changes. So
the version here is 1.5.2+20240419.

Debian's one patch (`01-nyancat-debhelper.patch`, Jonathan McCrohan) only
changes the Makefile's install paths, which this build does not use, so it
is not applied; salsa's packaging repo is the `debian` remote.

## Code (`src/nyancat.c`)

- **Any key ends the show.** Standalone, the terminal goes into raw mode
  (no echo, no line editing) and the frame wait polls the keyboard instead
  of sleeping: any key quits. Upstream ignored keys, which echoed over the
  cat, and only Ctrl+C stopped it. Telnet mode is unchanged.
- **Ctrl+C, SIGTERM, SIGHUP and SIGQUIT quit cleanly.** The handlers only
  raise a flag and the main loop finishes, putting back the cursor, the
  tty modes, the screen and the window title. Upstream called `printf` and
  `exit` inside the SIGINT handler, and SIGTERM or SIGHUP killed it with
  the cursor still hidden.
- **The terminal going away ends it.** A hung-up tty (poll reports
  POLLHUP, or a read fails) quits at once instead of drawing into nothing.
  Checked with `tmux kill-server`.
- **The alternate screen.** Standalone with clearing on (the default), the
  cat flies on the alternate screen, so quitting returns to the shell as
  it was. The window title upstream sets is saved first and put back
  (xterm's title stack, `CSI 22;0t` and `CSI 23;0t`).
- **Colour from COLORTERM and any 256color TERM.** Upstream chose its
  palette from `TERM` alone: `tmux-256color`, `screen-256color` and other
  256-colour terminals not named xterm fell back to 16 colours, and 24-bit
  colour needed `TERM=truecolor`. Standalone, `COLORTERM=truecolor` (or
  `24bit`) now picks the 24-bit palette and a `TERM` containing `256color`
  the 256-colour one. Upstream's explicit types (vt220, linux, fallback,
  truecolor and the rest) still win.
- **Window size read safely.** `TIOCGWINSZ` is asked on stdout, then
  stdin, and the last good size is kept when there is no answer (upstream
  used the struct uninitialised when the ioctl failed). The resize handler
  only raises a flag; the loop reads the size (upstream ran the ioctl and
  re-armed `signal` inside the handler).
- **Odd widths painted to the edge.** The cat is drawn two columns a
  pixel, so on an odd width the last column was never painted and kept
  whatever was there; each row now ends filling the rest with the sky.
- **No scrolling in narrow windows.** Below the width of "You have nyaned
  for N seconds!" the line wrapped and scrolled the whole picture up every
  frame; the counter is left out until it fits.
- **One write per frame.** Output is fully buffered and flushed once a
  frame, instead of line by line, so rows don't tear.
- **Telnet negotiation survives `longjmp`.** The terminal type, window
  size and other locals set during option negotiation are `volatile`:
  after the alarm's `longjmp` they could be lost at `-O2` (GCC's
  `-Wclobbered` warned on six of them).
- **Windows.** The console is put in VT mode for the escapes, keys are
  read with `ReadConsoleInput` (Ctrl+C arrives as a key, any key quits),
  the size comes from `GetConsoleScreenBufferInfo` every frame, and with no
  `TERM` the 24-bit palette is used. Telnet mode needs POSIX (`alarm`,
  `SIGALRM`) and says so on Windows.

Checked under ASan and UBSan in tmux: drawing, any key, Ctrl+C as a key,
SIGINT, SIGTERM and SIGHUP (exit 0, echo back on), resizes through 1x1,
2x1, 1x3, 41x7, 33x12, 101x31, 250x80 and back, and `tmux kill-server`.
Telnet mode was fed a client's window size (100x30) and type (xterm) and
drew 100 columns in 256 colours.

## Packaging (`asciiverse/`, `.github/workflows/release.yml`)

- `asciiverse/build.sh` compiles `src/nyancat.c` into `out/`; the compiler
  and flags come from the environment.
- `asciiverse/package.sh` packs the binary with README.md, LICENSE,
  PATCHES.md and the manual page into `dist/nyancat-<target>.tar.gz`
  (`.zip` on Windows).
- `.github/workflows/release.yml` builds on a tag `v*-av.N`: static musl
  Linux (x86_64, aarch64) in Alpine, macOS (Intel and Apple silicon), and
  Windows x86_64 cross-built with MinGW, then attaches the archives and
  SHA256SUMS to a GitHub release.
- `asciiverse/record-preview.sh` records the catalog preview
  (`asciiverse/nyancat.cast`, 100x30, 16 s, 24-bit colour) through tmux
  and asciinema, joining each frame's chunks into one event with
  `asciiverse/cast-join-frames.py` (from lavat).
- `LICENSE`: the licence notice from `src/nyancat.c`, word for word.

- Windows ARM64 (aarch64-pc-windows-gnu, v1.5.2+20240419-av.2): the same Windows build,
  cross-compiled on Linux with llvm-mingw 20261202 (pinned by sha256) beside
  the x64 MinGW build. No source change.
- macOS archives in v1.5.2+20240419-av.2 are carried over unchanged from v1.5.2+20240419-av.1 (Mac
  runners oversubscribed; no Mac-side change).
