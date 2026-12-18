-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LDNDScenePVEBattleLoading = class('LDNDScenePVEBattleLoading', function()
    return clscast(clscast(DNDScenePVEBattleLoading:scene(g_lglobal.SCENEID_LOADINGPVE), "CCNode"):getChildByTag(g_lglobal.SCENEID_LOADINGPVE), "DNDScenePVEBattleLoading");
end )

local m = LDNDScenePVEBattleLoading;
m.pUiLayer = nil;

-- 初始化函数
function LDNDScenePVEBattleLoading:lInit()
    cclog("Init LDNDScenePVEBattleLoading");
end



function LDNDScenePVEBattleLoading:lOnNetRecv(buf)

end


function LDNDScenePVEBattleLoading:lOnEnter()
    self.pUiLayer = clscast(self:getUiLayer(), "TouchGroup");
    
    --背景
    local loadingBgImg = clscast(self.pUiLayer:getWidgetByName("imgBg"), "ImageView");
    --描述层
    local loadingDescPanel = clscast(self.pUiLayer:getWidgetByName("panelBg"), "Layout");
    --技能信息
    local tSkillName = {};
    local tSkillNameZhu = {};
    for i = 1, 4 do
        local skillItem = clscast(self.pUiLayer:getWidgetByName("imgIconSkill" .. i), "ImageView");
        --技能名称
        tSkillName[i] = _.getLabelBMFontByName(skillItem, "fnt02skillname");
        tSkillNameZhu[i] = skillItem;
        tSkillNameZhu[i]:setVisible(false);
    end
    --描述信息
    local loadingTipsLab = _.getLabelByName(loadingDescPanel, "txtTips");
    --次登
    local ciDengFnt = _.getLabelByName(loadingDescPanel, "fntCideng");
    --首充
    local shouChongFnt = _.getLabelByName(loadingDescPanel, "fntShouchong");

    local herName = self.pUiLayer:getWidgetByName("Panel_name");
    --大名
    local heroBigName = _.getLabelBMFontByName(herName, "fntHeroName");

    local loadingInfo = self:lGetOneRandomInfo();

    if loadingInfo ~= nil then
        if loadingInfo.bg ~= "" then
            loadingBgImg:loadTexture(UI_BG_PATH .. loadingInfo.bg .. '.jpg');
        end

        loadingTipsLab:setText(loadingInfo.curDesc);

        if loadingInfo.zhanhun == nil or loadingInfo.zhanhun == "" then  
            tSkillName[4]:setText(loadingInfo.skill);
            tSkillNameZhu[4]:setVisible(true);
        else
            tSkillName[1]:setText(loadingInfo.skill);
            tSkillName[2]:setText(loadingInfo.zhanhun);
            tSkillName[3]:setText(loadingInfo.dazhao);
            tSkillNameZhu[1]:setVisible(true);
            tSkillNameZhu[2]:setVisible(true);
            tSkillNameZhu[3]:setVisible(true);
        end


        if loadingInfo.hide_action == 1 then
            shouChongFnt:setVisible(true);
        elseif loadingInfo.hide_action == 2 then
            ciDengFnt:setVisible(true);
        end

        heroBigName:setText(loadingInfo.name);

        self:setLoadBarTip(loadingInfo.barTips);
    end


    if self:getIsNewTeach() == true or g_lglobal.tConfig.isShowPretend == false then
        loadingDescPanel:setScale(0);
        loadingBgImg:loadTexture(UI_BG_PATH .. 'imgLoading_all' .. '.jpg');
    end

--    loadingBgImg:setVisible(false);

--    g_lglobal.tPveLoadingDesc
    g_lglobal:lSetIsloadingScene(true)
end

--获取当前hideAction类型(1:首充 2:次登录)
function LDNDScenePVEBattleLoading:lGetHideActionType()
    local hideAction = 0;
    --vip等于0表示首充未完成
    local playerVip = g_lglobal:getAccount():getPlayer():getVipLevel();
    --未获得钢铁侠表示次登未完成
    local hasGTXHero = self:lHasGangTieXia();

    if playerVip <= 0 then
        hideAction = 1;
    elseif hasGTXHero == false then
        hideAction = 2;
    end
    
    return hideAction;
end

--判断hideAction是否完成
function LDNDScenePVEBattleLoading:lIsFinishHideAction(hideAction)
    
    if hideAction == 1 then
        local playerVip = g_lglobal:getAccount():getPlayer():getVipLevel();
        if playerVip > 0 then
            return true;
        end
    end

    if hideAction == 2 then
        if self:lHasGangTieXia() == true then
            return true;
        end
    end

    return false;
end

-- 过滤一些不需要显示的loading 图
function LDNDScenePVEBattleLoading:lIsShowHero(heroId)

    local tHideHeroId = g_lglobal.tSDKConfig.SDK_LOADING_NOTSHOWHERO;
    if tHideHeroId == nil then 
        return true;
    end
    
    for k , v in pairs(tHideHeroId) do
        if v == heroId then
            return false;
        end
    end
    return true;
end

--获取当前随机的信息
function LDNDScenePVEBattleLoading:lGetOneRandomInfo()
    local hideType = self:lGetHideActionType();

    local tRandList = {};

    local curDescRate1 = 0;  --当前描述1递增随机值

    local tHideAction0 = {};   --记录hideAction是0的数据

    for k, v in pairs(g_lglobal.tPveLoadingDesc) do
        if self:lIsShowHero(v.shop_item_id) == true then
            if hideType == 0 then
                --等于0表示所有都完成
                if v.hide_action == 0 then
                    curDescRate1 = curDescRate1 + (v.desc_1_rate / 100);
    --                v.rateIndex = curDescRate1;
                    table.insert(tRandList,v);
                end
            else
                --除0外小于hideAction的数据
                if v.hide_action ~= 0 and self:lIsFinishHideAction(v.hide_action) == false then
                    curDescRate1 = curDescRate1 + (v.desc_1_rate / 100);
    --                v.rateIndex = curDescRate1;
                    table.insert(tRandList,v);
                end

                if v.hide_action == 0 then
                    table.insert(tHideAction0,v);
                end
            end
        end
    end

    --如果概率小于100再随机抽取相应概率的描述2
    if hideType ~= 0 then
        local hide0Count = #tHideAction0;
        if curDescRate1 < 100 then
            --剩余抽取条数
            local surRandNum = math.floor((100 - curDescRate1) / 10);
            for i = 1,surRandNum do
                local randIndex = math.random(0, hide0Count);
                if randIndex < 1 then
                    randIndex = 1;
                end
                if tHideAction0[randIndex] ~= nil then
                    table.insert(tRandList,tHideAction0[randIndex]);
                end
            end
        
        end
    end

    --随机一条信息
    local curRandInfo = nil;
    local randLen = #tRandList;
    local randIndex = math.random(0, randLen);
    if randIndex < 1 then
        randIndex = 1;
    end
    for k, v in pairs(tRandList) do
        if k == randIndex then
            curRandInfo = v;
            break;
        end
    end
    --容错
    if curRandInfo == nil then
        if randLen > 0 then
            curRandInfo = tRandList[1];
        else
            return nil;
        end
    end

    --判断取哪个描述(如果描述1概率不足100剩下的在描述2取)
    if curDescRate1 < 100 then
        --剩余概率
        local surRate = 100 - curDescRate1;
        local randVal = math.random(0, 100);
        if randVal < 1 then
            randVal = 1;
        end
        if randVal < surRate then
            --取第二条
            curRandInfo.curDesc = curRandInfo.desc_2;
        else
            --取第一条
            if curRandInfo.desc_1 ~= nil and curRandInfo.desc_1 ~= "" then
                curRandInfo.curDesc = curRandInfo.desc_1;
            else
                curRandInfo.curDesc = curRandInfo.desc_2;
            end
        end
    else
        --取第一条
        if curRandInfo.desc_1 ~= nil and curRandInfo.desc_1 ~= "" then
            curRandInfo.curDesc = curRandInfo.desc_1;
        else
            curRandInfo.curDesc = curRandInfo.desc_2;
        end
    end

    --获取loadingBar提示
    local tBarTip = string.split(curRandInfo.tips, ';');
    local barTipLen = #tBarTip;
    curRandInfo.barTips = '';
    if barTipLen > 0 then
        local randIndex = math.random(0, barTipLen);
        if randIndex < 1 then
            randIndex = 1;
        end
        curRandInfo.barTips = tBarTip[randIndex];
    end

    return curRandInfo;
end

--判断是否有钢铁侠
function LDNDScenePVEBattleLoading:lHasGangTieXia()
    local hasHero = false;

    if g_lglobal.iRegisterDay > 1 then
        return true;
    end

    local dress = g_lglobal:getMyDressByItemId(18102);
    if dress ~= nil then
        hasHero = true;
    end

    return hasHero;
end

function LDNDScenePVEBattleLoading:lOnExit()
    g_lglobal:lSetIsloadingScene(false)
end 


LSceneList[g_lglobal.SCENEID_LOADINGPVE] = LDNDScenePVEBattleLoading;


-- endregion
