-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2016/7/14
-- 此文件由[BabeLua]插件自动生成



-- endregion
-- region LNetCheckPlayerPretend.lua
-- Author : wm
-- Date   : 2014/12/23
--

LNetCheckPlayerPretend = class("LNetCheckPlayerPretend", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetCheckPlayerPretend)


local m = LNetCheckPlayerPretend 

-- 定义变量
m.totalNum = 0; -- 总数量
m.totalZh = 0; -- 战魂等级
m.totalZZ = 0; -- 资质
m.totalLevel = 0; -- 等级
m.totalStars = 0; -- 星级
-- 定义主协议和子协议
m.iMainType = CMD_MAIN_PLAYER
m.iSubType = PLAYER_CheckPlayerPretend 

-- 接受协议处理
function LNetCheckPlayerPretend:lOnRecvBuf(buf)

end

-- 发送协议处理
function LNetCheckPlayerPretend:lOnSendBuf(buf)
    writeShort(buf, self.totalNum)
    writeShort(buf, self.totalZh)
    writeShort(buf, self.totalZZ)
    writeShort(buf, self.totalLevel)
    writeShort(buf, self.totalStars)
end

-- endregion
