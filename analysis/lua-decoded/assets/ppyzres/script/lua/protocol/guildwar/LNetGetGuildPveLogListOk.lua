-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetGetGuildPveLogListOk = class("LNetGetGuildPveLogListOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildPveLogListOk);


local m = LNetGetGuildPveLogListOk;
m.tLogDate = {}; --日志日期
m.tMapId = {}; --地图ID
m.tGuildRank = {}; --公会排名
m.tGuildScore = {}; --公会积分
m.tPlayerName = {}; --玩家名字
m.tPlayerScore = {}; --玩家积分
m.iTopScore = 0; --最高积分
m.iCurrDifficult = 0; --当前难度


-- 定义主协议和子协议
m.iMainType = MAIN_GUILD;
m.iSubType = GUILD_GetGuildPveLogList;

-- 接受协议处理
function LNetGetGuildPveLogListOk:lOnRecvBuf(buf)
    self.tLogDate = readInts(buf); --日志日期
    self.tGuildRank = readInts(buf); --公会排名
    self.tGuildScore = readInts(buf); --公会积分
    self.tPlayerName = readStrings(buf); --玩家名字
    self.tPlayerScore = readInts(buf); --玩家积分
    self.iTopScore = readInt(buf); --最高积分
    self.iCurrDifficult = readByte(buf); --当前难度
end

-- 发送协议处理
function LNetGetGuildPveLogListOk:lOnSendBuf(buf)

end

-- endregion