-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetIslandStateOK = class("LNetGetIslandStateOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetIslandStateOK)


local m = LNetGetIslandStateOK  

-- 定义变量
m.iTime = 0;
m.bPveProgress = 0;
m.bPveHardProgress = 0;
-- 版本号
m.iVersion = 0;
-- 登入的天数
m.iDay = 0;

-- 技能战斗力
m.iFighting = 0;

-- 无差别 pvp 倒计时
m.iUndifPvpTime = 0

-- 定义主协议和子协议
m.iMainType = MAIN_SYSTEM
m.iSubType = SYSTEM_GetIslandStateOk 


function LNetGetIslandStateOK:lTimeDispose(time, serverTimeZone)
    local now = os.time()
    local localTimeZone = os.difftime(now, os.time(os.date("!*t", now)))
    local timeZoneD = serverTimeZone - localTimeZone;
    time = time + timeZoneD;

    g_lglobal.iLocalTimeZone = timeZoneD;

    return time;
end

-- 接受协议处理
function LNetGetIslandStateOK:lOnRecvBuf(buf)
    self.iTime = readInt(buf);
    self.bPveProgress = readByte(buf);
    self.bPveHardProgress = readByte(buf);
    self.iVrsions = readInt(buf);
    self.iDay = readByte(buf);
    self.iServerTimeZone = readInt(buf);
    self.iFighting = readInt(buf);

    local crit = readInt(buf);

    self.iUndifPvpTime = readInt(buf)

    -- 同时设置playerinfo里面的暴击值
    g_lglobal:getAccount():getPlayer():setCrit(crit);
    self.iTime = self:lTimeDispose(self.iTime, self.iServerTimeZone);

    g_lglobal.iUndifPvpLeftTime = self.iTime + self.iUndifPvpTime
end

-- 发送协议处理
function LNetGetIslandStateOK:lOnSendBuf(buf)
end




-- endregion
