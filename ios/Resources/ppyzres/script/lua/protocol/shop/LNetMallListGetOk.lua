-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetMallListGetOk = class("LNetMallListGetOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetMallListGetOk);


local m = LNetMallListGetOk;

-- 定义变量
m.tItemId = { };
m.tGold = { };
m.tGoldType = { };
m.iLeftTime = 0;
m.ileftTimes = 0;
m.iRefreshDiamond = 0;
m.iRefreshCount = 0; -- 总次数
m.tHasBuy = { };
m.tItemNum = { };
m.iGuildLevel = 0;

-- 新的 ---
m.aBuyId = { };
m.aItemId = { };
m.aGoodsNum = { };
m.aOriginalGold = { }; -- 原来的价格
m.aDiscountGold = { }; -- 折扣的价格
m.aGoldType = { };
m.aBuyTimes = { };-- 剩余买的次数

-- 定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_GetShopListOk;

-- 接受协议处理
function LNetMallListGetOk:lOnRecvBuf(buf)
    self.tItemId = readShorts(buf);
    self.tGold = readInts(buf);
    self.tGoldType = readBytes(buf);
    self.iLeftTime = readInt(buf);
    self.ileftTimes = readByte(buf);
    self.iRefreshDiamond = readShort(buf);
    self.iRefreshCount = readByte(buf);
    self.tHasBuy = readBools(buf)
    self.tItemNum = readShorts(buf);
    self.iGuildLevel = readByte(buf);
    self.iGuildLevel = self.iGuildLevel + 1;
    self.aDiscountGold = readInts(buf);

    -- 数据处理
    self.aBuyId = readInts(buf);
    self.aItemId = clone(self.tItemId);
    self.aOriginalGold = clone(self.tGold);
    self.aGoldType = clone(self.tGoldType);
    self.aGoodsNum = clone(self.tItemNum);

    for k, v in pairs(self.tHasBuy) do
        if v == true then
            self.aBuyTimes[k] = 0;
        else
            self.aBuyTimes[k] = 1;
        end
    end

    for k, v in pairs(self.aOriginalGold) do
        if (v == self.aDiscountGold[k]) then
            self.aDiscountGold[k] = 0;
        end
    end

    -- 0:金币 1:钻石 2:竞技币 3:工会币
    for k, v in pairs(self.aGoldType) do
        if v == 2 or v == 3 then
            self.aDiscountGold[k] = 0;
        end
    end
end

-- 发送协议处理
function LNetMallListGetOk:lOnSendBuf(buf)

end



-- endregion
