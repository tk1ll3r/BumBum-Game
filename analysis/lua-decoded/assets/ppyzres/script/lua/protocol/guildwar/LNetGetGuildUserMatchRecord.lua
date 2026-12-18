--region LNetGuildBatteReward.lua
--Author : mw
--Date   : 16.03.14
--公会战-我的战报
LNetGetGuildUserMatchRecord = class("LNetGetGuildUserMatchRecord", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildUserMatchRecord)

local m = LNetGetGuildUserMatchRecord
-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType  = GUILD_GetGuildUserMatchRecord
--发送时使用的属性
m.sPageNum = 1
--接收时使用的属性
--[[private String[] ]]  m.rArrPlayerName ={}   -- 对方名字
--[[private String[] ]]  m.rArrGuildName  ={}   -- 对方公会名字
--[[private boolean[]]   m.rArrIsWin      ={}   -- 是否成功
--[[private String[] ]]  m.rArrSysTime    ={}   -- 时间
--[[private byte[]   ]]  m.rArrStars      ={}   -- 获得星星数
--[[private boolean[]]   m.rArrIsAttack   ={}   -- true 进攻 false 防守
--[[private short[]  ]]  m.rArrItemId     ={}   -- 获得奖励id
--[[private short[]  ]]  m.rArrItemNum    ={}   -- 获得数量
--[[private short[]  ]]  m.rArrJifen      ={}   -- 获得积分
--[[private short[]  ]]  m.rArrMapId      ={}   -- 地图id
--[[private short    ]]  m.rWinTimes      = 0
--[[private short    ]]  m.rLoseTimes     = 0
--[[private short    ]]  m.rRobWinTimes   = 0
--[[private short    ]]  m.rRobLoseTimes  = 0
--[[private int[] ]]     m.rArrPlayerId   ={}   -- 复仇玩家ID
--[[private byte[]   ]]  m.rArrcanRob     ={}   -- 0不可能复仇，1可以复仇,2已复仇


-- 接受协议处理
function LNetGetGuildUserMatchRecord:lOnRecvBuf(buf)
     self.rArrPlayerName    = readStrings(buf)
     self.rArrGuildName     = readStrings(buf)
     self.rArrIsWin         = readBools(buf)
     self.rArrSysTime       = readInts(buf)
     self.rArrStars         = readBytes(buf)
     self.rArrIsAttack      = readBools(buf)
     self.rArrItemId        = readShorts(buf)
     self.rArrItemNum       = readShorts(buf)
     self.rArrJifen         = readShorts(buf)
     self.rArrMapId         = readShorts(buf)
     self.rWinTimes         = readShort(buf)
     self.rLoseTimes        = readShort(buf)
     self.rRobWinTimes      = readShort(buf)
     self.rRobLoseTimes     = readShort(buf)
     self.rArrPlayerId      = readInts(buf)
     self.rArrcanRob        = readBytes(buf)

     --[[self.rArrPlayerName    = {'刘一','陈二','张三','李四' }
     self.rArrGuildName     = {'刘家','陈家','张家','李家' }
     self.rArrIsWin         = {false, true, false, true}
     self.rArrSysTime       = {1458028820,1458028760,1458011042 }
     self.rArrStars         = {3,2,1,3}
     self.rArrIsAttack      = {true, true, false,false}
     self.rArrItemId        = {0,20058,20058,0,}
     self.rArrItemNum       = {0,9,8,0}
     self.rArrJifen         = {0,12,0,0}
     self.rArrMapId         = {11601,11602,11601,11601}
     self.rWinTimes         = 10
     self.rLoseTimes        =  5
     self.rRobWinTimes      = 10
     self.rRobLoseTimes     = 0
     self.rArrPlayerId      = {5,4,3,2}
     self.rArrcanRob        = {0,0,1,0}]]
end

-- 发送协议处理
function LNetGetGuildUserMatchRecord:lOnSendBuf(buf)
    writeByte(buf,self.sPageNum)
end


--endregion
