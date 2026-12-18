--region LNetPVEBigSkill.lua
--Author : sheng
--Date   : 2015/12/28
--点击使用大招

LNetPVEBigSkill = class("LNetPVEBigSkill", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetPVEBigSkill) 


local m = LNetPVEBigSkill 
--定义变量
m.iPlayerOrGuai = 0
m.iBattleId = 0
m.iCurrentId = 0

--定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE 
m.iSubType = BOSSMAPBATTLE_BigSkill 

--接受协议处理
function LNetPVEBigSkill:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetPVEBigSkill:lOnSendBuf(buf)
    writeInt(buf, self.iBattleId)
    writeInt(buf, self.iPlayerOrGuai)
    writeInt(buf, self.iCurrentId)
end

--endregion
