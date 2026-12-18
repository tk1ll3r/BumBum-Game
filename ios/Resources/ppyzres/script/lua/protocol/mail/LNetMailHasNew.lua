-- region NewFile_1.lua
-- Author : sevenstarsok
-- Date   : 2014/11/30
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetMailHasNew = class("LNetMailHasNew", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetMailHasNew);


local m = LNetMailHasNew;
m.iMailAccessoryNum = 0;
m.iTemplate = 0;

-- 定义主协议和子协议
m.iMainType = CMD_MAIN_MAIL;
m.iSubType = CMD_MAIL_HasNewMail;

-- 接受协议处理
function LNetMailHasNew:lOnRecvBuf(buf)
    self.iMailAccessoryNum = readByte(buf);
    self.iTemplate = readByte(buf);
end

-- 发送协议处理
function LNetMailHasNew:lOnSendBuf(buf)
end

-- endregion