-- region LNetDrawGetItemList.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetDrawGetItemList = class("LNetDrawGetItemList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetDrawGetItemList);


local m = LNetDrawGetItemList;

-- 定义变量
m.iType = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_DRAW;
m.iSubType = DRAW_GetItemList;

-- 接受协议处理
function LNetDrawGetItemList:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetDrawGetItemList:lOnSendBuf(buf)
    writeByte(buf, self.iType);
end

-- endregion
