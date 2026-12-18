-- region LNetDressUpdate.lua
-- Author : wm
-- Date   : 2014/12/23
--

LNetDressUpdate = class("LNetDressUpdate", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetDressUpdate)


local m = LNetDressUpdate 

-- 定义变量


m.iItemId = 0
-- 材料id
m.tMaterialId = { };
-- 类型
m.iType = 0;


-- 定义主协议和子协议
m.iMainType = MAIN_STAR
m.iSubType = STAR_UpgradePretend 

-- 接受协议处理
function LNetDressUpdate:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetDressUpdate:lOnSendBuf(buf)
    writeInt(buf, self.iItemId)
    writeInts(buf, self.tMaterialId)
    writeByte(buf, self.iType)
end

-- endregion
