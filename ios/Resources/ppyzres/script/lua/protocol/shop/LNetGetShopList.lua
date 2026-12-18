-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetShopList = class("LNetGetShopList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetShopList);


local m = LNetGetShopList;

-- 定义变量
m.aBuyId = { };
m.aItemId = { };
m.aGoodsNum = { };
m.aOriginalGold = { }; -- 原来的价格
m.aDiscountGold = { }; -- 折扣的价格
m.aGoldType = { };
m.aBuyTimes = { };-- 剩余买的次数
m.iShopType = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_GetMarketListOk;

-- 接受协议处理
function LNetGetShopList:lOnRecvBuf(buf)
    self.aBuyId = readInts(buf);
    self.aItemId = readShorts(buf);
    self.aGoodsNum = readInts(buf);
    self.aOriginalGold = readInts(buf);
    self.aDiscountGold = readInts(buf);
    self.aGoldType = readBytes(buf);
    self.aBuyTimes = readBytes(buf);
    self.iShopType = readByte(buf);
    
    for k , v in pairs(self.aOriginalGold) do
        if(v == self.aDiscountGold[k]) then
            self.aDiscountGold[k] = 0;
        end
    end
end

-- 发送协议处理
function LNetGetShopList:lOnSendBuf(buf)
    writeByte(buf, self.iShopType);
end



-- endregion
