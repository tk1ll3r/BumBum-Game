# Architecture

1. Android launcher `com.wsg.dnd.dnd` loads `cocos2dcpp`.
2. Cocos2d-x invokes the native application and Lua runtime.
3. Lua modules implement UI, battle, protocol, data and network flows.
4. Native code provides JNI, Cocos rendering, socket/HTTP, serialization and Lua loading.
5. Asset groups contain sprite atlases, XML animation, CCBI effects, UI scenes, maps and audio.
