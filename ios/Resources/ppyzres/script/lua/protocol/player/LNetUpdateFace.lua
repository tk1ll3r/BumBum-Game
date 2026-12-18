--region LNetUpdateFace.lua
--Author : wm
--Date   : 2014/12/23
--

LNetUpdateFace = class("LNetUpdateFace", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetUpdateFace) 


local m = LNetUpdateFace 

--定义变量
m.iFaceId       = 0
--定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER 
m.iSubType = CMD_PLAYER_UpdateFace 

--接受协议处理
function LNetUpdateFace:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetUpdateFace:lOnSendBuf(buf)
    writeShort( buf, self.iFaceId )
end

--endregion
