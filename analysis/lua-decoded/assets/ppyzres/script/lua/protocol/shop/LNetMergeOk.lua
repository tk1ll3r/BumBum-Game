-- region LNetMergeOk.lua
-- Author : mw
-- Date   : 2015/7/10
-- 合成成功
LNetMergeOk = class("LNetMergeOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetMergeOk);


local m = LNetMergeOk;

m.iSourceId = { };
m.iSourceNum = { };
m.iTargetUniqId = { };
m.iTargetId = { };
m.iTargetNum = { };

-- 定义主协议和子协议
m.iMainType = MAIN_STRENGTHEN;
m.iSubType = STRENGTHEN_MergeOk;

-- 接受协议处理
function LNetMergeOk:lOnRecvBuf(buf)
    self.iSourceId = readInts(buf);
    self.iSourceNum = readInts(buf);
    self.iTargetUniqId = readInts(buf);
    self.iTargetNum = readInts(buf);
    self.iTargetId = readInts(buf);
end

-- 发送协议处理
function LNetMergeOk:lOnSendBuf(buf)

end


-- endregion
