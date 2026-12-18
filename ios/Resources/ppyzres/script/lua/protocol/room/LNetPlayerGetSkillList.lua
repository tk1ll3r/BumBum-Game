--region NewFile_1.lua
--Author : Administrator
--Date   : 2014/12/12
--此文件由[BabeLua]插件自动生成

LNetPlayerGetSkillList = class("LNetPlayerGetSkillList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerGetSkillList);

local m=LNetPlayerGetSkillList;

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_GetSkillList;

-- 接受协议处理
function LNetPlayerGetSkillList:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetPlayerGetSkillList:lOnSendBuf(buf)
end




--endregion
