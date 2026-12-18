-- region lNetGetEventList.lua
-- Author : mw
-- Date   : 2015/8/7
-- 获取公会列表

lNetGetEventList = class("lNetGetEventList", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetGetEventList)

local m = lNetGetEventList

-- 定义变量

m.tId = { }
m.tType = { };
m.sParam = { };
m.tTime = { };
m.iNowPage = 0;
m.iTotalPage = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildEventList 

-- 接受协议处理
function lNetGetEventList:lOnRecvBuf(buf)
    self.tId = readInts(buf);
    self.tType = readBytes(buf);
    self.sParam = readStrings(buf);
    self.tTime = readStrings(buf);
    self.iNowPage = readByte(buf);
    self.iTotalPage = readByte(buf);
    
    for k, v in pairs(self.sParam) do
        self.sParam[k] = g_lglobal:lParseErrorCause(v, true)
    end
end

-- 发送协议处理
function lNetGetEventList:lOnSendBuf(buf)
    writeByte(buf, self.iNowPage);
end
-- endregion
