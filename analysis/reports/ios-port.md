# iOS port status

## Implemented

- CMake-based iOS project foundation under `ios/`
- C++ platform-neutral runtime and MVP scene state machine
- Lua entry preparation and optional Cocos2d-x Lua executor hook
- Asset provider with `ppyzres` path normalization and alpha-mask fallback
- Server profile and account/billing endpoint configuration
- iOS platform, auth, payment, analytics and TCP transport boundaries
- Cocos2d-x bootstrap hook
- Deterministic local PVE battle scaffold
- All 7,536 extracted `ppyzres` files staged under `ios/Resources/ppyzres`
- Cocos2d-x 3.17 fetched locally under `third_party/cocos2d-x`

## Verification

- Linux CMake core build passed
- CTest core smoke test passed
- Staged asset validation passed with 7,536 files

## Remaining integration work

- Set `COCOS2DX_ROOT` on macOS or let the GitHub workflow fetch Cocos2d-x 3.17.
- Replace the debug auth provider with the production iOS account adapter.
- Connect the TCP transport to the recovered packet framing and protocol code.
- Replace the deterministic battle scaffold with decoded Lua and native battle behavior.
- Add StoreKit product identifiers and receipt verification.
- Configure Apple signing, app capabilities, APNs and third-party SDK keys.

The recovered Android `.so` files remain evidence. They are not linked into
the iOS target. Their behavior must be reimplemented in portable C++.
