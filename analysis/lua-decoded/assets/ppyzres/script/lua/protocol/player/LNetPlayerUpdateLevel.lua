-- region LNetPlayerUpdateLevel.lua
-- Author : M.Wang
-- Date   : 2015/4/1
-- 获取玩家身上的装备数据

LNetPlayerUpdateLevel = class("LNetPlayerUpdateLevel", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerUpdateLevel)


local m = LNetPlayerUpdateLevel 

-- 定义变量
m.iPlayerLevel = 0;
m.iExp = 0;
-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_UpdatePlayerLevel 

-- 接受协议处理
function LNetPlayerUpdateLevel:lOnRecvBuf(buf)
    self.iPlayerLevel = readByte(buf);
    self.iExp = readInt(buf);
end

-- 发送协议处理
function LNetPlayerUpdateLevel:lOnSendBuf(buf)

end


-- endregion
