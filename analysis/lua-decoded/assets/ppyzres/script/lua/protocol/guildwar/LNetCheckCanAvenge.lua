--region LNetCheckCanAvenge.lua
--Author : mw
--Date   : 2016/3/15
--公会战复仇
LNetCheckCanAvenge = class("LNetCheckCanAvenge", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetCheckCanAvenge)

local m = LNetCheckCanAvenge
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_CheckCanAvenge
--发送时使用的属性
m.sRecordId = 0
--接收时使用的属性
m.rCanRob     =0   -- 0不可能复仇，1可以复仇,2已复仇


-- 接受协议处理
function LNetCheckCanAvenge:lOnRecvBuf(buf)
     self.rCanRob         = readByte(buf)
end

-- 发送协议处理
function LNetCheckCanAvenge:lOnSendBuf(buf)
    writeInt(buf,self.sRecordId)
end

--endregion
