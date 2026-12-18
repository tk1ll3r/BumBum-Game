--region LNetPVEDead.lua
--Author : lyf
--Date   : 2016/1/8
--PVE死亡

LNetPVEDead = class("LNetPVEDead", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEDead) 

local m = LNetPVEDead 
--定义变量
m.iBattleId = 0
m.tPlayerIds = {}
m.tGuaiBattleIds = {};
m.iPlayerId = 0;
m.tGuaiBoxs = {};
m.tPretendIds = {}
m.bIsOutOfScene = false;

--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_Dead 

--接受协议处理
function LNetPVEDead:lOnRecvBuf(buf) 
    self.iBattleId = readInt(buf);
    self.tPlayerIds = readInts(buf);
    self.tGuaiBattleIds = readInts(buf);
    self.tGuaiBoxs = readBools(buf);
    self.iPlayerId = readInt(buf);
    self.tPretendIds = readShorts(buf);
    self.bIsOutOfScene = readBool(buf);
end

--发送协议处理
function LNetPVEDead:lOnSendBuf(buf)
end

--endregion
