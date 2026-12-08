# Xro CLI on Termux

## Installing Xro (end users)

Xro needs two Termux packages: `opentui` (a bionic-native build of OpenTUI's
native renderer, since the upstream `@opentui/core` prebuilts are musl/glibc
only and won't `dlopen` on Android's bionic libc) and `xro` itself.

```bash
pkg install -y bun
pkg install -y tur-repo   # one-time: subscribes to the ULTRAXAS/TUR apt repo for `opentui`
pkg install -y opentui
pkg install -y xro
```

Then just run:

```bash
xro
```

This should reach the sign-in screen with a correctly rendered logo, prompt
arrow, icons and em dash — no `dlopen`/`__errno_location` error. If glyphs
show up as `â€”`-style mojibake, your Termux has no UTF-8 locale configured;
the `xro` launcher already exports `LANG=en_US.UTF-8`/`LC_ALL=en_US.UTF-8`
automatically when none is set, so this should not happen on current builds.

## Package Details
- **Package**: `xro`
- **Version**: `3.0.3`
- **Description**: `Xro 8.6 Autonomous AI coding agent CLI by ULTRAXAS`
- **Homepage**: `https://ultraxas.com`
- **License**: `Apache-2.0`
- **Runtime Dependencies**: `bun`, `opentui` (both available via Termux/TUR repositories)
- **Architecture**: `all` and `aarch64` .debs are both built; the `all` variant is a
  platform-independent JS/asset bundle executed by Termux's native `bun`, so it is the
  one actually installed (`aarch64` is built for completeness/future native pieces).

## How the `.deb` is produced

`packages/xro/build.sh` in this directory is **not** a from-source build: it downloads
and re-extracts the prebuilt `xro_<version>_all.deb` that ULTRAXAS already builds and
hosts at `https://ultraxas.com/termux/`, via `apps/cli/script/build-termux.ts`
(`bun run build:termux` from `apps/cli`). That script bundles the CLI with Bun
(`target: "bun"`), which bakes in the `@opentui/core` bun patch
(`patches/@opentui%2Fcore@0.4.3.patch`) adding an `android` branch to the native
resolver that loads `$PREFIX/lib/libopentui.so` (installed by the `opentui` package)
instead of the musl/glibc prebuilts — so the shipped bundle needs no further patching
at install time. The launcher it writes also sets `LANG`/`LC_ALL` to a UTF-8 locale if
none is already set.

The `opentui` package itself (bionic-native `libopentui.so`, built from OpenTUI's Zig
source for `aarch64-linux-android`) lives in the ULTRAXAS TUR fork at
`tur/opentui/build.sh` (and the from-source `xro` recipe at `tur/xro/build.sh`), not in
this directory — this directory only has the "repackage our own published .deb" recipe
used for `pkg install xro` from ULTRAXAS's own apt repo, not for a termux-packages PR.

## Submitting to termux/termux-packages (optional, separate effort)

The recipe below is kept for upstreaming to the official Termux repos (so that one day
`pkg install xro` needs no third-party repo at all). It is **not** what currently ships
on `ultraxas.com/termux/` — use the from-source recipe at `tur/xro/build.sh` in the TUR
fork as the basis for any such submission, since `termux-packages` CI builds from source
rather than re-extracting a foreign `.deb`.

1. Fork `termux/termux-packages` on GitHub.
2. Clone your fork:
   ```bash
   git clone https://github.com/xason0/termux-packages.git
   cd termux-packages
   ```
3. Create a feature branch:
   ```bash
   git checkout -b add-xro-package
   ```
4. Copy the from-source package directories (both `xro` needs `opentui`):
   ```bash
   mkdir -p packages/xro packages/opentui
   cp /home/ultraxas/tur-xro/tur/xro/build.sh packages/xro/
   cp /home/ultraxas/tur-xro/tur/opentui/build.sh packages/opentui/
   cp /home/ultraxas/tur-xro/tur/opentui/android-bionic.patch packages/opentui/
   ```
5. Test build inside the Termux Docker environment:
   ```bash
   ./scripts/run-docker.sh ./build-package.sh opentui
   ./scripts/run-docker.sh ./build-package.sh xro
   ```
6. Commit and create Pull Request:
   ```bash
   git add packages/xro packages/opentui
   git commit -m "xro, opentui: new packages at version 3.0.3 / 0.4.3"
   gh pr create --repo termux/termux-packages --title "xro: new package at version 3.0.3" --body "Xro is an advanced autonomous coding agent CLI developed by ULTRAXAS. Depends on the new opentui package (bionic-native OpenTUI renderer) in the same PR."
   ```

Once merged by the Termux maintainers, users will be able to run `pkg install xro` directly without adding any third-party repository.
