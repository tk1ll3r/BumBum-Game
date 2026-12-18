-- regio-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetSign = class("LNetSign", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSign);


local m = LNetSign;
m.iTaskId = 0;
m.bIsResing = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TASK;
m.iSubType = TASK_Sign;

-- 接受协议处理
function LNetSign:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetSign:lOnSendBuf(buf)
    writeShort(buf, self.iTaskId);
    writeBool(buf, self.bIsResing);
end

-- endregion
