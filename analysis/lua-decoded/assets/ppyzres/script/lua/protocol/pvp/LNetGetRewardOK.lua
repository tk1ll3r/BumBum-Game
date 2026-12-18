-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetGetRewardOK = class("LNetGetRewardOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetGetRewardOK);


local m = LNetGetRewardOK;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_REWARD;
m.iSubType = REWARD_GetRewardOk;


table.insert(LProtocol, LNetGetRewardOK)

-- 接受协议处理
function LNetGetRewardOK:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetRewardOK:lOnSendBuf(buf)

end


-- endregion
