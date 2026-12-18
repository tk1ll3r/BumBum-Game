-- region NewFile_1.lua
-- Author : Administrator
-- Date   : 2015/5/19
-- 此文件由[BabeLua]插件自动生成
LSysLuaMessge = class('LSysLuaMessge', function() return { }; end);

m = LSysLuaMessge;
m.tMessage = { };
m.uuid = 0;

function LSysLuaMessge:publish(everTage)

    local len = #self.tMessage;

    for k, v in pairs(self.tMessage) do
        if (v.eventTag == everTage) then
            v.callFunc();
            break;
        end
    end

end


function LSysLuaMessge:subscribe(eventTag, callFunc)
    local msg = { };
    msg.eventTag = eventTag;
    msg.callFunc = callFunc;
    msg.uuid = self:getUuid();
    table.insert(self.tMessage, msg);
    return msg.uuid;
end

function LSysLuaMessge:getUuid()
    self.uuid = self.uuid + 1;
    return self.uuid;
end

function LSysLuaMessge:unsubscribe(uuid)
    local index = nil;
    for k, v in pairs(self.tMessage) do
        if (v.uuid == uuid) then
            index = k;
            break;
        end
    end

    if (index ~= nil) then
        table.remove(self.tMessage, index);
    end
end

-- endregion
