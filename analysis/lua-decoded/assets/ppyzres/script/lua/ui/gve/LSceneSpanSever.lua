-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LSceneSpanSever = class("LSceneSpanSever", function()
    return DNDScene:create(g_lglobal.tSceneId.SCENEID_LUA_SPANSEVER)
end )

m = LSceneSpanSever;
m.pUILayer = nil;
m.pLayout = nil;
m.tMsgUuid = { };
m.isLoad = false;

function LSceneSpanSever:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_tishilan_shaodeng.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ----------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode, 222);
    g_lglobal.pSpanSeverUI = self;
    return false;
end

function LSceneSpanSever:lAnimotion()
    local item = self.pUILayer:getWidgetByName('img9tishi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();

    local pNotIcon = _.getImageViewByName(_.getPanelByName(self.pLayout, 'panelZi'), 'skill_yinshen');
    pNotIcon:setVisible(true);
    pNotIcon:loadTexture(UI_PATH_HEAD .. "guide/skill_yinshen.png");

    local pRight = ActionManager:shareManager():getActionByName('UI_tishilan_shaodeng.json', 'skill');
    pRight:play();
end

function LSceneSpanSever:lOnEnter()

    if self.isLoad == true then
        self:lCheckUI();
        return;
    end

    self.isLoad = true;

    self:lAnimotion();
    self:lInitBtn();

    g_lglobal:setTouchLayerIsTouch(false);
end

function LSceneSpanSever:lInitBtn()
    local pClose = _.getButtonByName(self.pLayout, 'btnClose');
    pClose:setTouchEnabled(true);
    pClose:addTouchEventListener(self:lOnBtn());
    self.pClose = pClose;
    local that = self;
    local run = function()
        that.pClose:setTouchEnabled(true);
        that.pClose:setVisible(true);
    end
    that.pClose:setTouchEnabled(false);
    that.pClose:setVisible(false);

    local pDelayTime = CCDelayTime:create(5);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LSceneSpanSever:lOnBtn()
    return function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            local pData = LNetBossmapRoomQuitRoom.new();
            lSend(pData, self, true);
            self:lRemove();
        end
    end
end

function LSceneSpanSever:lRemove()
    local pNode = clscast(self, 'CCNode');
    pNode:removeFromParentAndCleanup(true);
    g_lglobal.pSpanSeverUI = nil;
end

function LSceneSpanSever:lCheckUI()
    if g_lglobal.pSpanSeverUI ~= nil then
        g_lglobal.pSpanSeverUI:lRemove();
    end
end

function LSceneSpanSever:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
end

-- 绑定c++对象
LSceneList[g_lglobal.tSceneId.SCENEID_LUA_SPANSEVER] = LSceneSpanSever;