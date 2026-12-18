-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGameQueueOk = class("LNetGameQueueOk", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGameQueueOk)

local m = LNetGameQueueOk  

-- 定义变量
-- 存在附件的邮件数量
m.iPlayerNum = 0;
m.isStart = false;

-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPROOM
m.iSubType = BOSSMAPROOM_GameQueueOk 

-- 接受协议处理
function LNetGameQueueOk:lOnRecvBuf(buf)
    self.iPlayerNum = readByte(buf);
    self.isStart = readBool(buf);
end

-- 发送协议处理
function LNetGameQueueOk:lOnSendBuf(buf)
end

-- endregion