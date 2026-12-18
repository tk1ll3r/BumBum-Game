-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/1/13
-- 此文件由[BabeLua]插件自动生成
LLayerChritmasRank = class("LLayerChritmasRank", function()
    return DNDScene:create(999);
end );


function LLayerChritmasRank:lInit()
    local pLNode = clscast(self, "CCNode");
    CCDirector:sharedDirector():getRunningScene():addChild(pLNode);
    return false;
end

function LLayerChritmasRank:lOnEnter()
    self:lInitUI();
    self:lInitCloseBtn();
    self:lRefList();
end

function LLayerChritmasRank:lOnExit()

end

function LLayerChritmasRank:lOnNetRecv()

end

function LLayerChritmasRank:lInitUI()
    ---------------------------------------- 加载界面，绑定回调 ----------------------------------------
    self.pUILayer = TouchGroup:create();

    local pLayout = GUIReader:shareReader():widgetFromJsonFile(UI_PATH_HEAD .. "cocouinew/UI_Christmas04.json");
    if (pLayout ~= nil) then
        self.pLayout = pLayout;
        pLayout:setSize(CCSize(DNDUtil:GetWindowSizeInPixels().width + DNDUtil:getXEdgeCut() * 2, DNDUtil:GetWindowSizeInPixels().height + DNDUtil:getYEdgeCut() * 2));
        pLayout:setPositionX(- DNDUtil:getXEdgeCut());
        pLayout:setPositionY(- DNDUtil:getYEdgeCut());
        self.pUILayer:addWidget(pLayout);
        self.pLayout = pLayout;
    end

    ---------------------------------------- 把UI加入层里 ----------------------------------------
    local pLNode = clscast(self, "CCNode");
    pLNode:addChild(self.pUILayer);
    self.pTemplate = _.getPanelByName(self.pLayout, 'Panel_JiangliItem');
    self:lAnimotion();
end

function LLayerChritmasRank:lAnimotion()
    local item = self.pUILayer:getWidgetByName('Panel_QTPM');
    local ainmation = DNDAnimation:create(clscast(item, 'CCNode'));
    ainmation:easebackout();
end

function LLayerChritmasRank:lInitCloseBtn()
    local onClose = function(pSend, iType) if (iType ~= TOUCH_EVENT_ENDED) then return; end clscast(self, 'CCNode'):removeFromParentAndCleanup(true); end
    local pBtnClose = _.getButtonByName(self.pLayout, 'btnClose');
    pBtnClose:setTouchEnabled(true);
    pBtnClose:addTouchEventListener(onClose);
end

function LLayerChritmasRank:lGetNameByRankName(rankName)

    if (g_lglobal.tChristmasBellRankData == nil) or (rankName > 3) then return ""; end

    for k, v in pairs(g_lglobal.tChristmasBellRankData.tRankings) do
        if (v == rankName) then
            return g_lglobal.tChristmasBellRankData.tNames[k];
        end
    end
    return "";
end

function LLayerChritmasRank:lCreateItem(data)
    local item = self.pTemplate:clone();
    local pMc = _.getLabelByName(item, 'Label_Mingci');
    local listView = _.getListViewByName(item, 'ListView_item');

    local pTemplateItme = _.getImageViewByName(item, 'imgJiangli');

    local strNmae = self:lGetNameByRankName(data.rankName);
    if (strNmae == "") then
        local imageName = _.getImageViewByName(item, 'imgNamedi');
        imageName:setVisible(false);
    else
        local name = _.getLabelByName(item, 'Label_Name');
        name:setText(strNmae);
    end

    pMc:setText(data.taskName);
    listView:pushBackCustomItem(clscast(pMc:clone(), "CCNode"));
    pMc:setEnabled(false);

    local tShopId, tCount = self:lGetBoxData(data.boxId);

    for k, v in pairs(tShopId) do
        local node = pTemplateItme:clone();
        node = clscast(node, 'ImageView');
        node:removeAllNodes();
        node:setOpacity(0);
        local goodsIcon = DNDGoods:create(v);
        node:addNode(clscast(goodsIcon, 'CCNode'));
        local nlb = _.getLabelAtlasByName(node, 'nlbShuliang');
        nlb:setStringValue(tCount[k]);
        listView:pushBackCustomItem(node);
    end

    pTemplateItme:setEnabled(false);
    return item;
end

function LLayerChritmasRank:lRefList()
    local tData = { };
    local len = g_lglobal:getRankAwardInfoNum();
    for i = 0, len - 1 do
        local data = g_lglobal:getRankAwardInfoByIndex(i);
        if (data ~= nil) then
            if (data.tRankType == 4) then
                local t = { };
                t.rankName = data.iRankNum;
                t.taskName = data.sBoxName;
                t.boxId = data.iBoxId;
                table.insert(tData, t);
            end
        end
    end

    local listView = _.getListViewByName(self.pLayout, 'ListView');
    for k, v in pairs(tData) do
        local item = self:lCreateItem(v);
        listView:pushBackCustomItem(clscast(item, 'CCNode'));
    end
end


-- 获取宝箱数据
function LLayerChritmasRank:lGetBoxData(boxId)
    local pDNDAccount = g_lglobal:getAccount();
    local player = pDNDAccount:getPlayer();
    local job = player:getJobType();
    local tShopId = { };
    local tCount = { };

    local l = g_lglobal:getBoxInfoNum();
    for j = 0, l - 1 do
        local box = g_lglobal:getBoxInfo(j);
        if (box ~= nil) then
            if (box.iBoxId == boxId) then
                local goods = g_lglobal:getOriginalGoodsById(box.iItemId);
                if (goods ~= nil) then
                    if (goods.role == 0) or(goods.role == job) then
                        table.insert(tShopId, goods.id);
                        table.insert(tCount, box.iCount);
                    end
                end
            end
        end
    end
    return tShopId, tCount;
end

LSceneList[g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RANK] = LLayerChritmasRank;


-- endregion
