--region LDNDSceneConsole.lua
--Author : 控制台输出
--Date   : 2015/4/28
LDNDSceneConsole = class('LDNDSceneConsole', function()
    return DNDScene:create(999)
end )

local m = LDNDSceneConsole;

m.lpUILayer = nil;
m.pListView = nil;
m.pOpenTouch = nil;
m.iCurIndex = 0;
m.bIsTouchOpen = false;
m.iUpdateSchedule = 0;
m.pFilterInput = nil;

function LDNDSceneConsole:lInit()
    if self.pUILayer ~= nil then
        clscast(self, "CCNode"):removeFromParentAndCleanup(true);
        return;
    end

    self.tMsgUuid = {};
    local lpUILayer = TouchGroup:create();
    self.lpUILayer = lpUILayer;
    local lpLayer = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_COCOUINEW .. 'ZUI_xinhao_debug.json')
    if (lpLayer ~= nil) then
        lpLayer:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2))
        lpLayer:setPositionX(- DNDUtil:getXEdgeCut())
        lpLayer:setPositionY(- DNDUtil:getYEdgeCut())
        lpUILayer:addWidget(lpLayer)
    else 
        return false
    end

    local pLNode = clscast(self, "CCNode")
    pLNode:addChild(lpUILayer)

    self.lpUILayer = lpUILayer
    self.pListView = _.getListViewByName(lpLayer,'listviewLog')--列表
    self.pOpenTouch = _.getPanelByName(lpLayer, 'panelOpenTouch');    --打开触摸事件
    self.pFilterInput = _.getTextFieldByName(lpLayer, 'txtFilterInput');    --过滤输入
    self.pBtnSetting = _.getButtonByName(lpLayer, 'btnSetting');

    --初始化输入文本
    self.pFilterInput:setText(g_lglobal.sConsoleFilter);

    -- 设置回调
    local onSettingBtnClick = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then
            local curFilterStr = self.pFilterInput:getStringValue();
            g_lglobal.sConsoleFilter = curFilterStr;
        end
    end

    self.pBtnSetting:addTouchEventListener(onSettingBtnClick);

    -- 滚动回调
    local onOpenTouchClick = function(pSend, iType)
        if (iType == TOUCH_EVENT_ENDED) then

            local openTouchLab = _.getLabelByName(lpLayer, 'labOpenTouch');

            if self.bIsTouchOpen == false then
                self.bIsTouchOpen = true;
                openTouchLab:setText('滚动:开');
            else
                self.bIsTouchOpen = false;
                openTouchLab:setText('滚动:关');
            end

            self.pListView:setTouchEnabled(self.bIsTouchOpen);
        end
    end

    if (self.pOpenTouch ~= nil) then
        self.pOpenTouch:setTouchEnabled(true);
        self.pOpenTouch:addTouchEventListener(onOpenTouchClick);
    end

--    CCDirector:sharedDirector():getRunningScene():addChild(pLNode)

    return false
end

function LDNDSceneConsole:lOnExit()
    -- 释放监听
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v);
    end
    self.tMsgUuid = {};

    --重置log未显示
    local logLen = #g_lglobal.tConsoleListCache;
    for i = 1, logLen do
        g_lglobal.tConsoleListCache[i].isShow = false;
    end

    if self.iUpdateSchedule > 0 then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.iUpdateSchedule);
    end

    clscast(self, 'CCNode'):removeFromParentAndCleanup(true);
end

function LDNDSceneConsole:lOnEnter()

    self:lInit();

    local callback = function()
        self:lUpdateLog();
    end

    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_CONSOLE, callback));

    local lUpdate = function(dt)
        self:lUpdateLog();
    end

    self.iUpdateSchedule = CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(lUpdate, 0.1, false);

end

--收到刷新消息
function LDNDSceneConsole:lUpdateLog()

    if self.pListView == nil then
        return;
    end

    local logLen = #g_lglobal.tConsoleListCache;

    for i = 1, logLen do
        if g_lglobal.tConsoleListCache[i].isShow == false then
            self.iCurIndex = self.iCurIndex + 1;
--            local logItem = Label:create()
--            logItem:ignoreContentAdaptWithSize(false);
--            logItem:setAnchorPoint(CCPoint(0, 1));
--            logItem:setText(g_lglobal.tConsoleListCache[i].text);
--            logItem:setColor(ccc3(255, 0, 0));
--            cclog(g_lglobal.tConsoleListCache[i].text);

	        local params = {
		        fontName = "Arial",
		        fontSize = 15,
		        fontColor = ccc3(255, 0, 0),
		        dimensions = CCSize(960, 0),
		        text = '',
	        }

            if g_lglobal.tConsoleListCache[i].level == 2 then
                params.text = '[fontColor=ff6600 fontSize=15]' .. self.iCurIndex .. ': [/fontColor]' .. '[fontColor=ff0000 fontSize=15]'.. g_lglobal.tConsoleListCache[i].text ..'[/fontColor]';
            else
                params.text = '[fontColor=ff6600 fontSize=15]' .. self.iCurIndex .. ': [/fontColor]' .. '[fontColor=ffffff fontSize=15]'.. g_lglobal.tConsoleListCache[i].text ..'[/fontColor]';
            end

            local panlen = RichLabel:create(params);

            self.pListView:insertCustomItem(panlen, 0);

            g_lglobal.tConsoleListCache[i].isShow = true;

            local itemCount = self.pListView:getItems():count();
            if itemCount > g_lglobal.iConsoleMaxCount then
                local itemIndex = itemCount - 1;
                self.pListView:removeItem(itemIndex);
            end

            break;
        end
    end

end

function LDNDSceneConsole:lOnNetRecv(buf)

end

----------------------------UI回调--------------------------------


--LSceneList[g_lglobal.SCENEID_CONSOLE] = LDNDSceneConsole
--endregion
