-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/10
-- 此文件由[BabeLua]插件自动生成
-------------------------------------------------------这个事一个加物品的协议----------------------------------------------------
-- 创建一个网络协议类
LNetTest = class("LNetTest", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetTest)


local m = LNetTest 

-- 定义变量
m.iItemId = 0;
m.iItemNum = 0;
m.iLevel = 0;
m.iExp = 0;
m.iProgress = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_AddItemForTest 

-- 接受协议处理
function LNetTest:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetTest:lOnSendBuf(buf)
    writeInt(buf, self.iItemId);
    writeInt(buf, self.iItemNum);
    writeByte(buf, self.iLevel);
    writeInt(buf, self.iExp);
    writeByte(buf, self.iProgress);
end

-- endregion
