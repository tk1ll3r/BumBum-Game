-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/10
-- 此文件由[BabeLua]插件自动生成
-- 创建一个网络协议类
LNetGetPartBagData = class("LNetGetPartBagData", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetPartBagData);


local m = LNetGetPartBagData;


-- 定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER;
m.iSubType = PLAYER_GetNoPretendItemList;

-- 接受协议处理
function LNetGetPartBagData:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetPartBagData:lOnSendBuf(buf)

end
-- endregion
