-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetGetRechargeInfoOK = class("LNetGetRechargeInfoOK", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetGetRechargeInfoOK);


local m = LNetGetRechargeInfoOK;

-- 定义变量
m.iDiamond = 0;
m.tFristId = { };
m.tDrawId = { };
m.iAddRMB = 0;
m.isDraw = false;
m.iLastDay = 0;
m.isVipDraw = false;
m.isHaveRech = false;

m.frontVip = 0;
m.iRefTime = 0; -- 刷新时间

m.iDoubleTime = 0; -- 双倍活动时间

-- 定义主协议和子协议
m.iMainType = MAIN_PURCHASE;
m.iSubType = PURCHASE_GetVipInfoOk;

-- 接受协议处理
function LNetGetRechargeInfoOK:lOnRecvBuf(buf)
    self.iDiamond = readInt(buf);
    self.tFristId = readBytes(buf);
    self.tDrawId = readBytes(buf);
    self.iAddRMB = readInt(buf);
    self.isDraw = readBool(buf);
    self.iLastDay = readShort(buf);
    self.isVipDraw = readBool(buf);
    self.isHaveRech = readBool(buf);
    self.iDoubleTime = g_lglobal.iSysTime + readInt(buf);

    local pData = LLoginDispose.new();
    self.iRefTime = pData:lCountRefTimes();

    g_lglobal.iMyAddDiam = self.iAddRMB;
    self.frontVip = g_lglobal:getAccount():getPlayer():getVipLevel();

    local t = clone(self.tFristId)

    for k, v in pairs(t) do
        table.insert(self.tFristId, g_lglobal.lGetOtherRechId(v));
    end
end

-- 发送协议处理
function LNetGetRechargeInfoOK:lOnSendBuf(buf)

end



-- endregion
