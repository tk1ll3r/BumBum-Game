-- region NewFile_2.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 LNetUpdateSkill
LNetUpdateSkill = class("LNetUpdateSkill", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetUpdateSkill);


local m = LNetUpdateSkill;

-- 定义变量

m.iSkillId = { };  -- 当前id
m.iToSkillId = { }; -- 升级后的id

-- 定义主协议和子协议
m.iMainType = MAIN_STRENGTHEN;
m.iSubType = STRENGTHEN_UpdateSkill;

-- 接受协议处理
function LNetUpdateSkill:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetUpdateSkill:lOnSendBuf(buf)
    writeShorts(buf, self.iSkillId);
    writeShorts(buf, self.iToSkillId);
end



-- endregion
