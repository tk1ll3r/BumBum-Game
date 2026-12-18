-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetMemberListOK = class("LNetGetMemberListOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetMemberListOK)


local m = LNetGetMemberListOK  

-- 定义变量

m.tPlayerId = { }
m.tName = { };
m.tLevel = { };
m.tRoleId = { }; -- 公会玩家等级
m.tContribute = { }; -- 贡献度
m.tState = { }; -- 状态
m.iTotalNum = 0;
m.iIndex = 0;-- 开始Id
m.tLineTime = { }; -- 时间

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildUserList 

-- 接受协议处理
function LNetGetMemberListOK:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tName = readStrings(buf);
    self.tLevel = readBytes(buf);
    self.tRoleId = readBytes(buf);
    self.tContribute = readInts(buf);
    self.tState = readBools(buf);
    self.iTotalNum = readByte(buf);
    self.iIndex = readByte(buf);
    self.tLineTime = readInts(buf);

    local t = clone(self.tLineTime);
    for k, v in pairs(t) do
        self.tLineTime[k] = v + g_lglobal.iLocalTimeZone;
    end
end

-- 发送协议处理
function LNetGetMemberListOK:lOnSendBuf(buf)
    writeByte(buf, self.iIndex);
end




-- endregion
