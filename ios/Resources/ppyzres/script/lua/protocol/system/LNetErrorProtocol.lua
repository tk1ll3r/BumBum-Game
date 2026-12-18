-- region LNetErrorProtocol.lua
-- Author : wm
-- Date   : 2015/7/1
-- 此文件由[BabeLua]插件自动生成

LNetErrorProtocol = class("LNetErrorProtocol", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetErrorProtocol)


local m = LNetErrorProtocol 

-- 定义变量

m.iCode = 0;
m.sCause = "";

-- 定义主协议和子协议
m.iMainType = MAIN_ERROR
m.iSubType = ERROR_ProtocolError 

-- 接受协议处理
function LNetErrorProtocol:lOnRecvBuf(buf)
    self.iCode = readInt(buf);
    self.sCause = g_lglobal:lParseErrorCause(readString(buf));
end

-- 发送协议处理
function LNetErrorProtocol:lOnSendBuf(buf)

end


-- endregion