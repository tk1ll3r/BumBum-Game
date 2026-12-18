-- regio-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetSignComnitTask = class("LNetSignComnitTask", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSignComnitTask);


local m = LNetSignComnitTask;
m.iTaskId = 0;
m.iType = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TASK;
m.iSubType = TASK_CommitTask;

-- 接受协议处理
function LNetSignComnitTask:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetSignComnitTask:lOnSendBuf(buf)
    writeInt(buf, self.iTaskId);
    writeByte(buf, self.iType);
end

-- endregion
