-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2015/6/29
-- 定义一个类
LConnectCenter = class("LConnectCenter", function()
    return DNDConnectCenter:create();
end );

local m = LConnectCenter;

m.pHttpConnect = nil;
m.strMTContent = '';
m.iUpdateSchedule = 0;
m.tMsgUuid = { };

function LConnectCenter:lGetIp()
    return "192.168.0.150";
end

function LConnectCenter:lGetIsCdnDownload()
    return false;
end

function LConnectCenter:lGetPort()
    return 7887;
end

function LConnectCenter:lGetDownUrl()
    return "http://192.168.0.160:4000/";
end

function LConnectCenter:lGetDownBundleId()
    return "ppyz";
end

function LConnectCenter:lGetDownVersion()
    return "1_7_0";
end
function LConnectCenter:lGetVersionFormat()
    local strVersion = self:lGetDownVersion();
    local strV = string.gsub(strVersion, "_", ".")
    return strV;
end

function LConnectCenter:lGetDownNeedSpace()
    return 99 * 1024 * 1024;
end

function LConnectCenter:lConnectCenterServer()
    self:removeMessageListener();
    local that = self;
    local callback = function()
        that:checkIP();
        if that:isNetAble() then
            that:removeMessageListener();
            g_lglobal:lGotoScene(g_lglobal.SCENEID_SPLASH, pGotoParams);
        else
            DNDUiHelper:showMessage(2, DNDNotifyManager.E_NOTIFY_SHOW_TYPE_CONFIRM);
        end
    end
    -- 监听消息
    table.insert(self.tMsgUuid, g_lglobal.pSysMessge:subscribe(g_lglobal.tConstant.MSG_NOTIFY_CONFIRM, callback));

    if self:isNetAble() then
        local iServerId = g_lglobal:lGetCurServerId();
        local strUrl = "http://" .. self:lGetIp() .. ":" .. self:lGetPort() .. "/getserverinfo?auth=";
        local strAuth = "a=" .. g_lglobal:getLocal() .. "&l=" .. g_lglobal:getLanguage();
        if iServerId > 0 then
            strAuth = strAuth .. "&sid=" .. iServerId;
        end

        if CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            strAuth = strAuth .. "&pn" .. CCUserDefault:sharedUserDefault():getStringForKey("androidPackageName");
        end

        strAuth = strAuth .. "&v=" .. string.gsub(self:lGetDownVersion(), "_", ".") .. "&c=" .. DNDUtil:GetChannelId() .. "&id=" .. g_lglobal:getUDID() .. "&sn=" .. DNDUtil:getSystemName();
        strAuth = DNDUtil:encryptToString(strAuth);
        strUrl = strUrl .. strAuth;

        local pHttpConnect = HttpConnection:create(strUrl);
        pHttpConnect:retain();
        pHttpConnect:registerConnectSucceedCallback(self:lHttpConnectSuccess());
        pHttpConnect:registerConnectFailedCallback(self:lHttpConnectFail());
        self.pHttpConnect = pHttpConnect;
        -- if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        --    pHttpConnect:asynConnectUrl();
        -- else
        pHttpConnect:synConnectUrl();
        -- end

    end
end

function LConnectCenter:removeMessageListener()
    for k, v in pairs(self.tMsgUuid) do
        g_lglobal.pSysMessge:unsubscribe(v)
    end
    self.tMsgUuid = { };
end

function LConnectCenter:lHttpConnectSuccess()
    return function()

        local strRespon = self.pHttpConnect:getRequestBody();
        local arrData = json.decode(strRespon);
        local flag = arrData[1];
        if flag == "o" then
            local iServerId = tonumber(arrData[2]);
            local strGameServerIP = arrData[3];
            local strGameServerPort = arrData[4];
            local strGameServerVer = arrData[5];
            local strArea = arrData[6];
            local strUpdateUrl = arrData[7];
            local strServerName = arrData[8];
            local strAreaName = arrData[9];

            local strKey = 'SERVER_AREA_NAME';
            CCUserDefault:sharedUserDefault():setStringForKey(strKey, strAreaName);

            DNDUtil:saveServerInfo(iServerId, strArea);
            self:setGameServerIP(strGameServerIP);
            self:setGameServerPort(strGameServerPort);
            self:setServerName(strServerName);
            self:setUpdateUrl(strUpdateUrl);
            self:removeMessageListener();
            if g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_SPLASH then
                if self:checkVersion(strGameServerVer) == false then
                    local pGotoParams = DNDGotoSceneParams:create();
                    local pParams = pGotoParams:getGotoSceneParams();
                    pParams.paramA = 1;
                    g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, pGotoParams);
                end
            end
        else
            if #arrData >= 2 then
                DNDUiHelper:showMessage(arrData[2], DNDNotifyManager.E_NOTIFY_SHOW_TYPE_CONFIRM);
            else
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_SYS_CONNECTFAILED"), DNDNotifyManager.E_NOTIFY_SHOW_TYPE_CONFIRM);
            end
        end
    end
end

function LConnectCenter:lGetAreaName()
    local strKey = 'SERVER_AREA_NAME';
    local strAreaName = CCUserDefault:sharedUserDefault():getStringForKey(strKey);

    if(strAreaName == "" or strAreaName == nil) then
        return 0;
    end
    return tonumber(strAreaName);
end

function LConnectCenter:lHttpConnectFail()
    return function()
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_G_NOTIFY_SYS_CONNECTFAILED"), DNDNotifyManager.E_NOTIFY_SHOW_TYPE_CONFIRM);
    end
end
-- endregion
