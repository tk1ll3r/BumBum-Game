--region LNetRoulettHeroChipOk.lua
--Author : Administrator
--Date   : 2014/12/3
--此文件由[BabeLua]插件自动生成

--创建一个网络协议类
LNetRoulettHeroChipOk = class("LNetRoulettHeroChipOk", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetRoulettHeroChipOk);


local m = LNetRoulettHeroChipOk;

--定义变量
m.tPretendItemId={};
m.tPretendLeftTime={};
m.tPretendAddItem={};
m.tPretendDays = {};
m.tPretendStar = {};
m.tPretendZz = {}; --资质
m.tPretendWater = {}; --圣水



--定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER;
m.iSubType = PLAYER_GetRoulettHeroChipOk;

--接受协议处理
function LNetRoulettHeroChipOk:lOnRecvBuf(buf) 
    self.tPretendItemId = readShorts(buf);
    self.tPretendLeftTime = readInts(buf);
    self.tPretendAddItem = readShorts(buf);
    self.tPretendDays = readBytes(buf);
    self.tPretendStar = readBytes(buf);
    self.tPretendZz = readBytes(buf);
    self.tPretendWater = readShorts(buf);
end

--发送协议处理
function LNetRoulettHeroChipOk:lOnSendBuf(buf)

end



--endregion
