-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetAddGuildZhuShou = class("LNetAddGuildZhuShou", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
--table.insert(LProtocol, LNetAddGuildZhuShou)


local m = LNetAddGuildZhuShou
m.iBattleMapId = 0; --战斗地图id
m.iMapId = 0;
m.tPretendId = {};
m.tOldPretendId = {}; --移除或替换对应的英雄id
m.iFighting = {};   --战斗力对应tPretendId
-- 定义变量



-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_AddGuildZhuShou 

-- 接受协议处理
function LNetAddGuildZhuShou:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetAddGuildZhuShou:lOnSendBuf(buf)
    writeShort(buf, self.iBattleMapId);
    writeShort(buf, self.iMapId);
	writeShorts(buf, self.tPretendId);
    writeShorts(buf, self.tOldPretendId);
    writeInts(buf, self.iFighting);
end




-- endregion
