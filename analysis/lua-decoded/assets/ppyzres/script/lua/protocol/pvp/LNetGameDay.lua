-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetGameDay = class("LNetGameDay", function()
    return AbstractData:create();
end );

local m = LNetGameDay;

-- 定义变量
m.iGameDay = 0; 

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_SendGameDay;


table.insert(LProtocol, LNetGameDay)

-- 接受协议处理
function LNetGameDay:lOnRecvBuf(buf)
    self.iGameDay = readByte(buf);
    self.iGameDay = g_lglobal.tConfig.pvp_continue_day - self.iGameDay;
    g_lglobal.iGameDay = self.iGameDay;
end

-- 发送协议处理
function LNetGameDay:lOnSendBuf(buf)

end


-- endregion
