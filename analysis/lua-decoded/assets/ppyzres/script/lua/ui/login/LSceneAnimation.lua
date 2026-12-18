-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/27
-- 此文件由[BabeLua]插件自动生成

LSceneAnimation = class("LSceneAnimation", function()
    return clscast(clscast(DNDScene:scene(g_lglobal.tSceneId.SCENEID_LUA_ANIMA), "CCNode"):getChildByTag(g_lglobal.tSceneId.SCENEID_LUA_ANIMA), "DNDScene");
end );

m = LSceneAnimation;
m.pUILayer = nil;
m.pLayout = nil;
m.pPanlen = nil;
m.iSetp = 1;
m.iEffectType = 1;

function LSceneAnimation:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_comic.json");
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
end


function LSceneAnimation:lOnEnter()
    self.iSetp = 0;
    self.iEffectType = 0;
    self.pPanlen = _.getPanelByName(self.pLayout, 'eff_comic');
    self:lAnimationStare();
    self.pPanlen:setTouchEnabled(false);

    local onToucht = function(pSend, iType)
        if iType == TOUCH_EVENT_ENDED then
            self:lAnimationStare();
        end
    end
    local pMain = _.getPanelByName(self.pLayout, 'Panel_14');
    pMain:addTouchEventListener(onToucht);

    local pMusic = DNDAudioManager:shareAudio();
    pMusic:PlayBackGroundMusic("bg_wangzuo");

end

function LSceneAnimation:lAnimationStare()

    if self.iSetp >= 12 then self:lGotoScene(); return; end

    if (self.iSetp % 2) == 0 then
        self.pPanlen:removeAllNodes();
        self.iEffectType = self.iEffectType + 1;
        self.iSetp = self.iSetp + 1;
        self:lAddNodeEffect(self.iEffectType, true)
    else
        self.iSetp = self.iSetp + 1;
        self.pPanlen:removeAllNodes();
        self:lAddNodeEffect(self.iEffectType, false)
        self:lBtnAnim();
    end
end

function LSceneAnimation:lAnimationEnd()
    self.iSetp = self.iSetp + 1;
    self:lBtnAnim();
end

function LSceneAnimation:lBtnAnim()
    local str = 'zui_comic_zhi.ccbi';
    local effect = DNDUiHelper:createCCBEffect(str);
    self.pPanlen:addNode(clscast(effect, 'CCNode'));
end

function LSceneAnimation:lAddNodeEffect(iType, isCallback)
    local str = 'zui_comic0' .. iType;
    local effect = DNDUiHelper:createCCBEffect(str);

    if isCallback == true then
        local that = self;
        local run = function()
            that:lAnimationEnd();
        end
        effect:registerEndHandler(run);
    else
        clscast(effect, 'DNDSprite'):runAnimationsForSequenceNamed(STATIC_CCBI_BOX_SEQ);
    end

    self.pPanlen:addNode(clscast(effect, 'CCNode'));
end

function LSceneAnimation:lGotoScene()
    local pMusic = DNDAudioManager:shareAudio();
    pMusic:PlayBackGroundMusic("main");
    g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
end

function LSceneAnimation:lOnExit()

end


LSceneList[g_lglobal.tSceneId.SCENEID_LUA_ANIMA] = LSceneAnimation;
