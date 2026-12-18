-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetBaseStateOK = class("LNetGetBaseStateOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetBaseStateOK)

local m = LNetGetBaseStateOK  

-- 定义变量
-- 存在附件的邮件数量
m.iMialNum = 0;
m.iBuyPowerTimes = 0;
m.arrMapId = { };        -- 关卡ID      （精英）
m.arrLeftTimes = { };    -- 剩余闯关次数（精英）
m.bHasAddFriendCount = 0;
m.bHasPretendTools = false;
m.iPetSentRefTime = 0;  -- 宠物派遣刷新时间
-- 红点提示用的
m.bPvpDraw = 0;
m.bRankDraw = 0;
m.iFreeRefTime = 0;
m.bExerciseTime = 0;
-- 点石成金 用力多少次
m.iWithGoldTimes = 0;
-- 购买pvp 用了多少次
m.iWithPvpTimes = 0;
-- 召唤时间
m.iCallTime = 0;
-- 秘境
m.isGve = false;
-- 活动
m.isHasActivity = false;
-- 星星数
m.iStarNum = 0;
-- 是否领奖
m.isDraw = false;


-- 定义主协议和子协议
m.iMainType = MAIN_BATTLEPVE
m.iSubType = BATTLEPVE_GetBuyPowerOk 

-- 接受协议处理
function LNetGetBaseStateOK:lOnRecvBuf(buf)
    self.iMialNum = readByte(buf);
    self.iBuyPowerTimes = readByte(buf);
    self.arrMapId = readShorts(buf);
    self.arrLeftTimes = readBytes(buf);
    self.bHasAddFriendCount = readByte(buf);
    self.bHasPretendTools = readBool(buf);
    self.iPetSentRefTime = readInt(buf);
    self.bPvpDraw = readByte(buf);
    self.bRankDraw = readByte(buf);
    self.iFreeRefTime = readInt(buf);
    self.bExerciseTime = readInt(buf);
    self.iWithGoldTimes = readShort(buf);
    self.iWithPvpTimes = readByte(buf);
    self.iCallTime = readInt(buf);
    self.isGve = readBool(buf);
    self.isHasActivity = readBool(buf);
    self.iStarNum = readByte(buf);
    self.isDraw = readBool(buf);
end

-- 发送协议处理
function LNetGetBaseStateOK:lOnSendBuf(buf)
end




-- endregion