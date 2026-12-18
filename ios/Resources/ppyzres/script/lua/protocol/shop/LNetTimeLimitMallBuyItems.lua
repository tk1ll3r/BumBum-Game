-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetTimeLimitMallBuyItems = class("LNetTimeLimitMallBuyItems", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetTimeLimitMallBuyItems);


local m = LNetTimeLimitMallBuyItems;

-- 定义变量
m.iCount = 0;
m.iTemId = 0;
m.bShopType = 0;
m.sDiamond = 0;   -- 这个不用了
m.bTimes = 0;
m.iGouildLevel = 0;



-- 定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_BuyItems;

-- 接受协议处理
function LNetTimeLimitMallBuyItems:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetTimeLimitMallBuyItems:lOnSendBuf(buf)
    writeInt(buf, self.iCount);
    writeInt(buf, self.iTemId);
    writeByte(buf, self.bShopType);
    writeByte(buf, self.bTimes);
    writeByte(buf, self.iGouildLevel);
end
-- endregion
