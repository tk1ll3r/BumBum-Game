-- 全局加载本地数据文件
-- 14-12-20 wm

g_lglobal.tViewBS = ldofile("data/view_b_s.lua")
g_lglobal.tViewGold = ldofile("data/view_g_g.lua");
g_lglobal.tViewPower = ldofile("data/view_c_p.lua");
g_lglobal.tViewPrice = ldofile("data/view_s_i_p.lua");
g_lglobal.tViewS = ldofile("data/view_s.lua");
g_lglobal.tViewActivity = ldofile("data/view_c_a.lua");
g_lglobal.tViewPVPModel = ldofile("data/view_pvp_m.lua");
g_lglobal.tViewNP = ldofile("data/view_n_p.lua");
g_lglobal.tViewPvp = ldofile("data/view_pvp_t.lua");
g_lglobal.tViewPLA = ldofile("data/view_p_l_a.lua");
g_lglobal.tViewFBe = ldofile("data/view_fb_e.lua");
g_lglobal.tSceneId = ldofile("data/LSceneid.lua");

g_lglobal.tSceneIdToName = ldofile("data/LSceneIdToName.lua");
g_lglobal.tNewTeachIdToName = ldofile("data/LNewTeachIdToName.lua");
g_lglobal.tSDKConfig = ldofile("data/LSDKConfig.lua");
g_lglobal.tExplain = ldofile("data/cfg_desc.lua");
g_lglobal.tRecoMate = ldofile('data/view_c_re_m.lua');
g_lglobal.tLimitActivityViewData = ldofile("data/view_c_r_b.lua");
g_lglobal.tActivityOpendData = ldofile("data/view_c_o_f.lua");
g_lglobal.tRechargeDate = ldofile("data/view_c_r_i_2.lua");
-- 公会战驻守奖励
g_lglobal.tGuildWarReward = ldofile("data/view_c_gh_zs.lua");
-- 英雄皮肤
g_lglobal.tHeroSkin = ldofile("data/view_c_h_s.lua");
-- PVELoading描述
g_lglobal.tPveLoadingDesc = ldofile("data/view_c_l.lua");
-- 点金手倍数
g_lglobal.tGoldMultiply = ldofile("data/view_c_v_i_g.lua");
-- 公会角色表
g_lglobal.tGuildRole = ldofile("data/view_c_gh_j.lua");
-- 公会基础信息 
g_lglobal.tGuildBaseInfo = ldofile("data/view_c_gh_i.lua");
--
g_lglobal.tGuildEventInfo = ldofile("data/cfg_guild_event.lua");
-- 武器特效表配置
g_lglobal.tWeaponShowInfo = ldofile("data/view_w_s.lua");
-- 奖励表
g_lglobal.tPrizeInfo = ldofile("data/view_c_pa.lua");
-- 排行榜数据
g_lglobal.tRankData = ldofile("data/view_p_s_r_2.lua");
-- 总排行榜数据
g_lglobal.TotalTRankData = ldofile("data/view_p_t_r_2.lua");
-- 掠夺战结算数据
g_lglobal.tRobPointCountingData = ldofile("data/view_c_gh_r_p_c.lua");
-- 地图额外信息
g_lglobal.tMapExtraInfo = ldofile("data/view_m_e_i.lua");
-- 天梯特效数据
g_lglobal.tKingPvpData = ldofile("data/view_t_e.lua");
-- 版本信息
g_lglobal.tVersionInfo = ldofile("data/view_c_s_i.lua");

-- 地区码
g_lglobal.tAreaCode = ldofile("data/view_c_cnty.lua");

-- 选择英雄的数据（无差别）
g_lglobal.tSelectHeroData = ldofile("data/view_c_f_h.lua");
-- 选择宠物的数据（无差别）
g_lglobal.tSelectPetData = ldofile("data/view_c_f_p.lua");

-- 场景限制
g_lglobal.tDisposeScene = ldofile("data/view_c_f_d.lua");
-- 场景元素配置数据
g_lglobal.tMapElementsData = ldofile("data/view_c_m_e.lua");

-- 将g_lglobal.tGuildBaseInfo转换成hash-table key:level
g_lglobal.tGuildLevelMap = { }
table.foreach(g_lglobal.tGuildBaseInfo, function(i, item)
    g_lglobal.tGuildLevelMap[item.level] = item
end )

-- 事件
g_lglobal.tOasLevelEnverData = ldofile("data/view_c_osa_e.lua");

-- 英雄显示表
g_lglobal.tHeroShow = ldofile("data/view_c_p_s_2.lua");

-- 女神祝福配置
g_lglobal.vCfgGoddessBlessingData = ldofile("data/view_c_gh_ns.lua");
-- 女神祝福（英雄祝福）数据
-- mw 15.8.18
g_lglobal.getHeroBlessingData = function(goddessId)
    local result
    table.foreach(g_lglobal.vCfgGoddessBlessingData, function(i, item)
        if (item.shop_item_id == goddessId and item.item_star == 1) then
            result = item
            return
        end
    end )

    return result
end
-- 女神祝福（普通、钻石、精心祝福）数据
-- mw 15.8.18
g_lglobal.getNormalBlessingData = function(goddessId)
    local result = { }
    local sort = function(itemA, itemB)
        return itemA.id < itemB.id
    end
    table.foreach(g_lglobal.vCfgGoddessBlessingData, function(i, item)
        if (item.shop_item_id == goddessId and item.item_star == 0) then
            table.insert(result, item)
        end
    end )

    table.sort(result, sort)

    return result
end

-- 根据公会等级获得女神的开启等级
-- mw 15.8.18
g_lglobal.getGoddessOpenLv = function(guildLevel)
    local result = 0
    for key, val in pairs(g_lglobal.tGuildBaseInfo) do
        if (val.level == guildLevel) then
            result = val.ns_open_level
            break
        end
    end

    return result
end

-- 获取开启女神的公会等级
-- mw 15.8.19
g_lglobal.getGuildLevel = function(goddessLv)
    local result = 0
    local temp = { }
    for key, val in pairs(g_lglobal.tGuildBaseInfo) do
        if (val.ns_open_level == goddessLv) then
            table.insert(temp, val.level)
            break
        end
    end

    -- 找最小开启女神的公会等级
    for i = 1, table.length(temp) do
        if (i == 1) then
            result = temp[1]
        else
            if (temp[i] < result) then
                result = temp[i]
            end
        end
    end

    return result
end

--[[
Nhận Exp sau khi hero chúc phúc 
@param number star (指定英雄的星级之和)
mw 15.8.20
]]
g_lglobal.getHeroBlessingData2 = function(goddessId, star)
    local result = 0
    local id = 0
    local contributio = 0
    local len = table.length(g_lglobal.vCfgGoddessBlessingData)
    local goddess = { }
    local sort = function(itemA, itemB)
        return itemA.id < itemB.id
    end
    -- 先抽出当前女神的所有数据
    for i = 1, len do
        if (g_lglobal.vCfgGoddessBlessingData[i].shop_item_id == goddessId and g_lglobal.vCfgGoddessBlessingData[i].item_star > 0) then
            table.insert(goddess, g_lglobal.vCfgGoddessBlessingData[i]);
        end
    end

    -- 按星级排序（升序）
    table.sort(goddess, sort)

    len = table.length(goddess)
    for i = 1, len do
        if (goddess[i].item_star == star) then
            result = goddess[i].add_exp
            id = goddess[i].id
            contributio = goddess[i].add_my_prestige
            break
        elseif (goddess[i].item_star > star) then
            if (i ~= 1) then
                result = goddess[i - 1].add_exp
                id = goddess[i - 1].id
                contributio = goddess[i - 1].add_my_prestige
            end
            break
        end
    end

    return id, result, contributio
end

--[[
    获取祝福数据
    @param number id
    @return table
    @mw 15.8.20
]]
g_lglobal.getBlessingDataById = function(id)
    local result
    for key, val in pairs(g_lglobal.vCfgGoddessBlessingData) do
        if (val.id == id) then
            result = val
            break
        end
    end

    return result
end

--[[
    获取公会女神当前能升级的最高等级
    @param number guildLv 公会等级
    @return number
    @mw 15.8.24
]]
g_lglobal.getGuildMaxNsLv = function(guildLv)
    local result = 0
    for key, val in pairs(g_lglobal.tGuildBaseInfo) do
        if (val.level == guildLv) then
            result = val.max_ns_level
            break
        end
    end

    return result
end


--[[
    获取祝福奖励
    @param number id
    @return number, number shopItemId, num
    @mw 15.8.24
]]
g_lglobal.getBlessingPrize = function(id)
    local shopItemId
    local num
    local boxId = 0
    for key, val in pairs(g_lglobal.vCfgGoddessBlessingData) do
        if (val.id == id) then
            boxId = val.box_id
            break
        end
    end

    if (boxId ~= 0) then
        local data = g_lglobal:getBoxGoodsByBoxID(boxId)
        data = string.split(data, ',')
        if (table.length(data) == 2) then
            shopItemId = tonumber(data[1])
            num = tonumber(data[2])
        end
    end

    return shopItemId, num
end

--[[
    获取推荐物品的图标文字信息
    @param number id
    @return table
    @mw 15.11.20
]]
g_lglobal.getRecoMetaBySceneId = function(sceneId, category)
    for key, val in pairs(g_lglobal.tRecoMate) do
        if (category ~= nil) then
            if (val.scene_id == sceneId and val.category == category) then
                return val
            end
        else
            if (val.scene_id == sceneId) then
                return val
            end
        end
    end
end

--[[
    获取公会秘境地图产出周期时间（单位：分钟）
    @param number mapId
    @return number
    @mw 16.3.24
]]
g_lglobal.lGetGuildWarOutputCycleByMapId = function(mapId)
    local result = 0
    for key, val in pairs(g_lglobal.tGuildWarReward) do
        if val.map_id == mapId then
            result = val.round_time
            break
        end
    end
    return result
end

-- 根据mapId（英雄星级和等级）获取公会战奖励
g_lglobal.lGetGuildWarRewardByMapId = function(mapId, heroStar, heroLevel)
    local curInfo = nil;
    if (heroStar ~= nil) then
        for key, val in pairs(g_lglobal.tGuildWarReward) do
            if val.map_id == mapId and val.hero_star == heroStar then
                if curInfo ~= nil then
                    if val.hero_level < curInfo.hero_level then
                        -- and val.hero_level <= heroLevel then
                        curInfo = val;
                    end
                else
                    --                if val.hero_level <= heroLevel then
                    curInfo = val;
                    --                end
                end
            end
        end
    else
        for key, val in pairs(g_lglobal.tGuildWarReward) do
            if (val.map_id == mapId) then
                curInfo = val
                break
            end
        end
    end

    return curInfo;
end

-- 根据shopId获取武器特效信息配置表
g_lglobal.lGetWeaponShowByShopId = function(shopId)
    local pInfo = nil
    for k, v in pairs(g_lglobal.tWeaponShowInfo) do
        if v.shop_item_id == shopId then
            return v
        end
    end

    return nil
end

--[[
    获取天梯升阶数据
    @desc 根据积分和类型获取当前阶和下一阶数据
    @param number iIntegral 当前积分
    @return table,table
    @mw 16.2.26
]]
g_lglobal.lGetPvpLadderUpdateInfo = function(iIntegral)
    local dataType = 9
    local len = table.length(g_lglobal.tRankData)
    local currentData = nil
    local nextData = nil
    local data = { }
    for i = 1, len do
        if (g_lglobal.tRankData[i].rank_type == dataType) then
            table.insert(data, g_lglobal.tRankData[i])
            currentData = g_lglobal.tRankData[i - 1]
        end
    end

    len = table.length(data)
    for i = 1, len do
        if (data[i].max_point > iIntegral) then
            currentData = data[i]
            if ((i + 1) <= len) then
                nextData = data[i + 1]
            end
            break
            --[[elseif( data[i].max_point == iIntegral) then
            currentData = data[i]
            if( (i+1) <= len ) then
                nextData = data[i+1]
            end
            break]]
        end
    end

    return currentData, nextData
end

--[[
    获取天梯每一椽的最高积分
]]
g_lglobal.lGetPvpLadderAllIntegral = function()
    local dataType = 9
    local minLv = 1
    local maxLv = 8
    local len = table.length(g_lglobal.tRankData)
    local result = { }
    local data = { }
    local getPoint = function(lv, itype)
        local point = 0
        for i = 1, #data do
            if (data[i]['level'] == lv) then
                point = data[i].max_point
            end

        end

        return point
    end
    for i = 1, len do
        if (g_lglobal.tRankData[i].rank_type == dataType) then
            table.insert(data, g_lglobal.tRankData[i])
        end
    end

    for i = minLv, maxLv do
        local point = getPoint(i * 3)
        table.insert(result, point)
    end

    return result
end

-- 根据积分获取获取当前天梯阶的等级
g_lglobal.lGetKingPhasesLevel = function(integral)
    for k, v in pairs(g_lglobal.tRankData) do
        if v.rank_type == 9 and integral < v.max_point then
            return v.level
        end
    end
    return 21;
end

-- 根据等级获取天梯阶数据
g_lglobal.lGetKingPhasesData = function(level)
    for k, v in pairs(g_lglobal.tRankData) do
        if v.level == level and v.rank_type == 9 then
            return v;
        end
    end
    return nil;
end

-- 根据key获取奖励数据
g_lglobal.lGetPrizeData = function(key)
    for k, v in pairs(g_lglobal.tPrizeInfo) do
        if v.param_key == key then
            return v;
        end
    end
    return nil;
end

-- 根据key获得对应的数值
g_lglobal.lGetPrizeVal = function(key)
    for k, v in pairs(g_lglobal.tPrizeInfo) do
        if v.param_key == key then
            return tonumber(v.param_val);
        end
    end
    return 0;
end

-- 根据map_id获取掠夺数据
g_lglobal.lGetRobPointCountingData = function(mapId)
    for k, v in pairs(g_lglobal.tRobPointCountingData) do
        if v.map_id == mapId then
            return v;
        end
    end

    return nil;
end

-- 根据mapId 和 难度 获取地图额外信息
g_lglobal.lGetMapExtraInfo = function(mapId, diff)
    for k, v in pairs(g_lglobal.tMapExtraInfo) do
        if (v.map_id == mapId) and diff == v.difficulty then
            return v;
        end
    end
    return nil;
end

-- 根据等级活动天梯特效数据
g_lglobal.lGetKingPvpDataByLevel = function(level)
    for k, v in pairs(g_lglobal.tKingPvpData) do
        if (v.level == level) then
            return v;
        end
    end
    return nil;
end

--[[

    @desc 获取物品的图标路径
    @param goodsId
    @return string
    @mw 16.3.25
]]
local __GoodsIconPathCache__ = { }
g_lglobal.lGetGoodsIconPath = function(goodsId)
    local result = nil
    if (__GoodsIconPathCache__[goodsId] ~= nil) then
        result = __GoodsIconPathCache__[goodsId]
    else
        local goods = g_lglobal:getOriginalGoodsById(goodsId)
        if (goods ~= nil) then
            local icon = UI_COIN_PATH .. goods.icon
            __GoodsIconPathCache__[goodsId] = icon
            result = icon
        end
    end
    return result
end

-- 根据id获取房间信息
g_lglobal.lGetHallRoomInfoById = function(id)
    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if g_lglobal.tViewPVPModel[k].id == id then
            return g_lglobal.tViewPVPModel[k];
        end
    end
    return nil;
end


--[[
    @desc 获取物品的价格信息
    @param goodsId，itemId
    @return table
    @mw 16.3.31
]]
g_lglobal.lGetGoodsPriceInfo = function(itemId, shopType)
    -- 价格
    local price = nil;
    for k, v in pairs(g_lglobal.tViewPrice) do
        if (v.shopItemId == itemId) and(v.shop_type == shopType) then
            price = v
            break;
        end
    end
    return price
end

-- 获取版本信息
g_lglobal.lGetVersionInfo = function()
    local t = { };
    for k, v in pairs(g_lglobal.tVersionInfo) do
        if v.area == g_lglobal:getLocal() then
            table.insert(t, v);
        end
    end

    for k, v in pairs(t) do
        if v.channel_id == DNDUtil:GetChannelId() then
            return v;
        end
    end

    for k, v in pairs(t) do
        if v.channel_id == 0 then
            return v;
        end
    end

    return nil
end


g_lglobal.lGetGuildRoleName = function(id)
    for k, v in pairs(g_lglobal.tGuildRole) do
        if (v.id == id) then
            return v.name;
        end
    end
    return "Không"
end

g_lglobal.lGetOtherRechId = function(id)
    local bz = 0;
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            bz = v.pay_product_id;
            break;
        end
    end

    if bz == nil or bz == "" then
        return 0;
    else
        for k, v in pairs(g_lglobal.tRechargeDate) do
            if v.pay_product_id == bz and id ~= v.id then
                return v.id;
            end
        end
    end
    return 0;
end


g_lglobal.lGetAreaIsExist = function(code)
    for k, v in pairs(g_lglobal.tAreaCode) do
        if v.country == code then
            return true;
        end
    end

    return false;
end

-- 获取场景元素数据
g_lglobal.lGetMapElementsByMapId = function(mapId)
    local t = { }
    for k, v in pairs(g_lglobal.tMapElementsData) do
        if v.map_id == mapId then
            v.intervalRound = v.param1
            -- 间隔回合数
            v.lastRound = 1
            --开始回合数
            v.startRound = 0;
            table.insert(t, v)
        end
    end
    return t
end

-- 更具外装获取英雄显示数据
g_lglobal.lGetHeroShowInfo = function(heroId)
    if g_lglobal.tHeroShow == nil then return nil; end
    for k, v in pairs(g_lglobal.tHeroShow) do
        if v.shop_item_id == heroId then
            return v;
        end
    end
    return nil;
end

-- 根据英雄id 获取 选择英雄的数据
g_lglobal.lGetSelectHeroInfo = function(heroId)
    if g_lglobal.tSelectHeroData == nil then return nil; end
    for k, v in pairs(g_lglobal.tSelectHeroData) do
        if v.hero_id == heroId then
            return v;
        end
    end
    return nil;
end
-- 根据宠物id 获取 选择宠物的数据
g_lglobal.lGetSelectPetInfo = function(petId)
    if g_lglobal.tSelectPetData == nil then return nil; end
    for k, v in pairs(g_lglobal.tSelectPetData) do
        if v.pet_id == petId then
            return v;
        end
    end
    return nil;
end
