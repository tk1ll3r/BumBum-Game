-- regio-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/23
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetSendRecommendBox = class("LNetSendRecommendBox", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendRecommendBox);


local m = LNetSendRecommendBox;
m.tActivityId = { };
m.tLeftTime = { };
m.tPrice = { };
m.tDiscount = { };
m.tPriceType = { };

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_SendRecommendBox;

-- 接受协议处理
function LNetSendRecommendBox:lOnRecvBuf(buf)
    self.tActivityId = readShorts(buf);
    self.tLeftTime = readInts(buf);
    self.tPrice = readInts(buf);
    self.tDiscount = readInts(buf);
    self.tPriceType = readBytes(buf);


    local t = clone(self.tLeftTime);
    for k, v in pairs(t) do
        self.tLeftTime[k] = v + g_lglobal.iLocalTimeZone;
    end

    if g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        for k, id in pairs(self.tActivityId) do
            for a, tData in pairs(g_lglobal.tLimitActivityViewData) do
                if (tData.shop_item_id == id) then
                    local iItemId = tData.hero_item_id == nil and 0 or tData.hero_item_id
                    local pGoodsInfo = g_lglobal:getOriginalGoodsById(iItemId)
                    if pGoodsInfo.type == g_lglobal.tConstant.ITEM_TYPE_PRETEND then
                        self.tLeftTime[k] = 0
                        break
                    end
                end
            end
        end
    end
end

-- 发送协议处理
function LNetSendRecommendBox:lOnSendBuf(buf)

end

-- endregion
