-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetKingPvp = class("LNetKingPvp", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetKingPvp);


local m = LNetKingPvp;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_GetMyTTRankInfo;

m.iDay = 0;             -- 剩余时间
m.iWinNum = 0;          -- 赢的场数
m.iMaxWinNum = 0;       -- 最大连赢场数
m.iContiNueWin = 0;     -- 连赢场数
m.iRank = 0;            -- 我的排行
m.iIntegral = 0;        -- 积分
m.iTotalTimes = 0;    -- 总场次
m.iCountryRank = 0;      -- 国家排名
m.iCountryWinTimes = 0;   -- 国家胜场
m.iTodayWinTimes = 0; -- 今天胜场
m.isReset = false; -- 是否重置赛事
m.iLegendPoint = 0; -- 当前传奇胜点
m.iLastLegendPoint = 0; -- 上一赛季胜点


table.insert(LProtocol, LNetKingPvp)

-- 接受协议处理
function LNetKingPvp:lOnRecvBuf(buf)
    self.iDay = readInt(buf);
    self.iWinNum = readInt(buf);
    self.iMaxWinNum = readShort(buf);
    self.iContiNueWin = readShort(buf);
    self.iRank = readInt(buf);
    self.iIntegral = readInt(buf);
    self.iTotalTimes = readInt(buf);
    self.iCountryRank = readByte(buf);
    self.iCountryWinTimes = readInt(buf);
    self.iTodayWinTimes = readShort(buf);
    self.isReset = readBool(buf);

    self.iLegendPoint = readInt(buf);
    self.iLastLegendPoint = readInt(buf);
    self.iLastLegendPoint = self.iLegendPoint - self.iLastLegendPoint;

    local level = g_lglobal.lGetKingPhasesLevel(self.iIntegral);
    g_lglobal:getAccount():getPlayer():setMedalLevel(level);

    local n = level - 1;
    local lv = math.floor(n / 3) * 3 + 1;
    local modeId = 0;

    local goodsNum = g_lglobal:getOriginalNum();
    for i = 0, goodsNum - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods.type == g_lglobal.tConstant.ITEM_TYPE_MEDAL) and goods.advanced_level == lv then
            modeId = goods.id;
            break;
        end
    end

    if modeId ~= g_lglobal:getAccount():getPlayer():getSuitMedalId() then
        local pData = LNetPlayerTakeOnEequipment.new();
        pData.iItemId = 0;
        pData.shopItemId = modeId;
        pData.iItemMainType = g_lglobal.tConstant.ITEM_TYPE_MEDAL;
        lSend(pData, self, false);
        g_lglobal:getAccount():getPlayer():setSuitMedalId(modeId);
    end
end

-- 发送协议处理
function LNetKingPvp:lOnSendBuf(buf)

end


-- endregion
