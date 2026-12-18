-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetApplyListOk = class("LNetGetApplyListOk", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetApplyListOk)


local m = LNetGetApplyListOk  

-- 定义变量

m.tPlayerId = { };
m.tName = { };
m.tLevel = { }; -- 玩家等级
m.tFighting = { }; -- 战斗力
m.iTotalNum = 0;
m.iIndex = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildApplyLis 

-- 接受协议处理
function LNetGetApplyListOk:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tName = readStrings(buf);
    self.tLevel = readBytes(buf);
    self.tFighting = readInts(buf);
    self.iTotalNum = readShort(buf);
    self.iIndex = readByte(buf);
end

-- 发送协议处理
function LNetGetApplyListOk:lOnSendBuf(buf)
    writeByte(buf, self.iIndex);
end



-- endregion
