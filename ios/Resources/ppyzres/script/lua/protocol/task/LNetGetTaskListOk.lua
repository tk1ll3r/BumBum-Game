-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetTaskListOk = class("LNetGetTaskListOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetTaskListOk);


local m = LNetGetTaskListOk;

-- 定义变量
m.tIds = { };
m.tStatus = { };
m.tProgress = { };
m.tMapId = { };
m.tAtivityPoint = 0;

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_TASK;
m.iSubType = TASK_SendTaskList;

-- 接受协议处理
function LNetGetTaskListOk:lOnRecvBuf(buf)
    self.tIds = readInts(buf);
    self.tStatus = readBytes(buf);
    self.tProgress = readInts(buf);
    self.tMapId = readInts(buf);
    self.tAtivityPoint = readInt(buf);
end

-- 发送协议处理
function LNetGetTaskListOk:lOnSendBuf(buf)
end

-- endregion

