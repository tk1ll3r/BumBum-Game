-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetPetPlayd = class("LNetPetPlayd", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetPetPlayd);


local m = LNetPetPlayd;

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_PET;
m.iSubType = PET_Played;

m.iPetId = 0;
-- 0:出战 1:休息 2:上锁 3:解锁
m.iActionType = 0;
m.iSlotIndex = 0;

table.insert(LProtocol, LNetPetPlayd)

-- 接受协议处理
function LNetPetPlayd:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetPetPlayd:lOnSendBuf(buf)
    writeInt(buf, self.iPetId);
    writeByte(buf, self.iActionType);
    writeByte(buf, self.iSlotIndex);
end


-- endregion
