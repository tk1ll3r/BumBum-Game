function clone(object)
    local lookup_table = { }
    local function _copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = { }
        lookup_table[object] = new_table
        for key, value in pairs(object) do
            new_table[_copy(key)] = _copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return _copy(object)
end

function isnumber(num)
    local superType = type(super)
    if superType == 'number' then
        return true;
    end
    return false;
end

function tracebackex()
    local ret = ""
    local level = 2
    ret = ret .. "stack traceback:\n"
    while true do
        -- get stack info
        local info = debug.getinfo(level, "Sln")
        if not info then break end
        if info.what == "C" then
            -- C function
            ret = ret .. tostring(level) .. "\tC function\n"
        else
            -- Lua function
            ret = ret .. "\t[" .. info.source .. "]:" .. tostring(info.currentline) .. " in function `" ..(info.name or "") .. "`\n";
        end
        -- get local vars
        local i = 1
        while true do
            local name, value = debug.getlocal(level, i)
            if not name then break end
            ret = ret .. "\t\t" .. tostring(name) .. " =\t" .. tostringex(value, 3) .. "\n"
            i = i + 1

            if i > 50 then
                break;
            end
        end
        level = level + 1

        if level > 50 then
            break;
        end
    end
    return ret
end

function tostringex(v, len)
    if len == nil then len = 0 end
    local pre = string.rep('\t', len)
    local ret = ""
    if type(v) == "table" then
        if len > 2 then return "\t{ ... }" end
        local t = ""
        for k, v1 in pairs(v) do
            t = t .. "\n\t" .. pre .. tostring(k) .. ":"
            t = t .. tostringex(v1, len + 1)
        end
        if t == "" then
            ret = ret .. pre .. "{ }\t(" .. tostring(v) .. ")"
        else
            if len > 0 then
                ret = ret .. "\t(" .. tostring(v) .. ")\n"
            end
            ret = ret .. pre .. "{" .. t .. "\n" .. pre .. "}"
        end
    else
        ret = ret .. pre .. tostring(v) .. "\t(" .. type(v) .. ")"
    end
    return ret
end

-- Create an class.
function class(classname, super)
    local superType = type(super)
    local cls

    if superType ~= "function" and superType ~= "table" then
        superType = nil
        super = nil
    end

    if superType == "function" or(super and super.__ctype == 1) then
        -- inherited from native C++ Object
        cls = { }

        if superType == "table" then
            -- copy fields from super
            for k, v in pairs(super) do cls[k] = v end
            cls.__create = super.__create
            cls.super = super
        else
            cls.__create = super
        end

        cls.ctor = function() end
        cls.__cname = classname
        cls.__ctype = 1
        cls.__index = cls

        function cls.new(...)
            local instance = cls.__create(...)
            local newcls = clone(cls)
            -- copy fields from class to native object
            if cls.__super ~= nil and cls.__super.__super then
                for k, v in pairs(cls.__super.__super) do instance[k] = v end
            end

            if cls.__super ~= nil then
                for k, v in pairs(cls.__super) do instance[k] = v end
            end

            for k, v in pairs(newcls) do instance[k] = v end

            instance.class = cls
            instance:ctor(...)

            local __eventHandler = function(iEventType)
                if iEventType == kCCNodeOnEnter then
                    local super = instance.__super;
                    if super and nil ~= super.lOnEnter then
                        super.lOnEnter(instance);
                    end
                    if nil ~= instance.lOnEnter then
                        instance:lOnEnter();
                    end
                elseif iEventType == kCCNodeOnExit then
                    local super = instance.__super;
                    if super and nil ~= super.lOnExit then
                        super.lOnExit(instance);
                    end
                    if nil ~= instance.lOnExit then
                        instance:lOnExit();
                    end
                end
            end

            if nil ~= instance.registerScriptHandler then
                local pLNode = tolua.cast(instance, "CCNode");
                if nil ~= pLNode then
                    instance.__eventHandler = __eventHandler;
                    pLNode:registerScriptHandler(__eventHandler);
                end
            end

            return instance
        end

        function cls.extend(...)
            local instance = ...;
            -- copy fields from class to native object
            -- instance = setmetatable({}, getmetatable(instance));
            -- instance.__create = cls.__create;
            cls.__super = instance;
            return cls;
        end

        function cls.setsuper(...)
            local instance = ...;
            -- copy fields from class to native object
            local newcls = clone(cls)

            if cls.__super ~= nil and cls.__super.__super then
                for k, v in pairs(cls.__super.__super) do instance[k] = v end
            end

            if cls.__super ~= nil then
                for k, v in pairs(cls.__super) do instance[k] = v end
            end

            for k, v in pairs(newcls) do instance[k] = v end
            instance.class = cls
            instance:ctor(...)
            instance.__index = instance;

            if instance.__eventHandler == nil then
                local function lOnEventType(iEventType)
                    if iEventType == kCCNodeOnEnter and nil ~= instance.lOnEnter then
                        instance:lOnEnter();
                    elseif iEventType == kCCNodeOnExit and nil ~= instance.lOnExit then
                        instance:lOnExit();
                    end
                end

                if nil ~= instance.registerScriptHandler then
                    local pLNode = tolua.cast(instance, "CCNode");
                    if nil ~= pLNode then
                        pLNode:registerScriptHandler(lOnEventType);
                    end
                end
            end

            return instance
        end

    else
        -- inherited from Lua Object
        if super then
            cls = clone(super)
            cls.super = super
        else
            cls = { ctor = function() end }
        end

        cls.__cname = classname
        cls.__ctype = 2
        -- lua
        cls.__index = cls

        function cls.new(...)
            local instance = setmetatable( { }, cls)
            instance.class = cls
            instance:ctor(...)
            return instance
        end

        function cls.setsuper(...)
            local instance = ...;
            -- copy fields from class to native object
            for k, v in pairs(cls) do instance[k] = v end
            instance.class = cls
            instance:ctor(...)
            return instance
        end
    end

    return cls
end

function schedule(node, callback, delay)
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    local sequence = CCSequence:createWithTwoActions(delay, callfunc)
    local action = CCRepeatForever:create(sequence)
    node:runAction(action)
    return action
end

function performWithDelay(node, callback, delay)
    local delay = CCDelayTime:create(delay)
    local callfunc = CCCallFunc:create(callback)
    local sequence = CCSequence:createWithTwoActions(delay, callfunc)
    node:runAction(sequence)
    return sequence
end

--[[
--字符串分割
--@param {string} str 原始字符串
--@param {string} split_char 分割符
--@return {table}
--15.4.8
]]
if (not string.split) then
    string.split = function(str, split_char)
        if (str == nil) then return { } end;
        local sub_str_tab = { }
        assert(type(str) == "string")
        assert(type(split_char) == "string")
        while (true) do
            local pos = string.find(str, split_char)
            if (not pos) then
                sub_str_tab[#sub_str_tab + 1] = str
                break;
            end
            local sub_str = string.sub(str, 1, pos - 1)
            sub_str_tab[#sub_str_tab + 1] = sub_str
            str = string.sub(str, pos + 1, #str)
        end

        return sub_str_tab
    end
end

--[[
--删除字符串两端的空格
--@param {string} str 原始字符串
--@return {string}
--15.4.8
]]
if (not string.trim) then
    string.trim = function(str)
        assert(type(str) == "string")
        str = string.gsub(str, "^%s*(.-)%s*$", "%1")
        return str
    end
end

--[[
--获取table的长度
--@param {table}
--@return {int}
--15.4.8
]]
if (not table.length) then
    table.length = function(t)
        assert(type(t) == "table")
        local length = 0
        for k, v in pairs(t) do
            length = length + 1
        end

        return length
    end
end




