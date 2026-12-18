--region LNetDrawGetLogListOk.lua
--Author : Administrator
--Date   : 2014/12/3
--此文件由[BabeLua]插件自动生成

--创建一个网络协议类
LNetDrawGetLogListOk = class("LNetDrawGetLogListOk", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetDrawGetLogListOk);


local m = LNetDrawGetLogListOk;

--定义变量
m.tItemsId={};
m.tItemsNum={};
m.tPlayerName={};


--定义主协议和子协议
m.iMainType = MAIN_DRAW;
m.iSubType = DRAW_GetLogDrawListOK;

--接受协议处理
function LNetDrawGetLogListOk:lOnRecvBuf(buf) 
    self.tItemsId = readShorts(buf);
    self.tItemsNum = readShorts(buf);
    self.tPlayerName = readStrings(buf);
end

--发送协议处理
function LNetDrawGetLogListOk:lOnSendBuf(buf)

end

--endregion
