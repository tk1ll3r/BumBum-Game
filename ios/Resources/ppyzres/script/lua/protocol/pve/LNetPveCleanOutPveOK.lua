-- region LNetPveCleanOutPveOK.lua
-- Author : Administrator
-- Date   : 2015/1/15
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetPveCleanOutPveOK = class("LNetPveCleanOutPveOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPveCleanOutPveOK);


local m = LNetPveCleanOutPveOK;

-- 定义变量
m.bCleanTimes = 0;
m.tRewardCounts = { };
m.tRewardShopId = { };
m.sCleanOutFreeTimes = 0;
m.tRewarExp = { };
m.tRewarGold = { };
m.iPlayerPower = 0;
m.tRewarGoodsCount = { };


-- 定义主协议和子协议
m.iMainType = MAIN_BATTLEPVE;
m.iSubType = BATTLEPVE_CleanOutPveOk;

-- 接受协议处理
function LNetPveCleanOutPveOK:lOnRecvBuf(buf)
    self.bCleanTimes = readByte(buf);
    self.tRewardCounts = readBytes(buf);
    self.tRewardShopId = readShorts(buf);
    self.sCleanOutFreeTimes = readShort(buf);
    self.tRewarExp = readInts(buf);
    self.tRewarGold = readInts(buf);
    self.iPlayerPower = readInt(buf);
    self.tRewarGoodsCount = readShorts(buf);
end

-- 发送协议处理
function LNetPveCleanOutPveOK:lOnSendBuf(buf)

end