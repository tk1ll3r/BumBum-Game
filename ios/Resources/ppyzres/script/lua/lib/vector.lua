--region NewFile_1.lua
--Author : sevenstarsok
--Date   : 2016/7/24
--此文件由[BabeLua]插件自动生成

LIntVector = class("LIntVector", function()
    return vector_int_:new_local();
end );
LIntVector._iInitTime = 0;

LByteVector = class("LByteVector", function()
    return vector_byte_:new_local();
end );
LByteVector._iInitTime = 0;

LLongVector = class("LLongVector", function()
    return vector_long_:new_local();
end );
LLongVector._iInitTime = 0;

LStringVector = class("LStringVector", function()
    return vector_string_:new_local();
end );
LStringVector._iInitTime = 0;

LShortVector = class("LShortVector", function()
    return vector_short_:new_local();
end );
LShortVector._iInitTime = 0;
LBoolVector = class("LBoolVector", function()
    return vector_bool_:new_local();
end );
LBoolVector._iInitTime = 0;

-- 2秒后会自动释放vector对象
function table:toInts(arrData)
    local pIntVector = LIntVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        pIntVector:push_back(v);
    end
    return pIntVector;
end
-- 2秒后会自动释放vector对象
function table:toBytes(arrData)
    local pIntVector = LByteVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        pIntVector:push_back(v);
    end
    return pIntVector;
end
-- 2秒后会自动释放vector对象
function table:toLongs(arrData)
    local pIntVector = LLongVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        pIntVector:push_back(v);
    end
    return pIntVector;
end
-- 2秒后会自动释放vector对象
function table:toStrings(arrData)
    local pIntVector = LStringVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        pIntVector:push_back(v);
    end
    return pIntVector;
end
-- 2秒后会自动释放vector对象
function table:toShorts(arrData)
    local pIntVector = LShortVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        pIntVector:push_back(v);
    end
    return pIntVector;
end
-- 2秒后会自动释放vector对象
function table:toShorts(arrData)
    local pIntVector = LShortVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        pIntVector:push_back(v);
    end
    return pIntVector;
end

function table:toBools(arrData)
    local pIntVector = LBoolVector.new();
    pIntVector._iInitTime = os.time();
    table.insert(LVectorList, pIntVector);
    for k, v in pairs(arrData) do
        if v == false or v == 0 then
            pIntVector:push_back(false);
        else
            pIntVector:push_back(true);
        end
    end
    return pIntVector;
end


--[[
local testV = table:toBytes({1,2,3});
testV = table:toBytes({1,2,3});
testV = table:toBytes({1,2,3});
testV = table:toBytes({1,2,3});
local testV = table:toInts({1,2,3});
local testV = table:toInts({1,2,3});
local testV = table:toInts({1,2,3});
local testV = table:toInts({1,2,3});
--]]

--endregion
