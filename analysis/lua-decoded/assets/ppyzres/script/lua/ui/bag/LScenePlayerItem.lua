-- region LScenePlayerItem.lua
-- Author : Administrator
-- Date   : 2014/12/29
-- 背包


LScenePlayerItem = class('LScenePlayerItem', function()
    return clscast(clscast(DNDScenePlayerItem:scene(g_lglobal.SCENEID_PLAYERITEM), "CCNode"):getChildByTag(g_g_lglobal.SCENEID_PLAYERITEM), "DNDScenePlayerItem");
end )

local m = LScenePlayerItem;

m.iIndex = 0;           -- 当前选中的物品index
m.iUniqId = 0;          -- 开启的宝箱UID
m.pUILayer = nil;
m.pBagInfoPanel = nil;  -- 道具信息面板
m.pBtnOpen = nil;       -- 开启按钮
m.pBtnHecheng = nil;    -- 合成按钮
m.pBtnSale = nil;       -- 出售按钮
m.pImgPrice = nil;      -- 出售价层
m.iCount = 193;


function LScenePlayerItem:lOnNetRecv(buf)
    if buf.iMainType == MAIN_DRAW and buf.iSubType == DRAW_DrawBagItem then
        if nil ~= buf.tItemIds then
            if #buf.tItemCounts > 0 then
                if #buf.tItemCounts == 1 then
                    self:lBuyOkEffect(buf.tItemIds[1], buf.tItemCounts[1]);
                else
                    local pData = LLayerSignInDraw.new();
                    pData:LDrawBagBox(self, buf.tItemCounts, buf.tItemIds);
                end
            end
        end
        -- 开启按钮重新可用
        _.setTouchEnabled(self.btnOpen, true);
    elseif buf.iMainType == MAIN_PLAYER then
        g_lglobal:lOnReceiveInviteCallback(buf);
    end
end


function LScenePlayerItem:lBuyOkEffect(shopItemId, iBuyItemNum)

    -- 特效播放完的特效
    local that = self;
    local tag = self.iCount;
    cclog('Create tag = %d', tag);
    local lEndRoundCallback = function()
        cclog('Remove Tag = %d', tag);
        clscast(that, 'CCNode'):removeChildByTag(tag, true);
    end
    -- 特效对象
    self.pGetBuyOKEffect = DNDSprite:create();
    -- 注册 购买物品图标对象
    local pGoodsIcon = CCNode:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('imgIcon', pGoodsIcon);
    -- 注册获得数量文本数量
    local pGoodsNum = CCLabelTTF:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('txtShu', pGoodsNum);
    -- 获取播放特效
    DNDUiHelper:createCCBEffect("UI_itme.ccbi", self.pGetBuyOKEffect);
    -- 设置图标对象
    local pIconNode = pGoodsIcon:getUserObject();
    if (pIconNode ~= nil) then
        local goodsIcon = DNDGoods:create(shopItemId, false);
        local fade = function()
            clscast(goodsIcon, 'DNDGoods'):fadeOut(0.4);
        end
        local pDelayTime = CCDelayTime:create(0.85);
        local pCallFunc = CCCallFunc:create(fade);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
        clscast(pIconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'));
    end
    -- 设置数量
    local pGoodsNumNode = pGoodsNum:getUserObject();
    if (pGoodsNumNode ~= nil) then
        local str = string.format("x%d", iBuyItemNum);
        clscast(pGoodsNumNode, 'CCLabelBMFont'):setString(str);
    end
    -- 注册特效播放完的操作
    self.pGetBuyOKEffect:registerEndHandler(lEndRoundCallback);

    clscast(self, 'CCNode'):addChild(self.pGetBuyOKEffect, 193, self.iCount);
    self.pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
    self.iCount = self.iCount + 1;
end

-- 初始化函数
function LScenePlayerItem:lInit()
    if (g_lglobal.isCheckoutBageData == true) then
        local pDNDAccount = g_lglobal:getAccount();
        if (pDNDAccount:getIsAllBagData() == false) then return; end

        local pData = lNetPlayerCheckPlayerItem.new();
        local data = pDNDAccount:getBageCheckoutData();
        pData.iSumLastNum = data.iSumLastNum;
        pData.iSumTypeNum = data.iSumTypeNum;
        pData.iSumStarLevNum = data.iSumStarLevNum;
        pData.iSumProficiency = data.iSumProficiency;
        pData.iSumAtk = data.iSumAtk;
        pData.iSumDef = data.iSumDef;
        pData.iSumHp = data.iSumHp;
        pData.iSumCrit = data.iSumCrit;
        pData.iSumCritRate = data.iSumCritRate;
        lSend(pData, self, false);
        g_lglobal.isCheckoutBageData = false;
    end
end

function LScenePlayerItem:lOnEnter()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "Ui_beibao_1.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    -- 事件监听
    self:AddNetEventListener(MAIN_DRAW, DRAW_DrawBagItem);

    self.pImgPrice = self.pUILayer:getWidgetByName('imgChushoujia');
    self.pBagInfoPanel = self.pUILayer:getWidgetByName('imgXiangxi');
    -- 按钮事件
    self:lTouchBtn();
    -- 显示红点
    self:lCheckShowRetDot();

    -- 外装监听 宠物监听
    g_lglobal:addGetPetNetEvent();
    g_lglobal:addGetPretendNetEvent();
    self:AddNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);
end

function LScenePlayerItem:lOnExit()
    g_lglobal:removeGetPetNetEvent();
    g_lglobal:removeGetPretendNetEvent();
    self:removeNetEventListener(MAIN_DRAW, DRAW_DrawBagItem);
    self:removeNetEventListener(CMD_MAIN_PLAYER, PLAYER_GetRoulettHeroChipOk);
end

function LScenePlayerItem:lTouchBtn()
    -- 开启
    local onBtnOpen = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            -- 发送开启协议

            local sendData = LNetDrawBagItem.new()
            sendData.iItemId = self.iUniqId
            lSend(sendData, self, false)

            -- 数量减少
            g_lglobal:getAccount():refreshBagItemByUniqId(self.iUniqId, -1);
            local count = g_lglobal:getAccount():getBagLastNumByUnId(self.iUniqId);
            -- 如果物品为0，隐藏物品信息面板，否则更新信息面板数据
            if count <= 0 then
                self.pBagInfoPanel:setEnabled(false);
            else
                self:updateEquipInfoByIndex(self.iIndex);
            end

            self:BuildItemList();
            -- 显示红点
            self:lCheckShowRetDot();

            _.setTouchEnabled(self.btnOpen, false);
        end
    end

    self.pBtnHecheng = self.pUILayer:getWidgetByName('btnHecheng');
    self.pBtnSale = self.pUILayer:getWidgetByName('btnChushou');
    self.btnOpen = self.pUILayer:getWidgetByName('btnDakai');
    self.btnOpen:setVisible(false);
    self.btnOpen:setTouchEnabled(false);
    self.btnOpen:addTouchEventListener(onBtnOpen);
end

-- 检测是否显示红点
function LScenePlayerItem:lCheckShowRetDot()
    -- 宝箱红点
    local pBtnTagBox = clscast(self.pUILayer:getWidgetByName('chbTabBtn5'), 'CheckBox');
    local pDot = pBtnTagBox:getChildByName('imgRedDot');
    if pDot ~= nil then
        local showDot = false;
        local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
        -- 本地背包缓存
        if bagInfo then
            -- 找道具宝箱
            for i = 0, bagInfo.vItemId:size() -1 do
                -- 获取物品信息
                local itemInfo = g_lglobal:getOriginalGoodsById(bagInfo.vItemId[i]);
                if itemInfo ~= nil and itemInfo.bag_type == DNDScenePlayerItem.BAG_TYPE_BOX then
                    showDot = true;
                    break;
                end
                -- if itemInfo
            end
            -- for

        end

        pDot:setVisible(showDot == true);
    end
end

---------------------------------C++ 调用接口 --------------------------------------
-- 更新物品信息面板（index为网络返回信息的所引）
function LScenePlayerItem:lUpdateEquipInfoByIndex(index, goodsId)
    local pGoods = g_lglobal:getOriginalGoodsById(goodsId);
    if nil == pGoods then return end;

    self.iIndex = index;
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    -- 本地背包缓存
    if nil ~= bagInfo then
        local bagLen = bagInfo.vItemId:size() -1
        for i = 0, bagLen do
            if goodsId == bagInfo.vItemId[i] then
                self.iUniqId = bagInfo.vUniqId[i]
                break;
            end
        end
    end

    local isShowBtnOpen = false;
    if pGoods.bag_type == 5 then
        isShowBtnOpen = true;
        self.pBtnSale:setVisible(isShowBtnOpen == false);
        self.pBtnSale:setBright(isShowBtnOpen == false);
        self.pBtnSale:setTouchEnabled(isShowBtnOpen == false);
        self.pBtnHecheng:setVisible(isShowBtnOpen == false);
        self.pBtnHecheng:setBright(isShowBtnOpen == false);
        self.pBtnHecheng:setTouchEnabled(isShowBtnOpen == false);
    else
        self.pBtnSale:setVisible(isShowBtnOpen == false);
        self.pBtnHecheng:setVisible(isShowBtnOpen == false);
    end

    -- 单价（出售价）面板的显示或隐藏
    self.pImgPrice:setVisible(isShowBtnOpen == false);
    -- 相关按钮的显示与隐藏
    self.btnOpen:setVisible(isShowBtnOpen == true);
    _.setTouchEnabled(self.btnOpen, isShowBtnOpen == true);

    -- self:isCanCompound(pGoods.id)

end

function LScenePlayerItem:lGetUILayout()
    return self.pUILayer;
end

function LScenePlayerItem:lGetBagInfoPanel()
    return self.pBagInfoPanel;
end

function LScenePlayerItem:lGetBtnHecheng()
    return self.pBtnHecheng;
end

function LScenePlayerItem:lGetBtnSale()
    return self.pBtnSale;
end

LSceneList[g_lglobal.SCENEID_PLAYERITEM] = LScenePlayerItem;
-- endregion
