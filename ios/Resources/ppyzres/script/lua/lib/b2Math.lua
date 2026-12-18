--region b2Math.lua
--Author : sheng
--Date   : 2016/6/20
--此文件由[BabeLua]插件自动生成

do

local function b2Math_b2MulByTransform(t, v)
    local p, q = t.p, t.q
    local qC, qS = q.c, q.s
    local vX, vY = v.x, v.y
    local x = (qC * vX - qS * vY) + p.x
    local y = (qS * vX + qC * vY) + p.y

    return b2Vec2(x, y)
end

local function b2Math_b2Rot(a)
    local b2R = {}
    b2R['s'] = 0
    b2R['c'] = 0

    local setFunc = function(a)
        b2R['s'] = math.sin(a)
        b2R['c'] = math.cos(a)
    end
    b2R['Set'] = setFunc

    setFunc(a)
    return b2R
end

local function b2Math_b2Transform(p, a)
    local b2Tran = {}
    b2Tran['p'] = p
    b2Tran['q'] = nil

    local setFunc = function(p, a)
        local q = b2Math_b2Rot(a)
        b2Tran['p'] = p
        b2Tran['q'] = q
    end
    b2Tran['Set'] = setFunc

    setFunc(p, a)
    return b2Tran
end

b2Math = {
    b2Rot = b2Math_b2Rot,
    b2Transform = b2Math_b2Transform,
    b2MulByTransform = b2Math_b2MulByTransform,
}

end

--endregion
