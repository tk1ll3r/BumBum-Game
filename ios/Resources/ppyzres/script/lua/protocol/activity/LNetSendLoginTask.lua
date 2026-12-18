-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetSendLoginTask = class("LNetSendLoginTask ", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendLoginTask);

local m = LNetSendLoginTask;

m.iTaskId = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TASK;
m.iSubType = TASK_Send7DayLoginTask;

-- 接受协议处理
function LNetSendLoginTask:lOnRecvBuf(buf)
    self.iTaskId = readInt(buf);
end

-- 发送协议处理
function LNetSendLoginTask:lOnSendBuf(buf)

end
-- endregion
