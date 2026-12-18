--region NewFile_2.lua
--Author : Administrator
--Date   : 2014/12/12
--此文件由[BabeLua]插件自动生成 LNetUpdateWeaponSkillOK
LNetUpdateWeaponSkillOK = class("LNetUpdateWeaponSkillOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetUpdateWeaponSkillOK);


local m = LNetUpdateWeaponSkillOK;

-- 定义变量
m.iFromId=0;
m.iToSkillId=0;

-- 定义主协议和子协议
m.iMainType = MAIN_STRENGTHEN;
m.iSubType = STRENGTHEN_UpdateWeaponSkillOk;

-- 接受协议处理
function LNetUpdateWeaponSkillOK:lOnRecvBuf(buf)
    self.iFromId = readShort(buf);
    self.iToSkillId = readShort(buf);
end

-- 发送协议处理
function LNetUpdateWeaponSkillOK:lOnSendBuf(buf)
    -- writeByte(buf, self.iId);
end



--endregion
