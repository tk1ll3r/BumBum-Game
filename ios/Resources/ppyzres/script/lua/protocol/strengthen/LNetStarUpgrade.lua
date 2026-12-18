--region LNetStarUpgrade.lua
--Author : czd
--Date   : 2015/7/7
--此文件由[BabeLua]插件自动生成

LNetStarUpgrade = class("LNetStarUpgrade", function()
    return AbstractData:create() 
end) 
--把协议加入消息队列里面
table.insert(LProtocol, LNetStarUpgrade) 


local m = LNetStarUpgrade 

--定义变量
m.iUpgradeId = 0;
m.tAddItem = {};
m.bUpgradeType  = 0; --0强化 1进阶


--定义主协议和子协议
m.iMainType = MAIN_STAR 
m.iSubType = STAR_Upgrade 


--接受协议处理
function LNetStarUpgrade:lOnRecvBuf(buf) 

end

--发送协议处理
function LNetStarUpgrade:lOnSendBuf(buf)
    writeInt(buf, self.iUpgradeId)
    writeInts( buf, self.tAddItem )
    writeByte( buf, self.bUpgradeType )
end

--endregion