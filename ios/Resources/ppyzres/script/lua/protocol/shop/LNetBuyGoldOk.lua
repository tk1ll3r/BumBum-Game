-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetBuyGoldOk = class("LNetBuyGoldOk", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBuyGoldOk)

local m = LNetBuyGoldOk  

-- 定义变量
-- 存在附件的邮件数量
m.tTimes = 0;
m.tGold = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_TRATE
m.iSubType = TRATE_BuyGoldOk 

-- 接受协议处理
function LNetBuyGoldOk:lOnRecvBuf(buf)
    self.tTimes = readBytes(buf);
    self.tGold = readInts(buf);
end

-- 发送协议处理
function LNetBuyGoldOk:lOnSendBuf(buf)
end

-- endregion