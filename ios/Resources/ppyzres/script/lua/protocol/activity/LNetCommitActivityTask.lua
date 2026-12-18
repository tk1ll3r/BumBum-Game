-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetCommitActivityTask = class("LNetCommitActivityTask ", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetCommitActivityTask);


local m = LNetCommitActivityTask;

-- 定义变量
m.iTaskId = 0;
m.isShow = 0;


-- 定义主协议和子协议
m.iMainType = CMD_MAIN_TASK;
m.iSubType = TASK_CommitActivityTask;

-- 接受协议处理
function LNetCommitActivityTask:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetCommitActivityTask:lOnSendBuf(buf)
    writeInt(buf, self.iTaskId);
    writeByte(buf, self.isShow);
end
-- endregion
