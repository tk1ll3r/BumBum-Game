-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetAddGuildZhuShouOk = class("LNetAddGuildZhuShouOk", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetAddGuildZhuShouOk)


local m = LNetAddGuildZhuShouOk
m.sMapId = 0;
m.tPretendId = {};
m.tPretendStar = {};
m.tPretendLevel = {};
m.tFighting = {};
m.tPlayerName = {};
m.tMyPretend = {};

-- 定义变量



-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_AddGuildZhuShou 

-- 接受协议处理
function LNetAddGuildZhuShouOk:lOnRecvBuf(buf)
    self.sMapId = readShort(buf);
	self.tPretendId = readShorts(buf);
	self.tPretendStar = readBytes(buf);
	self.tPretendLevel = readBytes(buf);
	self.tFighting = readInts(buf);
	self.tPlayerName = readStrings(buf);
	self.tMyPretend = readShorts(buf);
end

-- 发送协议处理
function LNetAddGuildZhuShouOk:lOnSendBuf(buf)

end




-- endregion
