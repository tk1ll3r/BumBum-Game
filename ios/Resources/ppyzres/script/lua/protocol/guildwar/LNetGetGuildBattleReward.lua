-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildBattleReward = class("LNetGetGuildBattleReward", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildBattleReward)


local m = LNetGetGuildBattleReward
m.bRewardType = 0; -- 0:驻守奖励， 1：通关奖励 2：积分奖励
m.iMapId = 0;

-- 定义变量



-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildZhuShouReward 

-- 接受协议处理
function LNetGetGuildBattleReward:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetGuildBattleReward:lOnSendBuf(buf)
    writeByte(buf, self.bRewardType);
	writeShort(buf, self.iMapId);
end




-- endregion
