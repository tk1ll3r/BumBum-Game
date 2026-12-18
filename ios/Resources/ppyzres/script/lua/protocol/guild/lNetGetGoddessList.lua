--region lNetGetGoddessList.lua
--Author : mw
--Date   : 2015/8/14
--获取女神数据


lNetGetGoddessList = class("lNetGetGoddessList", function()
    return AbstractData:create()
end )
-- 把协议加入消息队列里面
table.insert(LProtocol, lNetGetGoddessList)

local m = lNetGetGoddessList

-- 定义变量
m.aReNsIds          = {}
m.aReShopItemIds    = {}
m.aReStars          = {}
m.aReLevels         = {}
m.aReExps           = {}
m.aReProgress       = {}
m.aRePlayerNum      = {} --祝福次数
m.aRePlayerProgress = {} 
m.aReTodayExps      = {} --今日祝福
m.aBlessyTimes            = {} --祝福次数

-- 定义主协议和子协议
m.iMainType = MAIN_GUILD
m.iSubType = GUILD_GetGuildNvShenList

--
m.iSeGuildId = 0

-- 接受协议处理
function lNetGetGoddessList:lOnRecvBuf(buf)
    self.aReNsIds           = readInts(buf)
    self.aReShopItemIds     = readShorts(buf)
    self.aReStars           = readBytes(buf)
    self.aReLevels          = readBytes(buf)
    self.aReExps            = readInts(buf)
    self.aReProgress        = readShorts(buf)
    self.aRePlayerNum       = readShorts(buf)
    self.aRePlayerProgress  = readShorts(buf)
    self.aReTodayExps       = readInts( buf )
    self.aBlessyTimes       = readStrings( buf )
    --祝福等级处理差异
    table.foreach( self.aReLevels,function(i, level) 
        if(level > 0) then
             --服务器星级（女神升级）
             self.aReLevels[i] = level 
             
             --服务器不能祝福到5级(最高级)需客户端计算
             if( self.aReLevels[i]  == g_lglobal.tConfig.GUILDGODDESSMAXLEVEL )  then
                local pGoddessInfo = g_lglobal:getOriginalGoodsById( self.aReShopItemIds[i] )
                if( pGoddessInfo ~= nil ) then
                    local dataA = g_lglobal:getEquipmentAttrInfo2(self.aReLevels[i] ,pGoddessInfo.type,pGoddessInfo.quality)
                    local dataB = g_lglobal:getEquipmentAttrInfo2(g_lglobal.tConfig.GUILDGODDESSMAXLEVEL ,pGoddessInfo.type,pGoddessInfo.quality)
                    if( dataA ~= nil and dataB ~= nil ) then
                        local needExp = dataB.need_exp - dataA.need_exp
                        --达到了升级需要的经验则增加等级
                        if( self.aReExps[i] >= needExp ) then
                            self.aReLevels[i] =  g_lglobal.tConfig.GUILDGODDESSMAXLEVEL
                            self.aReExps[i] = 0
                        end
                    end                    
                end
             end
        end
    end)
    for i = 1, table.length( self.aBlessyTimes ) do
        if(self.aBlessyTimes[i] == '' or self.aBlessyTimes[i] == nil) then
            self.aBlessyTimes[i] = {0,0,0}
        else
            self.aBlessyTimes[i] = string.split(self.aBlessyTimes[i] , ',' )
            for k = 1, table.length(self.aBlessyTimes[i]) do
                self.aBlessyTimes[i][k] = tonumber(self.aBlessyTimes[i][k])
            end
        end
    end
end

-- 发送协议处理
function lNetGetGoddessList:lOnSendBuf(buf)end

--endregion
