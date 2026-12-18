-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/20
-- 此文件由[BabeLua]插件自动生成

LUpdateBag = class('LUpdateBag', function() return { }; end);


function LUpdateBag:lDataProcessing(buf)
    cclog("CMD_PLAYER_UPDATEPLAYERSTOREEQUIPMENTOK");
    cclog("-----------------------push----------------------------")
    local pDNDAccount = g_lglobal:getAccount();
    local pBagCache = pDNDAccount:getBagCache();
    pBagCache.itemIds = table:toShorts(buf.itemIds);
    pBagCache.lastNum = table:toInts(buf.lastNums);
    pBagCache.vStarLevel = table:toBytes(buf.starlevels);
    pBagCache.lastTimeMark = table:toInts(buf.lastTimeMarks);
    pBagCache.uniqId = table:toInts(buf.uniqIds);
    pBagCache.totalItemCount = buf.totalItemCount;
    pBagCache.totalItemNum = buf.totalItemNum;
    pDNDAccount:updateBagCache(pBagCache);
    -----------如果背包是空的把道具放在*登入更好装备推送里--------
    local pDNDAccount = g_lglobal:getAccount();
    local bagInfo = pDNDAccount:getBagBaseInfo();

    if (pDNDAccount:getIsAllBagData() == false) then
        for i = 1, table.getn(buf.itemIds) do
            local goods = g_lglobal:getOriginalGoodsById(buf.itemIds[i]);

            if (goods == nil) then
                cclog("erro ................. goods ...................");
                return;
            end

            if (goods.type > 0) and(goods.type < 7) then
                table.insert(g_lglobal.tUnqiId, buf.uniqIds[i]);
                table.insert(g_lglobal.tItemId, buf.itemIds[i]);
                bIsHaveEqui = true;
            end
        end
    end

    -------------- 是否有装备 判断推出装备
    local bIsHaveEqui = false;

    for i = 1, table.getn(buf.itemIds) do
        local goods = g_lglobal:getOriginalGoodsById(buf.itemIds[i]);
        if (goods.type > 0) and(goods.type < 7) then
            local bIsGoodEqui = false;
            -- 头盔
            if (goods.type == 1) then
                cclog("--------------------------hord---------------------------------");
                local iItemId = pDNDAccount:getPlayer():getSuitHead();
                local bodyGoods = g_lglobal:getOriginalGoodsById(iItemId);
                if (bodyGoods ~= nil) then
                    if (goods.quality > bodyGoods.quality) then
                        bIsGoodEqui = true;
                    end
                else
                    bIsGoodEqui = true;
                end
                -- 衣服
            elseif (goods.type == 2) then
                cclog("--------------------------body--------------------------");
                local iItemId = pDNDAccount:getPlayer():getSuitBody();
                local bodyGoods = g_lglobal:getOriginalGoodsById(iItemId);
                if (bodyGoods ~= nil) then
                    if (goods.quality > bodyGoods.quality) then
                        bIsGoodEqui = true;
                    end
                else
                    bIsGoodEqui = true;
                end
                -- 武器
            elseif (goods.type == 3) then
                cclog("--------------------------weapon--------------------------");
                local iItemId = pDNDAccount:getPlayer():getSuitWeapon();
                local bodyGoods = g_lglobal:getOriginalGoodsById(iItemId);
                if (bodyGoods ~= nil) then
                    if (goods.quality > bodyGoods.quality) then
                        bIsGoodEqui = true;
                    end
                else
                    bIsGoodEqui = true;
                end
                -- 戒指
            elseif (goods.type == 4) then
                cclog("--------------------------ring--------------------------");
                local iItemId = pDNDAccount:getPlayer():getLRingId();
                local bodyGoods = g_lglobal:getOriginalGoodsById(iItemId);
                if (bodyGoods ~= nil) then
                    if (goods.quality > bodyGoods.quality) then
                        bIsGoodEqui = true;
                    end
                else
                    bIsGoodEqui = true;
                end
                if (bIsGoodEqui == false) then
                    iItemId = pDNDAccount:getPlayer():getRRingId();
                    bodyGoods = g_lglobal:getOriginalGoodsById(iItemId);
                    if (bodyGoods ~= nil) then
                        if (goods.quality > bodyGoods.quality) then
                            bIsGoodEqui = true;
                        end
                    else
                        bIsGoodEqui = true;
                    end
                end
                -- 项链
            elseif (goods.type == 6) then
                cclog("--------------------------newcklace--------------------------");
                local iItemId = pDNDAccount:getPlayer():getNecklaceId();
                local bodyGoods = g_lglobal:getOriginalGoodsById(iItemId);
                if (bodyGoods ~= nil) then
                    if (goods.quality > bodyGoods.quality) then
                        bIsGoodEqui = true;
                    end
                else
                    bIsGoodEqui = true;
                end
            end

            bIsHaveEqui = bIsGoodEqui;
            if (bIsHaveEqui == true) then
                break;
            end

        end
    end

    ---- 判断当前情况是否推送
    local bIsShowHint = g_lglobal.bIsShowHint;
    -- -
    local sene = CCDirector:sharedDirector():getRunningScene();
    local layer;
    local secenTag = sene:getTag();
    if (secenTag == g_lglobal.SCENEID_TASK) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_TASK), "DNDSceneTask");
        if (bIsShowHint == false) and(bIsHaveEqui == true) and(layer ~= nil) then
            layer:lEquiRoceShow();
        end
    end

    if (secenTag == g_lglobal.SCENEID_ISLAND) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
        if (bIsShowHint == false) and(bIsHaveEqui == true) and(layer ~= nil) then
            cclog("有更好装备来了");
            layer:lEquiRoceShow();
        end
    end

    -- 刷新红点
    if (secenTag == g_lglobal.SCENEID_ISLAND) then
        layer = clscast(clscast(sene, "CCNode"):getChildByTag(g_lglobal.SCENEID_ISLAND), "DNDSceneIsLand");
        g_lglobal:setHasNewDressTools(g_lglobal:getAccount():isShowDressRedDot());
        layer:lRefreshRedDotShow(false);
    end

end

-- endregion
