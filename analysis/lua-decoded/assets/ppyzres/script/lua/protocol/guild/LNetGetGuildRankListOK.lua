-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/12
-- 此文件由[BabeLua]插件自动生成 SYSTEM_GetIslandStateOk
LNetGetGuildRankListOK = class("LNetGetGuildRankListOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetGuildRankListOK)


local m = LNetGetGuildRankListOK  

-- 定义变量
m.bRePageNo = 0;
m.sReTotalNum = 0;
m.tReRanking = 0;
m.tReGuildIds = 0;
m.tReGuildNames = 0;
m.tReGuildOwers = "";
m.tReGuildLevels = "";
m.tReGuildPrestiges = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_QUALIFYING
m.iSubType = QUALIFYING_MyRankInfoOk 

-- 接受协议处理
function LNetGetGuildRankListOK:lOnRecvBuf(buf)
    self.bRePageNo = readByte(buf);
    self.sReTotalNum = readShort(buf);
    self.tReRanking = readShorts(buf);
    self.tReGuildIds = readInts(buf);
    self.tReGuildNames = readStrings(buf);
    self.tReGuildOwers = readStrings(buf);
    self.tReGuildLevels = readBytes(buf);
    self.tReGuildPrestiges = readInts(buf);
end

-- 发送协议处理
function LNetGetGuildRankListOK:lOnSendBuf(buf)
end
-- endregion
