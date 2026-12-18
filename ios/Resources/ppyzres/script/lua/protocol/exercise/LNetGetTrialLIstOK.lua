-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成 
LNetGetTrialLIstOK = class("LNetGetTrialLIstOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetTrialLIstOK)


local m = LNetGetTrialLIstOK  

-- 定义变量
m.sMapId = { };
m.bLeftTime = { };
m.sGoodsId = { };
m.bIsOpen = { };
m.iCDTime = { };

-- 定义主协议和子协议
m.iMainType = MAIN_TRIAL
m.iSubType = TRIAL_GetTrialListOk 

-- 接受协议处理
function LNetGetTrialLIstOK:lOnRecvBuf(buf)
    self.sMapId = readShorts(buf);
    self.bLeftTime = readBytes(buf);
    self.sGoodsId = readShorts(buf);
    self.bIsOpen = readBools(buf);
    self.iCDTime = readShorts(buf);
end

-- 发送协议处理
function LNetGetTrialLIstOK:lOnSendBuf(buf)
end




-- endregion
