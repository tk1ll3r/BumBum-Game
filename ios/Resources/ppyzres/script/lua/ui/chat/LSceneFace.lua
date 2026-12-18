-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成

LSceneFace = class("LSceneFace", function()
    return DNDScene:create(999)
end )


local m = LSceneFace;
m.isOpen = false;
m.paopaoArray = nil;
m.pUILayer = nil;
m.pFaceBtn = nil;
m.iMode = 0;

-- 机器人AI随机表情
m.AI_CHAT_HIT = 1 -- 击中对方时
m.AI_CHAT_NOTHIT = 2 -- 打不中对方时
m.AI_CHAT_BEHIT = 3 -- 被打中时
m.AI_CHAT_HUDONG = 4 -- 对方发了表情

m.isSettlementLayer = false;
m.isAI = false;
m.isFail = false;
m.isOut = false; -- 机器人是否离开

m.isRunAuto = false;

m.iOtherPlayerId = 0;

-- 初始化函数
function LSceneFace:lInit()
    self.pUILayer = TouchGroup:create();
    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_liaotian5_biaoqing.json");
    if (pLayout ~= nil) then
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
        self.pLayout:setTouchEnabled(false);
    end

    ----------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);

    self:AddNetEventListener(MAIN_CHAT, CHAT_BattleReceiveMessage);
    self:AddNetEventListener(MAIN_CHAT, CHAT_SendMessage);

end



function LSceneFace:lOnEnter()
    self.isSettlementLayer = false
    self.isAI = false;
    self.isRunAuto = false;
    self.isOut = false;
    if self.pUILayer ~= nil then
        self:AddNetEventListener(MAIN_CHAT, CHAT_BattleReceiveMessage);
        self:AddNetEventListener(MAIN_CHAT, CHAT_SendMessage);
        return;
    end
    self:lInit();
    self:lInitBtn();
end

-- 是否是结算界面
function LSceneFace:lSetIsSettlementLayer(isHave)
    self.isSettlementLayer = isHave;
end

-- 是否是机器人
function LSceneFace:lSetIsAI(isHave)
    self.isAI = isHave;
end

function LSceneFace:lInitBtn()
    local pImageFace = _.getImageViewByName(self.pLayout, "imgBiaoqingbg");
    for i = 0, 7 do
        local str = "A00" .. i;
        local btn = _.getButtonByName(pImageFace, str);
        btn:setTouchEnabled(true);
        btn:addTouchEventListener(self:lOnFace());
    end

    local pTxtPanlen = _.getPanelByName(self.pLayout, 'Panel_70');
    for i = 1, 8 do
        local str = "btnAn0" .. i;
        local btn = _.getButtonByName(pTxtPanlen, str);
        btn:setTouchEnabled(true);
        local text = _.getLabelByName(btn, 'txtZi01');
        local str = "";
        if self.iMode == DEF_MAP_TYPE_NORMAL then
            str = 'E_CHAT_K_PVP' .. i;
        else
            str = 'E_CHAT_C_MAP' .. i;
        end
        local str = g_lglobal:getClientText(str);
        text:setText(str);
        btn:addTouchEventListener(self:lOnStr());
        btn:setTag(i);
    end

    local onBtnPull = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            self:lAnima();
        end
    end

    self.pFaceBtn = _.getButtonByName(self.pLayout, 'btnBiaoqing');
    self.pFaceBtn:setTouchEnabled(true);
    self.pFaceBtn:addTouchEventListener(onBtnPull);
    self.pLayout:addTouchEventListener(onBtnPull);
end

function LSceneFace:lAnima()
    if self.isOpen == false then
        local pRight = ActionManager:shareManager():getActionByName('UI_liaotian5_biaoqing.json', 'open');
        pRight:play();
        self.isOpen = true;
        g_lglobal:setTouchLayerIsTouch(false);
        self.pLayout:setTouchEnabled(true);
    else
        local pLeft = ActionManager:shareManager():getActionByName('UI_liaotian5_biaoqing.json', 'close');
        pLeft:play();
        self.isOpen = false;
        g_lglobal:setTouchLayerIsTouch(true);
        self.pLayout:setTouchEnabled(false);
    end
end

function LSceneFace:lOnFace()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local msg = '#' .. pSend:getName();

            local pData = LNetSendChatMessage.new();
            pData.iChannel = 1;
            pData.iSendId = g_lglobal:getAccount():getPlayer():getPlayerId();
            pData.sMsg = msg;


            if self.isSettlementLayer == true then
                pData.sMessage = msg;
                self:showTitle(pData);
                if self.iOtherPlayerId == 0 then
                    self:lAnima();
                    return;
                end
                pData.iSendId = self.iOtherPlayerId;
                pData.iChannel = 7;
            end

            lSend(pData, self, false);
            self:lAnima();
        end
    end
end

function LSceneFace:lOnStr()
    return function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local msg = pSend:getTag();

            local pData = LNetSendChatMessage.new();
            pData.iChannel = 1;
            pData.iSendId = g_lglobal:getAccount():getPlayer():getPlayerId();
            pData.sMsg = msg;

            if self.isSettlementLayer == true then
                pData.sMessage = self:lGetStr(msg .. "");
                self:showTitle(pData);
                if self.iOtherPlayerId == 0 then
                    self:lAnima();
                    return;
                end
                pData.iSendId = self.iOtherPlayerId;
                pData.iChannel = 7;
            end

            lSend(pData, self, false);
            self:lAnima();
        end
    end
end


function LSceneFace:lOnNetRecv(buf)
    --    if buf.iMainType == MAIN_ERROR then
    --        if buf.iSubType == ERROR_ProtocolError then
    --            return;
    --        end
    --    end

    if buf.iMainType == MAIN_CHAT then
        if buf.iSubType == CHAT_BattleReceiveMessage then
            buf.sMessage = self:lGetStr(buf.sMessage);
            if self.isSettlementLayer == true then
                self:showTitle(buf);
            else
                self:showPoaPao(buf);
            end
        end
    end
end

function LSceneFace:lOnExit()
    if self.isSettlementLayer == true then
        self:lRelease();
    end

    self:removeNetEventListener(MAIN_CHAT, CHAT_BattleReceiveMessage);
    self:removeNetEventListener(MAIN_CHAT, CHAT_SendMessage);
end 

function LSceneFace:lRelease()
    if self.paopaoArray ~= nil then
        self.paopaoArray:removeAllObjects();
        CC_SAFE_RELEASE(self.paopaoArray);
    end
    self.paopaoArray = nil;
end

function LSceneFace:lAddPaoPao(object)
    if self.paopaoArray == nil then
        self.paopaoArray = CCArray:create();
        self.paopaoArray:retain();
    end

    if self.isSettlementLayer == true then
        if object:getTag() ~= g_lglobal:getAccount():getPlayer():getPlayerId() then
            self.iOtherPlayerId = object:getTag();
        end
    end

    self.paopaoArray:addObject(object);
end

function LSceneFace:lGetButton()
    return self.pFaceBtn;
end

function LSceneFace:showPoaPao(buf)
    if buf.iChannel ~= 1 then return; end
    if self.paopaoArray == nil then return; end
    local len = self.paopaoArray:count();

    for i = 0, len - 1 do
        local paopao = clscast(self.paopaoArray:objectAtIndex(i), 'DNDMsgPaoPao');
        if paopao then
            local hero = clscast(paopao:getCharacter(), 'DNDCharacter');
            if hero then
                if (buf.iSendId == hero:getPlayerId()) then
                    local params = clscast(g_lglobal:getSysMsg(), 'DNDSysMessage'):getParamsTpl()
                    params.iParamA = buf.iSendId
                    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SHOWPOPO, params);
                    paopao:setTimer(4);
                    paopao:setContent(buf.sMessage);
                    paopao:showPaoPao();
                    break
                end
            end
        end
    end

end


---------------------------机器人处理 ----------------
function LSceneFace:showTitle(buf)
    if buf.iChannel ~= 1 then return; end
    if self.paopaoArray == nil then return; end

    if buf.iSendId ~= 0 and self.isAI == true then
        self:lBeShowAIDelayed(self.isFail);
    end

    local len = self.paopaoArray:count();

    for i = 0, len - 1 do
        local paopao = clscast(self.paopaoArray:objectAtIndex(i), 'ImageView');
        if paopao:getTag() == buf.iSendId then
            self:lShowItmePaoPao(paopao, buf.sMessage);
        end
    end
end

function LSceneFace:lShowAI(isFaile, rand)
    self.isFail = isFaile;
    self.isRunAuto = true;
    local index = math.random(1, 1000)

    if index > rand then return; end
    if self.isOut == true then return; end

    if isFaile == true then
        self:lAISendWin();
    else
        self:lAISendFail();
    end
end

-- 机器人被动触发
function LSceneFace:lBeShowAIDelayed(isFaile)
    local that = self;
    self.isRunAuto = true;
    local run = function()
        that:lShowAI(isFaile, 750);
    end
    local pDelayTime = CCDelayTime:create(1.8);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

-- 触发机器人自动发表情
function LSceneFace:lShowAIDelayed(isFaile)
    self.isFail = isFaile;
    local that = self;
    local run = function()
        if that.isRunAuto == false then
            that:lShowAI(isFaile, 400);
        end
        that:lAIOut();
    end
    local pDelayTime = nil;
    if isFaile == true then
        pDelayTime = CCDelayTime:create(2);
    else
        pDelayTime = CCDelayTime:create(1.8);
    end
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LSceneFace:lAIOut()
    local that = self;
    local run = function()
        that.isOut = true;
    end
    local pDelayTime = CCDelayTime:create(6.5);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    clscast(self, 'CCNode'):runAction(pSequence);
end

function LSceneFace:lShowItmePaoPao(paopao, msg)
    paopao:setVisible(false);
    local label = _.getLabelByName(paopao, 'Label1');
    label:setText('');
    label:removeAllNodes();
    paopao:stopAllActions();

    local isFace = false;
    local faceIndx = g_lglobal:lIsHaveFace(msg);
    if (faceIndx ~= -1) then
        isFace = true;
        msg = "";
    end

    label:setText(msg);

    if isFace == true then
        local faceString = g_lglobal:lGetFaceCCbi(faceIndx);
        local effect = DNDUiHelper:createCCBEffect(faceString);
        label:addNode(clscast(effect, 'CCNode'));
        clscast(effect, 'CCNode'):setScale(1.2);
    end

    local run = function()
        paopao:setVisible(false);
    end

    local pDelayTime = CCDelayTime:create(5);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    paopao:runAction(pSequence);
    self:lAnimaPaoPao(paopao);

end

function LSceneFace:lAnimaPaoPao(paopao)
    local run = function()
        paopao:setVisible(true);
    end

    local pDelayTime = CCDelayTime:create(0.2);
    local pCallFunc = CCCallFunc:create(run);
    local arr = CCArray:create();
    arr:addObject(pDelayTime);
    arr:addObject(pCallFunc);
    local pSequence = CCSequence:create(arr);
    paopao:runAction(pSequence);
end

function LSceneFace:lAISendWin()
    local msg = self:lGetFaceWinHit();
    local pData = { };
    pData.iChannel = 1;
    pData.sSenderName = "";
    pData.iSendId = 0;
    pData.sMessage = self:lGetStr(msg);
    self:showTitle(pData);
end

function LSceneFace:lAISendFail()
    local msg = self:lGetFaceFailHit();
    local pData = { };
    pData.iChannel = 1;
    pData.sSenderName = "";
    pData.iSendId = 0;
    pData.sMessage = self:lGetStr(msg);
    self:showTitle(pData);
end
---------------------------机器人处理 end ----------------

function LSceneFace:lGetStr(tag)
    local msg = { '1', '2', '3', '4', '5', '6', '7', '8' }
    local n = false;
    for k, v in pairs(msg) do
        if v == tag then
            n = true;
            break;
        end
    end

    if n == false then return tag end;

    if self.iMode == DEF_MAP_TYPE_NORMAL then
        str = 'E_CHAT_K_PVP' .. tag;
    else
        str = 'E_CHAT_C_MAP' .. tag;
    end

    local str = g_lglobal:getClientText(str);

    return str;
end

function LSceneFace:lGetFaceByType(iType)
    local msg = ""

    if iType == self.AI_CHAT_HIT then
        msg = self:lGetFaceWhenHit()
    elseif iType == self.AI_CHAT_BEHIT then
        msg = self:lGetFaceWhenBeHit()
    elseif iType == self.AI_CHAT_NOTHIT then
        msg = self:lGetFaceWhenNotHit()
    elseif iType == self.AI_CHAT_HUDONG then
        msg = self:lGetFaceWhenHudong()
    end

    msg = self:lGetStr(msg);

    return msg
end

function LSceneFace:lHideBtn()
    self.pFaceBtn:setVisible(false);
end

-- AI打中时对方时随机表情
function LSceneFace:lGetFaceWhenHit()
    local tMsg = { "#A005", "#A007" };
    table.insert(tMsg, '5');
    local index = math.random(1, #tMsg)
    return tMsg[index]
end

-- AI胜利的表情
function LSceneFace:lGetFaceWinHit()
    local tMsg = { "#A005", "#A007" };
    table.insert(tMsg, '7');
    local index = math.random(1, #tMsg)
    return tMsg[index]
end

-- AI失败的表情
function LSceneFace:lGetFaceFailHit()
    local tMsg = { "#A000", "#A001", "#A002", "#A003", "#A004" };
    table.insert(tMsg, '1');
    table.insert(tMsg, '2');
    local index = math.random(1, #tMsg)
    return tMsg[index]
end

-- AI打不中对方时随机表情
function LSceneFace:lGetFaceWhenNotHit()
    local tMsg = { "#A000", "#A001", "#A002", "#A003", "#A004" };
    table.insert(tMsg, '4');
    local index = math.random(1, #tMsg)
    return tMsg[index]
end

-- AI被打中时随机表情
function LSceneFace:lGetFaceWhenBeHit()
    local tMsg = { "#A000", "#A001", "#A003", "#A004" };
    table.insert(tMsg, '4');
    table.insert(tMsg, '6');
    table.insert(tMsg, '2');
    local index = math.random(1, #tMsg)
    return tMsg[index]
end

-- 对方发了表情，AI回应表情
function LSceneFace:lGetFaceWhenHudong()
    local tMsg = { "#A000", "#A001", "#A002", "#A003", "#A004", "#A005", "#A006", "#A007" };
    local index = math.random(1, #tMsg)
    return tMsg[index]
end

