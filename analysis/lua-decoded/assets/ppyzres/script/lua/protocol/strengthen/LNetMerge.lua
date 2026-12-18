-- region LNetMerge.lua
-- Author : wm
-- Date   : 2015/7/1
-- 此文件由[BabeLua]插件自动生成

LNetMerge = class("LNetMerge", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetMerge)


local m = LNetMerge 

-- 定义变量
m.iSourceUniqId = { }
m.iTargetId = { }
m.iInlayGoodsUniqId = 0 -- 用来指定镶嵌物品的UID
m.iMergeCount = 1 -- 合成数量
m.iGoodsId = { }; -- 金币和钻石
m.itype = 0;
-- 定义主协议和子协议
m.iMainType = MAIN_STRENGTHEN
m.iSubType = STRENGTHEN_Merge 

-- 接受协议处理
function LNetMerge:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetMerge:lOnSendBuf(buf)
    writeInts(buf, self.iSourceUniqId)
    writeShorts(buf, self.iTargetId)
    writeInt(buf, self.iInlayGoodsUniqId)
    writeShort(buf, self.iMergeCount)
    writeShorts(buf, self.iGoodsId);
    writeShort(buf, self.itype);
end

-- endregion