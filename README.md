# Fast Functions compiler kit for Phoenix BASIC

The compiler files [Phoenix BASIC](https://tcksoft.itch.io) uses for its Fast Functions, which turn a game's Functions into
native code. Phoenix can download them for you, or you can do it by hand.

You only need them if you make games with Phoenix and want Fast Functions. People who play the games never do.

## By hand

1. On the Releases page, download the kit for the computer you are working on.
2. Unzip it into the `compiler` folder beside Phoenix.
3. In Phoenix, switch on Program > Fast Functions.

One kit builds for Windows, Linux, the Mac and the web.

| Kit | For |
|---|---|
| `phoenix-fast-kit-windows-x64-llvm-23.1.7.zip` | Phoenix on 64-bit Windows |

Linux and Mac kits are on their way.

## What is in it

`clang` (the C compiler) and `lld` (the linker), unchanged, from the LLVM Project's release:
https://github.com/llvm/llvm-project/releases/tag/llvmorg-23.1.7

The Windows files are LLVM's own, taken out of its package. LLVM's Linux and Mac programs need newer or extra things on the
computer, so those kits are built from LLVM's source instead (`build.sh`). Every kit is tried before it is put here: `check.sh`
compiles for all the systems, and `load.py` runs the result. The Releases page shows each file's SHA-256, and Phoenix checks it.

## Licence

clang and lld are part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions. The full text is in
`LICENSE.TXT`, here and in each kit. This repository is not made or endorsed by the LLVM Project.
