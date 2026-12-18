-- region LNetPetGetTaskListOk.lua
-- Author : Administrator
-- Date   : 2014/12/3
-- 此文件由[BabeLua]插件自动生成

-- 创建一个网络协议类
LNetPetGetTaskListOk = class("LNetPetGetTaskListOk", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetPetGetTaskListOk);


local m = LNetPetGetTaskListOk;

-- 定义变量
m.tTaskIds = {};	--任务id,读取奖励，任务标题用
m.tLeftTime = {};	--剩余时间，秒为单位
m.tPetTaskIds = {};	--宠物任务唯一id
m.tPetNums = {};	--宠物数量,如果宠物数量小于等0,那么任务还没有开始
m.tPetIds = {};		--派遣宠物id
m.bTotalTaskCount = 0;	--总任务数量
m.bFreetimes = 0;   -- 免费次数
m.tStatus = {};     --0 未开始 1 进行中 2 完成 5 cd中
m.tShopItemId = {}; --奖励id
m.tItemNum = {};    --奖励数量
m.tAddShopItemId = {}; -- 领奖额外物品
m.tAddItemNum = {}; --领奖额外物品数量


-- 定义主协议和子协议
m.iMainType = MAIN_PET;
m.iSubType = PET_GetTaskListOk;

-- 接受协议处理
function LNetPetGetTaskListOk:lOnRecvBuf(buf)

    self.tTaskIds = readShorts(buf);
    self.tLeftTime = readInts(buf);
    self.tPetTaskIds = readInts(buf);
    self.tPetNums = readBytes(buf);
    self.tPetIds = readInts(buf);
    self.bTotalTaskCount = readByte(buf);
    self.bFreetimes = readByte(buf);
    self.tStatus = readBytes(buf);
    self.tShopItemId = readShorts(buf);
    self.tItemNum = readInts(buf);
    self.tAddShopItemId = readShorts(buf);
    self.tAddItemNum = readInts(buf);

end

-- 发送协议处理
function LNetPetGetTaskListOk:lOnSendBuf(buf)

end



-- endregion
