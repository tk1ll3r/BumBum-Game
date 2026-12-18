-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildInfoOK = class("LNetGetGuildInfoOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildInfoOK)


local m = LNetGetGuildInfoOK  

-- 定义变量

-- 公会Id
m.iGuildId = 0;
-- 公会等级
m.iGuildLevel = 0;
-- 公会排行
m.iGuildRank = 0;
-- 公会繁荣
m.iGuildProsperous = 0;
-- 公会人数
m.iGuidPresonNum = 0;
-- 公会名字
m.sGuildName = "";
-- 会长名字
m.sChairmanName = "";
-- 公告
m.sNotice = ""
-- 我的职位id
m.iMyRoleId = 0;
-- 我的贡献值
m.iMyPrestige = 0;
-- 会长id
m.ChairmanId = 0;
-- 是不是会长
m.bIsOwner = false;
-- 可领取的奖品
m.sAtivityReward = 0;
-- 魂石
m.iSoulStone = 0;
-- 抽奖活跃度
m.sGuildAtivity = 0;
-- 公会总繁荣度
m.iGuildTotalProsperous = 0;

-- 公会战当前难度
m.bGuildWarCurLevel = 0;

-- 公会报名的难度(未报名是0, 其他是难度)
m.bGuildWardApplyLevel = 0;

-- 购买秘境挑战次数
m.iBuyGveTime = 0;

-- 公会战是否显示奖励红点
m.bGuildWarRewardRedDot = false;

-- 公会秘境积分 my
m.iGuildBattleScore = 0;

-- 公会总贡献 and 排名
m.iGuildTotalScore = 0;
m.iGuildTotalRank = 0;


-- 公会转盘红点
m.bRouletteDot = false;

-- 公会战报
m.iGuildZBDot = false;

-- 女神
m.iNvId = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildInfo 

-- 魂石
function LNetGetGuildInfoOK:lGetSoulStone()
    return self.iSoulStone;
end
-- 魂石
-- 正值增加，负值减少
function LNetGetGuildInfoOK:lSetSoulStone(num)
    self.iSoulStone = self.iSoulStone + num
end

-- 公会荣誉
function LNetGetGuildInfoOK:lGetGuildProsperous()
    return self.iGuildProsperous;
end

-- 获取工会等级
function LNetGetGuildInfoOK:lGetGuildLevel()
    return self.iGuildLevel;
end

-- 公会荣誉
-- 正值增加，负值减少
function LNetGetGuildInfoOK:lSetGuildProsperous(num)
    self.iGuildProsperous = self.iGuildProsperous + num;
    local exp = 0;
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level ==(self.iGuildLevel - 1)) then
            exp = v.need_exp;
        elseif (v.level ==(self.iGuildLevel)) then
            if (self.iGuildProsperous >=(v.need_exp - exp)) then
                self.iGuildProsperous = self.iGuildProsperous -(v.need_exp - exp);
                self.iGuildLevel = self.iGuildLevel + 1;
            end
            break;
        end
    end
end


-- 我的荣誉 
function LNetGetGuildInfoOK:lGetMyPrestige()
    return self.iMyPrestige;
end

-- 我的荣誉
-- 正值增加，负值减少
function LNetGetGuildInfoOK:lSetMyPrestige(num)
    self.iMyPrestige = self.iMyPrestige + num;
end

-- 可领取的奖品
function LNetGetGuildInfoOK:lSetAtivityReward(num)
    self.sAtivityReward = num;
    self:lCountGuildRouleDot();
end

function LNetGetGuildInfoOK:lGetAtivityReward()
    return self.sAtivityReward;
end

-- 抽奖活跃度
function LNetGetGuildInfoOK:lSetGuildAtivity(num)

    if num < self.sGuildAtivity then
        -- 如果小于当前值不设置
        return;
    end
    self.sGuildAtivity = num;
    self:lCountGuildRouleDot();
end

function LNetGetGuildInfoOK:lUpdateGuildAtivity(num)
    -- g_lglobal.pMyGuildInfo: = g_lglobal.pMyGuildInfo:.sGuildAtivity + num;
    g_lglobal.pMyGuildInfo:lSetGuildAtivity(g_lglobal.pMyGuildInfo:lGetGuildAtivity() + num);
end

function LNetGetGuildInfoOK:lGetGuildAtivity()
    return self.sGuildAtivity;
end

-- 我的职务id
function LNetGetGuildInfoOK:lSetMyRoleId(num)
    self.iMyRoleId = num;
end

function LNetGetGuildInfoOK:lGetMyRoleId()
    return self.iMyRoleId;
end

-- 奖励红点
function LNetGetGuildInfoOK:lSetGuildWarRewardRedDot(var)
    self.bGuildWarRewardRedDot = var;
end

-- 设置战报点
function LNetGetGuildInfoOK:lSetGuildZBRedDot(var)
    self.iGuildZBDot = var;
end

function LNetGetGuildInfoOK:lSetNvId(var)
    self.iNvId = var;
end

function LNetGetGuildInfoOK:lGetGuildWarRewardRedDot()
    return self.bGuildWarRewardRedDot;
end

function LNetGetGuildInfoOK:lGuildExp(exp, level)
    local e = 0;
    level = level - 1;
    if (level < 0) then level = 0; end
    for k, v in pairs(g_lglobal.tGuildBaseInfo) do
        if (v.level == level) then
            e = v.need_exp;
            break;
        end
    end
    self.iGuildProsperous = exp - e;
end

function LNetGetGuildInfoOK:lGetBuyGveTime()
    return self.iBuyGveTime;
end

function LNetGetGuildInfoOK:lSetBuyGveTime(time)
    self.iBuyGveTime = time;
end

function LNetGetGuildInfoOK:lGetGuildBattleScore()
    return self.iGuildBattleScore
end

function LNetGetGuildInfoOK:lSetGuildBattleScore(score)
    self.iGuildBattleScore = score;
end

-- 接受协议处理
function LNetGetGuildInfoOK:lOnRecvBuf(buf)
    self.iGuildId = readInt(buf);
    self.iGuildLevel = readByte(buf);
    self.iGuildRank = readInt(buf);
    self.iGuildProsperous = readInt(buf);
    self.iGuidPresonNum = readByte(buf);
    self.sGuildName = readString(buf);
    self.sChairmanName = readString(buf);
    self.sNotice = readString(buf);
    self.iMyRoleId = readByte(buf);
    self.iMyPrestige = readInt(buf);
    self.ChairmanId = readInt(buf);
    if (g_lglobal:getAccount():getPlayer():getPlayerId() == self.ChairmanId) then
        self.bIsOwner = true;
    end
    self.sAtivityReward = readShort(buf);
    self.iSoulStone = readInt(buf);
    self.sGuildAtivity = readShort(buf);

    self.iGuildTotalProsperous = self.iGuildProsperous;
    self:lGuildExp(self.iGuildProsperous, self.iGuildLevel);

    self.bGuildWarCurLevel = readByte(buf);
    self.bGuildWardApplyLevel = readByte(buf);

    if self.bGuildWardApplyLevel <= 0 then
        -- 添加公会报名监听
        g_lglobal:addStartGuildMatch();
    end

    self.bGuildWarRewardRedDot = readBool(buf);
    self.iBuyGveTime = readByte(buf);
    self.iGuildBattleScore = readShort(buf);

    self:lCountGuildRouleDot();
end

-- 发送协议处理
function LNetGetGuildInfoOK:lOnSendBuf(buf)
end


function LNetGetGuildInfoOK:lCountGuildRouleDot()
    local p = self.sGuildAtivity;

    self.bRouletteDot = false;

    if self.iMyRoleId == 1 or self.iMyRoleId == 2 then
        if bit.band(self.sAtivityReward, 2) == 0 then
            self.bRouletteDot = true;
            return;
        end
    end

    for i = 1, 4 do
        local var = 25 * i;
        local n = math.pow(2, i + 1);
        if p >= var then
            if bit.band(self.sAtivityReward, n) == 0 then
                self.bRouletteDot = true;
                return;
            end
        else
            break;
        end
    end

end
-- endregion
