-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/29
-- 此文件由[BabeLua]插件自动生成
lNetPlayerCheckPlayerItem = class("lNetPlayerCheckPlayerItem", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetPlayerCheckPlayerItem)


local m = lNetPlayerCheckPlayerItem;

m.iSumLastNum = 0;
m.iSumTypeNum = 0;
m.iSumStarLevNum = 0;
m.iSumProficiency = 0;
m.iSumAtk = 0;
m.iSumDef = 0;
m.iSumHp = 0;
m.iSumCrit = 0;
m.iSumCritRate = 0;

-- 定义变量

-- 定义主协议和子协议
m.iMainType = MAIN_PLAYER
m.iSubType = PLAYER_CheckPlayerItem

-- 接受协议处理
function lNetPlayerCheckPlayerItem:lOnRecvBuf(buf)
end

-- 发送协议处理
function lNetPlayerCheckPlayerItem:lOnSendBuf(buf)
    writeByte(buf, self.iSumTypeNum);
    writeInt(buf, self.iSumLastNum);
    writeInt(buf, self.iSumStarLevNum);
    writeInt(buf, self.iSumProficiency);
    writeInt(buf, self.iSumAtk);
    writeInt(buf, self.iSumDef);
    writeInt(buf, self.iSumHp);
    writeInt(buf, self.iSumCrit);
    writeInt(buf, self.iSumCritRate);
end


-- endregion
