-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/8/7
-- 此文件由[BabeLua]插件自动生成
LLayerGuildDonate = class("LLayerGuildDonate", function()
    -------------------------------   公会捐献 -----------------------------------
    return DNDScene:create(999);
end );

local m = LLayerGuildDonate;
m.pUILayer = nil;
m.rolePermission = 0;
m.pParentLayer = nil;

function LLayerGuildDonate:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_ juanxian.json");
    if (pLayout ~= nil) then
        self.pUILayer:addWidget(pLayout);
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
    end
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    -- 动画
    self:lAnimotion();
    return false;
end


function LLayerGuildDonate:lAnimotion()
    local item = self.pUILayer:getWidgetByName('imgGHjuanxiandi');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end


-- 设置角色 权限
function LLayerGuildDonate:lSetRoleId(rolePer)
    self.rolePermission = rolePer;
end

-- 设置父类
function LLayerGuildDonate:lSetParent(node)
    self.pParentLayer = node;
end


function LLayerGuildDonate:lLoadCloseBtn()
    local pCloseBtn = self.pUILayer:getWidgetByName('btnClose');

    local onCloseBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
    end

    pCloseBtn:setTouchEnabled(true);
    pCloseBtn:addTouchEventListener(onCloseBtn);
end


function LLayerGuildDonate:lOnEnter()
    self:lInit();
    self:lLoadCloseBtn();
end

function LLayerGuildDonate:lOnExit()

end

function LLayerGuildDonate:lOnNetRecv(buf)

end

-- endregion
