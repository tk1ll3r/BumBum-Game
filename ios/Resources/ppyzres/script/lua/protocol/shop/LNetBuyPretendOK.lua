-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetBuyPretendOK = class("LNetBuyPretendOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBuyPretendOK);


local m = LNetBuyPretendOK;

m.iPretendId = 0;
m.iShopItemId = 0;
m.iLevel = 0;
m.leftTime = 0;
m.toolsItemNum = 0;
m.iStar = 0;
m.iQuailty = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_BuyPretendOk;

-- 接受协议处理
function LNetBuyPretendOK:lOnRecvBuf(buf)
    self.iPretendId = readInt(buf);
    self.iShopItemId = readShort(buf);
    self.iLevel = readByte(buf);
    self.leftTime = readInt(buf);
    self.toolsItemNum = readShort(buf);
    self.iStar = readByte(buf);
    self.iQuailty = readByte(buf);
end

-- 发送协议处理
function LNetBuyPretendOK:lOnSendBuf(buf)

end

-- endregion