--region LDNDEquipmentInfo.lua
--Author : M.Wang
--Date   : 2015/4/6
--个人信息中查看装备信息UI(lua版）
LDNDEquipmentInfo = class('LDNDEquipmentInfo', function()
    return clscast(clscast(DNDScene:scene(201546), "CCNode"):getChildByTag(201546), "DNDScene");
end )

-- 初始化函数
function LDNDEquipmentInfo:lInit()
end

--退出
function LDNDEquipmentInfo:lOnExit()
end

function LDNDEquipmentInfo:lOnEnter()
     -- 关闭按钮回调
    local onCloseBtnTouch = self:onCloseBtnTouch()
    local onNextBtnTouch  = self:onNextBtnTouch()
    local onPrevBtnTouch  = self:onPrevBtnTouch()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_EquipmentInfo.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    end
--    local lBtnClose     = lpUILayer:getWidgetByName('btnFan')
--    local pPanel        = lpUILayer:getWidgetByName("Panel_188");
--    local pBtnLeft      = lpUILayer:getWidgetByName("btnLeft")
--    local pBtnRight     = lpUILayer:getWidgetByName("btnRight")

--    if( pPanel ~= nil) then
--        pPanel:setTouchEnabled(true);
--        pPanel:addTouchEventListener(onCloseBtnTouch)
--    end

--    lBtnClose:addTouchEventListener(onCloseBtnTouch )
--    pBtnLeft:addTouchEventListener( onPrevBtnTouch )
--    pBtnRight:addTouchEventListener( onNextBtnTouch )
    self._lpUILayer = lpUILayer
end

--***********************************UI事件*******************************
--[[
* 关闭窗口回调
]]--
function LDNDEquipmentInfo:onCloseBtnTouch()
    return  function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            
        end
    end
end

--下一个
function LDNDEquipmentInfo:onNextBtnTouch()
end
--上一个
function LDNDEquipmentInfo:onPrevBtnTouch()
end
--***********************************网络*********************************
function LDNDEquipmentInfo:lOnNetRecv(buf)
end 
--endregion
