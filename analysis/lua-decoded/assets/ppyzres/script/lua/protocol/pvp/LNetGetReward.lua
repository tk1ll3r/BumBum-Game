-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetGetReward = class("LNetGetReward", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetGetReward);


local m = LNetGetReward;

-- 定义变量
m.iRewardType = 0;  -- 9，领取下载资源包奖励；10，领取分享奖励；
m.iVipLevel = 0;
m.iTaskId = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_REWARD;
m.iSubType = REWARD_GetReward;

-- 接受协议处理
function LNetGetReward:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetReward:lOnSendBuf(buf)
    writeInt(buf, self.iRewardType);
    writeByte(buf, self.iVipLevel);
    writeShort(buf, self.iTaskId);
end


-- endregion
