--region NewFile_1.lua
--Author : Administrator
--Date   : 2014/12/11
--此文件由[BabeLua]插件自动生成
--创建一个网络协议类
LNetMallListGet = class("LNetMallListGet", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetMallListGet);


local m = LNetMallListGet;

--定义变量
m.bType=0;
m.iPageNum = 0;

--定义主协议和子协议
m.iMainType = MAIN_TRATE;
m.iSubType = TRATE_GetShopList;

--接受协议处理
function LNetMallListGet:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetMallListGet:lOnSendBuf(buf)
    writeByte(buf, self.bType);
    writeByte(buf, self.iPageNum);
end



--endregion
