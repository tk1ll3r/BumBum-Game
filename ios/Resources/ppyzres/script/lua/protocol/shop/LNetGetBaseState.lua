-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/21
-- 此文件由[BabeLua]插件自动生成
LNetGetBaseState = class("LNetGetBaseState", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetBaseState)

local m = LNetGetBaseState;


-- 定义主协议和子协议
m.iMainType = MAIN_BATTLEPVE
m.iSubType = BATTLEPVE_GetBuyPower 

-- 接受协议处理
function LNetGetBaseState:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetBaseState:lOnSendBuf(buf)
end


-- endregion
