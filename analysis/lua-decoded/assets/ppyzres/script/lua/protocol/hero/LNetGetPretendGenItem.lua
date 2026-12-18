-- 创建一个网络协议类，用来发送领取外装生产的技能道具的协议
LNetGetPretendGenItem = class("LNetGetPretendGenItem", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetPretendGenItem);


local m = LNetGetPretendGenItem;

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER;
m.iSubType = PLAYER_GetPretendGenItem;
--物品的全局唯一ID
m.iDressUniqId = 0;

-- 接受协议处理
function LNetGetPretendGenItem:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetPretendGenItem:lOnSendBuf(buf)
    writeInt(buf, self.iDressUniqId);--发送int型的数据(iDressUniqId为int型数据
end