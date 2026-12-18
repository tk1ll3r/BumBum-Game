# Bùm Chíu static reverse report

## Evidence

- APK `/home/tk1ll3r/Thuong/BumBum/Bùm+Chíu_1.0.0_APKPure.apk`
- APK SHA-256 `a4b626fce03cbadabfb7c7d06edfbd7f0c5d876a85e66fedc74cde548c4c164b`
- ZIP entries `8415`
- Uncompressed bytes `190024832`
- Package `com.vtcmobile.genkihero`
- Version `1.0.0`, version code `7`

## Coverage

- Java source files dumped `2625`
- Lua modules indexed `542`
- Lua to asset references `307`
- Asset files indexed `7536`
- CCBI files indexed `1038`
- CCBI dependency references resolved `11115`
- CCBI dependency references unresolved `50`
- Native libraries indexed `2`

## Architecture

The APK uses Android Java as a Cocos2d-x bridge. Gameplay, UI, protocol and
asset loading are distributed across decoded Lua and `libcocos2dcpp.so`.
The Java entry point is `com.wsg.dnd.dnd`.

## Static-analysis limits

This report was generated without executing the APK and without contacting
application servers. Decompiler output is an approximation. Native C++ source
cannot be restored exactly from the compiled ARM libraries. Dynamic Lua paths,
reflection and server-provided identifiers can remain unresolved.
