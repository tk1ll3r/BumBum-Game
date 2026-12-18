LNetArea = class("LNetArea", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetArea)


local m = LNetArea;

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_UpdatePlayerCountry 

m.sArea = ""

-- 接受协议处理
function LNetArea:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetArea:lOnSendBuf(buf)
    writeString(buf, self.sArea);
end