--region NewFile_1.lua
--Author : Administrator
--Date   : 2014/12/11
--此文件由[BabeLua]插件自动生成
--创建一个网络协议类
LNetGetMyRankInfo = class("LNetGetMyRankInfo", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetMyRankInfo);


local m = LNetGetMyRankInfo;

--定义变量
m.bIsAllRank = false;

--定义主协议和子协议
m.iMainType = MAIN_QUALIFYING;
m.iSubType = QUALIFYING_MyRankInfo;



--接受协议处理
function LNetGetMyRankInfo:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetGetMyRankInfo:lOnSendBuf(buf)
    writeBool(buf, self.bIsAllRank);
end



--endregion
