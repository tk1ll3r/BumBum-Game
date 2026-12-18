-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/24
-- 此文件由[BabeLua]插件自动生成 

LNetGetBodyEquipmentOK = class("LNetGetBodyEquipmentOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetBodyEquipmentOK)

local m = LNetGetBodyEquipmentOK

m.tItemId = { };          -- 物品序号 
m.tProficiency = { };          -- 武器熟练度
m.tHasExpired = { };          -- 是否过期false表示没有，true表示已过期
m.tSkillId = { };          -- 当前装备的武器的技能类型
m.tStarLevel = { };          -- 装备星级
m.tUniqId = { };          -- 装备的唯一id 
m.bSex = 0;            -- 玩家性别    
m.bJobType = 0;            -- 玩家职业
m.bAllowMobaiCount = 0;            -- 膜拜次数
m.bWingLevel = 0;            -- 翅膀等级
m.bPretendLevel = 0;            -- 外装等级
m.bMedalLevel = 0;            -- 勋章等级
m.bPlayerLevel = 0;            -- 玩家等级
m.iPlayerFight = 0;            -- 战斗力
m.tHpStoneId = { };          -- 生命石头
m.tDefendStoneId = { };          -- 防御石头
m.tAttackStoneId = { };          -- 攻击石头
m.tCritStoneId = { };          -- 暴击石头
m.tCritRateStoneId = { };          -- 幸运石头
m.tLHAddHp = { };          -- 炼化_附加属性_生命
m.tLHAddDefend = { };          -- 炼化_附加属性_防御
m.tLHAddAtk = { };          -- 炼化_附加属性_攻击
m.tLHAddCrit = { };          -- 炼化_附加属性_暴击
m.tLHAddCritRate = { };          -- 炼化_附加属性_幸运
m.tLHExAddHp = { };          -- 炼化_附加属性_生命单位(0:整数 1:百分比)
m.tLHExAddDefend = { };          -- 炼化_附加属性_防御单位
m.tLHAExAddAtk = { };          -- 炼化_附加属性_攻击单位
m.tLHExAddCrit = { };          -- 炼化_附加属性_暴击单位
m.tLHExAddCritRate = { };          -- 炼化_附加属性_幸运单位
-- m.iPretendHp       = 0;
-- m.iPretendDefend   = 0;
-- m.iPretendAttack   = 0;
-- m.iPretendCrit     = 0;
-- m.iPretendCritRate = 0;
m.tPetId = { };           -- 宠物id  
m.tPetLv = { };           -- 宠物等级  
m.bVipLv = 0;            -- vip等级
m.iPlayerId = 0;            -- 玩家id
m.iPretendStar = 0;            -- 外装星星
m.iPretendEquiAItemId = 0;         -- 外装装备a 等级
m.iPretendEquiBItemId = 0;         -- 外装装备b 等级
m.sGuildName = "";           -- 公会名称
m.bPretendZZLevel = 0;              -- 外装资质评分
m.tTeamId = { };           -- 战队英雄的ID
m.tTeamStar = { };           -- 战队英雄的星级
m.tTeamItemLevel1 = { };           -- 战队英雄装备等级1
m.tTeamItemLevel2 = { };           -- 战队英雄装备等级2
m.tTeamLevel = { };           -- 战队英雄外装等级
m.tTeamZZLevel = { };           -- 战队英雄资质评分
m.iRoleHp = 0;            -- 角色基础血量
m.iRoleAttack = 0;            -- 角色基础攻击
m.iRoleDefend = 0;            -- 角色基础防御
m.iRoleCrit = 0;            -- 角色基础暴击
m.iRloeCritRate = 0;            -- 角色基础幸运
m.vBattleSpiritsLv = { };           -- 战魂等级
m.bBattleSpiritsLv = 0;
m.sWingData = "";         --翅膀总属性
m.tSkinId = { };          --皮肤ID


-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_GetPlayerBodyEquipmentOk 

-- 接受协议处理
function LNetGetBodyEquipmentOK:lOnRecvBuf(buf)
    self.tItemId = readShorts(buf);
    self.tProficiency = readInts(buf);
    self.tHasExpired = readBools(buf);
    self.tSkillId = readShorts(buf);
    self.tStarLevel = readBytes(buf);
    self.tUniqId = readInts(buf);
    self.bSex = readByte(buf);
    self.bJobType = readByte(buf);
    self.bAllowMobaiCount = readByte(buf);
    self.bWingLevel = readByte(buf);
    -- ##self.bPretendLevel    = readByte(buf);
    self.bMedalLevel = readByte(buf);
    self.bPlayerLevel = readByte(buf);
    self.iPlayerFight = readInt(buf);
    self.tHpStoneId = readShorts(buf);
    self.tDefendStoneId = readShorts(buf);
    self.tAttackStoneId = readShorts(buf);
    self.tCritStoneId = readShorts(buf);
    self.tCritRateStoneId = readShorts(buf);
    self.tLHAddHp = readShorts(buf);
    self.tLHAddDefend = readShorts(buf);
    self.tLHAddAtk = readShorts(buf);
    self.tLHAddCrit = readShorts(buf);
    self.tLHAddCritRate = readShorts(buf);
    self.tLHExAddHp = readBytes(buf);
    self.tLHExAddDefend = readBytes(buf);
    self.tLHAExAddAtk = readBytes(buf);
    self.tLHExAddCrit = readBytes(buf);
    self.tLHExAddCritRate = readBytes(buf);
    --    self.iPretendHp       = readShort(buf);
    --    self.iPretendDefend   = readShort(buf);
    --    self.iPretendAttack   = readShort(buf);
    --    self.iPretendCrit     = readShort(buf);
    --    self.iPretendCritRate = readShort(buf);
    self.tPetId = readShorts(buf);
    self.tPetLv = readBytes(buf);
    self.bVipLv = readByte(buf);
    self.iPlayerId = readInt(buf);
    -- ##self.iPretendStar        = readByte(buf);
    -- ##self.iPretendEquiAItemId = readByte(buf);
    -- ##self.iPretendEquiBItemId = readByte(buf);
    self.sGuildName = readString(buf);
    self.tTeamId = readShorts(buf);
    self.tTeamStar = readBytes(buf);
    self.tTeamItemLevel1 = readBytes(buf);
    self.tTeamItemLevel2 = readBytes(buf);
    self.tTeamLevel = readBytes(buf);
    self.tTeamZZLevel = readBytes(buf);
    self.iRoleHp = readInt(buf);
    self.iRoleAttack = readInt(buf);
    self.iRoleDefend = readInt(buf);
    self.iRoleCrit = readInt(buf);
    self.iRoleCritRate = readInt(buf);
    self.tBattleSpiritsLv = readBytes(buf);
    self.sWingData = readString(buf);
    self.tSkinId = readShorts(buf);

    if #self.tBattleSpiritsLv <= 0 then table.insert(self.tBattleSpiritsLv, 0); end
    if #self.tTeamId <= 0 then table.insert(self.tTeamId, 0); end
    if #self.tTeamStar <= 0 then table.insert(self.tTeamStar, 0); end
    if #self.tTeamItemLevel1 <= 0 then table.insert(self.tTeamItemLevel1, 0); end
    if #self.tTeamItemLevel2 <= 0 then table.insert(self.tTeamItemLevel2, 0); end
    if #self.tTeamLevel <= 0 then table.insert(self.tTeamLevel, 0); end
    if #self.tTeamZZLevel <= 0 then table.insert(self.tTeamZZLevel, 0); end
    if #self.tSkinId <= 0 then table.insert(self.tSkinId, 0); end

    if (table:getn(self.tTeamStar) > 0) then
        self.iPretendStar = self.tTeamStar[0];
    end
    if (table:getn(self.tTeamItemLevel1) > 0) then
        self.iPretendEquiAItemId = self.tTeamItemLevel1[0];
    end
    if (table:getn(self.tTeamItemLevel2) > 0) then
        self.iPretendEquiBItemId = self.tTeamItemLevel2[0];
    end
    if (table:getn(self.tTeamLevel) > 0) then
        self.bPretendLevel = self.tTeamLevel[0];
    end
    if (table:getn(self.tTeamZZLevel) > 0) then
        self.bPretendZZLevel = self.tTeamZZLevel[0];
    end
end

-- 发送协议处理
function LNetGetBodyEquipmentOK:lOnSendBuf(buf)

end


-- endregion
