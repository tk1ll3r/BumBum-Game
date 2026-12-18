-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/20
-- 此文件由[BabeLua]插件自动生成
LNetChangeName = class("LNetChangeName", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetChangeName);


local m = LNetChangeName;
m.sName = '';

-- 定义变量


-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_UpdatePlayerName;

-- 接受协议处理
function LNetChangeName:lOnRecvBuf(buf)
    self.sName = readString(buf);
end

-- 发送协议处理
function LNetChangeName:lOnSendBuf(buf)
    writeString(buf, self.sName);
end




-- endregion
