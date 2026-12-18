-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetPayOK = class("LNetPayOK ", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPayOK);


local m = LNetPayOK;

m.iDiamond = 0;
m.iId = 0;
m.iVip = 0;
m.isFrist = false;
m.sOrderId = "";
m.iProgress = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_PURCHASE;
m.iSubType = PURCHASE_BuySuccess;

-- 接受协议处理
function LNetPayOK:lOnRecvBuf(buf)
    self.iId = readShort(buf);
    self.iDiamond = readInt(buf);
    self.iVip = readByte(buf);
    self.isFrist = readBool(buf);
    self.sOrderId = readString(buf);
    self.iProgress = readInt(buf);
end

-- 发送协议处理
function LNetPayOK:lOnSendBuf(buf)
end
-- endregion
