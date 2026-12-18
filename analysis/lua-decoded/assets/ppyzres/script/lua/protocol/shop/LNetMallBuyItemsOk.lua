-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetMallBuyItemsOk = class("LNetMallBuyItemsOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetMallBuyItemsOk);


local m = LNetMallBuyItemsOk;

-- 定义变量
m.bBuyResult = false;
-- 唯一id
m.iUnqiId = 0;
-- 物品id
m.shopItemId = 0;
m.itemNum = 0;
-- 公会商店等级
m.iShopLevel = 0;
-- 次数
m.iTime = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_BuyItemsOk;

-- 接受协议处理
function LNetMallBuyItemsOk:lOnRecvBuf(buf)
    self.bBuyResult = readBool(buf);
    self.iUnqiId = readInt(buf);
    self.shopItemId = readShort(buf);
    self.itemNum = readShort(buf);
    self.iShopLevel = readByte(buf);
    self.iTime = readByte(buf);
end

-- 发送协议处理
function LNetMallBuyItemsOk:lOnSendBuf(buf)

end

-- endregion
