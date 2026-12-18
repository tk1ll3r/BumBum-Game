--region LNetDrawBagItem.lua
--Author : sheng
--Date   : 2015/8/26
--背包开启宝箱协议

LNetDrawBagItem = class("LNetDrawBagItem", function()
    return AbstractData:create()
end)

-- 把协议加入消息队列里面
table.insert(LProtocol, LNetDrawBagItem)

local m = LNetDrawBagItem

-- 定义变量

m.iItemId = 0;
m.tItemIds = { };
m.tItemCounts = { };

-- 定义主协议和子协议
m.iMainType = MAIN_DRAW
m.iSubType = DRAW_DrawBagItem 

-- 接受协议处理
function LNetDrawBagItem:lOnRecvBuf(buf)
    self.tItemIds = readShorts(buf);
    self.tItemCounts = readInts(buf);
end

-- 发送协议处理
function LNetDrawBagItem:lOnSendBuf(buf)
    writeInt(buf, self.iItemId);
end

--endregion
