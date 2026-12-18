-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetBuyPower = class("LNetBuyPower", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBuyPower);


local m = LNetBuyPower;

-- 定义主协议和子协议
m.iMainType = MAIN_BATTLEPVE;
m.iSubType = BATTLEPVE_BuyPower;

-- 接受协议处理
function LNetBuyPower:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetBuyPower:lOnSendBuf(buf)

end

-- endregion
