--region LNetGetOnlinePlayer.lua
-- Author : lzy
-- Date   : 2015/8/11
--此文件由[BabeLua]插件自动生成

LNetGetOnlinePlayer = class("LNetGetOnlinePlayer", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetOnlinePlayer) 


local m = LNetGetOnlinePlayer 
m.iPageNumber = 1;
m.iType = 0;

--定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER 
m.iSubType = PLAYER_GetOnlinePlayer 

--接受协议处理
function LNetGetOnlinePlayer:lOnRecvBuf(buf) 
    
end

--发送协议处理
function LNetGetOnlinePlayer:lOnSendBuf(buf)
    writeInt( buf, self.iPageNumber);
    writeInt( buf, self.iType);
end

--endregion
