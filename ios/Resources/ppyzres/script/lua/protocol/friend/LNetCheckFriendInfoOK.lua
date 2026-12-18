-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetCheckFriendInfoOK = class("LNetCheckFriendInfoOK", function()
    return AbstractData:create()
end ) 
-- 把协议加入消息队列里面
table.insert(LProtocol, LNetCheckFriendInfoOK)


local m = LNetCheckFriendInfoOK  

-- 定义变量
m.iPlayerId      = 0;    --玩家id
m.sPlayerName    = "";   --玩家名称
m.bLevel         = 0;    --玩家等级
m.iCurrentExp    = 0;    --玩家当前经验
m.iNeedExp       = 0;    --玩家升级经验
m.bVipLev        = 0;    --vip等级
m.iPlayerAttack  = 0;    --攻击力
m.iHp            = 0;    --生命值
m.iDefend        = 0;    --防御值
m.bHasBeenFriend = 0;    --是否是好友
m.bIsOnline      = 0;    --是否在线
m.iCrit          = 0;    --暴击
m.iCritRate      = 0;    --幸运值
m.iFighting      = 0;    --战斗力
m.bRole          = 0;    --角色
m.iPvpRankNum    = 0;    --pvp排行
m.bPvpLevel      = 0;    --排行段位
m.iRank          = 0;    --总排名

-- 定义主协议和子协议
m.iMainType = MAIN_FRIEND
m.iSubType = FRIEND_CheckFriendInfoOk 

-- 接受协议处理
function LNetCheckFriendInfoOK:lOnRecvBuf(buf)

	self.iPlayerId      = readInt(buf);   
	self.sPlayerName    = readString(buf);
	self.bLevel         = readByte(buf);  
	self.iCurrentExp    = readInt(buf);   
	self.iNeedExp       = readInt(buf);   
	self.bVipLev        = readByte(buf);  
	self.iPlayerAttack  = readInt(buf);   
	self.iHp            = readInt(buf);   
	self.iDefend        = readInt(buf);   
	self.bHasBeenFriend = readBool(buf);  
	self.bIsOnline      = readBool(buf);  
	self.iCrit          = readInt(buf);   
	self.iCritRate      = readInt(buf);   
	self.iFighting      = readInt(buf);   
	self.bRole          = readByte(buf);  
	self.iPvpRankNum    = readInt(buf);   
	self.bPvpLevel      = readByte(buf);
    self.iRank          = readInt(buf);
end

-- 发送协议处理
function LNetCheckFriendInfoOK:lOnSendBuf(buf)
end


-- endregion
