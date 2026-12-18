
function ldofile(file)
    file = CCFileUtils:sharedFileUtils():fullPathFromRelativePath("ppyzres/script/lua/" .. file);
    -- 获取系统路径
    return require(file);
end

clscast = tolua.cast
ldofile("lib/extern.lua")
ldofile("lib/utf8.lua")
_ = ldofile("lib/util.lua")
ldofile('lib/bit/bit.lua')
ldofile('lib/b2Math.lua')
ldofile("lib/json.lua")
LWebView = ldofile('lib/webview.lua');

-- for CCLuaEngine traceback
function __G__TRACKBACK__(msg)
    print("----------------------------------------")
    print("LUA ERROR: " .. tostring(msg) .. "\n")
    print(debug.traceback())
    print("----------------------------------------")
end

function cclog(...)
    print(string.format(...))
end


-- 加载lua代码
ldofile("LGlobal.lua");
ldofile("LGameLogic.lua");
ldofile("net/LConnectCenter.lua");

local function main()
    -- 设定LUAGC的拉圾回收参数  
    collectgarbage("setpause", 100)  
    collectgarbage("setstepmul", 5000) 

    if CC_TARGET_PLATFORM ~= CC_PLATFORM_WIN32 then
       cclog = function(...) end
    end


    -- 初始化游戏逻辑类
    if g_lgameLogic ~= nil then
        clscast(g_lgameLogic, "CCObject"):release();
    end
    g_lgameLogic = LGameLogic.new();
    clscast(g_lgameLogic, "CCObject"):retain();
    -- 启动游戏
    g_lgameLogic:lRun();
end

-- 异常处理
xpcall(main, __G__TRACKBACK__);

cclog("lua starup ok");

function lReloadLua()
    LTimeCheckList = { };
    if g_lgameLogic.iUpdateSchedule > 0 then
            CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(g_lgameLogic.iUpdateSchedule);
            g_lgameLogic.iUpdateSchedule = 0;
    end
    g_lglobal.bIsDownload = false;
    local ignoreLib = { io = 1, string = 1, ["jit.util"] = 1, os = 1, debug = 1, coroutine = 1, ["jit.opt"] = 1, jit = 1, bit = 1, table = 1, package = 1, math = 1, ["_G"] = 1, ["lib/extern"] = 1 };
    for k, v in pairs(package.loaded) do
        if (ignoreLib[k] == nil) then
            cclog("reload.." .. k);
            package.loaded[k] = nil;
            package.preload[k] = nil;
        end
    end
    ldofile("LMain.lua");
    lInitGlobal(g_lglobal);
    
end







