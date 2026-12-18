-- region LNetPetDetermineCultureOk.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetPetDetermineCultureOk = class("LNetPetDetermineCultureOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPetDetermineCultureOk);


local m = LNetPetDetermineCultureOk;

-- 定义变量
m.iPetUniqId = 0;
m.iPetShopId = 0;
m.bPetLevel = 0;
m.bIsLock = true;
m.bIsFighting = true;
m.iExp = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_PET;
m.iSubType = PET_DetermineCultureOk;

-- 接受协议处理
function LNetPetDetermineCultureOk:lOnRecvBuf(buf)

    self.iPetUniqId = readInt(buf);
    self.iPetShopId = readInt(buf);
    self.bPetLevel = readByte(buf);
    self.bIsLock = readBool(buf);
    self.bIsFighting = readBool(buf);
    self.iExp = readInt(buf);

end

-- 发送协议处理
function LNetPetDetermineCultureOk:lOnSendBuf(buf)

end



-- endregion
