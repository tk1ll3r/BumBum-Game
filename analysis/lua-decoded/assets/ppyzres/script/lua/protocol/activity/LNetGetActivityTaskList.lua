-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetActivityTaskList = class("LNetGetActivityTaskList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetActivityTaskList);


local m = LNetGetActivityTaskList;

-- 定义变量

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_TASK;
m.iSubType = TASK_GetActivityList;

m.iType = 0;

-- 接受协议处理
function LNetGetActivityTaskList:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetGetActivityTaskList:lOnSendBuf(buf)
    writeByte(buf, self.iType);
end

-- endregion


