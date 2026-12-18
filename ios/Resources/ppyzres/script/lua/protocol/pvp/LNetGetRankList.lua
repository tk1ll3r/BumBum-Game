-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetRankGetRanklist = class("LNetRankGetRanklist", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
-- table.insert(LProtocol, LNetRankGetRanklist);


local m = LNetRankGetRanklist;

-- 定义变量
m.iPageNo = 1;
m.bIsAllRank = false; --是否总排行榜

-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_EnterRoom;

-- 接受协议处理
function LNetRankGetRanklist:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetRankGetRanklist:lOnSendBuf(buf)
    writeInt(buf, self.iPageNo);
    writeBool(buf, self.bIsAllRank);
end


-- endregion
