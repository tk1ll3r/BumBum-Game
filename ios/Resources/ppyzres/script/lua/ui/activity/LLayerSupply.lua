-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/4/1
-- 此文件由[BabeLua]插件自动生成


-- 领体力

LLayerSupply = class("LLayerSupply", function()
    return DNDScene:create();
end );

m = LLayerSupply;
m.pUILayer = nil;
m.tActivity = nil;
m.iGroup = -1;
m.iPower = 0;
m.pParent = nil;
m.tData = { };
m.iUpdateSchedule = 0;
m.isUpdate = false;

function LLayerSupply:lOnEnter()
    self.isUpdate = false;
    if (self.pUILayer ~= nil) then
        self:lSetBtn(self.tData)
        self:lRrfPwer();
        return;
    end
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Huodong_JiTui.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    -- if (self.tActivity == nil) then return; end;

    local tData = { };
    local n = 0;
    local len = g_lglobal:getTaskInofNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getTaskInfoByIndex(i);
        if (data ~= nil) then
            if (data.group == self.iGroup) then
                table.insert(tData, data);
                n = n + 1;
                if (n == 3) then break; end
            end
        end
    end

    self.tData = tData;
    local len = table.getn(tData);
    if (len == 0) then return; end;
    self:lSetBtn(tData);
    self:lRrfPwer();
end

function LLayerSupply:lRrfPwer()
    local that = self;
    local ref = function()
        that:lSetBtn(that.tData);
    end
    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(ref, 2, false);
end

function LLayerSupply:lSetBtn(tData)
    --   cclog("ref.......");
    local pBtn1 = self.pUILayer:getWidgetByName('Button_24');
    pBtn1:setBright(false);
    pBtn1:setTouchEnabled(false);
    local pBtn2 = self.pUILayer:getWidgetByName('myJt');
    pBtn2:setTouchEnabled(false);
    local pNode = self.pUILayer:getWidgetByName('imgTYjianbian1');
    local pName = pNode:getChildByName('txtZi');
    local pTime = pNode:getChildByName('txtZi1');
    clscast(pTime, 'CCNode'):setColor(ccc3(255, 0, 15));

    local pText = self.pUILayer:getWidgetByName('txtZitxt');
    clscast(pText, 'Label'):setText(g_lglobal:getClientText("E_HAV_CHICKEN"));

    local isDraw = false;
    local id = 0;

    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    print(os.date("%H", time) .. ":" .. os.date("%M", time) .. ":" .. os.date("%S", time));
    if (iNowDayTime < 11 * 3600) then
        id = tData[1].id;
        clscast(pTime, 'Label'):setText('11:00-14:00');
        clscast(pName, 'Label'):setText(tData[1].taskName);
    elseif (iNowDayTime >= 11 * 3600) and(iNowDayTime <= 14 * 3600) or(iNowDayTime < 17 * 3600) then
        if (iNowDayTime <= 14 * 3600) and(self:lGetTadkStar(tData[1].id) == true) then
            clscast(pTime, 'Label'):setText('11:00-14:00');
            clscast(pName, 'Label'):setText(tData[1].taskName);
            isDraw = true;
            id = tData[1].id;
        else
            id = tData[2].id;
            clscast(pTime, 'Label'):setText('17:00-20:00');
            clscast(pName, 'Label'):setText(tData[2].taskName);
        end
    elseif (iNowDayTime >= 17 * 3600) and(iNowDayTime <= 20 * 3600) or(iNowDayTime < 21 * 3600) then
        if (iNowDayTime <= 20 * 3600) and(self:lGetTadkStar(tData[2].id) == true) then
            clscast(pTime, 'Label'):setText('17:00-20:00');
            clscast(pName, 'Label'):setText(tData[2].taskName);
            isDraw = true;
            id = tData[2].id;
        else
            clscast(pTime, 'Label'):setText('21:00-23:00');
            id = tData[3].id;
            clscast(pName, 'Label'):setText(tData[3].taskName);
        end
    elseif (iNowDayTime >= 21 * 3600) and(iNowDayTime <= 23 * 3600) then
        if (self:lGetTadkStar(tData[3].id) == true) then
            clscast(pTime, 'Label'):setText('21:00-23:00');
            clscast(pName, 'Label'):setText(tData[3].taskName);
            isDraw = true;
            id = tData[3].id;
        else
            clscast(pTime, 'Label'):setText('11:00-14:00');
            clscast(pName, 'Label'):setText(tData[1].taskName);
            id = tData[1].id;
        end
    else
        clscast(pTime, 'Label'):setText('11:00-14:00');
        clscast(pName, 'Label'):setText(tData[1].taskName);
        id = tData[1].id;
    end

    local onBtn = function(pSend, iType)
        if (iType ~= TOUCH_EVENT_ENDED) then return; end
        pBtn1:setBright(false);
        pBtn1:setTouchEnabled(false);
        pBtn2:setTouchEnabled(false);
        self:refPower();
        self:lSendData(id);
    end

    if (isDraw == true) then
        clscast(pTime, 'CCNode'):setColor(ccc3(239, 255, 0));
        pBtn1:setBright(true);
        pBtn1:setTouchEnabled(true);
        pBtn2:setTouchEnabled(true);
        pBtn1:addTouchEventListener(onBtn);
        pBtn2:addTouchEventListener(onBtn);
        self:addEffect();
    else
        pBtn2:removeAllNodes();
        clscast(pText, 'Label'):setText(g_lglobal:getClientText("E_NOT_CHICKEN"));
    end

    self:lSetShowPower(id);
end


function LLayerSupply:addEffect()
    local pNode = self.pUILayer:getWidgetByName('myJt');
    local node = pNode:getNodeByTag(100);
    if (node ~= nil) then
        return;
    end
    local eff = DNDUiHelper:createCCBEffect("UI_chicken.ccbi");
    pNode:addNode(clscast(eff, 'CCNode'), 1, 100);
    pNode:setOpacity(0);
    eff:setPosition(CCPoint(eff:getPositionX() + 10, eff:getPositionY() -20));
    pNode:setVisible(true);
end

function LLayerSupply:lGetTadkStar(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            if (g_lglobal.tActivityTaskData.tStatus[k] == 1) or(g_lglobal.tActivityTaskData.tStatus[k] == 2) then
                return true;
            else
                return false;
            end
        end
    end
    return false;
end

function LLayerSupply:lSetTadksTar(id)
    local ids = g_lglobal.tActivityTaskData.tIds;
    for k, v in pairs(ids) do
        if (v == id) then
            g_lglobal.tActivityTaskData.tStatus[k] = 3;
        end
    end
end

-- 设置显示 鸡腿的值
function LLayerSupply:lSetShowPower(id)

    local data = g_lglobal:getTaskInfoById(id);
    local boxId = 0;
    if (data ~= nil) then
        boxId = data.boxId;
    end
    local len = g_lglobal:getBoxInfoNum();

    local num = 0;
    for j = 0, len - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                num = box.iCount;
                break;
            end
        end
    end
    local pNode = self.pUILayer:getWidgetByName('imgTYjianbian3');
    local pTxt = pNode:getChildByName('txtZi');
    clscast(pTxt, 'Label'):setText(num);
    self.iPower = num;

    if (self.isUpdate == false) then
        local pDNDAccount = g_lglobal:getAccount();
        local player = pDNDAccount:getPlayer();
        local power = player:getPower();

        pNode = self.pUILayer:getWidgetByName('imgTYjianbian');
        pTxt = pNode:getChildByName('Label_61');
        clscast(pTxt, 'Label'):setText(power);
    end

end

function LLayerSupply:refPower()
    local pNode = self.pUILayer:getWidgetByName('imgTYjianbian');
    local pTxt = pNode:getChildByName('Label_61');

    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local power = player:getPower();
    power = self.iPower + power;
    clscast(pTxt, 'Label'):setText(power);
    self.isUpdate = true;
end

function LLayerSupply:lSendData(id)
    local pData = LNetCommitActivityTask.new();
    pData.iTaskId = id;

    -- 停止刷新
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
    self:lShowDraw();
    self:lSetTadksTar(id);
    local len = table.getn(self.tData);
    self:lSetBtn(self.tData);
    lSend(pData, self, false);
end

function LLayerSupply:lShowDraw()
    self:lBuyOkEffect(9, self.iPower);
end



function LLayerSupply:lBuyOkEffect(shopItemId, iBuyItemNum)

    -- 特效播放完的特效
    local that = self;
    local lEndRoundCallback = function()
        clscast(that, 'CCNode'):removeChildByTag(193, true);
    end
    -- 特效对象
    self.pGetBuyOKEffect = DNDSprite:create();
    -- 注册 购买物品图标对象
    local pGoodsIcon = CCNode:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('imgIcon', pGoodsIcon);
    -- 注册获得数量文本数量
    local pGoodsNum = CCLabelTTF:create();
    self.pGetBuyOKEffect:registerCCBNodeObject('txtShu', pGoodsNum);
    -- 获取播放特效
    DNDUiHelper:createCCBEffect("UI_itme.ccbi", self.pGetBuyOKEffect);
    -- 设置图标对象
    local pIconNode = pGoodsIcon:getUserObject();
    if (pIconNode ~= nil) then
        local goodsIcon = DNDGoods:create(shopItemId, false);
        local fade = function()
            clscast(goodsIcon, 'DNDGoods'):fadeOut(0.4);
        end
        local pDelayTime = CCDelayTime:create(0.85);
        local pCallFunc = CCCallFunc:create(fade);
        local arr = CCArray:create();
        arr:addObject(pDelayTime);
        arr:addObject(pCallFunc);
        local pSequence = CCSequence:create(arr);
        clscast(self, 'CCNode'):runAction(pSequence);
        clscast(pIconNode, 'CCNode'):addChild(clscast(goodsIcon, 'CCNode'));
    end
    -- 设置数量
    local pGoodsNumNode = pGoodsNum:getUserObject();
    if (pGoodsNumNode ~= nil) then
        local str = string.format("x%d", iBuyItemNum);
        clscast(pGoodsNumNode, 'CCLabelBMFont'):setString(str);
    end
    -- 注册特效播放完的操作
    self.pGetBuyOKEffect:registerEndHandler(lEndRoundCallback);

    clscast(self.pParent, 'CCNode'):addChild(self.pGetBuyOKEffect, 193, 193);
    self.pGetBuyOKEffect:setPosition(CCPoint(DNDUtil:GetWindowSizeInPixels().width * 0.5, DNDUtil:GetWindowSizeInPixels().height * 0.5));
end

function LLayerSupply:lOnExit()
    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end
    local pNode = self.pUILayer:getWidgetByName('myJt');
    pNode:removeAllNodes();
end

function LLayerSupply:lOnNetRecv(buf)

end

-- endregion
