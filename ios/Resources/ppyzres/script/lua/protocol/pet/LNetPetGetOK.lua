-- region LNetPetGetOK.lua
-- Author : Administrator
-- Date   : 2014/12/11
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetPetGetOK = class("LNetPetGetOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPetGetOK);


local m = LNetPetGetOK;

m.iPetId = 0;
m.iPetShopItemId = 0;
m.level = 0;
m.lock = false;
m.exp = 0;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_PET;
m.iSubType = PET_GetPetOk;

-- 接受协议处理
function LNetPetGetOK:lOnRecvBuf(buf)
    self.iPetId = readInt(buf);
    self.iPetShopItemId = readInt(buf);
    self.level = readByte(buf);
    self.lock = readBool(buf);
    self.exp = readInt(buf);
end

-- 发送协议处理
function LNetPetGetOK:lOnSendBuf(buf)

end

-- endregion
