-- region LNetCheckPlayerPet.lua
-- Author : wm
-- Date   : 2014/12/23
--

LNetCheckPlayerPet = class("LNetCheckPlayerPet", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetCheckPlayerPet)


local m = LNetCheckPlayerPet 

-- 定义变量
m.totalLevel = 0; --  宠物等级
m.totalNum = 0; --   宠物数量
m.totalLock = 0; --   宠物锁

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER
m.iSubType = PLAYER_CheckPlayerPet 

-- 接受协议处理
function LNetCheckPlayerPet:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetCheckPlayerPet:lOnSendBuf(buf)
    writeShort(buf, self.totalLevel)
    writeShort(buf, self.totalNum)
    writeByte(buf, self.totalLock)
end

-- endregion
