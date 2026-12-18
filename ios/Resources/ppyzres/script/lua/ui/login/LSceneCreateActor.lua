-- region LDNDSceneMail.lua
-- Author : Administrator
-- Date   : 2014/12/3

DNDSceneCreateActor = class("DNDSceneCreateActor", function()
    return clscast(clscast(DNDSceneCreateActor:scene(g_lglobal.SCENEID_CREATEACTOR), "CCNode"):getChildByTag(g_lglobal.SCENEID_CREATEACTOR), "DNDSceneCreateActor");
end );



function DNDSceneCreateActor:lOnEnter()
    self:setCkAtrr();
    self:setFsAtrr();
    self:setQsAtrr();
    self:setJsAtrr();
end

function DNDSceneCreateActor:lOnExit()

end 
 
--    atrr.iHp = 生命 百分比
--    atrr.iDef = 防御 百分比
--    atrr.iAtk = 攻击 百分比
--    atrr.iCrit =  暴击 百分比
--    atrr.iLucky =  幸运 百分比

-- 刺客属性
function DNDSceneCreateActor:setCkAtrr()
    local atrr = self:getJobAttribution(self.Role_Ck);
    atrr.iHp = 71;
    atrr.iDef = 82;
    atrr.iAtk = 64;
    atrr.iCrit = 100;
    atrr.iLucky = 100;
end

-- 法师属性
function DNDSceneCreateActor:setFsAtrr()
    local atrr = self:getJobAttribution(self.Role_Fs);
    atrr.iHp = 57;
    atrr.iDef = 73;
    atrr.iAtk = 100;
    atrr.iCrit = 75;
    atrr.iLucky = 92;
end

-- 枪手属性
function DNDSceneCreateActor:setQsAtrr()
    local atrr = self:getJobAttribution(self.Role_Gun);
    atrr.iHp = 64;
    atrr.iDef = 100;
    atrr.iAtk = 71;
    atrr.iCrit = 83;
    atrr.iLucky = 83;
end

-- 剑手属性
function DNDSceneCreateActor:setJsAtrr()
    local atrr = self:getJobAttribution(self.Role_Sword);
    atrr.iHp = 100;
    atrr.iDef = 91;
    atrr.iAtk = 57;
    atrr.iCrit = 67;
    atrr.iLucky = 67;
end

-- 绑定c++对象
LSceneList[g_lglobal.SCENEID_CREATEACTOR] = DNDSceneCreateActor;
-- endregion
