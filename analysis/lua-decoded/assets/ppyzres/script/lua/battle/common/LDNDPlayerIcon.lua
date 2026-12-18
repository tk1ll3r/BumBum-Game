-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/7/18
-- 此文件由[BabeLua]插件自动生成

LDNDPlayerIcon = class("LDNDPlayerIcon", function()
    return LDNDPlayerIcon:create()
end )

-- endregion

function LDNDPlayerIcon:lUpdateMultIcon(pretendId)
    local items = self:getMultIconAry();
    local count = items:count() -1;
    for i = 0, count do
        local node = items:objectAtIndex(i);
        node = clscast(node, 'DNDPlayerIcon');
        local icon = node:getPlayerIcon();
        local vipIcon = _.getImageViewByName(icon, 'imgVip');
        if vipIcon:getTag() == -1 then break; end
        if pretendId == node:getPretendId() then
            vipIcon:setVisible(true);
        else
            vipIcon:setVisible(false);
        end
    end
    return g_lglobal.tConstant.NOT_IMPL
end

function LDNDPlayerIcon:lSetPercent(percent)
    if percent > 0 and percent < 5 then percent = 5 end
    local pBloodBar = self:getBloodBar();
    if pBloodBar then
        pBloodBar = clscast(pBloodBar, 'LoadingBar');
        pBloodBar:setPercent(percent);
    end

    local items = self:getMultIconAry();
    if items then
        local count = items:count() -1;
        for i = 0, count do
            local pPlayerIcon = items:objectAtIndex(i);
            pPlayerIcon = clscast(pPlayerIcon, 'DNDPlayerIcon');
            if pPlayerIcon:getPretendId() == self:getPretendId() then
                pPlayerIcon:setPercent(percent);
                break;
            end
        end
    end
end