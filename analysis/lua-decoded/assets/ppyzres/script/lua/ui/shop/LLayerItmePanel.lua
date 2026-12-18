-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/10/9
-- 此文件由[BabeLua]插件自动生成

LLayerItmePanel = class("LLayerItmePanel", function()
    return DNDScene:create(999)
end )

local m = LLayerItmePanel
m.pUILayer = nil
m.pLayout = nil
m.mode = 1
m.tShopItem = { }
m.tCount = { }
m.pParent = nil

function LLayerItmePanel:lAddItmesPanel(data)
    local node = LLayerItmePanel.new()
    node.mode = data.mode
    node.tShopItem = data.tShopItem
    node.tCount = data.tCount
    node.pParent = data.pParent
    local pLNode = clscast(node, "CCNode")
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end

function LLayerItmePanel:initUI(mode)
    self.pUILayer = TouchGroup:create()
    local pLayout = nil;

    if mode == 1 then
        pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_zhuanpan_2.json")
    else
        pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_zhuanpan_3.json")
    end

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout)
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pLayout = pLayout
    end
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

    self.pBtnAgen = _.getButtonByName(self.pLayout, 'btnZaichou')
    self.pBtnOk = _.getButtonByName(self.pLayout, 'btnQueding')
    self.pBtnAgen:setTag(self.mode)
end

function LLayerItmePanel:lBtnBoundEvent()
    local agen = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        local num = pSend:getTag()
        self.pParent:lStartRoulette(num)
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end

    local close = function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then return end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
    self.pBtnAgen:addTouchEventListener(agen)
    self.pBtnOk:addTouchEventListener(close)
end

function LLayerItmePanel:lInitList()
    if self.mode == 1 then
        local item = _.getImageViewByName(self.pLayout, 'imgJiangpin')
        self:lInitItem(item, self.tShopItem[1], self.tCount[1], '')
    else
        for k, v in pairs(self.tShopItem) do
            local str = 'imgJiangpin_0' ..(k - 1)
            local item = _.getImageViewByName(self.pLayout, str)
            local s = '_0' ..(k - 1)
            self:lInitItem(item, self.tShopItem[k], self.tCount[k], s)
        end
    end
end

function LLayerItmePanel:lInitItem(item, itmeId, count, str)
    local goods = g_lglobal:getOriginalGoodsById(itmeId)
    if goods == nil then return end

    local icon = _.getImageViewByName(item, 'imgIbai')
    local effectIcon = _.getImageViewByName(item, 'PanelEffict' .. str)
    local num = _.getLabelAtlasByName(item, 'nlbWPshu' .. str)
    local name = _.getLabelByName(item, 'WPname' .. str)

    icon:setZOrder(2)
    num:setZOrder(3)
    name:setText(goods.name)

    local goodsIcon = DNDGoods:create(itmeId)
    icon:addNode(clscast(goodsIcon, 'CCNode'))
    num:setStringValue(count)

    if goods.border >= 4 then
        local effect = DNDUiHelper:createCCBEffect('ui_shengji_c.ccbi')
        clscast(effect, 'CCNode'):setScale(0.8)
        effectIcon:addNode(clscast(effect, 'CCNode'))
        clscast(effect, 'CCNode'):setPosition(ccp(40, 40))
    end
end

function LLayerItmePanel:lOnEnter()
    self:initUI(self.mode)
    self:lBtnBoundEvent()
    self:lInitList()
end

function LLayerItmePanel:lOnExit()

end

-- endregion
