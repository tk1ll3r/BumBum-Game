--region LNetUpdateHP.lua
--Author : sheng
--Date   : 2016/1/8
--PVE更新血量

LNetPVEUpdateHP = class("LNetPVEUpdateHP", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEUpdateHP) 


local m = LNetPVEUpdateHP 
--定义变量
m.iBattleId = 0
m.tPlayerIds = {}
m.tHP = {}
m.tGuaiBattleIds = {}
m.tGuaiHP = {}
m.iAdditionalHurt = 0   -- 追加伤害，只用于同步显示
m.bIsPlusHP = true      -- true:回血；false:减血
m.tPretendIds = {}
m.tVersions = {}        -- 版本号


--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_UpdateHP 

--接受协议处理
function LNetPVEUpdateHP:lOnRecvBuf(buf) 
    self.iBattleId = readInt(buf)
    self.tPlayerIds = readInts(buf)
    self.tHP = readInts(buf)
    self.tGuaiBattleIds = readInts(buf);
    self.tGuaiHP = readInts(buf);
    self.iAdditionalHurt = readInt(buf);
    self.bIsPlusHP = readBool(buf);
    self.tPretendIds = readShorts(buf);
    self.tVersions = readShorts(buf)
end

--发送协议处理
function LNetPVEUpdateHP:lOnSendBuf(buf)

end

--endregion
