-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/1/5
-- 此文件由[BabeLua]插件自动生成
LNetNewGetRoomList = class("LNetNewGetRoomList", function()
    return AbstractData:create();
end );
-- 把协议加入消息队列里面, 此协议用来模拟数据，不用添加监听
table.insert(LProtocol, LNetNewGetRoomList);


local m = LNetNewGetRoomList;

-- 定义变量

m.tRoomId = { }        -- 房间id
m.tModeId = { }        -- 模式id
m.tIsBatte = { }       -- 是否战斗
m.tRoomName = { }      -- 房间名字
m.tNumber = { }        -- 房间人数 
m.tPwd = { }           -- 密码
m.tMapId = { }
m.tDeleteRoomId = { }  -- 删除的房间
m.iMaxRoomId = 0       -- 最大房间
m.iType = 0            -- 类型
m.iModeId = 0          -- mode id

-- 定义主协议和子协议
m.iMainType = MAIN_ROOM;
m.iSubType = ROOM_GetNewRoomList;

-- 接受协议处理
function LNetNewGetRoomList:lOnRecvBuf(buf)
    self.tRoomName = readStrings(buf)
    self.tPwd = readStrings(buf)
    self.tRoomId = readInts(buf)
    self.tModeId = readShorts(buf)
    self.tIsBatte = readBytes(buf)
    self.tNumber = readBytes(buf)
    self.tMapId = readShorts(buf)
    self.tDeleteRoomId = readInts(buf)
end

-- 发送协议处理
function LNetNewGetRoomList:lOnSendBuf(buf)
    writeInts(buf, self.tRoomId);
    writeInt(buf, self.iMaxRoomId);
    writeShort(buf, self.iModeId)
end


-- endregion
