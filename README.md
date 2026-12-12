<p align="center">
  <img src="docs/media/icon.png" width="128" alt="Sumi app icon">
</p>

<h1 align="center">Sumi</h1>

<p align="center">
  <a href="https://github.com/rvnztolentino/sumi/releases/latest"><img src="https://img.shields.io/github/v/release/rvnztolentino/sumi?label=release" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License: MIT"></a>
</p>

A small always-on-top video player for macOS that stays out of your way. It plays local MOV
and MP4 files in a screen corner, and can dodge your cursor, tuck against the edge, or let
clicks pass through.

## Install

Download the zip from the [latest release](https://github.com/rvnztolentino/sumi/releases/latest),
unzip it and move Sumi.app to Applications. The app isn't notarized, so on first launch
right click it and choose Open. Requires macOS 14 or later.

## Modes

Pick a mode from the Player menu or the menu bar item. **Hold Option** in any mode to take
back full control, then let go and the mode carries on.

**Normal Player** `⌃⌥⌘N`: an ordinary player. Drag it to any corner, resize it, or collapse it
to a small tab at the edge.

![Normal Player](docs/media/normal-player.gif)

**Lock Player** `⌃⌥⌘L`: clicks pass through to the app underneath, and it fades while your
cursor rests on it.

![Lock Player](docs/media/lock-player.gif)

**Peek Player** `⌃⌥⌘P`: tucks against the edge when your cursor arrives and slides back when
it leaves.

![Peek Player](docs/media/peek-player.gif)

**Avoid Cursor** `⌃⌥⌘A`: moves to the other corner on its side as your cursor gets close.

![Avoid Cursor](docs/media/avoid-cursor.gif)

## Shortcuts

| Shortcut | Action |
| --- | --- |
| `⌃⌥⌘N` `⌃⌥⌘L` `⌃⌥⌘P` `⌃⌥⌘A` | Select a mode |
| `⌃⌥⌘C` | Move to the next corner |
| `⌥` held | Take back control |

The menu bar item always works, even when the player is locked or tucked away.

![The menu bar item](docs/media/menu.png)

## Settings

Sumi remembers its corner, mode, size and collapsed state. Reset Settings in either menu
puts everything back, or from the shell:

```bash
defaults delete com.rvnztolentino.Sumi
```

## Building

Needs Xcode 15 or later, or just the Command Line Tools.

```bash
git clone https://github.com/rvnztolentino/sumi.git && cd sumi
```

```bash
Scripts/build-cli.sh && open build/Sumi.app
```

Or open `Sumi.xcodeproj` in Xcode and press ⌘R. Pass `release` to the script for an
optimised build. The icon is drawn by `Scripts/make-icon.swift`.

## License

MIT. See [`LICENSE`](LICENSE).
