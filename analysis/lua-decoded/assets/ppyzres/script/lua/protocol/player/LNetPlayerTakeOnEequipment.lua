-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/24
-- 此文件由[BabeLua]插件自动生成 

LNetPlayerTakeOnEequipment = class("LNetPlayerTakeOnEequipment", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPlayerTakeOnEequipment)


local m = LNetPlayerTakeOnEequipment 

-- 定义变量
m.iItemMainType = 0;
--唯一id
m.iItemId = 0;
m.shopItemId = 0;
m.bIsDress = true;
-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_TakeOnEquipment 

-- 接受协议处理
function LNetPlayerTakeOnEequipment:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetPlayerTakeOnEequipment:lOnSendBuf(buf)
    writeByte(buf, self.iItemMainType);
    writeInt(buf, self.iItemId);
    writeInt(buf, self.shopItemId);
    writeBool(buf, self.bIsDress);
end


-- endregion
