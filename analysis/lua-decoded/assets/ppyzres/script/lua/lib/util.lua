-- region util.lua
-- Author : wm
-- Date   : 2015/6/30
-- 工具函数
local util = {
    --元素选择器
    getPanelByName = function( parentEl, name )
        return _._getWidget(parentEl,name,'Layout')
    end,

    getImageViewByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'ImageView')
    end,

    getLabelAtlasByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'LabelAtlas')
    end,

    getLabelByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'Label')
    end,

    getCCNodeByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'CCNode')
    end,

    getButtonByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'Button')
    end,

    getListViewByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'ListView')
    end,

    getLabelBMFontByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'LabelBMFont')
    end,

    getTextFieldByName = function( parentEl,name)
         return _._getWidget(parentEl,name,'TextField')
    end,

    getLoadingBarByName = function( parentEl,name)
        return _._getWidget(parentEl,name,'LoadingBar')
    end,

    getCheckBoxByName = function( parentEl,name)
        return _._getWidget(parentEl,name,'CheckBox')
    end,

    getPageViewByName = function( parentEl, name)
        return _._getWidget(parentEl,name,'PageView')
    end,

    removeFromParentAndCleanup = function(parentEl)
        clscast(parentEl, 'CCNode'):removeFromParentAndCleanup(true);
    end,

    convertToNodeSpace = function(parentEl, point)
        return clscast(parentEl, 'CCNode'):convertToNodeSpace(point);
    end,

    convertToWorldSpace = function(parentEl, point)
        return clscast(parentEl, 'CCNode'):convertToWorldSpace(point);
    end,

    convertToNodeSpaceAR = function(parentEl, point)
        return clscast(parentEl, 'CCNode'):convertToNodeSpaceAR(point);
    end,

    convertToWorldSpaceAR = function(parentEl, point)
        return clscast(parentEl, 'CCNode'):convertToWorldSpaceAR(point);
    end,

    getContentSize = function(parentEl)
        return clscast(parentEl, 'CCNode'):getContentSize();
    end,

    getEffectContentSize = function(el)
        local pNode = el:getCCBNodeObject()
        if nil == pNode then return _.getContentSize(el) end

        local iEffScale = _.getScale(el)
        local s = _.getContentSize(pNode)
        local iWidth, iHeight = s.width, s.height
        s.width = iWidth * iEffScale
        s.height = iHeight * iEffScale
        return s
    end,

    autoRemoveInAniCompleted = function(pEffect)
        local rmEffectCallBack = function()
            _.removeFromParentAndCleanup(pEffect)
        end
        pEffect:registerEndHandler(rmEffectCallBack);
    end,

    ccptostr = function(point)
        return point.x .. "," .. point.y;
    end,

    strtoccp = function(str)
        local tArr = string.split(str, ",");
        return ccp(tonumber(tArr[1]), tonumber(tArr[2]));
    end,

    strtob2v = function(str)
        local tArr = string.split(str, ",");
        return b2Vec2(tonumber(tArr[1]), tonumber(tArr[2]));
    end,

    ccptoxy = function(point)
        return point.x, point.y;
    end,

    strtocollisionstatus = function(str)
        local tArr = string.split(str, ",");
        local cs = {}
        cs.xPos = tonumber(tArr[1]);
        cs.yPos = tonumber(tArr[2]);
        cs.isNeedMove = tostring(tArr[3]) == "true";
        cs.isCollision = tostring(tArr[4]) == "true";
        return cs;
    end,

    setPosition = function(el, pos)
        return clscast(el, 'CCNode'):setPosition(pos);
    end,

    getPosition = function(el)
        return clscast(el, 'CCNode'):getPosition();
    end,

    getPosition2 = function(el)
        local x, y = clscast(el, 'CCNode'):getPosition();
        return ccp(x, y)
    end,

    setRotation = function(el, r)
        clscast(el, 'CCNode'):setRotation(r)
    end,

    _getWidget = function( parentEl, name, elType )
        assert( parentEl,'ERROR: _._getWidget(  parentEl, name, elType), arguments parentEl  not nil!!!')
        assert( name , 'ERROR: _._getWidget(  parentEl, name, elType), arguments name  not nil!!!')
        local el = UIHelper:seekWidgetByName(parentEl, name)
        if( pcall(clscast,el, elType)) then
            el = clscast(el, elType)
        else 
            el = nil
        end
        return el  
    end,

    getParent = function(el)
        return clscast(el, 'CCNode'):getParent()
    end,

    --[[元素操作]]
    --隐藏与显示
    setVisible = function( el, visible )    
        if ( visible ) then
            visible = true
        else 
            visible = false  
        end
        assert( el, 'ERROR: _.setVisible( el, visible), arguments el  not nil!!!')

        if( type(el)=="table" ) then
            table.foreach( el, function(i,elment)
                _.setVisible( elment, visible )
            end)
        else 
                clscast(el, 'CCNode'):setVisible(visible)
        end
    end,
    setVisible2 = function( el, visible )    
        if ( visible ) then
            visible = true
        else 
            visible = false  
        end
        assert( el, 'ERROR: _.setVisible2( el, visible), arguments el  not nil!!!')

        if( type(el) ~="table" ) then
            el = { el }
        end

        table.foreach( el, function(i,element)
            _.setVisible( element, visible )
            if( visible ) then
                _.setScale( element, 1)
            else
                _.setScale( element, 0)
            end
        end)

    end,

    --禁用与启用Touch
    setTouchEnabled = function( el, enabled, bright )    
        if ( enabled ) then
            enabled = true
        else 
            enabled = false  
        end

        if( bright == nil ) then
            bright = enabled
        end

        assert( el, 'ERROR: _.setTouchEnabled( el, enabled, bright ), arguments el  not nil!!!')
        if( type(el)=="table" ) then
            table.foreach( el, function(i,elment)
                _.setTouchEnabled( elment, enabled, bright )
            end)
        else 
            el:setTouchEnabled(enabled)
            el:setBright(bright)
        end
    end,

    setText = function( el, text )
        if( text == nil) then
            text = ''
        end

        assert( el, 'ERROR: _.setText( el, text ), arguments el  not nil!!!')
        el:setText( text )
    end,

    getText=function( el )
        if(nil ~=  el) then
            return el:getText()
        end
        return el
    end,

    setStringValue = function( el, text )
        if( text == nil) then
            text = ''
        end
        
        assert( el, 'ERROR: _.setStringValue( el, text ), arguments el  not nil!!!')
        el:setStringValue( text )
        
    end,

    getStringValue = function( el )        
        assert( el, 'ERROR: _.getStringValue( el, text ), arguments el  not nil!!!')
       return el:getStringValue()
        
    end,

    setTag = function( el, tag )
        if( type( tag ) ~= 'number' ) then 
            tag = 0
        end
        assert( el, 'ERROR: _.setTag( el, tag ), arguments el  not nil!!!')
        clscast(el,'CCNode'):setTag( tag )
    end,

    setColor = function( el, color )
        if( nil == color or type( color ) ~= 'userdata' ) then
            color = g_lglobal.tConstant.COLOR_WHITE
        end

        assert( el, 'ERROR: _.setColor( el, color ), arguments el  not nil!!!')
        el:setColor( color )
    end,

    setScale = function( el, scale )
        if( type( scale ) ~= 'number' ) then 
            scale = 1
        end

        assert( el, 'ERROR: _.setScale( el, scale ), arguments el  not nil!!!')
        clscast(el,'CCNode'):setScale(scale)
    end,

    getScale = function( el )
        assert( el, 'ERROR: _.getScale( el ), arguments el  not nil!!!')
        return clscast(el,'CCNode'):getScale()
    end,

    addNode = function( el, node, order )
        if( type( order ) ~= 'number' ) then 
            order = 1
        end
        assert( el, 'ERROR: _.addNode( el, node, order ), arguments el  not nil!!!')
        assert( el, 'ERROR: _.addNode( el, node, order ), arguments node  not nil!!!')
        el:addNode(clscast(node,'CCNode'), order)
    end,

    addChild = function( el, child, order )
        if( type( order ) ~= 'number' ) then 
            order = 0
        end
        assert( el, 'ERROR: _.addChild( el, child, order ), arguments el  not nil!!!')
        assert( child, 'ERROR: _.addChild( el, child, order ), arguments child  not nil!!!')
        clscast(el, 'CCNode'):addChild(clscast(child, 'CCNode'), order)
        
    end,

    removeAllNodes = function(el) 
        assert( el, 'ERROR: _.removeAllNodes( el ), arguments el  not nil!!!')
        clscast(el,'Widget'):removeAllNodes()
    end,

    bindEvent = function( el, fn )
        assert( el, 'ERROR: _.bindEvent( el, fn ), arguments el  not nil!!!')
        assert( el, 'ERROR: _.bindEvent( el, fn ), arguments fn  not nil!!!')
        el:setTouchEnabled(true)
        el:setBright(true)
        el:addTouchEventListener( fn )
    end,

    scheduleOnce=function(node, callback, delay)
        local arr = CCArray:create()
        local delay = CCDelayTime:create(delay)
        local callfunc = CCCallFunc:create(callback)
        arr:addObject(delay)
        arr:addObject(callfunc)
        local sequence = CCSequence:create(arr);
        clscast(node, "CCNode"):runAction(sequence)
    end,
    --设置透明度
    setOpacity = function( el, opacity)
        assert( el, 'ERROR: _.setOpacity( el,opacity ), arguments el  not nil!!!')
        if( opacity == nil )  then
            opacity = 0
        end

        if( type(el)=="table" ) then
            table.foreach( el, function(i,elment)
                _.setOpacity( elment, opacity )
            end)
        else 
            el:setOpacity(opacity)
        end
    end,
    --添加ccbi
    addCCbi = function( el, ccbiFileName )
        assert( el, 'ERROR: _.addCCbi( el,opacity ), arguments el  not nil!!!')
        assert( ccbiFileName, 'ERROR: _.addCCbi( el,opacity ), arguments ccbiFileName  not nil!!!')
        local effect = DNDUiHelper:createCCBEffect(ccbiFileName..'.ccbi')
        if(effect ~= nil ) then
            _.addNode( el,clscast(effect, 'CCNode') )
        end
    end,
    --table copy 
    copy = function(st)
        if( type(st) ~= 'table' ) then return st end
        local tab = {}
        for k, v in pairs(st) do
            if type(v) ~= "table" then
                tab[k] = v
            else
                tab[k] = _.copy(v)
            end
        end
        return tab
    end,
    -- 判断设置对换为空的标志，用于C++的DNDTypeInfo判断
    checkNull = function(obj)
        return nil == obj and -999999 or obj
    end,

    setSelectedState = function( el, state )
        assert( el, 'ERROR: _.setSelectedState( el,state ), arguments el  not nil!!!')
        if( nil == state ) then state = false end
        local fnt1 = _.getLabelBMFontByName( el, "fnt1")
        local fnt2 = _.getLabelBMFontByName( el, "fnt2")
        if( state ) then
            _.setVisible(fnt1, true)
            _.setVisible(fnt2, false)
        else 
            _.setVisible(fnt1, false)
            _.setVisible(fnt2, true)
        end
        el:setSelectedState( state )
    end, 

    -- 取整
    getIntPart = function(n)
        local rt = math.ceil(n) 
        if rt > 0 and rt ~= x then
            rt = rt - 1
        end
        return rt
    end,

    -- 判断两坐标点是否相等
    equalsPos = function(p1, p2)
        return (p1.x == p2.x and p1.y == p2.y)
    end,

    -- 角度转弧度 CC_DEGREES_TO_RADIANS
    degreesToRadians = function(degrees)
        return degrees * 0.01745329252 -- PI / 180
    end,

    -- 弧度转角度 CC_RADIANS_TO_DEGREES
    radiansToDegrees = function(radians)
        return radians * 57.29577951 -- PI * 180
    end,

    -- 获取两点间的距离
    getDistance = function(x1, y1, x2, y2)
        return math.sqrt(math.pow(x2 - x1, 2) + math.pow(y2 - y1, 2))
    end,

    getLength = function(pt)
        local x = pt.x
        local y = pt.y
        return math.sqrt(x * x + y * y)
    end,

    -- 实现b2Vec2.Normalize()
    b2Normalize = function(b2)
        local x = b2.x
        local y = b2.y
        local length = math.sqrt(x * x + y * y)
        local invLength = 1.0 / length
        b2.x = b2.x * invLength
        b2.y = b2.y * invLength
        return length, b2
    end,

    b2Sub = function(a, b)
        return b2Vec2(b.x - a.x, b.y - a.y)
    end,

    b2Dot = function(a, b)
        return a.x * b.x + a.y * b.y
    end,

    b2Cross = function(a, b)
        return a.x * b.y - a.y * b.x
    end,

    indexOf = function( t, v )
        if type(t) ~= 'table' then return nil end
        local len  = #t
        local index = -1
        for i = 1, len do
            if(t[i] == v) then
                index = i
                break
            end
        end
        return index
    end,
    mergeArray = function(dst,src)
        if type(dst) ~= "table" and  type(src) ~= 'table' then return dst end
        local len = #src
        for i=1,len do
            table.insert( dst, src[i])
        end

        return dst
    end,
    mergeTable = function(dst,src)
        if type(dst) ~= "table" and  type(src) ~= 'table' then return dst end
        for k,v in pairs(src) do
            dst[k] = v
        end

        return dst
    end,
    --数组升序（number类型）
    sortAsc = function( a,b )
        return a > b
    end,
    --数组升序（number类型）
    sortDesc = function( a,b )
        return a < b
    end,

    -- 按钮延迟
    delayBtn = function(pSend, sec)
        if nil == sec then sec = 1.5 end

        pSend:setTouchEnabled(false)
        pSend:setBright(false)
        local run = function()
            pSend:setTouchEnabled(true)
            pSend:setBright(true)
        end

        local pDelayTime = CCDelayTime:create(sec)
        local pCallFunc = CCCallFunc:create(run)
        local arr = CCArray:create()
        arr:addObject(pDelayTime)
        arr:addObject(pCallFunc)
        local pSequence = CCSequence:create(arr)
        clscast(pSend, 'CCNode'):runAction(pSequence)
    end,
}

return util
-- endregion

