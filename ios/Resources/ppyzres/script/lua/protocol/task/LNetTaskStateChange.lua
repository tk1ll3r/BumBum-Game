-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetTaskStateChange = class("LNetTaskStateChange", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetTaskStateChange);


local m = LNetTaskStateChange;

-- 定义变量
m.iTaskId = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TASK;
m.iSubType = TASK_FinishTask;

-- 接受协议处理
function LNetTaskStateChange:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetTaskStateChange:lOnSendBuf(buf)
    writeShort(buf, self.iTaskId);
end

-- endregion
