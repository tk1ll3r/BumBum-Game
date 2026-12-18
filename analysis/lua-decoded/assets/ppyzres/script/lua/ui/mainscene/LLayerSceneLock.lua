-- region lua_tpl.lua
-- Author : wm
-- Date   : 2015/10/28
-- lua模板
LLayerSceneLock = class("LLayerSceneLock", function()
    return DNDScene:create()
    -- return clscast(clscast(DNDScene:scene(g_lglobal.SCENEID_GUILDGODDESS), "CCNode"):getChildByTag(g_lglobal.SCENEID_GUILDGODDESS), "DNDScene")
end )
local m = LLayerSceneLock
-- 消息列表
m.tMsgUuid = { }
m.iSceneId = 0;
m.isLoad = false

function LLayerSceneLock:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. "UI_tishilan_newopen.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return
    end
    self._pUILayer = lpUILayer
    self._pLayer = lpLayer
    self._pBtnClose = _.getButtonByName(lpLayer, 'btnClose')
    self._pBtnQue = _.getButtonByName(lpLayer, 'btnBackground')
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
    return false
end

function LLayerSceneLock:lOnEnter()

    if self.isLoad == true then
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
        return;
    end
    self.isLoad = true

    local pImg9 = self._pUILayer:getWidgetByName('img9tishi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch())
    _.bindEvent(self._pBtnQue, self:lOnCloseBtnTouch())

    local _pTitle = _.getLabelBMFontByName(self._pLayer, 'fntTitle');
    local _ImageBg = _.getImageViewByName(self._pLayer, 'imgNewopen');
    local _pContent = _.getLabelByName(self._pLayer, 'Label_Tips');
    local _pLimit = _.getLabelBMFontByName(self._pLayer, 'fntOpentime');

    local data = self:lGetData();

    local limitStr = '';
    if data.type == 0 then
        limitStr = string.format(g_lglobal:getClientText("E_NEED_LEVEL"), data.process);
    elseif data.type == 2 then
        limitStr = string.format(g_lglobal:getClientText("E_SQ_LOCK"), data.process);
    else
        local var = data.process;
        local mapChapter = math.floor((var - 1) / 10) + 1;
        local mapLevel = var % 10;
        if (mapLevel == 0) then
            mapLevel = 10;
        end
        limitStr = string.format(g_lglobal:getClientText("E_PVP_NEED_LEVEL_MATCH"), mapChapter, mapLevel);
    end

    _pLimit:setText(limitStr);

    _ImageBg:loadTexture(UI_BG_PATH .. data.pic);
    _pTitle:setText(data.title);
    _pContent:setText(data.desc);

    g_lglobal:lSetIsLandHaveLayout(true);

end

function LLayerSceneLock:lGetData()
    for k, v in pairs(g_lglobal.tDisposeScene) do
        if v.sceneid == self.iSceneId then
            return v;
        end
    end
    return { };
end

function LLayerSceneLock:lOnExit()
    g_lglobal:lSetIsLandHaveLayout(false);
end

function LLayerSceneLock:lOnNetRecv(buf)
end

-- 关闭按钮回调
function LLayerSceneLock:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
        end
    end
end

-- endregion
