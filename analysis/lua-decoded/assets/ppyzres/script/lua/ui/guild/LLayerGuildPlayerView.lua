-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/7
-- 此文件由[BabeLua]插件自动生成
LLayerGuildPlayerView = class("LLayerGuildPlayerView", function()
    return DNDScene:create(999);
end );

local m = LLayerGuildPlayerView;
m.pUILayer = nil;
m.iRoleLevel = 0;
m.iPlayerId = 0;
m.iMyRoleLevel = 0;
m.iMyRoleId = 0;
m.pParentLayer = nil;
m.bNotDispose = false;


function LLayerGuildPlayerView:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_huiyuantanchu .json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    return false;
end


function LLayerGuildPlayerView:lOnEnter()
    self:lInit();
    self:lLoadBtn();
    self:lAnimotion();
end

function LLayerGuildPlayerView:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgTanchu_03');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


-- 设置 自己 公会 等级
function LLayerGuildPlayerView:lSetMyRoleId(id)
    self.iMyRoleId = id;
    self.iMyRoleLevel = g_lglobal:lGetGuildRoleLevel(id);
end

-- 设置角色 等级
function LLayerGuildPlayerView:lSetRoleId(id)
    self.iRoleLevel = g_lglobal:lGetGuildRoleLevel(id);
end

-- 设置玩家id
function LLayerGuildPlayerView:lSetPlayerId(playerId)
    self.iPlayerId = playerId;
end

-- 设置父类
function LLayerGuildPlayerView:lSetParent(node)
    self.pParentLayer = node;
end

-- 不要对容器特殊处理
function LLayerGuildPlayerView:lNotDisposeY()
    self.bNotDispose = true;
end

function LLayerGuildPlayerView:lRemoveShowTitle()
    self.pParentLayer:lRemoveShowTitle();
end

function LLayerGuildPlayerView:lGetRoleId(level)
    for k, v in pairs(g_lglobal.tGuildRole) do
        if (v.level == level) then
            return v.id;
        end
    end
    return 0;
end

-- 踢出公会
function LLayerGuildPlayerView:lOnExpelBtn()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        self.pParentLayer:lRemoveMenber(self.iPlayerId);

        local pData = lNetQuitGuild.new();
        pData.iPlayerId = self.iPlayerId;
        pData.isKick = true;
        lSend(pData, self, false);

        self:lRemoveShowTitle();
    end
end

-- 转让
function LLayerGuildPlayerView:lOnTransferBtn()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        self:lLoadTransferUI();
        self:lRemoveShowTitle();
    end
end

-- 提升
function LLayerGuildPlayerView:lOnUpgradeBtn()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end
        self:lSendUpeteRoleId(self.iPlayerId, self:lGetRoleId(self.iRoleLevel + 1));
        self:lRemoveShowTitle();
    end
end

-- 降级
function LLayerGuildPlayerView:lOnDemoteBtn()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        self:lSendUpeteRoleId(self.iPlayerId, self:lGetRoleId(self.iRoleLevel - 1));
        self:lRemoveShowTitle();
    end
end


-- 查看
function LLayerGuildPlayerView:lOnSeePlayerBtn()
    return function(pSened, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then
            return;
        end

        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setTaskId(-1);
        pGotoParams:setParamA(self.iPlayerId);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PLAYERINFONEW, pGotoParams);

        self:lRemoveShowTitle();
    end
end

function LLayerGuildPlayerView:lLoadBtn()

    local tBtn = { };
    local tBtnClone = { };
    -- 公会踢出
    local pBtnClone = self.pUILayer:getWidgetByName('btnTichuGH');
    table.insert(tBtnClone, pBtnClone);
    if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.EXPELLEDMEMBERS) == true) and(self.iRoleLevel > 0) and(self.iMyRoleLevel > self.iRoleLevel) then
        local pBtn = pBtnClone:clone();
        pBtn:setTouchEnabled(true);
        pBtn:addTouchEventListener(self:lOnExpelBtn());
        table.insert(tBtn, pBtn);
    end
    -- 公会转让
    pBtnClone = self.pUILayer:getWidgetByName('btnZhuanranhuizhang');
    table.insert(tBtnClone, pBtnClone);
    if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.GUILDtRANSFER) == true) and(self.iRoleLevel > 0) then
        local pBtn = pBtnClone:clone();
        pBtn:setTouchEnabled(true);
        pBtn:addTouchEventListener(self:lOnTransferBtn());
        table.insert(tBtn, pBtn);
    end
    -- 提升
    pBtnClone = self.pUILayer:getWidgetByName('btnTishengfuh');
    table.insert(tBtnClone, pBtnClone);
    if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.POSTPROMOTION) == true) and((self.iMyRoleLevel - 1) > self.iRoleLevel) and(self.iRoleLevel > 0) then
        local pBtn = pBtnClone:clone();
        pBtn:setTouchEnabled(true);
        pBtn:addTouchEventListener(self:lOnUpgradeBtn());
        table.insert(tBtn, pBtn);
    end
    -- 降级
    pBtnClone = self.pUILayer:getWidgetByName('btnJiahaoyou');
    table.insert(tBtnClone, pBtnClone);
    if (g_lglobal:lIsHaveGuildPermission(self.iMyRoleId, g_lglobal.tConstant.POSTPROMOTION) == true) and(self.iMyRoleLevel > self.iRoleLevel) and(self.iRoleLevel ~= 1) and(self.iRoleLevel > 0) then
        local pBtn = pBtnClone:clone();
        pBtn:setTouchEnabled(true);
        pBtn:addTouchEventListener(self:lOnDemoteBtn());
        table.insert(tBtn, pBtn);
    end
    -- 查看
    pBtnClone = self.pUILayer:getWidgetByName('btnChakan');
    table.insert(tBtnClone, pBtnClone);
    if self.iPlayerId > 0 then
        local pBtn = pBtnClone:clone();
        pBtn:setTouchEnabled(true);
        pBtn:setTag(self.iPlayerId);
        pBtn:addTouchEventListener(self:lOnSeePlayerBtn());
        table.insert(tBtn, pBtn);
    end

    local pPanlen = self.pUILayer:getWidgetByName('imgTanchu_03');
    pPanlen = clscast(pPanlen, 'ImageView');
    local n = 0;

    local size = pPanlen:getSize();

    for k, v in pairs(tBtn) do
        local pNode = clscast(v, 'CCNode');
        pPanlen:addChild(pNode);
        pNode:setPosition(CCPoint(size.width * 0.5, n * 55 + 33));
        n = n + 1;
    end

    for k, v in pairs(tBtnClone) do
        v:setTouchEnabled(false);
        v:setVisible(false);
    end

    local y = 55 *(n - 1) + 66;
    pPanlen:setSize(CCSize(size.width, y));

    local imag = _.getImageViewByName(pPanlen, 'Image_39');
    if (n >= 4) and(self.bNotDispose == false) then
        imag:setPositionY(y * 0.5);
        pPanlen:setPositionY(y * 0.5 * -1 + 33);
    else
        imag:setPositionY(33);
    end

end

function LLayerGuildPlayerView:lSendUpeteRoleId(playerId, roleId)
    local pData = lNetUpdateRoleId.new();
    pData.iPlayerId = playerId;
    pData.iRoleId = roleId;
    lSend(pData, self, false);
end

-- 转让
function LLayerGuildPlayerView:lLoadTransferUI()
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_tishi01.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end


    local playerId = self.iPlayerId;

    local pLNode = clscast(self.pParentLayer, "CCNode");
    pLNode:addChild(pUILayer);

    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local onOkBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end

        local pData = lNetUpdateRoleId.new();
        pData.iPlayerId = playerId;
        pData.iRoleId = 1;
        lSend(pData, nil, false);

        clscast(pUILayer, 'CCNode'):removeFromParentAndCleanup(true);
    end

    local pBtnClose = pUILayer:getWidgetByName('btnClose');
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onCloseBtn);

    local pOk = pUILayer:getWidgetByName('btnZhuanrang');
    pOk:setTouchEnabled(true);
    pOk:addTouchEventListener(onOkBtn);

    local item = pUILayer:getWidgetByName('imgTanchuangdi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();

end

-- 转让的协议
function LLayerGuildPlayerView:lSendTransfer()

end

function LLayerGuildPlayerView:lOnExit()

end

function LLayerGuildPlayerView:lOnNetRecv(buf)

end

-- endregion
