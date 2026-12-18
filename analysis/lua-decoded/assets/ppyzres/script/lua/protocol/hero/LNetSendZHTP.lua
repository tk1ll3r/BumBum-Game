-- 创建一个网络协议类，用来发送领取外装生产的技能道具的协议
LNetSendZHTP = class("LNetSendZHTP", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetSendZHTP);


local m = LNetSendZHTP;

-- 定义主协议和子协议
m.iMainType = MAIN_STAR;
m.iSubType = STAR_UpgradePretendZH;


m.iUuId = 0;
m.tAddItemIds = { };
m.iType = 0;

-- 接受协议处理
function LNetSendZHTP:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetSendZHTP:lOnSendBuf(buf)
    writeInt(buf, self.iUuId);
    writeInts(buf, self.tAddItemIds);
    writeByte(buf, self.iType);
end