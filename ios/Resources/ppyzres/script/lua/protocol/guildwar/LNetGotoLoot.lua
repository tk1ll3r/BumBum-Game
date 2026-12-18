-- region LNetGotoLoot.lua
-- Author : czd
-- Date   : 2015/12/31
-- 获取抢夺的数据

LNetGotoLoot = class("LNetGotoLoot", function()
    return AbstractData:create()
end )

-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGotoLoot)

local m = LNetGotoLoot

m.iLootId = 0;
m.isRevenge = false;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_StartGuildRobMatch


-- 接受协议处理
function LNetGotoLoot:lOnRecvBuf(buf)
    --    self.bGuildWardApplyLevel = readByte(buf);
end

-- 发送协议处理
function LNetGotoLoot:lOnSendBuf(buf)
    writeInt(buf, self.iLootId);
    writeBool(buf, self.isRevenge);
end

-- endregion
