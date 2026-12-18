-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成

LNetPlayerGetSkillListOK = class("LNetPlayerGetSkillListOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerGetSkillListOK);


local m = LNetPlayerGetSkillListOK;

-- 定义变量
m.tId = {};
m.tGiftId = {};

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_GetSkillListOk;

-- 接受协议处理
function LNetPlayerGetSkillListOK:lOnRecvBuf(buf)
    self.tId = readShorts(buf);
    self.tGiftId = readShorts(buf);
end

-- 发送协议处理
function LNetPlayerGetSkillListOK:lOnSendBuf(buf)
    -- writeByte(buf, self.iId);
end


-- endregion
