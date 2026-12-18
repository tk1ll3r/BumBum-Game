--region LDialogQuitGame.lua
--Author : sheng
--Date   : 2015/9/3
--退出游戏对话框

LDialogQuitGame = class("LDialogQuitGame", function()
    return DNDScene:create();
end
);

local m = LDialogQuitGame;
m.pUILayer = nil;


function LDialogQuitGame:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW.."UI_tishilan_quitgame.json");

    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end

    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    self.pUILayer:setTouchPriority(-150);
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode,99999);
    
    return false;
end

function LDialogQuitGame:lOnEnter()
    self:lTouchBtn();    
    g_lglobal:setTouchLayerIsTouch(false);
end

function LDialogQuitGame:lOnExit()
    g_lglobal:setTouchLayerIsTouch(true);
    g_lglobal:lCallJavaSdkFun(10002,"EXITGAME_DIALOG_CANCEL");
end

function LDialogQuitGame:lTouchBtn()
    local onBtnClose = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            g_lglobal:lCallJavaSdkFun(10002,"EXITGAME_DIALOG_CANCEL");
        end
    end

    local onBtnQuit = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
           clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
           g_lglobal:lCallJavaSdkFun(10001,"EXIT GAME");
        end
    end

    local onBtnCancel = function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
           clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
            g_lglobal:lCallJavaSdkFun(10002,"EXITGAME_DIALOG_CANCEL");
        end
    end

    --关闭按钮
    local btnClose = self.pUILayer:getWidgetByName("btnClose");
    btnClose:addTouchEventListener(onBtnClose);
    --退出按钮
    local btnQuit = self.pUILayer:getWidgetByName('btnQuxiao');
    btnQuit:addTouchEventListener(onBtnQuit);
    --取消按钮
    local btnCancel = self.pUILayer:getWidgetByName('btnQueding');
    btnCancel:addTouchEventListener(onBtnCancel);
end


LSceneList[g_lglobal.SCENEID_QUIT_GAME] = LDialogQuitGame;

--endregion
