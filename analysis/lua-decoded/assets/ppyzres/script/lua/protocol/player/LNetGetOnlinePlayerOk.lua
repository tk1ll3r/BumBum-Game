-- region LNetGetOnlinePlayer.lua
-- Author : lzy
-- Date   : 2015/8/11
-- 此文件由[BabeLua]插件自动生成


LNetGetOnlinePlayerOk = class("LNetGetOnlinePlayerOk", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetOnlinePlayerOk)


local m = LNetGetOnlinePlayerOk

m.tPlayerId = { };
m.tPlayerName = { };
m.tLevel = { };
m.tSex = { };
m.pageNumber = 0;
m.totalPlayer = 0;
m.tAvatars = { };
m.tRoles = { };
m.tFighting = { };
m.tVipLevel = { };
m.type = 0;
m.pageSize = 0;
m.tIsFriend = { };
m.totalPage = 0;

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER
m.iSubType = PLAYER_SendOnlinePlayer 

-- 接受协议处理
function LNetGetOnlinePlayerOk:lOnRecvBuf(buf)
    self.tPlayerId = readInts(buf);
    self.tPlayerName = readStrings(buf);
    self.tLevel = readInts(buf);
    self.tSex = readBools(buf);
    self.pageNumber = readInt(buf);
    self.totalPlayer = readInt(buf);
    self.tAvatars = readInts(buf);
    self.tRoles = readBytes(buf);
    self.tFighting = readInts(buf);
    self.tVipLevel = readInts(buf);
    self.type = readInt(buf);
    self.pageSize = readInt(buf);
    self.tIsFriend = readBools(buf);
    self.totalPage = 0;
    if (self.pageSize > 0) then
        self.totalPage = self.totalPlayer / self.pageSize;
        if (self.totalPlayer % self.pageSize > 0) then self.totalPage = self.totalPage + 1; end
    elseif (self.totalPlayer > 0) then
        self.totalPage = 1;
    end

end

-- 发送协议处理
function LNetGetOnlinePlayerOk:lOnSendBuf(buf)

end

-- endregion
