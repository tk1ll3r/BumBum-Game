--region LNetPVPUpdateHP.lua
--Author : sheng
--Date   : 2016/1/8
--PVP更新血量

LNetPVPUpdateHP = class("LNetPVPUpdateHP", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVPUpdateHP) 


local m = LNetPVPUpdateHP 
--定义变量
m.iBattleId = 0
m.iPlayerId = 0
m.tPlayerIds = {}
m.tHP = {}
m.iAdditionalHurt = 0   -- 追加伤害，只用于同步显示
m.bIsPlusHP = true      -- true:回血；false:减血
m.tPretendIds = {}
m.tVersions = {}        -- 版本号


--定义主协议和子协议
m.iMainType = MAIN_BATTLE 
m.iSubType = BATTLE_UpdateHP 

--接受协议处理
function LNetPVPUpdateHP:lOnRecvBuf(buf) 
    self.iBattleId = readInt(buf)
    self.iPlayerId = readInt(buf);
    self.tPlayerIds = readInts(buf)
    self.tHP = readInts(buf)
    self.iAdditionalHurt = readInt(buf)
    self.bIsPlusHP = readBool(buf)
    self.tPretendIds = readShorts(buf)
    self.tVersions = readShorts(buf)
end

--发送协议处理
function LNetPVPUpdateHP:lOnSendBuf(buf)

end

--endregion
