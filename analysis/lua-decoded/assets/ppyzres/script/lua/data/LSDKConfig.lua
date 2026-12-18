local tSDKConfig =
{
    SDK_MODE = "VN",
    SDK_SHOWUSECENTER = true,
    -- 1登入界面，非1表示没有登入界面
    SDK_REGION = 0,
    -- 是否内购
    SDK_IOS_BUY = 0,
    -- 下载资源包按钮：0，不显示；大于0显示，且大于或等于此数时，表示系统强制打开下载界面。
    SDK_SHOW_DOWNLOAD = 15,
    -- 切换语言版本功能：true开启，false隐藏；
    SDK_CHANGE_LANGUAGE = false,
    -- 战斗操作模式：1，拖动操作；2，按钮操作；
    SDK_CONTROL_MODEL = 1,
    -- 是否显示自定义充值
    SDK_SHOW_CURRENCY = 0,
    -- 是否显示 小苹果
    SDK_SHOW_XAPPLE = 0,
    -- 时候显示跨服PVP
    SDK_SHOWSPANPVP = true,
    -- 过滤显示Loading图
    SDK_LOADING_NOTSHOWHERO = { },
    -- 是否显示旗帜
    IS_SHOW_FLAG = false,
    -- 默认的语言
    LAN_DEFAULT = 'EN',
    -- 语言表
    LAN_TAB = { 'TW', 'EN' },
    -- 是否是一次双倍
    SDK_IS_ONE_DOUBLE = false,
    -- 配置更新奖励
    SDK_DOWNLOAD_GOOS = { 27, 200 },
    -- 配置多人竞技的时间
    SDK_PVP_TIME = "00:00-24:00",
    -- pvp 1基本，2杀手榜+基本，3创建房间+基本 ，4全开
    SDK_PVP_OPEN_TYPE = 4,
}
return tSDKConfig