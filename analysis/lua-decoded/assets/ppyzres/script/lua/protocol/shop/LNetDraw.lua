--region NewFile_1.lua
--Author : Administrator
--Date   : 2014/12/11
--此文件由[BabeLua]插件自动生成
--创建一个网络协议类
LNetDraw = class("LNetDraw", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetDraw);


local m = LNetDraw;

--定义变量
m.iType=0;

--定义主协议和子协议
m.iMainType = MAIN_DRAW;
m.iSubType = DRAW_Draw;

--接受协议处理
function LNetDraw:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetDraw:lOnSendBuf(buf)
    writeByte(buf, self.iType);
end



--endregion
