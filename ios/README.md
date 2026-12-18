# Bùm Chíu iOS port

This is the iOS port foundation for the reverse-engineered Bùm Chíu client.
The game logic remains Lua and the rendering/runtime target is Cocos2d-x.
The Android ARM shared objects are evidence only and are not linked into this
project.

## Dependencies

- macOS with Xcode and an iOS SDK
- Cocos2d-x 3.17 source tree, or a compatible fork exposing the legacy CCB and
  armature APIs used by the client
- Cocoa Touch frameworks
- A valid Apple signing team for device builds
- `Config/Debug.xcconfig` enables the local MVP login path.
- `Config/Release.xcconfig` requires the real iOS auth, payment and backend adapters.

Set `COCOS2DX_ROOT` to the Cocos2d-x source tree. The CMake project can then
be generated as an Xcode project on macOS.
Set `COCOS2DX_LIBRARIES` to the built Cocos2d-x iOS library targets or paths.

## Stage game data

From the repository root on macOS or Linux:

```bash
python3 ios/scripts/stage_assets.py \
  --source analysis/apk-unpacked/assets/ppyzres \
  --destination ios/Resources/ppyzres \
  --lua-mode decoded
python3 ios/scripts/validate_stage.py ios/Resources/ppyzres
```

The script copies the extracted `ppyzres` tree and preserves the original
relative paths. It does not contact the original game servers.

## Generate an Xcode project on macOS

```bash
cmake -S ios -B ios/build -G Xcode \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT=iphoneos \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCOCOS2DX_ROOT="$COCOS2DX_ROOT"
  -DCOCOS2DX_LIBRARIES="cocos2d;lua"
cmake --build ios/build --config Debug
```

The Linux workspace cannot run Xcode or sign an iOS application. The C++ core
can still be syntax-checked locally with the standalone CMake target.

## GitHub Actions

The workflow `.github/workflows/BumBum-Game.yml` runs core validation on Ubuntu
and builds an unsigned arm64 iOS app on a macOS runner. The default GitHub
artifact is `BumBum-Game-ios-unsigned`.

The macOS workflow fetches Cocos2d-x 3.17 into the runner and configures the
full engine build through `COCOS2DX_ROOT`. Apple signing still requires
certificates, provisioning profiles and App Store credentials stored as GitHub
Actions secrets.

For local builds, either keep the cloned engine at
`third_party/cocos2d-x` and pass that path as `COCOS2DX_ROOT`, or provide a
compatible Cocos2d-x fork.

The generated bundle is named `BumBum-Game.app`.

## Current implementation boundary

The project contains the platform interfaces, MVP state machine, asset staging,
server profile configuration and iOS adapter boundaries. The recovered native
Android binary is not source code. Native gameplay methods still need to be
implemented against the Cocos2d-x API and verified on an iOS device.
