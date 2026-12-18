-- region LDNDLayerCreateGuild.lua
-- Author : mw
-- Date   : 2015/8/5
-- 创建公会
LDNDLayerCreateGuild = class("LDNDLayerCreateGuild", function()
    return DNDScene:create();
end );

local m = LDNDLayerCreateGuild;
m.CREATEGUILDDIAMOND = 0;

function LDNDLayerCreateGuild:lInit()
    local lpUILayer = TouchGroup:create()
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Gonghui_chuangjian.json")
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else
        return false
    end
    self._pTextGuildName = _.getTextFieldByName(lpLayer, 'TextField_name')
    -- 输入框 名称
    self._pTextGuildDeclaration = _.getTextFieldByName(lpLayer, 'TextField_declaration')
    -- 输入框 宣言
    --    self._pLabFontNumber = _.getLabelByName(lpLayer, 'Label_count')
    self._pLabAsDiamondNumber = _.getLabelAtlasByName(lpLayer, 'Label_Zuanshishu')
    self._pBtnCreate = _.getButtonByName(lpLayer, 'btnChuangjian')
    self._pBtnClose = _.getButtonByName(lpLayer, 'btnClose')

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)
    self.lpUILayer = lpUILayer

    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)
end;

function LDNDLayerCreateGuild:lOnEnter()
    self.CREATEGUILDDIAMOND = g_lglobal.lGetPrizeVal('pay_newguild');
    local pImg9 = self.lpUILayer:getWidgetByName('imgGHchuangjiandi')
    local ainmation = DNDAnimation:create(clscast(pImg9, 'CCNode'))
    ainmation:easebackout()
    self.animation = ainmation
    self.animation:retain()

    _.bindEvent(self._pBtnCreate, self:lOnCreateBtnTouch())
    _.bindEvent(self._pBtnClose, self:lOnCloseBtnTouch())

    _.setStringValue(self._pLabAsDiamondNumber, self.CREATEGUILDDIAMOND)
    self:AddNetEventListener(MAIN_GUILD, GUILD_CreateGuild)

    self:lLimiteText();
    self._pTextGuildDeclaration:setFocused(true)
end


-- 限制文本输入
function LDNDLayerCreateGuild:lLimiteText()
    local onTextChange1 = function(pSend, iType)
        if (iType == TEXTFIELD_EVENT_INSERT_TEXT) or(iType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local str = self._pTextGuildName:getStringValue();
            str = DNDUiHelper:getLimitedTextCount(str, g_lglobal.tConfig.GUILDNAMEMAXLENGTH);
            self._pTextGuildName:setText(str);
        end
    end

    local onTextChange2 = function(pSend, iType)
        if (iType == TEXTFIELD_EVENT_INSERT_TEXT) or(iType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
            local str = self._pTextGuildDeclaration:getStringValue();
            str = DNDUiHelper:getLimitedTextCount(str, g_lglobal.tConfig.GUILDDECLARATIONMAXLENGTH);
            self._pTextGuildDeclaration:setText(str);
        end
    end

    self._pTextGuildName:addEventListenerTextField(onTextChange1);
    self._pTextGuildDeclaration:addEventListenerTextField(onTextChange2);
end

function LDNDLayerCreateGuild:lOnExit()
    if (self.animation ~= nil) then
        self.animation:autorelease()
    end
    self:removeNetEventListener(MAIN_GUILD, GUILD_CreateGuild)
end

function LDNDLayerCreateGuild:lOnNetRecv(buf)
    if buf.iMainType == MAIN_GUILD and buf.iSubType == GUILD_CreateGuild then
        if( buf.iReGuild > 0 ) then
            --创建成功
            g_lglobal:getAccount():getPlayer():setCommunityId(buf.iReGuild)
            g_lglobal:getAccount():getPlayer():setGuildName(self.sGuildName)
            DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_17"))

            _.setTouchEnabled(self._pBtnClose, false)
            _.scheduleOnce(self, self:lgotoGuild(), 0.3)

            --加入公会事件
            g_lglobal:lSendJoinedGuild();
        else
            --创建失败
            _.setTouchEnabled(self._pBtnCreate, true)
        end
    end
end

-- 关闭按钮回调
function LDNDLayerCreateGuild:lOnCloseBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then
            if (self.animation) then
                self.animation:hide()
            end
            _.scheduleOnce(self, self:close(), 0.1)
        end
    end
end

-- 删除自己
function LDNDLayerCreateGuild:close()
    return function()
        clscast(self, 'CCNode'):removeFromParentAndCleanup(true)
    end
end

-- 删除自己
function LDNDLayerCreateGuild:lgotoGuild()
    return function()
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setParamB(1);
        g_lglobal:lGotoScene(g_lglobal.SCENEID_GUILD, pGotoParams);
    end
end

-- 创建公会按钮回调
function LDNDLayerCreateGuild:lOnCreateBtnTouch()
    return function(pSender, eventType)
        if (eventType == TOUCH_EVENT_ENDED) then

            local guildName = string.trim(self._pTextGuildName:getStringValue())
            local guildDeclaration = string.trim(self._pTextGuildDeclaration:getStringValue())
            local lenA = DNDUiHelper:getCountByte(guildName)
            -- 公会名称长度检查
            if (lenA < g_lglobal.tConfig.GUILDNAMEMINLENGTH * 2) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_14"));
                return
            end

            -- 宣言长度检查
            local lenB = DNDUiHelper:getCountByte(guildDeclaration)
            if (lenB > g_lglobal.tConfig.GUILDDECLARATIONMAXLENGTH * 2) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_TXTTPL_15"));
                return
            end

            -- 钻石数量检查
            local diamondNumber = g_lglobal:getAccount():getPlayer():getTickets();
            if (diamondNumber < self.CREATEGUILDDIAMOND) then
                g_lglobal:lGotoScene(g_lglobal.SCENEID_GOTORECHARGE, nil);
                -- DNDUiHelper:showMessage(g_lglobal:getClientText("E_TIP_DIAMOND_NOT_ENOUGH"))
                return
            end



            self.sGuildName = guildName
            local sendData = lNetCreateGuild.new()
            sendData.sSeGuildName = guildName
            sendData.sSeGuildNotice = guildDeclaration
            lSend(sendData, self, true)
            _.setTouchEnabled(self._pBtnCreate, false)

            --5秒后自动打开创建按钮的点击事件
            _.scheduleOnce( self,self:lEnabelCreateBtn(),5)
        end
    end
end


function LDNDLayerCreateGuild:lEnabelCreateBtn()
   return function(pSender, eventType)
       _.setTouchEnabled(self._pBtnCreate, true)
   end
end
-- 监听宣言输入事件
-- function LDNDLayerCreateGuild:lOnTextField()
--    return function(pSender, eventType)
--        if (eventType == TEXTFIELD_EVENT_INSERT_TEXT or eventType == TEXTFIELD_EVENT_DELETE_BACKWARD) then
--            local stringValue = self._pTextGuildDeclaration:getStringValue();
--            local len = string.utf8len(stringValue);
--            _.setText(self._pLabFontNumber, len)
--        end
--    end
-- end
---- endregion
