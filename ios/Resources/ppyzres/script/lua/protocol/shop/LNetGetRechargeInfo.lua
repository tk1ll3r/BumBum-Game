-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetRechargeInfo = class("LNetGetRechargeInfo", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetRechargeInfo);


local m = LNetGetRechargeInfo;

-- 定义变量

-- 定义主协议和子协议
m.iMainType = MAIN_PURCHASE;
m.iSubType = PURCHASE_GetVipInfo;

-- 接受协议处理
function LNetGetRechargeInfo:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetRechargeInfo:lOnSendBuf(buf)

end



-- endregion
