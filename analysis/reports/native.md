# Native analysis

- Native libraries 2
- Recovered symbol/function labels 24025
- ARM libraries `analysis/native/libcocos2dcpp.arm.so` and `analysis/native/libcocos2dcpp.armv7.so`
- Shared disassembly `analysis/native/disassembly.txt`
- Recovered source bundle `analysis/source/native/native_recovered.cpp`
- Lua container decoder is reconstructed in the source bundle.
- Other functions are emitted as address-preserving evidence stubs because the APK contains compiled ARM code rather than original C++ source.

Key native names include `DNDConnectCenter`, `HttpConnection`, `ProtocolReader`, `ProtocolWriter`, `DNDUtil`, `decodeLua`, `DNDScene*`, `DNDSprite` and CCB loader symbols.
