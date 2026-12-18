-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/9/12
-- 此文件由[BabeLua]插件自动生成


LSceneLocalRecharge = class("LSceneLocalRecharge", function()
    return DNDScene:create(999)
end )

m.iSelectType = 0
m.isDouble = false;

function LSceneLocalRecharge:lOnEnter()
    self:lInitUI()
    self:lLoadPage()
end 

function LSceneLocalRecharge:lOnExit()

end

function LSceneLocalRecharge:lInitUI()
    local pUILayer = TouchGroup:create()
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Chongzhi_2.json")
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        pLayout:setPositionX(- DNDUtil:getXEdgeCut())
        pLayout:setPositionY(- DNDUtil:getYEdgeCut())
        pUILayer:addWidget(pLayout)
        self.pLayout = pLayout
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(pUILayer)

    self.pTempLastItem = _.getButtonByName(self.pLayout, 'imgTaocan00')
    self.pListView = _.getListViewByName(self.pLayout, 'ListTaocan')
    local pCloseBtn = _.getButtonByName(self.pLayout, 'btnClose')
    pCloseBtn:addTouchEventListener(self:lOnClose())
end

-- 加载套餐
function LSceneLocalRecharge:lLoadPage()
    local data = self:lGetAllProduct()
    for k, v in pairs(data) do
        local item = self:lCreateItem(v)
        self.pListView:pushBackCustomItem(item)
    end
end

-- 创建一个套餐
function LSceneLocalRecharge:lCreateItem(struct)
    local pImage = self.pTempLastItem:clone()
    if (pImage ~= nil) then
        pImage:setVisible(true)
        pImage:setTag(struct.id)
        -- 图标
        local pHeadImage = pImage:getChildByName('imgYuelibao')
        -- 推荐
        local pRecomImage = pImage:getChildByName('imgTuijianjiao')
        -- 冲多少钻
        local pDiamondNum = pImage:getChildByName('nlblvshuzhi_0')
        -- 礼包名字
        local pGiftBag = pImage:getChildByName('Label_17')
        -- 送的钻石
        local pGiveDiamond = pImage:getChildByName('Label_39')
        pGiveDiamond = clscast(pGiveDiamond, 'Label')

        -- 双倍
        local pImgDouble = _.getImageViewByName(pImage, 'imgDouble');
        pImgDouble:setVisible(self.isDouble);

        -- 设置
        if struct.code == 'S1001' then
            clscast(pHeadImage, 'ImageView'):loadTexture(UI_PATH_EQUIP .. string.format("%s.jpg", struct.code))
        else
            local eStr = g_lglobal:lGetProductIconName(struct.id)
            pHeadImage:setOpacity(0)
            local effect = DNDUiHelper:createCCBEffect(string.format("%s.ccbi", eStr))
            pHeadImage:setVisible(true)
            pHeadImage:addNode(clscast(effect, 'CCNode'))
            local pKuang = pImage:getChildByName('imgKuang')
            pKuang:setVisible(false)
        end

        if (struct.isRecommand == 0) then
            pRecomImage:setVisible(false)
        else
            pRecomImage:setVisible(true)
        end
        clscast(pDiamondNum, 'LabelAtlas'):setStringValue(struct.diamond)

        local sM = "0.00"
        -- 冲多少钱
        local pMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum')
        sM = self:lGetPriTxt(struct.id)
        pMoneyNum:setText(sM)
        pMoneyNum:setVisible(true)

        local tMoneyNum = _.getLabelBMFontByName(pImage, 'fntYuanNum_cn')
        tMoneyNum:setVisible(false)
        clscast(pGiftBag, 'Label'):setText(struct.name)

        -- 首次充值要判断 传一个值给我 是否首次充值--
        if (struct.firstDesc == "") then
            pGiveDiamond:setText(struct.normalDesc)
        else
            if (self:lGetIsFrist(struct.id) == true) then
                pGiveDiamond:setText(struct.firstDesc)
            else
                pGiveDiamond:setText(struct.normalDesc)
            end
        end
    end
    pImage:addTouchEventListener(self:lOnItem())
    return pImage
end

function LSceneLocalRecharge:lGetIsFrist(id)
    if g_lglobal.pRechargeData.iDiamond > 0 then
        return false;
    end
    return true;
end

-- 点击一个套餐
function LSceneLocalRecharge:lOnItem()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return
        end
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY : LSceneLocalRecharge:lOnItem");
        local itemId = pSend:getTag();
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY itemId = " .. itemId);
        local sPriceTxt = g_lglobal:lGetPriTxtByItemId(itemId);
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY sPriceTxt = " .. sPriceTxt);
        local sChannel = g_lglobal:lGetProductLocal(itemId);
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY sChannel = " .. sChannel);
        local iDiamond = g_lglobal:lGetProductDiamondByItemId(itemId);
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY iDiamond = " .. iDiamond);

        --[[
        local test1 = string.sub(sPriceTxt,0,string.len(sPriceTxt) - 2);
       --  CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY test1 = " .. test1);
        local test2 = string.sub(sPriceTxt,3,string.len(sPriceTxt));
       -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY test2 = " .. test2);
        local test3 = string.sub(test1,3,string.len(test1));
       -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY test3 = " .. test3);
        local moneyTypeFlag = string.find(sPriceTxt,"Rb");
       -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY moneyTypeFlag = " .. moneyTypeFlag);
        ]]
        --
        local sPriceTxtPre = string.sub(sPriceTxt, 0, string.len(sPriceTxt) -2);
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY sPriceTxtPre = " .. sPriceTxtPre);
        local sPriceTxtMid = string.sub(sPriceTxtPre, 3, string.len(sPriceTxtPre));
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY sPriceTxtMid = " .. sPriceTxtMid);
        local sPrice = tonumber(sPriceTxtMid);
        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY sPrice = " .. sPrice);

        -- 根据价格符号生成纯数字的印尼币价格
        local moneyTypeFlag = string.find(sPriceTxt, "Rb");
        if (sPrice ~= nil and moneyTypeFlag == nil) then
            moneyTypeFlag = string.find(sPriceTxt, "Jt");
            sPrice = sPrice * 1000000;
        elseif (sPrice ~= nil) then
            sPrice = sPrice * 1000;
        end

        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY sPrice2 = " .. sPrice);

        -- CCApplication:sharedApplication():callJavaMethod(10004, "ID CHANNEL PAY moneyTypeFlag = " .. moneyTypeFlag);

        if (sPrice ~= nil and moneyTypeFlag ~= nil) then
            local pPlayer = g_lglobal:getAccount():getPlayer();
            CCApplication:sharedApplication():callJavaMethod(2, sChannel .. "|" .. DNDUtil:getServerId() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. iDiamond .. "|" .. sPrice);
        end

        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

-- 获取一个套餐数据
function LSceneLocalRecharge:lGetOneProduct()

end

-- 获取全部套餐数据
function LSceneLocalRecharge:lGetAllProduct()
    local tData = { }
    local len = g_lglobal:getRechargeInfoNum()
    local selectID = string.format('ID%d', self.iSelectType)
    for i = 0, len - 1 do
        local info = g_lglobal:getRechargeInfo(i)
        local are = g_lglobal:lGetProductLocal(info.id)
        if are == selectID then
            table.insert(tData, info)
        end
    end
    return tData
end

function LSceneLocalRecharge:lGetPriTxt(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.price_txt;
        end
    end

    return "";
end

function LSceneLocalRecharge:lOnClose()
    return function(pSend, iType)
        if iType ~= TOUCH_EVENT_ENDED then
            return
        end
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end


-- endregion
