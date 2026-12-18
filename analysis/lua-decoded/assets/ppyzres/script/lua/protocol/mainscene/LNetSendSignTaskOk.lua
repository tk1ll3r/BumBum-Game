-- regio-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetSendSignTaskOk = class("LNetSendSignTaskOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendSignTaskOk);


local m = LNetSendSignTaskOk;
m.tTaskId = { };
m.tStatus = { };
m.tProgress = { };
m.iDay = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TASK;
m.iSubType = TASK_SendSignTaskListOk;

-- 接受协议处理
function LNetSendSignTaskOk:lOnRecvBuf(buf)
    self.tTaskId = readShorts(buf);
    self.tStatus = readBytes(buf);
    self.tProgress = readShorts(buf);
    self.iDay = readByte(buf);
end

-- 发送协议处理
function LNetSendSignTaskOk:lOnSendBuf(buf)
end

-- endregion
