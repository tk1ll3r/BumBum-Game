--region LNetGuildBatteReward.lua
--Author : mw
--Date   : 2015/12/31
--公会战获取奖励
LNetGuildBatteReward = class("LNetGuildBatteReward", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGuildBatteReward)

local m = LNetGuildBatteReward
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_GetGuildBattleReward
--发送时使用的属性
m.sMapId    = 0
m.sType     = 0  -- 0:驻守奖励， 1：通关奖励 2：积分奖励
--接收时使用的属性


-- 接受协议处理
function LNetGuildBatteReward:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetGuildBatteReward:lOnSendBuf(buf)
     writeByte( buf, self.sType)
     writeShort( buf, self.sMapId)
end


--endregion
