-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetGetGuildScoreRewardList = class("LNetGetGuildScoreRewardList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildScoreRewardList);


local m = LNetGetGuildScoreRewardList;
m.sRewardList = "";--已结领取过的奖励的level(用逗号隔开的一组数字的字符串）

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD;
m.iSubType = GUILD_GetGuildPveReward;

-- 接受协议处理
function LNetGetGuildScoreRewardList:lOnRecvBuf(buf)
    self.sRewardList = readString(buf);
end

-- 发送协议处理
function LNetGetGuildScoreRewardList:lOnSendBuf(buf)

end

-- endregion