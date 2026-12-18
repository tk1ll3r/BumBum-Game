--region LTypeDefine.lua
--Author : wm
--Date   : 2015/4/7
 local constant  = {
    DEBUG                     = false,
    ISRESETBTN                = false,
    AUTO_JOIN_MAP_ID          = 0,
    MSG_ZERO                  = 0 ,
    MSG_CHANGEPLAYERATTR      = 1 ,--玩家信息改变：hp, atk,defend, crit,critRate
    MSG_UPDATEBAGCACHE        = 2 ,--更新背包缓存数据
    MSG_NOGOLD                = 3 ,--金币不足
    MSG_GETMYDRESSOK          = 4 ,--获取时装成功
    MSG_CURRENCYCHANGE        = 5 ,--货币的值发生改变（金币,钻石,体力,时装碎片,荣誉币）
    MSG_SHOWNEWTEACH          = 6 ,--显示新手教学
    MSG_PLAYERATTACK          = 7 ,--主角攻击
    MSG_CREATENEXTHERONPC     = 8 ,--主场景创建下一个HERO NPC
    MSG_FRIENDSCENECLOSE      = 9 ,--好友面板关闭消息（叠加层时关闭时父容器有可能需要干点事情）
    MSG_FRIENDLIST            = 10,--好友信息列表
    MSG_REMOVEFRIEND          = 11,--lua个人信息面板删除好友
    MSG_ADDFRIEND             = 12,--lua个人信息面板添加好友
    MSG_BUYDRESSOK            = 13,--lua外装购买成功
    MSG_RESETEXERCDOK         = 14,--重置试练CD时间
    MSG_PLAYERUPGRADECLOSE    = 15,--LUA玩家升级界面关闭时派发的事件
    MSG_CHOOSEDRESSCLOSE      = 16,--LUA选择时装手动关闭时派发的事件
    MSG_COMPOSITEOK           = 17,-- 镶嵌 "合" OK
    MSG_TAKSUPDATE            = 18,--任务更新
    MSG_INTOCHEGOLD           = 19,--进入货币变化的地方 -- 更新技能
    MSG_INTOBATTLE            = 20,--选外装进入游戏
    MSG_GETROLELIST           = 21,--获取角色列表
    MSG_RESETLOGIN            = 22,--重新登入
    MSG_TFSKILLINIT           = 23,--天赋技能初始化回调
    MSG_ADOPTEVEN             = 24,--领养初始化调用
    MSG_GETPETTASKLIST        = 25,--获取宠物派遣列表
    MSG_RECCLOSE              = 26,--推荐关闭回调
    MSG_PVEMAPGETREWARD       = 27,--pve地图星奖励回调
    MSG_LOGOOK                = 28,-- 次登入确定
    MSG_DRAWOK                = 29,--领奖成功后
    MSG_REFCDUI               = 30,--刷新次登入ui
    MSG_STOPPARTTITLESTOP     = 31,--停止组队提示
    MSG_PKBOSSCHOOSEGEM       = 32,--召唤BOSS选中召唤石s
    MSG_HERODRESSUPGRADE      = 33,--英雄时装升级成功
    MSG_MERGEOK               = 34,--合成成功（lua派发）
    MSG_DRESSEQUIPUPGRADEOK   = 35,--时装装备升级成功
    MSG_SHOWPOPO              = 36,--显示聊天泡泡
    MSG_REFLASHISLANDICON     = 37,--刷新主场景头像
    MSG_TEACHNEXT             = 38,--新手引导下一步
    MSG_RESETEXERCDOVER       = 39,--试练CD倒计时结束
    MSG_ALLBAGDATA            = 40,--获取所有背包数据
    MSG_CALLBACKSHOW          = 41,--回调弹出框
    MSG_REFLASHISLANDVIPICON  = 42,--刷新主场景vip图标
    MSG_GUILDTEAMCHANGE       = 43,--公会调整战队
    MSG_ACRIVITYK             = 44,--活动月卡刷新
    MSG_AXRIVITYREF           = 45,--活动的一些刷新
    MSG_UPDATEFRIEND          = 46,--刷新好友
    MSG_GAMEBRRAKLINE         = 47,--游戏短线
    MSG_REMOVEGUILDAPPLY      = 48,--删除公会申请 
    MSG_UPDATERANKLISTOK      = 49,--更新天梯排行榜列表结束
    MSG_GETPETDATA            = 50, --获取宠物的数据
    MSG_UPDATEZLRANKLISTOK    = 51,--更新战力排行榜列表结束
    MSG_UPDATECFRANKLISTOK    = 52,--更新财富排行榜列表结束
    MSG_DISABLEDGOODS         = 53,--禁用GOODS的touch事件
    MSG_ENABLEGOODS           = 54,--启用GOODS的touch事件
    MSG_NOTIFY_CONFIRM        = 55,--提示框确认
    MSG_HERODRESSSKIN         = 56,--英雄更换皮肤
    MSG_ZHANHUN_INFO_TEACH    = 57,--查看战魂详细新手教学
    MSG_DOWNLOAD_RES          = 58,--下载资源
    MSG_DOWNLOAD_UPDATENOTIFY = 59,--下载资源消息更新
    MSG_DOWNLOAD_UPDATEFORCE  = 60,--强制更新
    MSG_PVP_GAMEFRONTLAYER    = 61,--PVP GameFrontLayer事件
    MSG_PVPLADDER_REFFLE      = 62,--天梯抽奖
    MSG_HUD                   = 63,--DNDHud事件
    MSG_TAPJOY                = 64,--tapjoy事件
    MSG_TAPJOY_DAT            = 65,--tapjoy每天事件
    MSG_DOWNLOAD_LAN          = 66,--下载资源
	MSG_DOWNLOAD_LAN_UPDATENOTIFY = 67,
	MSG_DOWNLOAD_LAN_UPDATEFORCE  = 68,
    MSG_NEXT_ROUND            = 69,--下一回合
    MSG_ISLAN_CLEAE_LISTFRAME = 70, --在主场景清空队列框
    MSG_ROULETTE_BTN          = 71, -- 抽奖按钮回调

    -- 如果是事件是lua与c++ 无关就用下面的吧


    -- 从1200开始在lua中使用  C++禁用
    MSG_REFVIPBOX               = 1200,--跟新vip宝箱
    MSG_RRFVIPBOXDAY            = 1201,--单独刷新每日宝箱
    MSG_RRFYIYUAN               = 1202,--刷新一元商店
    MSG_CONSOLE                 = 1203,--控制台消息
    MSG_REFKINGPVPREDDOT        = 1204,--刷新王者天梯的红点
    MSG_ZHDOWN                  = 1205,--战魂下拉
    MSG_REFCHRI_RECHARGE        = 1206,--刷新圣诞充值
    MSG_REFSELECTSERVE          = 1208,-- 刷新选择服务器
    MSG_REFCONTINUERECH         = 1209,-- 刷新连续充值
    MSG_REFGOULIDMAPINFO        = 1210,-- 刷新公会地图
    MSG_GUILDWARCHANGEHERO      = 1211,-- 切换守护英雄
    MSG_REFGOULIDJFAWARD        = 1212,-- 刷新红点
    MSG_REFSDCZ                 = 1213,-- 刷新圣诞充值
    MSG_GARRISON_GET_REWARD     = 1214,-- 助手领取奖励
    MSG_UPDATA_TEAMS            = 1215,-- 更新了主队
    MSG_UPDATA_PRICE            = 1216,-- 更新价格
    MSG_UPDATA_HERO_RE          = 1217,-- 更连续充值今天充值
    MSG_CLOSE_LAYOUT            = 1218,-- 删除当前场景的层
    MSG_SELECT_HERO             = 1219,-- pvp 选英雄
    
    -- sdk
    MSG_SDK_SHOWLOGIN           = -1201,-- 这个是 sdk调用的  其他地方直接是用
    MSG_SDK_ACCOUNRBOUND        = -1202,-- 这个是 sdk调用的  其他地方直接是用
    MSG_SDK_KSLOGIN             = -1203,-- 快速登入
    MSG_SDK_FBLOGIN             = -1204,-- facebook登入
    MSG_SDK_GCLOGIN             = -1205,-- game cente登入
    MSG_SDK_FBBOUND             = -1206,-- facebook绑定
    MSG_SDK_GCBOUND             = -1207,-- game cente绑定
    MSG_SDK_SHOWIC              = -1208,-- 显示loding 
    MSG_SDK_HIDEIC              = -1209,-- 隐藏loding
    MSG_SDK_REMOVELOGIN         = -1210,-- 去掉登入界面
    MSG_SDK_SHOWTL              = -1211,-- 显示提示 快速的提示
    MSG_SDK_HIDETl              = -1212,-- 隐藏提示 
    MSG_SDK_JYLOGIN             = -1213,-- Jollity登入
    MSG_SDK_VNLOFIN             = -1214,-- Jollity登入

    ITEM_TYPE_HEAD            = 1 ,
    ITEM_TYPE_BODY            = 2 ,
    ITEM_TYPE_WEAPON          = 3 ,
    ITEM_TYPE_RING1           = 4 ,
    ITEM_TYPE_RING2           = 5 ,
    ITEM_TYPE_NECKLACE        = 6 ,
    ITEM_TYPE_MEDAL           = 7 ,
    ITEM_TYPE_WING            = 8 ,
    ITEM_TYPE_ATTRIBUTE_STONE = 9 ,
    ITEM_TYPE_SKILL_STONE     = 10,
    ITEM_TYPE_TOOLS           = 11,
    ITEM_TYPE_FACE            = 12,
    ITEM_TYPE_FRAGMENT        = 13, --碎片
    ITEM_TYPE_ADVANCED_ITEM   = 14, --升阶道具
    ITEM_TYPE_ENERGY_ITEM     = 15, --能量石头
    ITEM_TYPE_GOLD_OR_DIAMOND = 16, --金币砖石
    ITEM_TYPE_PET             = 17,
    ITEM_TYPE_PRETEND         = 18, --时装
    ITEM_TYPE_SUMMONGEM       = 19, --召唤石
    ITEM_TYPE_GODDESS         = 38, --女神
    ITEM_ID_GUILD_MONEY       = 29002, --公会币
    ITEM_ID_GOLD              = 26, --金币
    ITEM_ID_DIAMOND           = 27, --钻石
    ITEM_ID_EXP               = 28, --经验
    ITEM_ID_CRY               = 35, --水晶
    ITEM_TYPE_BATTLESPIRITS   = 33, --战魂
    ITEM_TYPE_APTITUDE        = 36, --资质
    ITEM_TYPE_SKIN            = 40, --皮肤
    ITEM_ID_COIN              = 920,--荣誉币ID
    ITEM_ID_JZ                = 20000, --天赋卷轴
    ITEM_ID_ZH                = 20001, --好友召唤石
    ITEM_ID_SSJF              = 20002, --赛事积分物品
    ITEM_ID_NS_STONE          = 29000, --女神魂石
    ITEM_ID_NS_LOVE           = 29001, --女神爱心
    ITEM_ID_GULID             = 29002, --公会币
    ITEM_ID_GUILD_CJ          = 29003, --公会抽奖卷
    ITEM_ID_GUILD_BOOM        = 29004, --贡献度（繁荣度）
    ITEM_ID_KINGPVP_JP	      = 20019, --奖牌（天梯奖牌）
    ITEM_ID_WINPOINT          = 20071, --天梯赛胜点（积分）
    ITEM_ID_WCXUANZHANG       = 20338, --无差异勋章


    ITME_ID_MT                = 20058, --魔铁
    ITME_ID_HS                = 20059, --海石
    ITME_ID_ZS                = 20060, --金砂
    ITME_ID_LJ                = 20061, --龙晶
    ITME_ID_LL                = 20062, --龙鳞

    GUILD_ROOM_ID             = 13, --公会房间ID
    COPY_ROOM_ID              = 15, --副本ID

    ITEM_KEY_DOWNLOAD         = "get_download", --下载资源包奖励key

    COLOR_WHITE               = ccc3(255,255,255), --白
    COLOR_GREEN               = ccc3(49,190,1)   , --绿
    COLOR_BLUE                = ccc3(23,146,226) , --蓝
    COLOR_VIOLET              = ccc3(189,89,225) , --紫
    COLOR_GOLD                = ccc3(255,126,0)  , --金
    COLOR_RED                 = ccc3(255,51,0)   , --红
    COLOR_YELLOW              = ccc3(240, 242, 0), --黄

    DIFFICULTYNORMAL          = 1, --pve普通
    DIFFICULTYHARD            = 2, --pve精英
    
    PVP_M_GUILD               = 6, --工会竞技场模式
    PVP_M_KING                = 7, --天梯竞技场模式
    PVP_M_GUILD_PT            = 13, --工会训练场模式

    PVP_MODE_TYPE_INDIS       = 5, -- 无差异
    PVP_MODE_TYPE_KILLER      = 4, -- 多人pvp
    PVP_MODE_TYPE_KILLER_TZ   = 3, -- pvp挑战

    --公会权限
    GUILDUPDATE               = 2,      --公会升级
    GUILDtRANSFER             = 4,      --公会转让
    WELFAREMANAGE             = 8,      --福利管理
    POSTPROMOTION             = 16,     --任免职位 
    BUILDINGUPDATE            = 32,    --建筑升级
    NOTICEMANAGE              = 64,     --公告管理
    EXPELLEDMEMBERS           = 128,    --开除会员
    ACCEPTMEMBER              = 256,    --接受会员
    INVITEMEMBER              = 512,    --邀请会员

    --S facebook分享
    FB_MAINTYPE_CGH           = 2,  --创建公会分享
    FB_MAINTYPE_AGH           = 3,  --加入公会分享
    FB_MAINTYPE_HERO          = 9,  --获得英雄外装分享
    FB_MAINTYPE_DJ            = 13, --等级升级分享
    FB_MAINTYPE_CW            = 14, --领养新宠物分享
    FB_MAINTYPE_ZJ            = 15, --战阶提升分享

    FB_VAL_HEROSHARE         = "heroShare",
    FB_VAL_ALWAYSHARE        = "alwaysShare",
    FB_VAL_DAYSHARE          = "dayShare",

    FB_SHARE_TYPE_0          = 0,   --分享类型0：只分享一次
    FB_SHARE_TYPE_1          = 1,   --分享类型1：每次调用都分享
    FB_SHARE_TYPE_3          = 3,   --分享类型3：当targetValue改变时进行分享
    FB_SHARE_TYPE_6          = 6,   --分享类型6：一天只限分享一次
    FB_SHARE_TYPE_7          = 7,   --分享类型7：没有包含targetValue时分享（例如领养宠物时，只分享之前没领养过的宠物）
    --E facebook分享

    NOT_IMPL                  = -444444444,
 }

 return constant; 
--endregion 
