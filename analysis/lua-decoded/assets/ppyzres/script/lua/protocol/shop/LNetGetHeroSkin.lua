-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetHeroSkin = class("LNetGetHeroSkin", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetHeroSkin);


local m = LNetGetHeroSkin;

-- 定义变量
m.tBuyId = { }; --购买ID
m.tSkinId = { }; --皮肤ID
m.tOriginalGold = { }; -- 原来的价格
m.tDiscountGold = { }; -- 折扣的价格
m.tGoldType = { };--货币类型
m.tUseTime = { };--使用时间
m.iHeroId = -1; --英雄的ID

-- 定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_GetPretendSkinInfo ;

-- 接受协议处理
function LNetGetHeroSkin:lOnRecvBuf(buf)
    self.tBuyId = readInts(buf);
    self.tSkinId = readShorts(buf);
    self.tOriginalGold = readInts(buf);
    self.tDiscountGold = readInts(buf);
    self.tGoldType = readBytes(buf);
    self.tUseTime = readShorts(buf);
    self.iHeroId = readShort(buf);
    
    for k , v in pairs(self.tOriginalGold) do
        if(v == self.tDiscountGold[k]) then
            self.tDiscountGold[k] = 0;
        end
    end
end

-- 发送协议处理
function LNetGetHeroSkin:lOnSendBuf(buf)
    writeShort(buf, self.iHeroId);
end



-- endregion