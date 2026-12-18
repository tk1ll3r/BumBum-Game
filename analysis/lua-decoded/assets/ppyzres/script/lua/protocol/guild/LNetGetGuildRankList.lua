-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildRankList = class("LNetGetGuildRankList", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildRankList)


local m = LNetGetGuildRankList

-- 定义变量
m.bSendPageNo = 1;


-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING
m.iSubType = QUALIFYING_GetGuildRankList 

-- 接受协议处理
function LNetGetGuildRankList:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetGetGuildRankList:lOnSendBuf(buf)
    writeByte(buf, self.bSendPageNo);
end




-- endregion
