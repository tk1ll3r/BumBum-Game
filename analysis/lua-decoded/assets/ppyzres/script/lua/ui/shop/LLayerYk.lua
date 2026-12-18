-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/1/6
-- 此文件由[BabeLua]插件自动生成
LLayerYk = class('LLayerYk', function() return { }; end);

local m = LLayerYk;

function LLayerYk:lShowYKDraw(object)
    local layer = LLayerYk.new();
    layer:lShowYk(object);
end


function LLayerYk:lShowYk(object)
    cclog("show ..............2");
    local pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_yueka.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        pUILayer:addWidget(pLayout);
    end
    self:lAnima(pLayout);
    local pEff = pUILayer:getWidgetByName('imgYueka');
    pEff:setOpacity(0);
    local bgEffect = DNDUiHelper:createCCBEffect("UI_chongui_d.ccbi");
    pEff:addNode(clscast(bgEffect, 'CCNode'));
    -- 特效
    local loadEff = function()
        if (pUILayer ~= nil) then
            if (pEff ~= nil) then
                local effect = DNDUiHelper:createCCBEffect("ui_yueka01.ccbi");
                pEff:setVisible(true);
                pEff:addNode(clscast(effect, 'CCNode'));
            end
        end
    end

    local pDelayTime = CCDelayTime:create(0.1);
    local pCallFunc = CCCallFunc:create(loadEff);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(pUILayer, 'CCNode'):runAction(pSequence);

    local diam = pUILayer:getWidgetByName('nlbZuan');
    diam = clscast(diam, 'LabelAtlas');

    local len = g_lglobal:getTaskInofNum();
    local boxId = 0;
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == 82) then
                boxId = data.boxId;
                break;
            end
        end
    end
    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                diam:setStringValue(box.iCount);
                break;
            end
        end
    end

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pUILayer:removeFromParentAndCleanup(true);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ACTIVITYYK, nil);
    end

    local onBtnClose = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pUILayer:removeFromParentAndCleanup(true);
    end

    local pBtn = _.getButtonByName(pLayout, 'btnLing');
    pBtn:addTouchEventListener(onBtn);
    pBtn:setTouchEnabled(true);

    local pClose = _.getButtonByName(pLayout, 'btnClose');
    pClose:addTouchEventListener(onBtnClose);
    pClose:setTouchEnabled(true);

    local pLNode = clscast(object, "CCNode");
    pLNode:addChild(pUILayer, 101);
end

function LLayerYk:lAnima(pLayout)
    local pPanlen = _.getPanelByName(pLayout, 'Panel_1');
    local ainmation = DNDAnimation:create(clscast(pPanlen, 'CCNode'));
    ainmation:easebackout();
end


-- endregion
