--region LNetGotoBattle.lua
--Author : yf
--此文件由[BabeLua]插件自动生成

LNetGotoBattle = class("LNetGotoBattle", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetGotoBattle) 


local m = LNetGotoBattle 
--定义变量
m.mapId = 0


--定义主协议和子协议
m.iMainType = MAIN_BATTLE
m.iSubType = BATTLE_GotoBattle

--接受协议处理
function LNetGotoBattle:lOnRecvBuf(buf) 
    readInt(buf);
    readInt(buf);
    readInt(buf);
    readInt(buf);
    readBool(buf);
    readShorts(buf);
    readShorts(buf);
    readInts(buf);
    readShorts(buf);
    readBools(buf);
    self.mapId = readShort(buf);
end

--发送协议处理
function LNetGotoBattle:lOnSendBuf(buf)

end

--endregion
