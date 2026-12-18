--region NewFile_1.lua
--Author : sevenstarsok
--Date   : 2014/11/30
--此文件由[BabeLua]插件自动生成

--创建一个网络协议类
LNetTaskTiroOk = class("LNetTaskTiroOk", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetTaskTiroOk);


local m = LNetTaskTiroOk;

--定义变量
m.tIds = {};
m.tLevel = {};
m.tInterfaceId = {};
m.tStep = {};

--定义主协议和子协议
m.iMainType = CMD_MAIN_TASK;
m.iSubType = CMD_TASK_TiroTaskOk;

--接受协议处理
function LNetTaskTiroOk:lOnRecvBuf(buf) 
    self.tIds = readInts(buf);
    self.tLevel = readInts(buf);
    self.tInterfaceId = readInts(buf);
    self.tStep = readInts(buf);
end

--发送协议处理
function LNetTaskTiroOk:lOnSendBuf(buf)
    writeInts(buf, self.tIds);
    writeInts(buf, self.tLevel);
    writeInts(buf, self.tInterfaceId);
    writeInts(buf, self.tStep);
end

--endregion
