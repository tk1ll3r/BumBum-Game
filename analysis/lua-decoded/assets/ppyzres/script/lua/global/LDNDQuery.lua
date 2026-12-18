--region lDNDQuery.lua
--Author : wm
--Date   : 2015/11/5
--相关属性计算
LDNDQuery = class("lDNDQuery", function()
    return DNDQuery:create()
end )

--[[
获取自己的获取英雄总属性： 
heroProperties( int dressItemId )
create wm 15.11.9
@param {number}     dressItemId --外装ID
@return {string} 'hp,defend,attack,crit,crit-rate'
]]
function LDNDQuery:lHeroProperties( dressItemId )
    local result ="0,0,0,0,0" --hp,defend,attack,crit,crit-rate
    local dress = g_lglobal:getMyDressByItemId( dressItemId )
    if( dress == nil ) then return result end

    local pPlayer = g_lglobal:getAccount():getPlayer()
    local role = pPlayer:getJobType()
    local equiALv = g_lglobal:getBagGoodsStarLvByUniqId( dress.equiAUnqid )
    local equiBLv = g_lglobal:getBagGoodsStarLvByUniqId( dress.equiBUnqid )
    result = self:lHeroAllProperties(   pPlayer:getPlayerHp(),
                                        pPlayer:getPlayerAttack(), 
                                        pPlayer:getPlayerDefend(), 
                                        pPlayer:getCrit(), 
                                        pPlayer:getCritRate(), 
                                        dressItemId, 
                                        dress.level, 
                                        dress.star,
                                        dress.iQuailty,
                                        equiALv, 
                                        equiBLv, 
                                        role, 
                                        dress.pretendStrengthenLevel,
                                        dress.iSkinId 
                                     )
    return result
end


--[[
获取外装总属性
create wm 15.11.9
@param {number}     hp,            --生命
@param {number}     attack,        --攻击
@param {number}     defend,        --防御
@param {number}     crit,          --暴击
@param {number}     crit_rate,     --幸运
@param {number}     dressItemId,   --外装ID
@param {number}     dressLevel,    --外装等级
@param {number}     dressStar,     --外装星级
@param {number}     equiALevel,    --外装装备A 等级
@param {number}     equiBLevel,    --外装装备B 等级
@param {number}     playerRole,    --角色
@param {number}     battleSpiritsLv--战魂等级
@param {number}     skinId         --皮肤id
@return {string} 'hp,defend,attack,crit,crit-rate'
]] 
function LDNDQuery:lHeroAllProperties( hp, attack, defend, crit, crit_rate, 
                                     dressItemId, dressLevel, dressStar,zizhiLv,
                                     equiALevel,  equiBLevel, playerRole, battleSpiritsLv, skinId )
    
    if battleSpiritsLv == 127 and self:lIsInUndifferentiatedPvp() == true then
        return self:lGetSelectHeroAttribute(dressItemId) 
    end
    -- 新手关客户端写死外装，但外装等级为0，导致取到的数据为0，此处特殊处理
    if g_lglobal:getNewTeachStep() <= DNDGlobal.DEF_NEWTEACH_GUIDE_ANGER then
        dressStar = 1
        dressLevel = 1
    end
                                        
    local result ="0,0,0,0,0" --hp,defend,attack,crit,crit-rate
    --角色基本属性
    local roleBaseProp = {
        hp=hp,
        defend=defend,
        attack=attack,
        crit = crit,
        crit_rate=crit_rate
    }

    --外装基本属性
    local dressBaseProp = self:lHeroBaseProperrties( dressItemId, dressLevel, dressStar, zizhiLv,equiALevel,equiBLevel, playerRole )
    dressBaseProp = self:lToTable( dressBaseProp )

    --获取外装系数
    local pGoods = g_lglobal:getOriginalGoodsById( dressItemId )
    if( pGoods == nil ) then return result end
    local updateInfo = g_lglobal:getUpdateStarData(dressStar, pGoods.quality)
    if( updateInfo == nil ) then return result end
    local dressFactor = {
        hp       = updateInfo.hp,
        defend   = updateInfo.defend,
        attack   = updateInfo.attack,
        crit     = updateInfo.crit,
        crit_rate= updateInfo.critrate
    }

    --战魂信息
    local battleSpirits = g_lglobal:getZhInfoByPretnedIdAndLevel( dressItemId, battleSpiritsLv )
    if( battleSpirits == nil ) then return result end
    result = self:_lHeroAllProperties(roleBaseProp,dressBaseProp, dressFactor, battleSpirits, skinId, dressItemId)

    return result
end

--[[
获取外装总属性
create wm 15.11.9
@param {table} playerBaseProp 玩家基础属性
@param {table} dressBaseProp 外装基础属性
@param {table} dressFactor  外装系数
@param {c++_table} battleSpirits 战魂系数
@return {string} 'hp,defend,attack,crit,crit-rate'
]]
function LDNDQuery:_lHeroAllProperties( playerBaseProp,dressBaseProp, dressFactor, battleSpirits, skinId, dressItemId)
    local result = {0,0,0,0,0}

    local battleSpiritsGoods = g_lglobal:getOriginalGoodsById( battleSpirits.iZhId )
    local battleSpiritsBaseProp = {}
    if( battleSpiritsGoods ~= nil ) then
        local battleSpiritsEquiInfo = g_lglobal:getEquipmentAttrInfo2( battleSpirits.iLevel, g_lglobal.tConstant.ITEM_TYPE_BATTLESPIRITS, battleSpiritsGoods.quality )
        if( battleSpiritsEquiInfo ~= nil ) then
            battleSpiritsBaseProp.hp        = battleSpiritsEquiInfo.hp
            battleSpiritsBaseProp.attack    = battleSpiritsEquiInfo.attack
            battleSpiritsBaseProp.defend    = battleSpiritsEquiInfo.defend
            battleSpiritsBaseProp.crit      = battleSpiritsEquiInfo.crit
            battleSpiritsBaseProp.crit_rate = battleSpiritsEquiInfo.crit_rate
        else
            battleSpiritsBaseProp.hp        = 0
            battleSpiritsBaseProp.attack    = 0
            battleSpiritsBaseProp.defend    = 0
            battleSpiritsBaseProp.crit      = 0
            battleSpiritsBaseProp.crit_rate = 0
        end
    end

    --公式：外装基础属性 +  战魂基础属性 + 角色的基础属性 * 战魂系数 + 角色基础属性 * 外装系数    
    local A = dressBaseProp                    --外装基础属性
    local B = battleSpiritsBaseProp            --战魂基础属性
    local C = playerBaseProp                   --角色的基础属性
    local D = battleSpirits.iAttrRate * 0.0001--战魂系数
    local E = dressFactor                      --外装系数
    local F = self:lGetAttrBySkinId(skinId); --皮肤属性


    result[1] = math.floor( A.hp        + B.hp        + C.hp        * D + ( C.hp        * (E.hp        * 0.0001)) + F.hp)
    result[2] = math.floor( A.defend    + B.defend    + C.defend    * D + ( C.defend    * (E.defend    * 0.0001)) + F.defend   )
    result[3] = math.floor( A.attack    + B.attack    + C.attack    * D + ( C.attack    * (E.attack    * 0.0001)) + F.attack   )
    result[4] = math.floor( A.crit      + B.crit      + C.crit      * D + ( C.crit      * (E.crit      * 0.0001)) + F.crit     )
    result[5] = math.floor( A.crit_rate + B.crit_rate + C.crit_rate * D + ( C.crit_rate * (E.crit_rate * 0.0001)) + F.crit_rate)

    if self:lIsInUndifferentiatedPvp() == true then
        -- 无差异英雄属性
        local G = g_lglobal.lGetSelectHeroInfo(dressItemId)
        local H = G.hero_rate * 0.0001
        result[1] = math.floor(G.hero_hp)       +       math.floor(result[1] * H )
        result[2] = math.floor(G.hero_defend)   +       math.floor(result[2] * H )
        result[3] = math.floor(G.hero_attack)   +       math.floor(result[3] * H )
        result[4] = math.floor(G.hero_crit)     +       math.floor(result[4] * H )
        result[5] = math.floor(G.hero_critrate) +       math.floor(result[5] * H )
    end

    return table.concat( result, ',' )
end

--[[
获取自己的外装基础属性
create wm 15.11.9
@param {number} dressItemId外装物品ID
@param {number} quailty资质等级
@return {string} 'hp,defend,attack,crit,crit-rate'
]]
function LDNDQuery:lMyHeroBaseProperrtiesA( dressItemId, quailty )
    local result ="0,0,0,0,0" --hp,defend,attack,crit,crit-rate
    --获取指定时装ID的数据
    local dress = g_lglobal:getMyDressByItemId(dressItemId)
    if( dress == nil)  then return result end

    --角色
    local role = g_lglobal:getAccount():getPlayer():getJobType()
    local equiALevel = 0
    local equiBLevel = 0
    --四星装备孔装备属性
    if(dress.equiAUnqid > 0) then
        equiALevel = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiAUnqid)
    end

    --五星装备孔装备属性
    if(dress.equiBUnqid > 0) then
        equiBLevel = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiBUnqid)
    end

    if(quailty == 0 or quailty == nil) then
        quailty = dress.iQuailty
    end
    result = self:lHeroBaseProperrties( dressItemId, dress.level, dress.star, quailty,equiALevel,equiBLevel,role)

    return result
end

--[[
获取自己的外装基础属性
create wm 15.11.9
@param {number} dressItemId外装物品ID
@param {number} lv外装等级
@return {string} 'hp,defend,attack,crit,crit-rate'
]]
function LDNDQuery:lMyHeroBaseProperrtiesB( dressItemId, lv )
    local result ="0,0,0,0,0" --hp,defend,attack,crit,crit-rate
    --获取指定时装ID的数据
    local dress = g_lglobal:getMyDressByItemId(dressItemId)
    if( dress == nil)  then return result end

    --角色
    local role = g_lglobal:getAccount():getPlayer():getJobType()
    local equiALevel = 0
    local equiBLevel = 0
    --四星装备孔装备属性
    if(dress.equiAUnqid > 0) then
        equiALevel = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiAUnqid)
    end

    --五星装备孔装备属性
    if(dress.equiBUnqid > 0) then
        equiBLevel = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiBUnqid)
    end

    if(lv == 0 ) then
        lv = dress.level
    end

    result = self:lHeroBaseProperrties( dressItemId, lv, dress.star, dress.iQuailty,equiALevel,equiBLevel,role)

    return result
end

--[[
获取自己的外装基础属性
create wm 15.11.19
@param {number} dressItemId外装物品ID
@param {number} dressStar外装星级
@return {string} 'hp,defend,attack,crit,crit-rate'
]]
function LDNDQuery:lMyHeroBaseProperrtiesC( dressItemId, dressStar )
    local result ="0,0,0,0,0" --hp,defend,attack,crit,crit-rate
    --获取指定时装ID的数据
    local dress = g_lglobal:getMyDressByItemId(dressItemId)
    if( dress == nil)  then return result end

    --角色
    local role = g_lglobal:getAccount():getPlayer():getJobType()
    local equiALevel = 0
    local equiBLevel = 0
    --四星装备孔装备属性
    if(dress.equiAUnqid > 0) then
        equiALevel = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiAUnqid)
    end

    --五星装备孔装备属性
    if(dress.equiBUnqid > 0) then
        equiBLevel = g_lglobal:getBagGoodsStarLvByUniqId(dress.equiBUnqid)
    end

    if(dressStar == 0 ) then
        dressStar = dress.star
    end

    result = self:lHeroBaseProperrties( dressItemId, dress.level, dressStar, dress.iQuailty,equiALevel,equiBLevel,role)

    return result
end

--[[
获取别人的获取别人的：
create wm 15.11.9
@param {number} dressItemId  外装Id 
@param {number} dressLevel   外装
@param {number} dressStar    外装星级
@param {number} equiALevel   外装装备A等级
@param {number} equiBLevel   外装装备B等级
@param {number}  playerRole  玩家职业
@return {string} 'hp,defend,attack,crit,crit-rate'
]]
function LDNDQuery:lHeroBaseProperrties( dressItemId, dressLevel, dressStar, zizhiLv,equiALevel,equiBLevel, playerRole )
    local result = {0,0,0,0,0}

    --获取时装的物品原始数据
    local pGoods = g_lglobal:getOriginalGoodsById( dressItemId )
    if( pGoods == nil ) then return table.concat( result,',' ) end

    --获取时装配置属性
    local pAttr = g_lglobal:getEquipmentAttrInfo4(g_lglobal.tConstant.ITEM_TYPE_PRETEND, playerRole, dressLevel,pGoods.quality )
    if( pAttr  == nil ) then return table.concat( result,',' ) end

    --获取时装升星数据
    local  updateInfo = g_lglobal:getUpdateStarData(dressStar, pGoods.quality)
    --星级系数
    local iAttrRate = 1.0
    if( updateInfo ~= nil ) then iAttrRate = tonumber(string.format("%.6f", updateInfo.iAttrRate)) end
    --计算装A与装备B的附加属性
    local fixAttrs = {0, 0, 0, 0, 0}
    local pEquipmentData = g_lglobal:getPretendEquipmentDataByPretendId(dressItemId)
    if( pEquipmentData ==  nil ) then return table.concat( result,',' ) end
    local equiAItemId = pEquipmentData.itemAId
    local equiBItemId = pEquipmentData.itemBId
    --装备A (四星开启)
    if(equiAItemId > 0) then
        local curLv = equiALevel
        local goods = g_lglobal:getOriginalGoodsById(equiAItemId)

        if(goods == nil) then
            pGoods = g_lglobal:getOriginalGoodsById(pEquipmentData.itemAId)
            curLv = 1
        end 
        if(goods ~= nil) then
            local pEquipInfo = g_lglobal:getEquipmentAttrInfo2(curLv, goods.type, goods.quality)

            if(pEquipInfo ~= nil) then
               fixAttrs[1] = fixAttrs[1] + pEquipInfo.hp
               fixAttrs[2] = fixAttrs[2] + pEquipInfo.defend
               fixAttrs[3] = fixAttrs[3] + pEquipInfo.attack
               fixAttrs[4] = fixAttrs[4] + pEquipInfo.crit
               fixAttrs[5] = fixAttrs[5] + pEquipInfo.crit_rate
            end
        end
    end


    --装备B (五星开启)
    if( equiBItemId > 0 ) then
        local curLv = equiBLevel
        local goods = g_lglobal:getOriginalGoodsById(equiBItemId)
        if(goods == nil) then
            goods = g_lglobal:getOriginalGoodsById(pEquipmentData.itemBId)
            curLv = 1
        end 

        if(goods ~= nil) then
            local pEquipInfo = g_lglobal:getEquipmentAttrInfo2(curLv, goods.type, goods.quality)

            if(pEquipInfo ~= nil) then
                fixAttrs[1] = fixAttrs[1] + pEquipInfo.hp
                fixAttrs[2] = fixAttrs[2] + pEquipInfo.defend
                fixAttrs[3] = fixAttrs[3] + pEquipInfo.attack
                fixAttrs[4] = fixAttrs[4] + pEquipInfo.crit
                fixAttrs[5] = fixAttrs[5] + pEquipInfo.crit_rate
            end
        end
    end

    --资质系数
    local aptitudeInfo = g_lglobal:getUpdateStarData(zizhiLv, pGoods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE)
    local iAptitudeRate = 1.0
    if( aptitudeInfo ~= nil )then
        iAptitudeRate = tonumber(string.format("%.6f", aptitudeInfo.iAttrRate));
    end

    --公式：外装属性 * 星级系数 * 资质系数 + （装备A属性（等级） + 装备B属性（等级））
    result[1] = math.floor(pAttr.hp        * (iAttrRate * iAptitudeRate) + fixAttrs[1])
    result[2] = math.floor(pAttr.defend    * (iAttrRate * iAptitudeRate) + fixAttrs[2])
    result[3] = math.floor(pAttr.attack    * (iAttrRate * iAptitudeRate) + fixAttrs[3])
    result[4] = math.floor(pAttr.crit      * (iAttrRate * iAptitudeRate) + fixAttrs[4])
    result[5] = math.floor(pAttr.crit_rate * (iAttrRate * iAptitudeRate) + fixAttrs[5])

    return self:lToStr(result)
end

--根据外装id获取对应的玩家本体的转化属性
function LDNDQuery:lGetPlayerConvAttrByPretendId(pretendId)
    local result = self:lCreatePropTpl(); --hp,defend,attack,crit,crit-rate

    --获取外装物品信息(本地)
    local dressInfo = g_lglobal:getOriginalGoodsById(pretendId);
    if dressInfo == nil then
        return self:lToStrByTpl(result);
    end

    --获取已获取的外装信息
    local myDressData = g_lglobal:getMyDressByItemId(dressInfo.id);
    if myDressData == nil then
        return self:lToStrByTpl(result);
    end

    --获取外装星级转化率
    local starData = g_lglobal:getUpdateStarData(myDressData.star, dressInfo.quality, dressInfo.type);
    local starRate = 0;
    if starData ~= nil then
        starRate = starData.hp * 0.0001;
    end

    --获取战魂转化率
    local zhLevel = g_lglobal:getDressZhLevel(dressInfo.id);
    local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(dressInfo.id, zhLevel);
    local zhRate = 0;
    if zhInfo ~= nil then
        zhRate = zhInfo.iAttrRate * 0.0001;
    end

    --总转化率
--    local allRate = starRate + zhRate;

    local pPlayer = g_lglobal:getAccount():getPlayer();

    local test = math.floor(pPlayer:getPlayerDefend() * zhRate);

    result.hp = math.floor(pPlayer:getPlayerHp() * starRate) + math.floor(pPlayer:getPlayerHp() * zhRate);
	result.attack = math.floor(pPlayer:getPlayerAttack() * starRate) + math.floor(pPlayer:getPlayerAttack() * zhRate);
	result.defend = math.floor(pPlayer:getPlayerDefend() * starRate) + math.floor(pPlayer:getPlayerDefend() * zhRate);
	result.crit = math.floor(pPlayer:getCrit() * starRate) + math.floor(pPlayer:getCrit() * zhRate);
	result.crit_rate = math.floor(pPlayer:getCritRate() * starRate) + math.floor(pPlayer:getCritRate() * zhRate);

    return self:lToStrByTpl(result);
end

--根据id获取自己的战魂属性
function LDNDQuery:lGetMyHeroAdamWarAttrById(pretendId)
    local result = self:lCreatePropTpl(); --hp,defend,attack,crit,crit-rate

    --获取战魂等级
    local zhLevel = g_lglobal:getDressZhLevel(pretendId);
    --获取战魂信息
    local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(pretendId, zhLevel);
    if zhInfo ~= nil then
        local zhGoodsInfo = g_lglobal:getOriginalGoodsById(zhInfo.iZhId);
        if zhGoodsInfo ~= nil then
            local curAttrInfo = g_lglobal:getEquipmentAttrInfo2(zhLevel, zhGoodsInfo.type, zhGoodsInfo.quality);
            if curAttrInfo ~= nil then
				result.hp = curAttrInfo.hp;
				result.defend = curAttrInfo.defend;
				result.attack = curAttrInfo.attack;
				result.crit = curAttrInfo.crit;
				result.crit_rate = curAttrInfo.crit_rate;
            end
        end

    end

    return self:lToStrByTpl(result);
end

--根据英雄id获取自已的英雄战力
function LDNDQuery:lGetMyHeroFightById(pretendId)
    --英雄战力=英雄基础战力+主角转化战力+战魂战力
    local fighting = 0;

    local result = self:lCreatePropTpl(); --hp,defend,attack,crit,crit-rate

    --本体转化后属性
    local playerAttr = self:getPlayerConvAttrByPretendId(pretendId);
	result.hp = playerAttr.hp;
	result.defend = playerAttr.defend;
	result.attack = playerAttr.attack;
	result.crit = playerAttr.crit;
	result.crit_rate = playerAttr.crit_rate;

    --英雄基础属性
    local heroAttr = self:lToTable(self:lMyHeroBaseProperrtiesA(pretendId));
	result.hp = result.hp + heroAttr.hp;
	result.defend = result.defend + heroAttr.defend;
	result.attack = result.attack + heroAttr.attack;
	result.crit = result.crit + heroAttr.crit;
	result.crit_rate = result.crit_rate + heroAttr.crit_rate;
    

    --战魂战力
    local adamWarAttr = self:lToTable(self:lGetMyHeroAdamWarAttrById(pretendId));
	result.hp = result.hp + adamWarAttr.hp;
	result.defend = result.defend + adamWarAttr.defend;
	result.attack = result.attack + adamWarAttr.attack;
	result.crit = result.crit + adamWarAttr.crit;
	result.crit_rate = result.crit_rate + adamWarAttr.crit_rate;

    --获取皮肤属性
    local skinAttr = self:lGetSkinAttrByHeroId(pretendId);
	result.hp = result.hp + skinAttr.hp;
	result.defend = result.defend + skinAttr.defend;
	result.attack = result.attack + skinAttr.attack;
	result.crit = result.crit + skinAttr.crit;
	result.crit_rate = result.crit_rate + skinAttr.crit_rate;

    --加上英雄技能战力
    local dress = g_lglobal:getMyDressByItemId(pretendId);
    local heroSkillFihgt = 0;
    if dress ~= nil then
        heroSkillFihgt = math.floor(dress.level * (g_lglobal.tConfig.fightWeightSkin / 100));
    end

    --英雄战斗力
    fighting = g_lglobal:calculateGeneralAttribFight(result.attack, result.hp, result.defend, result.crit_rate, result.crit);
    --乘与总系数
    fighting = math.floor(fighting * (g_lglobal.tConfig.totalFightCoefSkin / 100)) + heroSkillFihgt;

    fighting = fighting + g_lglobal.iMySkilFighting;

    return fighting;
end

--获取对应英雄已穿戴得皮肤属性
function LDNDQuery:lGetSkinAttrByHeroId(heroId)
    local skinDataList = g_lglobal:lGetAllSkinsByPretnedId(heroId);
    local result = self:lCreatePropTpl(); --hp,defend,attack,crit,crit-rate

    local dressData = g_lglobal:getMyDressByItemId(heroId);
    --本地背包缓存索引
    if dressData ~= nil and dressData.iSkinId > 0 then
        result = self:lGetAttrBySkinId(dressData.iSkinId);
    end

    return result;
end

--根据英雄皮肤id获取皮肤属性
function LDNDQuery:lGetAttrBySkinId(skinId)
    local result = self:lCreatePropTpl(); --hp,defend,attack,crit,crit-rate
    --已获得的皮肤
    local skinInfo = g_lglobal:getOriginalGoodsById(skinId);
    if skinInfo ~= nil then
        local skinAttribute = g_lglobal:getEquipmentAttrInfo(skinInfo.advanced_level, skinInfo.type, skinInfo.quality, 0);

        if (skinAttribute.hp > 0) then
            result.hp = result.hp + skinAttribute.hp;
        end
        if (skinAttribute.defend > 0) then
            result.defend = result.defend + skinAttribute.defend;
        end
        if (skinAttribute.attack > 0) then
            result.attack = result.attack + skinAttribute.attack;
        end
        if (skinAttribute.crit > 0) then
            result.crit = result.crit + skinAttribute.crit;
        end
        if (skinAttribute.crit_rate > 0) then
            result.crit_rate = result.crit_rate + skinAttribute.crit_rate;
        end
    end

    return result;
end

--根据table(skinIds)返回所有皮肤id的属性
function LDNDQuery:lGetAllAttrBySkinIds(tSkinId)
    local result = self:lCreatePropTpl();

    for key, val in pairs(tSkinId) do
        local skinAttribute = self:lGetAttrBySkinId(val);
        if (skinAttribute.hp > 0) then
            result.hp = result.hp + skinAttribute.hp;
        end
        if (skinAttribute.defend > 0) then
            result.defend = result.defend + skinAttribute.defend;
        end
        if (skinAttribute.attack > 0) then
            result.attack = result.attack + skinAttribute.attack;
        end
        if (skinAttribute.crit > 0) then
            result.crit = result.crit + skinAttribute.crit;
        end
        if (skinAttribute.crit_rate > 0) then
            result.crit_rate = result.crit_rate + skinAttribute.crit_rate;
        end
    end

    return result;
end

--根据外装id获取资质属性
function LDNDQuery:lGetMyHeroZiZhiById(pretendId)
    local result = self:lCreatePropTpl(); --hp,defend,attack,crit,crit-rate
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    local dress = g_lglobal:getMyDressByItemId(pretendId);
    if goods ~= nil and dress ~= nil then
        --获取资质系数
        local zizhiInfo = g_lglobal:getUpdateStarData(dress.iQuailty, goods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE);
        local aptitudeRate = 1;
        if zizhiInfo ~= nil then
            aptitudeRate = zizhiInfo.iAttrRate;
        end

		result.hp = math.floor(goods.add_hp * aptitudeRate);
		result.attack = math.floor(goods.add_attack * aptitudeRate); 
		result.defend = math.floor(goods.add_defend * aptitudeRate);
		result.crit = math.floor(goods.add_crit * aptitudeRate);
		result.crit_rate = math.floor(goods.add_crit_rate * aptitudeRate);

    end

    return self:lToStrByTpl(result);
end

--根据外装品质和外装ID获取资质属性
function LDNDQuery:lGetPlayerHeroZiZhiByInfo(dressQuilty, pretendId)
    local result = self:lCreatePropTpl();
    local goods = g_lglobal:getOriginalGoodsById(pretendId);
    if (goods ~= nil) then
        local zizhiInfo = g_lglobal:getUpdateStarData(dressQuilty, goods.quality, g_lglobal.tConstant.ITEM_TYPE_APTITUDE);
        local aptitudeRate = 1;
        if (zizhiInfo ~= nil) then
            aptitudeRate = zizhiInfo.iAttrRate;
        end

	    result.hp = math.floor(goods.add_hp * aptitudeRate);
	    result.attack = math.floor(goods.add_attack * aptitudeRate); 
	    result.defend = math.floor(goods.add_defend * aptitudeRate);
	    result.crit = math.floor(goods.add_crit * aptitudeRate);
	    result.crit_rate = math.floor(goods.add_crit_rate * aptitudeRate);
    end
    return self:lToStrByTpl(result);
end

--根据宠物唯一id获取玩家宠物战力
function LDNDQuery:lGetMyPetFightByUniqId(uniqId)
    local fightPet = 0;
    local petData = g_lglobal:getAccount():getPetBaseInfo();
    if petData == nil then
        return fightPet;
    end

    if petData.vPetFightPos:size() <= 0 then
        return fightPet;
    end

    --计算属性
    local allPetAttackVal = 0;    --宠物攻击（总）
    --增加角色的属性（总）
	local addHp = 0;
	local addDefense = 0;
	local addAttack = 0;
	local addCrit = 0;
	local addCritRate = 0;

    local petUniqId = uniqId;
    local bagItemIndex = g_lglobal:getPetBagIndexByUniqId(petUniqId);
    if bagItemIndex == -1 then
        return fightPet;
    end

    --获取本地信息
    local shopItemInfo = g_lglobal:getOriginalGoodsById(petData.vPetShopId[bagItemIndex]);
    if shopItemInfo == nil then
        return fightPet;
    end

    --获取强化信息
    local petEquipInfo = g_lglobal:getEquipmentAttrInfo(petData.vPetLevel[bagItemIndex], shopItemInfo.type, shopItemInfo.quality, shopItemInfo.role);

    --品阶
    local petAdvanceVal = petEquipInfo.advanced_level + petEquipInfo.quality;
    
    --是否队长
    local isCaptain = g_lglobal:petIsCaptainByUniqId(petUniqId);

    --宠物攻击(只有队长才计算宠物伤害)
    if isCaptain == true then
        allPetAttackVal = allPetAttackVal + petEquipInfo.attack;
    end

    --技能附加属性
    local weaponSkillId = shopItemInfo.addition_skill_id;

    if weaponSkillId > 0 then
        local weaponSkillinfo = g_lglobal:getWeaponSkillById(weaponSkillId);
        --当前等级技能信息
        local curPetSkillinfo = g_lglobal:getWeaponSkillByLevelAndType(petAdvanceVal, weaponSkillinfo.uniqueId);

        if curPetSkillinfo.attrType == 1 then
            addHp = addHp + curPetSkillinfo.param2;
        elseif curPetSkillinfo.attrType == 2 then
            addDefense = addDefense + curPetSkillinfo.param2;
        elseif curPetSkillinfo.attrType == 3 then
            addAttack = addAttack + curPetSkillinfo.param2;
        elseif curPetSkillinfo.attrType == 5 then
            addCrit = addCrit + curPetSkillinfo.param2;
        elseif curPetSkillinfo.attrType == 4 then
            addCritRate = addCritRate + curPetSkillinfo.param2;
        end

    end

    --宠物战斗力=主角加成：攻击+生命+防御+（幸运+暴击）*0.5+宠物攻击*2
    fightPet = g_lglobal:calculateGeneralAttribFight(addAttack, addHp, addDefense, addCritRate, addCrit) + allPetAttackVal * 2;
    --乘与宠物系数
    fightPet = math.floor(fightPet * (g_lglobal.tConfig.totalFightCoefPet / 100));

    return fightPet;

end

--计算玩家穿戴的装备战斗力（包括附魔镶嵌等）
function LDNDQuery:lGetMyPutOnEquipFight()
    local fightEquip = 0;
    local pDataList = g_lglobal:getAccount():getBagBaseInfo();
    if pDataList == nil then
        return fightEquip;
    end

    local vEquipmentData = {};

    for i = 0, pDataList.vItemId:size() -1 do
        local eq = {};
        eq.itemId = pDataList.vItemId[i];
        eq.lastNum = pDataList.lastNum[i];
        eq.proficiency = pDataList.proficiency[i];
        eq.hasExpired = pDataList.hasExpired[i];
        eq.skillId1 = pDataList.skillId1[i];
        eq.skillId2 = pDataList.skillId2[i];
        eq.starLevel = pDataList.starLevel[i];
        eq.lastTimeMark = pDataList.lastTimeMark[i];
        eq.uniqId = pDataList.uniqId[i];
        if pDataList.isPutOn[i] < 255 then
            eq.isPutOn = true;
        else
            eq.isPutOn = false;
        end
        eq.hpStoneId = pDataList.hpStoneId[i];
        eq.defendStoneId = pDataList.defendStoneId[i];
        eq.attackStoneId = pDataList.attackStoneId[i];
        eq.critStoneId = pDataList.critStoneId[i];
        eq.critRateStoneId = pDataList.critRateStoneId[i];
        eq.vLHAddHp = pDataList.vLHAddHp[i];
        eq.vLHAddDefened = pDataList.vLHAddDefened[i];
        eq.vLHAddAtk = pDataList.vLHAddAtk[i];
        eq.vLHAddCrit = pDataList.vLHAddCrit[i];
        eq.vLHAddCritRate = pDataList.vLHAddCritRate[i];
        eq.vLHExAddHp = pDataList.vLHExAddHp[i];
        eq.vLHExAddDefened = pDataList.vLHExAddDefened[i];
        eq.vLHExAddAtk = pDataList.vLHExAddAtk[i];
        eq.vLHExAddCrit = pDataList.vLHExAddCrit[i];
        eq.vLHExAddCritRate = pDataList.vLHExAddCritRate[i];

        --只添加已穿戴的
        if eq.isPutOn == true then
            table.insert(vEquipmentData, eq);
        end

    end
    
    for k, v in pairs(vEquipmentData) do
        local item = v;
        local origGoods = g_lglobal:getOriginalGoodsById(item.itemId);
        if origGoods ~= nil then
            local strengthenInfo = g_lglobal:getEquipmentAttrInfo(item.starLevel, origGoods.type, origGoods.quality, origGoods.role);

            local origHpGoods = g_lglobal:getOriginalGoodsById(item.hpStoneId);
            local origAtkGoods = g_lglobal:getOriginalGoodsById(item.attackStoneId);
            local origdefendGoods = g_lglobal:getOriginalGoodsById(item.defendStoneId);
            local origCritGoods = g_lglobal:getOriginalGoodsById(item.critStoneId);
            local origCritRateGoods = g_lglobal:getOriginalGoodsById(item.critRateStoneId);

            --镶嵌属性
            local xqAddHp = 0;
            local xqAddAtk = 0;
            local xqAddDefend = 0;
            local xqAddCrit = 0;
            local xqAddCritRate = 0;

            if origHpGoods ~= nil then
                xqAddHp = origHpGoods.add_hp;
            end
            if origAtkGoods ~= nil then
                xqAddAtk = origAtkGoods.add_attack;
            end
            if origdefendGoods ~= nil then
                xqAddDefend = origdefendGoods.add_defend;
            end
            if origCritGoods ~= nil then
                xqAddCrit = origCritGoods.add_crit;
            end
            if origCritRateGoods ~= nil then
                xqAddCritRate = origCritRateGoods.add_crit_rate;
            end

            --炼化属性
            local lhAddHp = item.vLHAddHp;
            local lhAddAtk = item.vLHAddAtk;
            local lhAddDefend = item.vLHAddDefened;
            local lhAddCrit = item.vLHAddCrit;
            local lhAddCritRate = item.vLHAddCritRate;

            if item.vLHExAddHp == 1 then
                lhAddHp = strengthenInfo.hp * item.vLHAddHp * 0.01;
            end
            if item.vLHExAddAtk == 1 then
                lhAddAtk = strengthenInfo.attack * item.vLHAddAtk * 0.01;
            end
            if item.vLHExAddDefened == 1 then
                lhAddDefend = strengthenInfo.defend * item.vLHAddDefened * 0.01;
            end
            if item.vLHExAddCrit == 1 then
                lhAddCrit = strengthenInfo.crit * item.vLHAddCrit * 0.01;
            end
            if item.vLHExAddCritRate == 1 then
                lhAddCritRate = strengthenInfo.crit_rate * item.vLHAddCritRate * 0.01;
            end

            vEquipmentData[k].hp       = strengthenInfo.hp        + xqAddHp       + lhAddHp;
		    vEquipmentData[k].atk      = strengthenInfo.attack    + xqAddAtk      + lhAddAtk;
		    vEquipmentData[k].defened  = strengthenInfo.defend    + xqAddDefend   + lhAddDefend;
		    vEquipmentData[k].crit     = strengthenInfo.crit      + xqAddCrit     + lhAddCrit;
		    vEquipmentData[k].critRate = strengthenInfo.crit_rate + xqAddCritRate + lhAddCritRate;
		    vEquipmentData[k].quality  = strengthenInfo.quality;
		    vEquipmentData[k].flag     = -1;


		    --装备战斗力(装备战斗力=攻击+生命+防御+（幸运+暴击）*0.5  ----包括镶嵌和附魔)
		    vEquipmentData[k].fighting = g_lglobal:calculateGeneralAttribFight(vEquipmentData[k].atk, vEquipmentData[k].hp, vEquipmentData[k].defened, vEquipmentData[k].critRate, vEquipmentData[k].crit);
		    fightEquip = fightEquip + vEquipmentData[k].fighting;
        end
    end

	--乘与装备系数
	fightEquip = math.floor(fightEquip * (g_lglobal.tConfig.totalFightCoefEquip / 100));
    
    return fightEquip;
end

--获取上场的3个角色战力
function LDNDQuery:lGetBattleHeroFight()
    local allFight = 0;

    --获取外装
    local myPretendIds = g_lglobal:lGetGuildFightTeamIds();

    for k, v in pairs(myPretendIds) do
        if v ~= -1 then
            if v == 0 then
                --如果id等于0是英雄本体
                allFight = allFight + g_lglobal:getAccount():getPlayer():getPlayerFighting();
            else
                --英雄
                allFight = allFight + self:lGetMyHeroFightById(v);
            end
        end
    end

    return allFight;
end

--[[
将字符串转为table
]]
function LDNDQuery:lToTable( propString )
    propString = string.split(propString, ',')
    return {
        hp= tonumber(propString[1]),
        defend = tonumber(propString[2]),
        attack = tonumber(propString[3]),
        crit= tonumber(propString[4]),
        crit_rate= tonumber(propString[5]),
    }
end
--[[
将table转为字符串
]]
function LDNDQuery:lToStr( tab )
    return table.concat( tab, ',');
end

--[[
创建模板
]]
function LDNDQuery:lCreatePropTpl()
    local propTab = {};
    propTab.hp = 0;
    propTab.defend = 0;
    propTab.attack = 0;
    propTab.crit = 0;
    propTab.crit_rate = 0;
    return propTab;
end

--[[
将模板转为字符串
]]
function LDNDQuery:lToStrByTpl(tab)
    return string.format('%d,%d,%d,%d,%d', tab.hp, tab.defend, tab.attack, tab.crit, tab.crit_rate);
end

-- 用来无差异英雄 返回 英雄基础属性
function LDNDQuery:lGetSelectHeroAttribute(dressId)
    local A = g_lglobal.lGetSelectHeroInfo(dressId)
    local result = { 0, 0, 0, 0, 0 }
    result[1] = math.floor(A.hero_hp)
    result[2] = math.floor(A.hero_defend)
    result[3] = math.floor(A.hero_attack)
    result[4] = math.floor(A.hero_crit)
    result[5] = math.floor(A.hero_critrate)
    return table.concat( result, ',' )
end

-- 是否 无差异 pvp
function LDNDQuery:lIsInUndifferentiatedPvp()
    local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
    if mapInfo then
        if mapInfo.type == DEF_MAP_TYPE_NORMAL and g_lglobal:lGetBattleGlobal():lGetBattleModeType() == g_lglobal.tConstant.PVP_MODE_TYPE_INDIS then
            return true
        end
    end
    return false
end
-- endregion
