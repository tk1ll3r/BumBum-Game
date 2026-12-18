--region LNetDrawGetItemListOk.lua
--Author : Administrator
--Date   : 2014/12/3
--此文件由[BabeLua]插件自动生成

--创建一个网络协议类
LNetDrawGetItemListOk = class("LNetDrawGetItemListOk", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetDrawGetItemListOk);


local m = LNetDrawGetItemListOk;

--定义变量
m.tItemId={};
m.tItemNum={};
m.iLeftTime= 0;
m.bDrawType = 0;


--定义主协议和子协议
m.iMainType = MAIN_DRAW;
m.iSubType = DRAW_GetItemListOk;

--接受协议处理
function LNetDrawGetItemListOk:lOnRecvBuf(buf) 
    self.tItemId= readShorts(buf);
    self.tItemNum = readShorts(buf);
    self.iLeftTime = readInt(buf);
    self.bDrawType = readByte(buf);
end

--发送协议处理
function LNetDrawGetItemListOk:lOnSendBuf(buf)

end



--endregion
