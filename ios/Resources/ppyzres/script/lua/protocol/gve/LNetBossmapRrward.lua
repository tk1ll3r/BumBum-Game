-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

---------- 副本退回房间 -------------

-- 创建一个网络协议类
LNetBossmapRrward = class("LNetBossmapRrward", function()
    return AbstractData:create()
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetBossmapRrward)


local m = LNetBossmapRrward;



-- 定义主协议和子协议
m.iMainType = MAIN_BOSSMAPBATTLE
m.iSubType = BOSSMAPBATTLE_Reward

-- 接受协议处理
function LNetBossmapRrward:lOnRecvBuf(buf)
end

-- 发送协议处理
function LNetBossmapRrward:lOnSendBuf(buf)

end



-- endregion
