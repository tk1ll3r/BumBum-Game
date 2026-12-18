-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetGetGuildScoreReward = class("LNetGetGuildScoreReward", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildScoreReward);


local m = LNetGetGuildScoreReward;
m.iRewardType = -1;
m.iRewardLevel = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD;
m.iSubType = GUILD_GetGuildBattleReward;

-- 接受协议处理
function LNetGetGuildScoreReward:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetGetGuildScoreReward:lOnSendBuf(buf)
    writeByte(buf, self.iRewardType);
    writeShort(buf ,self.iRewardLevel);
end

-- endregion