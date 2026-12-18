--region LNetGetMailOk.lua
--Author : sevenstarsok
--Date   : 2014/12/3

--创建一个网络协议类
LNetGetMailOk = class("LNetGetMailOk", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
--table.insert(LProtocol, LNetGetMailOk) 


local m = LNetGetMailOk 

--定义变量
m.mailIds = {} 
m.titles = {} 
m.content = {} 
m.sender = {} 
m.time = {} 
m.mailType = {} 
m.isRead = {} 
m.pageNum = {} 
m.pageTotal = {} 
m.itemId = {} 
m.itemNum = {} 
m.tplId = {} 
m.itemCount = {} 

--定义主协议和子协议
m.iMainType = CMD_MAIN_MAIL 
m.iSubType = CMD_MAIL_GETMAILOK 

--接受协议处理
function LNetGetMailOk:lOnRecvBuf(buf) 
    self.mailIds = readInts(buf)
    self.titles  = readStrings(buf)
    self.content = readStrings(buf)
    self.sender  = readStrings(buf)
    self.time    = readStrings(buf)
    self.mailType= readBytes(buf)
    self.isRead  = readBools(buf)
    self.pageNum = readByte(buf)
    self.pageTotal = readByte(buf)
    self.itemId   = readShorts(buf)
    self.itemNum  = readShorts(buf)
    self.tplId    = readShorts(buf)
    self.itemCount= readBytes(buf)
end

--发送协议处理
function LNetGetMailOk:lOnSendBuf(buf)
end

--endregion
