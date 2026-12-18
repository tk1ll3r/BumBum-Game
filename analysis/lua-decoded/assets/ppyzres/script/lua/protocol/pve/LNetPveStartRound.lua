-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/12/11
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetPveStartRound = class("LNetPveStartRound", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetPveStartRound);


local m = LNetPveStartRound;

-- 定义变量
m.iBattleId = 0;
m.iWind = 0;
m.iIsMonster = 0;
m.iCurrentPlayerId = 0;
m.bIsCriticalHit = false;
m.tAttackRate = { };
m.bIsNewRound = false;
m.tBattleRandNum = { };
m.iRoundTimes = 0;
m.tPlayerIdsForSkill = { };
m.tSkillType = { };
m.tPlayerQueueList = { };
m.tMonsterIdsForTool = { };
m.tToolIds = { };
m.tPlayerPf = 0;
m.iPlayerRound = 0;

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_PVE;
m.iSubType = CMD_PVE_StartRound;

-- 接受协议处理
function LNetPveStartRound:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetPveStartRound:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId);
    writeInt(buf, self.iWind);
    writeByte(buf, self.iIsMOnster);
    writeInt(buf, self.iCurrentPlayerId);
    writeBool(buf, self.bIsCriticalHit);
    writeShorts(buf, self.tAttackRate);
    writeBool(buf, self.bIsNewRound);
    writeShorts(buf, self.tBattleRandNum);
    writeShort(buf, self.iRoundTimes);
    writeInts(buf, self.tPlayerQueueList);
    writeShorts(buf, self.tPlayerPf);    
    writeShort(buf, self.iPlayerRound);
end
-- endregion
