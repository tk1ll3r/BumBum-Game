-- region LNetPetGetPetListOk.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetPetGetPetListOk = class("LNetPetGetPetListOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPetGetPetListOk);


local m = LNetPetGetPetListOk;

-- 定义变量
m.tPetUniqId = {};
m.tPetShopId = {};
m.tPetLevel = {};
m.tIsLock = {};
--m.tIsFighting = {};
m.tExp = {};


-- 定义主协议和子协议
m.iMainType = MAIN_PET;
m.iSubType = PET_GetPetListOk;

-- 接受协议处理
function LNetPetGetPetListOk:lOnRecvBuf(buf)

    self.tPetUniqId = readInts(buf);
    self.tPetShopId = readInts(buf);
    self.tPetLevel = readBytes(buf);
    self.tIsLock = readBools(buf);
    --self.tIsFighting = readBools(buf);
    self.tExp = readInts(buf);

end

-- 发送协议处理
function LNetPetGetPetListOk:lOnSendBuf(buf)

end



-- endregion
