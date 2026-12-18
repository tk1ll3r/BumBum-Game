-- region LNetStarUpgradeOk.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetStarUpgradeOk = class("LNetStarUpgradeOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetStarUpgradeOk);


local m = LNetStarUpgradeOk;

-- 定义变量
m.iUpgradeId = 0;
m.iLevel = 0;
m.iExp = 0;
m.bUpgradeType = 0;
m.iSkillId = {};


-- 定义主协议和子协议
m.iMainType = MAIN_STAR;
m.iSubType = STAR_UpgradeResult;

-- 接受协议处理
function LNetStarUpgradeOk:lOnRecvBuf(buf)

    self.iUpgradeId = readInt(buf);
    self.iLevel = readInt(buf);
    self.iExp = readInt(buf);
    self.bUpgradeType = readByte(buf);
    self.iSkillId = readInt(buf);

end

-- 发送协议处理
function LNetStarUpgradeOk:lOnSendBuf(buf)

end



-- endregion
