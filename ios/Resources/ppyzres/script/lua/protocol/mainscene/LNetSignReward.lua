-- regio-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetSignReward = class("LNetSignReward", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSignReward);


local m = LNetSignReward;
m.iTaskId = 0;
m.tShopCount = { };
m.tShopId = { };

-- 定义主协议和子协议
m.iMainType = MAIN_TASK;
m.iSubType = TASK_ShowRewardOk;

-- 接受协议处理
function LNetSignReward:lOnRecvBuf(buf)
    self.tShopId = readShorts(buf);
    self.tShopCount = readInts(buf);
    self.iTaskId = readShort(buf);
end

-- 发送协议处理
function LNetSignReward:lOnSendBuf(buf)
end

-- endregion