--region lNetCancelApply.lua
--Author : mw
--Date   : 2015/8/7
--取消申请

lNetCancelApply = class("lNetCancelApply", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetCancelApply);


local m = lNetCancelApply;
m.iSeGuildId = 0;

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD;
m.iSubType = GUILD_CancelApply;

-- 接受协议处理
function lNetCancelApply:lOnRecvBuf(buf)
end

-- 发送协议处理
function lNetCancelApply:lOnSendBuf(buf)
    writeInt( buf , self.iSeGuildId )
end

--endregion
