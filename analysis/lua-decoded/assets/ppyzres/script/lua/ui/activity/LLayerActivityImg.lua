-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成


-- 图片

LLayerActivityImg = class("LLayerActivityImg", function()
    return DNDScene:create()
end )

m = LLayerActivityImg
m.iActivityType = 0
m.pUILayer = nil
m.pList = nil

function LLayerActivityImg:lOnEnter()
    if (self.pUILayer ~= nil) then
        return
    end
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create()

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_tp.json")
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        self.pUILayer:addWidget(pLayout)
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(self.pUILayer)

end


function LLayerActivityImg:lOnExit()

end

function LLayerActivityImg:lOnNetRecv(buf)

end

-- endregion
