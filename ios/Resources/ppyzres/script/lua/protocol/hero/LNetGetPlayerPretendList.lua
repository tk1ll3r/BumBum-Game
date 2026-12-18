-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/11
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetGetPlayerPretendList = class("LNetGetPlayerPretendList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetPlayerPretendList);


local m = LNetGetPlayerPretendList;

-- 定义变量
m.isCheck = false;
m.iTotalStra = 0;
m.iTotalLevel = 0;
m.iTotalTools = 0; -- 道具

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER;
m.iSubType = PLAYER_GetPlayerPretendList;

-- 接受协议处理
function LNetGetPlayerPretendList:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetGetPlayerPretendList:lOnSendBuf(buf)
    writeBool(buf, self.bType);
    writeShort(buf, self.iTotalStra);
    writeShort(buf, self.iTotalLevel);
    writeShort(buf, self.iTotalTools);
end



-- endregion
