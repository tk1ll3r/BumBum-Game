cmake_minimum_required(VERSION 3.20)
project(BumChiuIOS LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

option(BUMCHIU_BUILD_TESTS "Build the platform-independent core smoke test" ON)
option(BUMCHIU_STANDALONE_IOS "Build an unsigned UIKit iOS shell without Cocos2d-x" OFF)
set(COCOS2DX_ROOT "" CACHE PATH "Path to the pinned Cocos2d-x source tree")
set(COCOS2DX_LIBRARIES "" CACHE STRING "Cocos2d-x libraries or targets for the iOS app")

set(BUMCHIU_CORE_SOURCES
    BumChiu/Classes/Core/GameRuntime.cpp
    BumChiu/Classes/Core/IOSAssetProvider.cpp
    BumChiu/Classes/Core/LuaRuntime.cpp
    BumChiu/Classes/Core/BackendConfig.cpp
    BumChiu/Classes/Core/BattleEngine.cpp
)

add_library(BumChiuCore STATIC ${BUMCHIU_CORE_SOURCES})
target_include_directories(BumChiuCore PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/BumChiu/Classes/Core
)

if(APPLE)
    enable_language(OBJC OBJCXX)
    # Cocos2d-x 3.17 still uses std::binary_function, which libc++ hides
    # when compiling as C++17 on modern Xcode toolchains.
    add_compile_definitions(_LIBCPP_ENABLE_CXX17_REMOVED_UNARY_BINARY_FUNCTION=1)
    if(NOT BUMCHIU_STANDALONE_IOS AND NOT COCOS2DX_ROOT)
        message(FATAL_ERROR "Set COCOS2DX_ROOT to a Cocos2d-x 3.17 compatible source tree")
    endif()

    if(COCOS2DX_ROOT AND NOT BUMCHIU_STANDALONE_IOS)
        set(COCOS2DX_ROOT_PATH "${COCOS2DX_ROOT}" CACHE PATH "Cocos2d-x root" FORCE)
        set(ENGINE_BINARY_PATH "${CMAKE_BINARY_DIR}/cocos-engine" CACHE PATH "Cocos2d-x build directory" FORCE)
        set(BUILD_LUA_LIBS ON CACHE BOOL "Build Cocos2d-x Lua bindings" FORCE)
        set(BUILD_JS_LIBS OFF CACHE BOOL "Build Cocos2d-x JavaScript bindings" FORCE)
        set(BUILD_TESTS OFF CACHE BOOL "Skip Cocos2d-x test targets" FORCE)
        set(CMAKE_MODULE_PATH "${COCOS2DX_ROOT}/cmake/Modules" ${CMAKE_MODULE_PATH})
        if(IOS)
            # The 3.17 audio CMake list forces its iOS .m files to LANGUAGE C.
            # Patch that temporary checkout before it is added to this build.
            set(COCOS_AUDIO_CMAKE "${COCOS2DX_ROOT}/cocos/audio/CMakeLists.txt")
            file(READ "${COCOS_AUDIO_CMAKE}" COCOS_AUDIO_CMAKE_TEXT)
            string(REPLACE "PROPERTIES LANGUAGE C" "PROPERTIES LANGUAGE OBJC"
                COCOS_AUDIO_CMAKE_TEXT "${COCOS_AUDIO_CMAKE_TEXT}")
            file(WRITE "${COCOS_AUDIO_CMAKE}" "${COCOS_AUDIO_CMAKE_TEXT}")

            # Newer iOS SDKs expose iconv_t as an opaque pointer type while
            # Cocos2d-x 3.17 stores the handle as void*.
            set(COCOS_FONT_ATLAS_CPP "${COCOS2DX_ROOT}/cocos/2d/CCFontAtlas.cpp")
            file(READ "${COCOS_FONT_ATLAS_CPP}" COCOS_FONT_ATLAS_TEXT)
            string(REPLACE "iconv_close(_iconv)" "iconv_close((iconv_t)_iconv)"
                COCOS_FONT_ATLAS_TEXT "${COCOS_FONT_ATLAS_TEXT}")
            string(REPLACE "iconv(_iconv," "iconv((iconv_t)_iconv,"
                COCOS_FONT_ATLAS_TEXT "${COCOS_FONT_ATLAS_TEXT}")
            file(WRITE "${COCOS_FONT_ATLAS_CPP}" "${COCOS_FONT_ATLAS_TEXT}")

            set(COCOS_AUDIO_CACHE_H "${COCOS2DX_ROOT}/cocos/audio/apple/AudioCache.h")
            file(READ "${COCOS_AUDIO_CACHE_H}" COCOS_AUDIO_CACHE_TEXT)
            string(REPLACE "#include <vector>" "#include <vector>\n#include <functional>"
                COCOS_AUDIO_CACHE_TEXT "${COCOS_AUDIO_CACHE_TEXT}")
            file(WRITE "${COCOS_AUDIO_CACHE_H}" "${COCOS_AUDIO_CACHE_TEXT}")
        endif()
        include("${COCOS2DX_ROOT}/cmake/Modules/CocosBuildSet.cmake")
        add_subdirectory("${COCOS2DX_ROOT}/cocos" "${ENGINE_BINARY_PATH}/cocos/core")
        if(IOS)
            # Cocos2d-x 3.17 marks these .m files as C in its generic CMake
            # list. They import Foundation and must use the Objective-C
            # compiler on iOS.
            set_source_files_properties(
                "${COCOS2DX_ROOT}/cocos/audio/ios/CDAudioManager.m"
                "${COCOS2DX_ROOT}/cocos/audio/ios/CDOpenALSupport.m"
                "${COCOS2DX_ROOT}/cocos/audio/ios/CocosDenshion.m"
                "${COCOS2DX_ROOT}/cocos/audio/ios/SimpleAudioEngine_objc.m"
                PROPERTIES LANGUAGE OBJC)
        endif()
    endif()

    add_executable(BumChiu
        BumChiu/Classes/App/main.mm
        BumChiu/Classes/App/AppDelegate.mm
        BumChiu/Classes/App/GameViewController.mm
        BumChiu/Classes/App/CocosBootstrap.mm
        BumChiu/Classes/Platform/IOSPlatformBridge.mm
        BumChiu/Classes/Platform/IOSProviders.mm
        BumChiu/Classes/Platform/IOSNetworkTransport.mm
    )
    file(GLOB_RECURSE BUMCHIU_RESOURCE_FILES CONFIGURE_DEPENDS
        "${CMAKE_CURRENT_SOURCE_DIR}/Resources/*")
    # Keep the APK's directory layout inside the iOS bundle. iOS bundles are
    # flat at the top level, so CMake strips the leading Resources component
    # while preserving the nested path below it.
    foreach(resource_file IN LISTS BUMCHIU_RESOURCE_FILES)
        file(RELATIVE_PATH resource_relative
            "${CMAKE_CURRENT_SOURCE_DIR}/Resources" "${resource_file}")
        get_filename_component(resource_directory "${resource_relative}" DIRECTORY)
        if(resource_directory STREQUAL "." OR resource_directory STREQUAL "")
            set(resource_location "Resources")
        else()
            set(resource_location "Resources/${resource_directory}")
        endif()
        set_source_files_properties("${resource_file}"
            PROPERTIES MACOSX_PACKAGE_LOCATION "${resource_location}")
    endforeach()
    target_sources(BumChiu PRIVATE ${BUMCHIU_RESOURCE_FILES})
    target_include_directories(BumChiu PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/BumChiu/Classes/Core
        ${CMAKE_CURRENT_SOURCE_DIR}/BumChiu/Classes/Platform
    )
    if(COCOS2DX_ROOT)
        target_include_directories(BumChiu PRIVATE
            ${COCOS2DX_ROOT}/cocos
            ${COCOS2DX_ROOT}/external
            # The Lua binding target keeps these directory-level include paths
            # private.  The app includes CCLuaEngine.h directly, so expose the
            # same LuaJIT headers to the application target as well.
            ${COCOS2DX_ROOT}/external/lua
            ${COCOS2DX_ROOT}/external/lua/luajit/include
            ${COCOS2DX_ROOT}/external/lua/tolua
        )
    endif()
    target_link_libraries(BumChiu PRIVATE BumChiuCore
        "-framework Foundation"
        "-framework UIKit"
        "-framework StoreKit"
    )
    if(COCOS2DX_LIBRARIES)
        target_link_libraries(BumChiu PRIVATE ${COCOS2DX_LIBRARIES})
    elseif(COCOS2DX_ROOT AND NOT BUMCHIU_STANDALONE_IOS)
        target_link_libraries(BumChiu PRIVATE cocos2d luacocos2d)
    endif()
    if(COCOS2DX_ROOT AND NOT BUMCHIU_STANDALONE_IOS)
        target_compile_definitions(BumChiu PRIVATE BUMCHIU_HAS_COCOS2DX=1)
    endif()
    if(BUMCHIU_STANDALONE_IOS)
        target_compile_definitions(BumChiu PRIVATE BUMCHIU_STANDALONE_IOS=1)
    endif()
    set_target_properties(BumChiu PROPERTIES CLANG_ENABLE_OBJC_ARC YES)
    set_target_properties(BumChiu PROPERTIES
        MACOSX_BUNDLE TRUE
        OUTPUT_NAME "BumBum-Game"
        MACOSX_BUNDLE_BUNDLE_NAME "BumBum-Game"
        MACOSX_BUNDLE_GUI_IDENTIFIER "vn.bumchiu.game"
        MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Config/Info.plist"
    )
endif()

if(BUMCHIU_BUILD_TESTS)
    enable_testing()
    add_executable(bumchiu_core_smoke tests/core_smoke.cpp)
    target_link_libraries(bumchiu_core_smoke PRIVATE BumChiuCore)
    add_test(NAME bumchiu_core_smoke
        COMMAND bumchiu_core_smoke
            "${CMAKE_CURRENT_SOURCE_DIR}/../analysis/apk-unpacked/assets/ppyzres")
endif()
