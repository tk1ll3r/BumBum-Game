UI_PATH_HEAD = "ppyzres/"
COMMON_PATH = "ppyzres/ui/common"
DEF_EXPLODE_IMAGE_PATH = "ppyzres/battle/explode/"
DEF_BATTLE_MAP_PATH = "ppyzres/battle/map/"
UI_PATH_HERO = "ppyzres/ani/hero/"
UI_PATH_HUD = "ppyzres/hud/"
UI_PATH_CHARACTER = "ppyzres/ani/character/"
UI_PATH_EFFECT = "ppyzres/ani/effect/"
UI_PATH_PET = "ppyzres/ani/pet/"
UI_AVATAR_PATH = "ppyzres/avatar/"
UI_MAPICON_PATH = "ppyzres/cocoui/normal/ditu/small/"
UI_PATH_MAPICONNEW = "ppyzres/cocouinew/normal/ditu/small/"
UI_GOODS_PATH = "ppyzres/equipitems/"
UI_FRAME_PATH = "ppyzres/cocoui/frame/"
UI_BUTTON_PATH = "ppyzres/cocoui/btn/"
UI_NORMAL_PATH = "ppyzres/cocouinew/normal/"
UI_PATH_FLAG = "ppyzres/cocouinew/normal/flag/"
UI_BG_PATH = "ppyzres/cocouinew/bg/"
UI_COIN_PATH = "ppyzres/cocouinew/coin/"
UI_PATH_ICON = "ppyzres/icon/"
UI_PATH_MAP = "ppyzres/cocomap/"
UI_PATH_EQUIP = "ppyzres/equipitems/"
UI_PATH_COCOUI = "ppyzres/cocoui/"
UI_PATH_COCOUINEW = "ppyzres/cocouinew/"
UI_PATH_SCRIPT_LUA = "ppyzres/script/lua/"
DEF_SYSTEM_HUD_PATH = "ppyzres/hud/"
DEF_SOUND_PATH = "ppyzres/sound/"
DEF_SOUND_PATH_BATTLE = "ppyzres/sound/battle/"
DEF_SOUND_PATH_MONSTER = "ppyzres/sound/monster/"
DEF_SOUND_PATH_NORMAL = "ppyzres/sound/normal/"
DEF_SOUND_PATH_WEAPON = "ppyzres/sound/weapon/"
UI_AVATAR_DEFAULT = UI_AVATAR_PATH .. "0.jpg"

SYSSIGNTIME = "sysSingTime"
DEF_CCBI_DEFAULT_SEQ = 'a'
B_CCBI_B_SEQ = 'b'

DYMAMIC_CCBI_BOX_SEQ = 'a'
STATIC_CCBI_BOX_SEQ = 'b'
OPEN_PROCESS_CCBI_BOX_SEQ = 'c'
OPEN_CCBI_BOX_SEQ = 'd'

-- 战斗同步坐标等保留小数后5位
BATTLE_DECIMAL = 100000
BATTLE_DECIMAL_2 = 100

-- 怪攻击类型
DEF_GUAI_ATTACKTYPE_MELEE_RANGED = 0    -- 会近远攻的怪
DEF_GUAI_ATTACKTYPE_RANGED = 1    -- 只会远攻的怪
DEF_GUAI_ATTACKTYPE_MELEE = 2    -- 只会近攻的怪
DEF_GUAI_ATTACKTYPE_NOMOVE = 3
DEF_GUAI_ATTACKTYPE_HOOK = 4    -- 陷阱（火）
DEF_GUA_ATTACKTYPE_B_BOSS = 8    -- BOSS 怪

DEF_WB_TEAMATTACK_TYPE_NONE = 0    -- 不是群组移动
DEF_WB_TEAMATTACK_TYPE_MELEE = -1   -- 近攻的怪群组移动
DEF_WB_TEAMATTACK_TYPE_HOOK = -3   -- 陷阱

DEF_BATTLEMODE_NORMAL = 0
DEF_BATTLEMODE_BOSSMAP_1 = 1
DEF_BATTLEMODE_BOSSMAP_2 = 2
DEF_BATTLEMODE_QULIFYING = 4
DEF_BATTLE_NORMAL_MODE_ATHLETICS = 1
DEF_BATTLE_NORMAL_MODE_REBORN = 2
DEF_BATTLE_NORMAL_MODE_MIXUP = 3
-- 道具类型
DEF_TYPE_COIN = 1     -- 金币
DEF_TYPE_DIAMONDS = 2     -- 钻石
DEF_TYPE_POWER = 3     -- 能量
DEF_TYPE_TREATMENT = 4     -- 治疗
DEF_TYPE_ANGRY = 5     -- 怒气
DEF_TYPE_RANDOM = 6     -- 随机技能

DEF_MAPID_NOVICE = 30001   -- 新手地图ID
DEF_MAP_TYPE_NORMAL = 0   -- 普通地图
DEF_MAP_TYPE_BOSSMAP = 3   -- 副本地图
DEF_MAP_TYPE_PVE = 4   -- PVE地图
DEF_MAP_TYPE_CALLBOSS = 5   -- 召唤boss地图
DEF_MAP_TYPE_EXERCISE = 6   -- 试练地图
DEF_CHAPTER_TYPE_GUILPWAR = 10 -- 公会战地图
DEF_CHAPTER_TYPE_GUILDROB = 11 -- 公会战掠夺地图
DEF_CHAPTER_TYPE_CHRISTMAS = 12 -- 春节活动（圣诞活动）

DEF_MAP_TYPE_GOULIDBOSS = 103 -- 公会推图

-- 玩家AI状态定义
DEF_AI_NONE = 0     -- 重新随机AI状态
DEF_AI_MOVE_LEFT = 1     -- AI向左移动
DEF_AI_MOVE_RIGHT = 2     -- AI向右移动
DEF_AI_SKILL = 3     -- AI使用道具
DEF_AI_FLY = 4     -- AI飞行
DEF_AI_SHOOT = 5     -- AI普通攻击
DEF_AI_BIGSKILL = 6     -- AI使用大招
DEF_AI_WAIT = 7     -- AI等待

-- 碰撞步骤
STEP0 = 0
STEP1 = 9999
STEP2 = 99999
STEP3 = 999999
STEP4 = 9999999
STEP5 = 99999999

DEF_WB_CTRL_SELF = 0
DEF_WB_CTRL_OTHER = 1
DEF_WB_CTRL_AI = 2     -- AI
DEF_WB_CTRL_FOLLOW = 3     -- 跟随其他一起行动
DEF_WB_CTRL_ASSIST = 4     -- 助战
-- 技能槽数量
DEF_SKILL_LEN = 5
DEF_SKILL_TOTAL_LEN = 8
-- 随机道具技能槽数量
DEF_PROPS_LEN = 5
-- 角色类型
DEF_WB_PLAYER = 0
DEF_WB_GUAI = 1
DEF_WB_PET = 2
-- 角色性别            
DEF_MALE = 0    -- 男
DEF_FEMALE = 1    -- 女
-- 面对方向
DEF_FACE_LEFT = 0
DEF_FACE_RIGHT = 1
-- 大招类型
DEF_BIGSKILL_TYPE_0 = 0    -- 划屏
DEF_BIGSKILL_TYPE_1 = 1    -- 戳屏
-- 角色职业类型
DEF_JOB_1 = 1    -- 剑士
DEF_JOB_2 = 2    -- 枪手
DEF_JOB_4 = 4    -- 刺客
DEF_JOB_3 = 3    -- 法师
-- 英雄动作文件模块
DEF_HERO_MODE_A = 1     -- xx_A  自己展示动作
DEF_HERO_MODE_B = 2     -- xx_B  战斗动作
DEF_HERO_MODE_C = 3     -- xx_C  主场景动作
DEF_HERO_MODE_D = 4     -- xx_D  战斗动作 - 简化版
DEF_HERO_MODE_E = 5     -- xx_E  漂浮的动作 - 带了翅膀

-- 移动类型：按指定目标点移动
DEF_MOVE_TYPE_TARGET = -999

-- 角色层次
DEF_ZORDER_HOOK = 0
DEF_ZORDER_GUAI = 1
DEF_ZORDER_HERO = 2
DEF_ZORDER_PET = 2
DEF_ZORDER_BULLET = 3
DEF_ZORDER_BOX = 4
DEF_ZORDER_PROPS = 5
DEF_ZORDER_LABEL = 6
DEF_ZORDER_FONT = 7

-- 对象类型
DEF_OBJ_TYPE_MAN = 1
DEF_OBJ_TYPE_BULLET = 2
DEF_OBJ_TYPE_BULLETSMOOK = 3
DEF_OBJ_TYPE_GUAI = 4
DEF_OBJ_TYPE_PET_BULLET = 5
DEF_OBJ_TYPE_PET = 6
DEF_OBJ_TYPE_PROP = 7

-- 定义战斗道具槽index
DEF_VIP_PROP_INDEX = 2   -- VIP技能槽index
DEF_CLOTH_PROP_INDEX = 3   -- 外装技能槽index
DEF_PET_PROP_INDEX = 4   -- 宠物队长技能槽index

-- TAG定义
DEF_TAG_PROPS = 10  -- 定义技能道具槽的技能图标tag
DEF_TAG_PROPS_MASK = 11  -- 定义技能槽禁用遮罩tag
DEF_TAG_TR_EFFECT = 12  -- 定义技能槽队长技能可能时显示特效的tag
DEF_TAG_SKILL_TEACH = 13  -- 定义使用技能教程箭头tag
DEF_TAG_NOME_ITEM = 14  -- 定义技能槽空槽模板
DEF_TAG_ICON = 15  -- 定义头像图标tag

-- 战斗hudlayer层TAG定义
DEF_TAG_HUD_PAOPAO = 999     -- 定义聊天泡泡tag
DEF_TAG_HUD_CHAT = 1000    -- 定义聊天面板tag

-- 好友助战
DEF_TAG_ASSIST_ICON = 20  -- 好友助战头像tag
DEF_TAG_ASSIST_CD = 21  -- 好友助战CD tag
DEF_TAG_ASSIST_TEACH = 22  -- 好友助战箭头引导tag

-- 定义技能道具槽的技能为NULL
DEF_NULL_SKILL_ID = -9

-- 切换英雄模式中，角色死亡时机：死亡n个英雄（外装）
DEF_HERO_DEAD_1 = 1
DEF_HERO_DEAD_2 = 2
DEF_HERO_DEAD_3 = 3

-- 战斗操作模式
CONTROL_MODEL_DRAG = 1
CONTROL_MODEL_BTN = 2

-- 新手教学引导id
DEF_SKILLTEACH_GUIDE_MOVE = 1       -- 新手移动
DEF_SKILLTEACH_GUIDE_NEWSKILL = 2   -- 新技能提示
DEF_SKILLTEACH_GUIDE_FLY = 3        -- 飞跃历练
DEF_SKILLTEACH_GUIDE_USESKILL = 4   -- 引导使用两次技能
DEF_SKILLTEACH_GUIDE_TUOGUAN = 5    -- 托管引导
DEF_SKILLTEACH_GUIDE_USEPROP = 6    -- 引导使用道具
DEF_SKILLTEACH_GUIDE_CHANGEHERO = 7 -- 引导切换英雄

DEF_NEWTEACH_GUIDE_SHOOT = 1               -- 基本射击
DEF_NEWTEACH_GUIDE_SKILL = 2               -- 技能使用
DEF_NEWTEACH_GUIDE_ANGER = 3               -- 怒气使用
DEF_NEWTEACH_GUIDE_PVE_ADVENTURE = 4       -- 关卡冒险
DEF_NEWTEACH_GUIDE_PVE_MOVE = 5            -- 移动历练(1-1)

-- 本地用户数据前缀名称
PREFIX_SCENE_FRIEND_ASSIST = "SCENE_FRIEND_ASSIST"       -- 场景中，引导使用好友助战（0，未引导；1，已引导；）
PREFIX_BATTLE_ANGRY_TIMES = "BATTLE_ANGRY_TIMES"        -- 战斗中使用怒气次数
PREFIX_BATTLE_CLICKSKILL_TIMES = "BATTLE_CLICKSKILL_TIMES"   -- 战斗中没精力后点击技能次数
PREFIX_BATTLE_FRIEND_TIMES = "BATTLE_FRIEND_TIMES"       -- 战斗中使用好友助战次数
PREFIX_BATTLE_NEW_CLOTHSKILL = "BATTLE_NEW_CLOTHSKILL"     -- 战斗中引导新外装技能（0，未引导；1，已引导；）
PREFIX_BATTLE_CHANGE_CLOTH = "PREFIX_BATTLE_CHANGE_CLOTH"     -- 战斗中第一次切换英雄引导（0，未引导；1，已引导；）

-------------------- 怪物动作 STA --------------------
-- BOSS
DND_ANI_BOSS_FIRE_MONSTER = "C0_B001"     -- 新手关卡BOSS
DND_ANI_BOSS_B001a = "C1_B001"     -- 女妖
DND_ANI_BOSS_ICE_FIRE = "C2_B001"     -- 冰火人
DND_ANI_BOSS_LORDS = "C3_B001"     -- 领主
DND_ANI_BOSS_OCTOPUS = "C4_B001"     -- 章鱼
DND_ANI_BOSS_BONE_DRAGON = "C5_B001"     -- BOSS骨龙
DND_ANI_BOSS_DOCTOR = "C6_B001"     -- 博士
DND_ANI_BOSS_REVENGE_KING = "F1_B001"     -- BOSS复仇的帝王
DND_ANI_BOSS_TURNED_KING = "F1_B002"     -- BOSS变身的帝王
DND_ANI_BOSS_MECHANICAL_DRAGON = "F2_B001"     -- 机械龙
DND_ANI_B002b = "B002b"       -- 机械领主
DND_ANI_B002c = "B002c"       -- 十一章BOSS，同新手关BOSS
DND_ANI_B004b = "B004b"       -- 冰火人b
DND_ANI_B007b = "B007b"       -- 机械龙b
DND_ANI_B009a = "B009a"       -- 列车长
DND_ANI_B010a = "B010a"       -- 暴龙王
DND_ANI_B011a = "B011a"       -- 魔化女主角
DND_ANI_B011b = "B011b"       -- 冰妖王(冰女)
DND_ANI_B012a = "B012a"       -- 花妖
DND_ANI_B013a = "B013a"       -- 女主角a
DND_ANI_B013b = "B013b"       -- 女主角b
DND_ANI_B015 = "B015"         -- 鱼妖
DND_ANI_B016 = "B016"         -- 娜迦女王
DND_ANI_B016b = "B016b"       -- 娜迦女王
DND_ANI_B017 = "B017"         -- 圣诞老人
DND_ANI_B018 = "B018"         -- 圣诞老人
DND_ANI_B020 = "B020"         -- 鲨鱼怪
DND_ANI_B021 = "B021"         -- 蝎子王
DND_ANI_B022 = "B022"         -- 水晶龙
DND_ANI_B023 = "B023"         -- 红龙王
-- 普通怪
DND_ANI_ACTRESS = "nvzhu_npc"   -- 女主角
DND_ANI_C1_G001 = "C1_G001"     -- 刀哥布林
DND_ANI_C1_G002 = "C1_G002"     -- 火箭布林
DND_ANI_C1_G003 = "C1_G003"     -- 帝国拳手
DND_ANI_C1_G004 = "C1_G004"     -- 帝国枪手
DND_ANI_C1_G005 = "C1_G005"     -- 野猪
DND_ANI_C1_G006 = "C1_G006"     -- 钢猪
DND_ANI_C2_G001 = "C2_G001"     -- 火猫妖
DND_ANI_C2_G002 = "C2_G002"     -- 冰猫妖
DND_ANI_C2_G003 = "C2_G003"     -- 牛头怪
DND_ANI_C2_G004 = "C2_G004"     -- 召唤师
DND_ANI_C2_G005 = "C2_G005"     -- 猎狗
DND_ANI_PUPPETEERS = "C3_G001"     -- 人偶师
DND_ANI_GOLEM = "C3_G002"     -- 石头人
DND_ANI_C3_G003 = "C3_G003"     -- 飞龙
DND_ANI_C3_G004 = "C3_G004"     -- 召唤人偶师长老A
DND_ANI_C3_G005 = "C3_G005"     -- 召唤人偶师长老B
DND_ANI_C3_G006 = "C3_G006"     -- 小石头人
DND_ANI_AIRSHIP = "C4_G001"     -- 飞艇
DND_ANI_JIANG_SHI = "C4_G003"     -- 僵尸
DND_ANI_ZHU_JIAO = "C4_G002"     -- 主教
DND_ANI_DA_ZHU_JIAO = "C4_G009"     -- 大主教
DND_ANI_C4_G004 = "C4_G004"     -- 河豚
DND_ANI_C4_G005 = "C4_G005"     -- 僵尸
DND_ANI_C4_G006 = "C4_G006"     -- 水母
DND_ANI_C4_G007 = "C4_G007"     -- 乌龟
DND_ANI_C4_G008 = "C4_G008"     -- 人鱼召唤师
DND_ANI_KU_LOU = "C5_G001"     -- 骷髅
DND_ANI_C5_G002 = "C5_G002"     -- 吞灵者
DND_ANI_C5_G003 = "C5_G003"     -- 性感女鬼
DND_ANI_C6_G001 = "C6_G001"     -- 机械狗
DND_ANI_C6_G002 = "C6_G002"     -- 天堂炮
DND_ANI_C6_G003 = "C6_G003"     -- 机械人
DND_ANI_C6_G004 = "C6_G004"     -- 纵火犯
DND_ANI_G001b = "G001b"       -- 刀哥布林b
DND_ANI_G002b = "G002b"       -- 火箭布林b
DND_ANI_G003b = "G003b"       -- 帝国拳手b
DND_ANI_G004b = "G004b"       -- 帝国枪手b
DND_ANI_G005b = "G005b"       -- 野猪b
DND_ANI_G007d = "G007d"       -- 人偶师b
DND_ANI_G007e = "G007e"       -- 人偶师c
DND_ANI_G008c = "G008c"       -- 泥石巨人b
DND_ANI_G008d = "G008d"       -- 小石头人b
DND_ANI_G009b = "G009b"       -- 飞龙b
DND_ANI_G009c = "G009c"       -- 吸金小飞龙
DND_ANI_G014b = "G014b"       -- 美人鱼
DND_ANI_G016b = "G016b"       -- 猎狗b
DND_ANI_G017b = "G017b"       -- 牛头怪b
DND_ANI_G018b = "G018b"       -- 召唤师b
DND_ANI_G020b = "G020b"       -- 骷髅弓箭手2
DND_ANI_G021b = "G021b"       -- 吞灵者b
DND_ANI_G022b = "G022b"       -- 性感女鬼b
DND_ANI_G023b = "G023b"       -- 机械狗b
DND_ANI_G024b = "G024b"       -- 天堂炮b
DND_ANI_G025b = "G025b"       -- 机械人b
DND_ANI_G026b = "G026b"       -- 纵火犯b
DND_ANI_G027c = "G027c"       -- 大主教b
DND_ANI_G029b = "G029b"       -- 小机械暴龙b
DND_ANI_G030b = "G030b"       -- 机械小飞龙b
DND_ANI_G030c = "G030c"       -- 机械小飞龙c
DND_ANI_G031a = "G031a"       -- 炮弹海龟
DND_ANI_G032a = "G032a"       -- 列车员
DND_ANI_C8_G004 = "C8_G004"     -- 海盗
DND_ANI_G034a = "G034a"       -- 龙怪
DND_ANI_G035a = "G035a"       -- 真龙
DND_ANI_G036a = "G036a"       -- 黑龙
DND_ANI_G036a = "G036a"       -- 暗黑精灵
DND_ANI_G037a = "G037a"       -- 飞蓝龙
DND_ANI_G038a = "G038a"       -- 邪恶绿水灵
DND_ANI_G041a = "G041a"       -- 邪恶小蜗牛
DND_ANI_G042 = "G042"        -- 人鱼
DND_ANI_G043 = "G043"        -- 大冰螺
DND_ANI_G044 = "G044"        -- 大雪人
DND_ANI_G045 = "G045"        -- 暗黑龙龟
DND_ANI_G046 = "G046"        -- 暗黑河豚
DND_ANI_G047 = "G047"        -- 骨头鱼
DND_ANI_G048 = "G048"        -- 章鱼怪
DND_ANI_G049 = "G049"        -- 暗黑章鱼螺
DND_ANI_G050 = "G050"        -- 鱼人
DND_ANI_G051 = "G051"        -- 水元素
DND_ANI_G052 = "G052"        -- 龙虾
DND_ANI_G053 = "G053"        -- 娜迦战士
DND_ANI_G056 = "G056"        -- 
DND_ANI_G062 = "G063"        -- 圣诞小偷
DND_ANI_G065 = "G065"        -- 圣诞小偷
DND_ANI_F1_G001 = "F1_G001"     -- 忠诚的士兵A
DND_ANI_F1_G002 = "F1_G002"     -- 骷髅弓箭手
DND_ANI_F2_G001 = "F2_G001"     -- 小机械暴龙
DND_ANI_F2_G002 = "F2_G002"     -- 机械小飞龙
-- 宠物
DND_ANI_PET_001 = "Pet_001"
DND_ANI_PET_002 = "Pet_002"
DND_ANI_PET_003 = "Pet_003"
DND_ANI_PET_004 = "Pet_004"
DND_ANI_PET_005 = "Pet_005"
-- 机关
DND_ANI_HOOK_SOLDIER_CAMP = "C1_J001"     -- 士兵营地（有血量）（每回合产生怪）
DND_ANI_HOOK_JAR = "C1_J004"     -- 罐，被爆后出宝箱
DND_ANT_RED_FRUIT = "C1_J005"     -- 红血果实
DND_ANI_TENT = "C1_J003"     -- 帐篷
DND_ANI_HOOK_MOVE_STAGE = "C2_J001"     -- 
DND_ANI_C2_J003 = "C2_J003"     -- 捆绑的小动物
DND_ANI_C2_J004 = "C2_J004"     -- 会飞的晶石（被击后出技能石）
DND_ANI_FIRE = "C2_J005"     -- 火
DND_ANI_BLACK_HOLE = "T_Z_008"     -- 黑洞
DND_ANI_BLACK_FRUIT = "C3_J005"     -- 黑色果实（增加攻击力）
DND_ANI_YELLOW_FRUIT = "C4_J001"     -- 黄色果实（增加怒气）
DND_ANI_MOVABLE_PLATFORM = "C4_J002"     -- 上下移动的平台
DND_ANI_ROBOT = "C5_J001"     -- 机械人
DND_ANI_SKELETON = "C5_J002"     -- 骨头堆
DND_ANI_HEAVEN_GUN = "C6_J001"     -- 天堂炮
DND_ANI_F1_J001 = "F1_J001"     -- 怒气灵石
DND_ANI_J001a = "J001a"       -- 爆炸桶a
DND_ANI_J001b = "J001b"       -- 爆炸桶b
DND_ANI_J001c = "J001c"       -- 爆炸桶c
DND_ANI_J001d = "J001d"       -- 爆炸桶d
DND_ANI_J001e = "J001e"       -- 爆炸桶e
DND_ANI_J002 = "J002"        -- 机械龙维修站
DND_ANI_J003 = "J003"        -- 洞穴
-- NPC
DND_ANI_NPC_001 = "ZUI_npc001.ccbi"
DND_ANI_NPC_002 = "ZUI_npc002.ccbi"
DND_ANI_NPC_003 = "ZUI_npc003.ccbi"
DND_ANI_NPC_004 = "NPC_004"
DND_ANI_NPC_005 = "ZUI_npc005.ccbi"
DND_ANI_NPC_006 = "ZUI_npc006.ccbi"
DND_ANI_NPC_008 = "NPC_008"         -- 小飘飘
GOODS_SDCARD_ID = 925 -- 扫荡卡

-- 引导ID
DEF_NEWTEACH_LADDER_PRIZES = 50
-------------------- 怪物动作 END --------------------


-------------- SDK LUA 调用 IOS begin ----------------------
LUA_IOS_SDKID = -10017; -- 充值成功调用
LUA_IOS_SDKID_URL = -10018; -- 印尼 打开网页
LUA_IOS_SDKID_FB = -10019; -- 印尼 跳转到社交
LUA_IOS_SDKID_LG = -10020; -- 印尼 语言切换
LUA_IOS_SDKID_RS = -10021; -- 印尼  派发加载资源完成的事件
LUA_IOS_SDKID_SR = -10022; -- 返回选角 --撤掉悬浮窗
-------------- SDK LUA 调用 IOS end ----------------------

-- 定义全局变量class
LGlobal = class("LGlobal", function()
    return { };
end );

local m = LGlobal;
-- 缓存器
m.CACHE = { };
-- c++调用绑定lua类，用于c++没导出pkg文件
m.tBindClass = { }
-- 是否下载中
m.bIsDownload = false;
-- 是否正在下载资源包
m.isDownloadRes = false;
-- 地精商店的信息
m.tSpriteShopInfo = nil;
m.iSpriteShopRefTime = 0;
m.pBattleGlobal = nil;
-- 普通商店
m.tShopInfo = nil;
m.iShopRefTime = 0;
-- pvp商店
m.tPvpShop = nil;
m.iPvpShopRefTime = 0;
-- 公会商店
m.tGuildShop = { };
m.tGuildRefTime = { 0, 0, 0, 0, 0 };
-- 系统时间 秒
m.iSysTime = 0;
m.iSysTimeTemp = 0;
m.iLocalStartTiem = 0;
m.iSysStartTime = 0;
-- 技能信息存储
m.iSkillList = nil;
-- 装备推荐
m.tItemId = { };
m.tUnqiId = { };
-- 红点是否提示
m.tRedDotHint = { };
m.tRedDotHint['iPvp'] = 0;
m.tRedDotHint['iRanking'] = 0;
-- * 宠物剩余刷新时间
m.tRedDotHint['iPetRefTime'] = -1;
m.tRedDotHint['bIsExerciseTime'] = false;
-- *宠物派遣剩余时间/状态(-1 表示没有派遣任务)
m.tRedDotHint["iPetSentRefTime"] = -1;
-- 红点提示 记录各个功能的状态
m.tRedDotHintFunctionState = { };
m.tRedDotHintFunctionState['iPvpDraw'] = 0;
m.tRedDotHintFunctionState['iRankingDraw'] = 0;
m.tRedDotHintFunctionState['iExeriseTime'] = -1;
m.tRedDotHintFunctionState['iResetTime'] = 0;
-- **pet有免费的时间 1普通 2中级 3高级  普通的有免费次数
m.tRedDotHintFunctionState['iPetFree1RefTime'] = 0;
m.tRedDotHintFunctionState['iPetFree1Time'] = 0;
m.tRedDotHintFunctionState['iPetFree2RefTime'] = 0;
m.tRedDotHintFunctionState['iPetFree3RefTime'] = 0;
m.tRedDotHintFunctionState['iPetSentRefTotleTime'] = 0;  -- 宠物派遣总时间
-- 天赋技能红点
m.isTFSkillRedDot = false;
-- 秘境次数
m.iMiJingTimes = 0;
-- 召唤剩余时间 -1表示不能召唤
m.tRedDotHint['iCallTime'] = -1;
-- 注册天数
m.iRegisterDay = 0;
-- 竞技场入口缓存版本
m.sPvpEntranceVer = 0;
-- 竞技场入口列表缓存
m.tPvpEntranceCache = nil;
-- 大厅列表缓存版本
m.sHallListVer = 0;
-- 大厅列表缓存
m.tHallListCache = nil;
-- 公会竞技列表缓存版本
m.sGuildListVer = 0;
-- 公会竞技列表缓存
m.tGuildListCache = nil;
-- 公会战列表缓存版本
m.sGuildWarListVer = 0;
-- 公会战列表缓存
m.tGuildWarListCache = nil;
-- 赛事竞技列表缓存版本
m.sKingPvpListVer = 0;
-- 赛事竞技列表缓存
m.tKingPvpListCache = nil;
-- 我要变强的数据
m.tViewBS = { };
-- 点石成金的数据
m.tViewGold = { };
-- 用的次数
m.iWithTiem = 0;
-- 购买体力用的
m.tViewPower = { };
m.iPowerWidth = 0;
-- 购买pvp次数用的
m.tViewPvp = { };
m.iPvpWidth = 0;
-- 配置
m.tConfig = { };
-- SDK配置
m.tSDKConfig = { };
-- faceBook分享配置表
m.tViewFBe = { };
-- 是否已经提示装备
m.bIsShowHint = false;
-- 签到的数据
m.tViewS = { };
m.tSignData = { tTaskId = { }, tTatus = { }, iDay = 0, isSing = true, iProgres = 0, isloadData = false, iTotalProgres = 0, iRefTime = 0 };
-- 第一次检查签到
m.isExamineSign = false;
-- 第一次校验背包数据
m.isCheckoutBageData = true;
-- 物品价格的数据
m.tViewPrice = { };
-- 活动类型数据
m.tViewActivity = { };
m.tActivityTaskData = nil;
m.isNotice = 0;
m.isHasActivity = false;
m.iChickenTime = 0;
-- 缓存外装类
m.pDBYClass = nil;
-- 缓存pvp大厅类
m.pPvpHall = nil;
-- 手机推送
m.tViewNP = { };
-- 推送跳转id
m.iPushGotoSceneId = -1;
-- 游戏登入的时间
m.iLoginTime = 0;
-- pve加的体力值
m.iAddPveEng = 0;
-- 是否请求数据
m.isGetBaseData = false;
-- lua系统消息
m.pSysMessge = nil;
-- 低端机
m.isLowDev = false;
m.isJudgeDev = false;
-- 聊天消息
m.pMsg = nil;
m.pMsgBuf = nil;
m.pMsgData = { };
-- 充值的数据
m.pRechargeData = nil;
m.pRecharLayer = nil;
-- 第一次充值
m.isFristPay = false;
m.isDrawFristPay = false;

-- 次登入
m.isShowLogo = false;
-- 是否组队
m.partyTable = { partyNum = 0, roomId = 0, mapId = 0, difficulty = 0 };
-- 组队剩余时间
m.partyRemainingTime = -1;

-- 组队状态
m.pParty = nil;
-- 登入送礼任务id
m.iLoginTaskId = -1;

-- 以sceneid作为下标获取对应场景的中文名称、
m.tSceneIdToName = { };
m.tNewTeachIdToName = { };
-- 当前运行的场景Id
m.iLogCurrentSceneId = -1;

-- 是否打开邀请界面
m.isOpenInvite = false;

-- 保存当前VIP等级（用于检测VIP升级）
m.iOldPlayerVipLevel = 0;
-- 新开启的翅膀红点提示
m.sNewWingRedDotStr = { };

-- 性能测试
m.testId = 0;
m.testTimes = 0;
m.testInterval = 0;
m.pTestLayer = nil;

-- 说明
m.tExplain = { };

-- 公会角色表
m.tGuildRole = { };

-- 公会基础信息 
m.tGuildBaseInfo = { };
m.pMyGuildInfo = nil;

-- 公会事件
m.tGuildEventInfo = { };

-- 是否自动使用英雄技能
m.bIsAutoUseHeroSkill = false;

-- 是否校验喇叭数量
m.isCheckHorn = false;

-- 是否校验外装的数量
m.isCheckDress = false;

-- 是否校验宠物的数据
m.isCheckPet = false;

-- 商场数据
m.tShopData = { };

-- 保存当前进入的serverId
m.iServerId = -1;

-- 累计充值奖
m.iMyAddDiam = 0;
-- 累计消耗奖
m.iMySubDaim = 0;

-- 公会主场景NPC信息缓存
m.arrNpcCache = { };

-- 抽奖免费次数
m.iRoulettFreeTimes = 3;

-- 是否显示控制台
m.bConsoleEnabled = false;
-- 控制台信息缓存
m.tConsoleListCache = { };
-- 控制台最大缓存个数
m.iConsoleMaxCount = 100;
-- 控制台过滤标签
m.sConsoleFilter = "";

-- 王者天梯的记录
m.tKingPvpWrite = { winNum = 0, maxWinNum = 0 };
m.tKingPvpTaskData = nil;

-- 水晶id
m.tCrystalIds = { };

-- 突破外装id
m.iTuPoPretendId = 0;

-- 记录女神上一次战力（用于战力提升提示）
m.iOldGoddessFight = -1;

-- 缓存战力排行榜列表数据
m.tZLRankListCache = { };
m.tZLRankListCacheMain = { };
-- 杀手榜
m.tZLRankListCacheDay = { };
-- 缓存财富排行榜列表数据
m.tCFRankListCache = { };
m.tCFRankListCacheMain = { };
-- 杀手榜
m.tZLRankListCacheWeek = { };
-- 缓存竞技排行榜数据
m.tTTRankListCache = { }


-- 第一名玩家的名字
m.sFristName = "";

-- 圣诞充值进度
m.iChristmasRecharge = 0;
m.tChristmasRechargeData = nil;
-- 任务框数值
m.taskValue = 0;

-- 英雄皮肤缓存
m.tHeroSkinCache = { };
-- 是否已经删除过过期皮肤
m.isDeleteOverdueSkin = false;

-- 公会秘境战绩排行缓存
m.tGuildBattleMysteryCache = { };
-- 公会秘境战绩奖励已领取列表
m.tGuildScoreRewardCache = nil;
-- 公会进度排行
m.tGoulidProgressRank = nil;
-- 圣诞铃铛排行数据
m.tChristmasBellRankData = nil;
-- 圣诞铃铛任务数据
m.tChristmasTaskCache = nil;

-- 即时折扣
m.tLimitActivityViewData = { };
m.tLimitActivity = nil;

-- 圣诞活动
m.tChritmasTaskData = nil;
-- 开启活动
m.tActivityOpendData = { };
-- 显示的活动
m.tActivityShow = { id = 0, time = 0, limitTime = 0, lastTime = 0 };

-- 竞技场大厅房间类型
m.iPvPRoomType = 5; -- 5:积分场 3:奖杯赛

-- 绑定的id
m.sBoundId = "";
m.tRechargeDate = { };

-- 是否在物品信息了显示数量
m.isShowTitleNum = true;

-- 天梯积分
m.iPvpLadderIntegral = -1;
-- 天梯胜场
m.iPvpLadderWinTimes = 0;
-- 排行榜数据
m.tRankData = { };
m.TotalTRankData = { };

-- 天梯胜点
m.iPvpWinDot = 0;
-- 天梯赛玩家信息（国旗、服务器、胜点）
m.tKingData = { };

-- 公会抢夺的数据
m.pGuildLootData = nil;
-- 没经过mapCodeInfo转化的mpaId
m.iRealMapId = 0;
-- 掠夺战多个英雄协议数据
m.theHerosData = nil;
-- 地图额外信息 
m.tMapExtraInfo = { };

-- 天梯特效数据
m.tKingPvpData = { };
m.tRankKingData = { { }, { }, { }, { } };

-- 评分
m.isGrade = false;
-- 战斗操作模式
m.iControlMode = CONTROL_MODEL_DRAG

m.iMySkilFighting = 0;

-- 时间差
m.iLocalTimeZone = 0;

-- 神器
m.iSqStarNum = -1;

-- 副本地区
m.tFbArea = { };

-- 跨服ui
m.pSpanSeverUI = nil;

-- 开服时间差
m.iGameDay = 0;

-- pve 1-1 引导
m.pveyd = false;

-- 是否有更新按钮
m.isHaveDownLoadBtn = false;

-- 我要变强跳转
m.isMyBQgotoISLan = false;

-- 房间id
m.iPvpRoomMapId = 0

-- 无差别英雄
m.tUndifPretendId = { }
-- 无差别宠物
m.tUndifPetId = { }
m.tUndifPetLevel = { }

-- 无差别pvp 时间
m.iUndifPvpLeftTime = 0

-- 是否登入了游戏 -- 越南
m.iIsHasAccount = false

m.tFbBtnAnima = { }

----------------------- 好友邀请 begin -------------------------------
-- 好友邀请应用链接
function LGlobal:lGetFriendUrl()
    local ardId = DNDUtil:getAreaId();
    local id = g_lglobal:getAccount():getPlayer():getPlayerId();
    local area = g_lglobal:getLocal();

    local tUrl = { };
    local url = '?id=' .. id .. '&area_id=' .. ardId;

    for k, v in pairs(g_lglobal.tViewFBe) do
        if v.type == 16 and v.area == area then
            tUrl[1] = v.linkage_2;
        end
    end

    url = tUrl[1] .. url;

    return url;
end

-- 好友邀请 图片链接
function LGlobal:lGetFriendImgUrl()
    local area = g_lglobal:getLocal();
    for k, v in pairs(g_lglobal.tViewFBe) do
        if v.type == 16 and v.area == area then
            return v.pic;
        end
    end

    return '';
end

-- 好友邀请
function LGlobal:lFriendInvite()
    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        CCApplication:sharedApplication():callJavaMethod(-10012, 'Invitation Marketing');
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
        if (sdkmode == "VN") then
            CCApplication:sharedApplication():callJavaMethod(24, "VN-INVITE");
        else
            local friendInviteParams = g_lglobal:lGetFriendUrl() .. '|' .. g_lglobal:lGetFriendImgUrl();
            CCApplication:sharedApplication():callJavaMethod(24, friendInviteParams);
        end

    end
end

-- 发送好友邀请数据
function LGlobal:lSendFriendData(id, ardId)
    id = tonumber(id);
    local pData = LNetSendInvite.new();
    pData.friendId = id;
    pData.inviteAreaId = ardId;
    lSend(pData, nil, false);
end

----------------------- 好友邀请 end -------------------------------


--------------- skd 是否登入游戏 越南---------------------------------
function LGlobal:lSetHasAccount(var)
    g_lglobal.iIsHasAccount = var
end

function LGlobal:lGetHasAccount()
    return g_lglobal.iIsHasAccount
end

-------------- end ---------------------------------------

---------------------------------------------IOS 内购 --------------------------------------------------- begin
-- ios内购套餐
m.tProductData = { };
m.tProductData.productId = { };
m.tProductData.price = { };
m.tProductData.icon = { };

m.tVersionInfo = { };

-- 保存ios内购套餐数据
-- @productId {string} 商品id
-- @price {string} 价格
-- @icon {string} 地区钱的符号
function LGlobal:lSaveProductData(productId, price, icon)
    -- CCApplication:sharedApplication():callJavaMethod(10004, "productIds2:" .. productId)
    -- CCApplication:sharedApplication():callJavaMethod(10004, "prices2:" .. price)
    local proData = string.split(productId, '|');
    local priceData = string.split(price, '|');
    local iconData = string.split(icon, '|');
    if icon == "" then
        local t = { };
        for k, v in pairs(priceData) do
            table.insert(t, "");
        end
        iconData = t;
    end
    g_lglobal.tProductData.productId = proData;
    g_lglobal.tProductData.price = priceData;
    g_lglobal.tProductData.icon = iconData;

    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_UPDATA_PRICE);
end

-- 获取ios内购套餐
function LGlobal:lGetProduct(productId)
    for k, v in pairs(g_lglobal.tProductData.productId) do
        if v == productId then
            local t = { };
            t.price = g_lglobal.tProductData.price[k];
            t.icon = g_lglobal.tProductData.icon[k];
            return t;
        end
    end
    return nil;
end

-- 校验商品数据
function LGlobal:lCheckIosPeoductData()
    if (#g_lglobal.tProductData.productId <= 0) then
        if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
            CCApplication:sharedApplication():callJavaMethod(-10011, "check pay data");
        elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
            -- 安卓接口
            -- CCApplication:sharedApplication():callJavaMethod(10004, "get goods price");
            local productIds = g_lglobal:lGetAllProductData()
            if g_lglobal.tSDKConfig.SDK_MODE ~= 'HK' and g_lglobal.tSDKConfig.SDK_MODE ~= 'ID' then
                CCApplication:sharedApplication():callJavaMethod(19, productIds);
            else
                local proData = string.split(productIds, ',');
                local priData = clone(proData);
                for k, v in pairs(priData) do
                    priData[k] = 0;
                end
                g_lglobal.tProductData.productId = proData;
                g_lglobal.tProductData.price = priData;
                g_lglobal.tProductData.icon = priData;
            end
        end
    end
end


-- 获取All套餐的数据
function LGlobal:lGetAllProductData()

    local platform = DNDUtil:getSystemName();
    local area = g_lglobal:getLocal();
    -- CCApplication:sharedApplication():callJavaMethod(10004, "lGetAllProductData platform:" .. platform .. " area:" .. area);
    local str = "";
    local len = g_lglobal:getRechargeInfoNum() -1;
    for i = 0, len do
        local info = g_lglobal:getRechargeInfo(i);
        if info ~= nil and(g_lglobal:lGetProductLocal(info.id) == area) and(g_lglobal:lGetProductDev(info.id) == platform) then
            local productId = g_lglobal:lGetProductName(info.id);
            if (str ~= "") then
                productId = ',' .. productId;
            end

            str = str .. productId;

        end
    end
    return str;
end

-- 根据id找到产品
function LGlobal:lGetProductName(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.product_id;
        end
    end
    return '';
end

-- 根据id找到图标
function LGlobal:lGetProductIconName(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.icon;
        end
    end
    return '';
end

-- 根据id找到去area
function LGlobal:lGetProductLocal(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.area;
        end
    end
    return "";
end

-- 根据id找到去dev
function LGlobal:lGetProductDev(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.dev;
        end
    end
    return "";
end


function LGlobal:lGetPriTxt(pId)
    local area = g_lglobal:getLocal();
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.product_id == pId and area == v.area and v.dev == dev then
            local ts = v.price_txt;
            if area ~= 'HK' then
                local str = string.gsub(ts, '%$', '');
                return str;
            else
                local str = string.gsub(ts, 'NT%$', '');
                return str;
            end
        end
    end
    return "";
end

-- 此方法目前只是用于印尼本地储值使用 lzy
function LGlobal:lGetPriTxtByItemId(id)
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.id == id then
            return v.price_txt;
        end
    end
    return "";
end

function LGlobal:lGetProductDiamond(productId)
    local itemId = 0;
    local area = g_lglobal:getLocal();
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.product_id == productId and area == v.area and v.dev == dev then
            itemId = v.id;
            break;
        end
    end
    local info = g_lglobal:getRechargeInfoById(itemId);
    if info then
        return info.diamond;
    else
        return 0;
    end
end

-- 此方法目前只用于印尼本地充值获取对应套餐的钻石数量 lzy
function LGlobal:lGetProductDiamondByItemId(id)
    local info = g_lglobal:getRechargeInfoById(id);
    if info then
        return info.diamond;
    else
        return 0;
    end
end



---------------------------------------------IOS 内购 end --------------------------------------------------- end



-- oas 跟踪 ---
m.tOasLevelEnverData = { };
function LGlobal:lGetLevelEvent(level)
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.dev == dev and v.level == level and v.type == 1 then
            return v.event_name;
        end
    end
    return '';
end

-- 获取事件 类名
function LGlobal:lGetTopjoyClassName(level, iType)
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.level == level and v.type == iType then
            return v.cate_name;
        end
    end
    return '';
end

-- 获取事件 名
function LGlobal:lGetTopjoyEventName(level, iType)
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.level == level and v.type == iType then
            return v.event_name;
        end
    end
    return '';
end

-- 获取事件 参数
function LGlobal:lGetTopjoypPrameter(level, iType)
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.level == level and v.type == iType then
            return v.token;
        end
    end
    return '';
end

-- 获取版本获取事件 类名
function LGlobal:lGetTopjoyPurchaseClassName(iType)
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.dev == dev and v.type == iType then
            return v.cate_name;
        end
    end
    return '';
end

-- 获取版本获取事件 名
function LGlobal:lGetTopjoyPurchaseEventName(iType)
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.dev == dev and v.type == iType then
            return v.event_name;
        end
    end
    return '';
end

-- 获取type获取事件 类名
function LGlobal:lGetTopjoyTypeClassName(iType)
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.type == iType then
            return v.cate_name;
        end
    end
    return '';
end

-- 获取type获取事件 名
function LGlobal:lGetTopjoyTypeEventName(iType)
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.type == iType then
            return v.event_name;
        end
    end
    return '';
end

-- 获取事件type 参数
function LGlobal:lGetTopjoypTypePrameter(iType)
    for k, v in pairs(g_lglobal.tOasLevelEnverData) do
        if v.type == iType then
            return v.token;
        end
    end
    return '';
end

-- 关卡进度
function LGlobal:lSendPveProgressNomal(var)
    var = var - 1;
    local className = self:lGetTopjoyClassName(1, 6);
    local eventName = self:lGetTopjoyEventName(1, 6);
    local p1 = self:lGetTopjoypPrameter(1, 6);

    local mapChapter = math.floor((var - 1) / 10) + 1;
    local mapLevel = var % 10;
    if (mapLevel == 0) then
        mapLevel = 10;
    end
    p1 = string.format(p1, mapChapter, mapLevel);

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        local params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
        params.sParamG = className;
        params.sParamH = eventName;
        params.sParamI = p1;
        params.sParamJ = "";
        params.iParamA = 0;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TAPJOY, params)
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        local trackEventParams = className .. "|" .. eventName .. "|" .. p1 .. "|" .. " " .. "|" .. "0";
        -- CCApplication:sharedApplication():callJavaMethod(10004, "lSendPveProgressNomal : " .. trackEventParams);
        CCApplication:sharedApplication():callJavaMethod(200, trackEventParams);
        local appsflyerParams = "pveprogress|" .. className .. "-" .. eventName .. "_" .. p1;
        self:lAppsFlyerTrack(appsflyerParams);
    end
end

function LGlobal:lSendPveProgressHard(var)
    var = var - 1;
    local className = self:lGetTopjoyClassName(2, 6);
    local eventName = self:lGetTopjoyEventName(2, 6);
    local p1 = self:lGetTopjoypPrameter(2, 6);

    local mapChapter = math.floor((var - 1) / 10) + 1;
    local mapLevel = var % 10;
    if (mapLevel == 0) then
        mapLevel = 10;
    end
    p1 = string.format(p1, mapChapter, mapLevel);

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        local params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
        params.sParamG = className;
        params.sParamH = eventName;
        params.sParamI = p1;
        params.sParamJ = "";
        params.iParamA = 0;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TAPJOY, params)
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        local trackEventParams = className .. "|" .. eventName .. "|" .. p1 .. "|" .. " " .. "|" .. "0";
        -- CCApplication:sharedApplication():callJavaMethod(10004, "lSendPveProgressHard : " .. trackEventParams);
        CCApplication:sharedApplication():callJavaMethod(200, trackEventParams);
        local appsflyerParams = "pveprogress|" .. className .. "-" .. eventName .. "_" .. p1;
        self:lAppsFlyerTrack(appsflyerParams);
    end
end

-- 创建角色
function LGlobal:lSendGameRole(job)
    -- 创建角色
    self:LSendEverydayCrateRole();

    -- 角色
    local className1 = self:lGetTopjoyClassName(job, 5);
    local eventName1 = self:lGetTopjoyEventName(job, 5);
    local p1 = self:lGetTopjoypPrameter(job, 5);

    -- 等级范围
    local className2 = self:lGetTopjoyClassName(1, 2);
    local eventName2 = self:lGetTopjoyEventName(1, 2);
    local p2 = self:lGetTopjoypPrameter(1, 2);

    -- 等级
    local className3 = self:lGetTopjoyTypeClassName(7);
    local eventName3 = self:lGetTopjoyTypeEventName(7);
    local p3 = self:lGetTopjoypTypePrameter(7);
    p3 = string.format(p3, 1);

    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then

        local params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
        params.sParamG = className1;
        params.sParamH = eventName1;
        params.sParamI = p1;
        params.sParamJ = "";
        params.iParamA = 0;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TAPJOY, params)

        params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
        params.sParamG = className2;
        params.sParamH = eventName2;
        params.sParamI = p2;
        params.sParamJ = "";
        params.iParamA = 0;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TAPJOY, params)

        params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
        params.sParamG = className3;
        params.sParamH = eventName3;
        params.sParamI = "";
        params.sParamJ = p3;
        params.iParamA = 0;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TAPJOY, params)

    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        -- CCApplication:sharedApplication():callJavaMethod(10004, "lSendGameRole ");
        -- 角色
        local trackRoleParams = className1 .. "|" .. eventName1 .. "|" .. p1 .. "|" .. " " .. "|" .. "0";
        CCApplication:sharedApplication():callJavaMethod(200, trackRoleParams);
        -- 等级范围
        local trackLevelRangeParams = className2 .. "|" .. eventName2 .. "|" .. p2 .. "|" .. " " .. "|" .. "0";
        CCApplication:sharedApplication():callJavaMethod(200, trackLevelRangeParams);
        -- 等级
        local trackLevelParams = className3 .. "|" .. eventName3 .. "|" .. " " .. "|" .. p3 .. "|" .. "0";
        CCApplication:sharedApplication():callJavaMethod(200, trackLevelParams);
    end

end


-- 记入每天创建角色的人数
function LGlobal:LSendEverydayCrateRole()
    -- 角色
    self:lSendEverydayEvent(5, 5);
end

-- 副本  秘境 等
function LGlobal:lSendBoosTapjoyType(iType)
    local envetType = 0;
    local level = 1;
    if iType == DEF_MAP_TYPE_CALLBOSS then
        envetType = 13
    elseif iType == DEF_MAP_TYPE_EXERCISE then
        envetType = 12
    elseif iType == DEF_MAP_TYPE_GOULIDBOSS then
        envetType = 9
        level = 2
    elseif iType == DEF_CHAPTER_TYPE_GUILDROB then

    elseif iType == DEF_MAP_TYPE_BOSSMAP then
        envetType = 14
    end

    if envetType > 0 then
        local key = 'MAP_EVENT' .. iType .. "_"
        local isSend = self:lIsSendEvent(key);
        if isSend == true then
            self:lSendEverydayEvent(envetType, level);
        end
    end
end

function LGlobal:lSendPvpEvent()
    local key = 'PVP_EVENT_';
    local isSend = self:lIsSendEvent(key);

    if isSend == true then
        self:lSendEverydayEvent(8, 1);
    end
end

function LGlobal:lSendJoinedGuild()
    self:lSendEverydayEvent(9, 1);
end

-- 抽奖
function LGlobal:lSendRouleTapjoyType(iType)
    --  幸运0、1 灵魂 2、3
    local var = 1;
    local sendType = 0;
    if iType == 0 then
        var = 1;
    elseif iType == 1 then
        var = 10;
    elseif iType == 2 then
        sendType = 2;
        var = 1;
    elseif iType == 3 then
        sendType = 2;
        var = 10;
    end

    if sendType == 2 then
        local key = 'SUMMON_EVENT' .. iType .. "_"
        local isSend = self:lIsSendEvent(key);
        if isSend == true then
            self:lSendEverydayEvent(11, var);
        end
        self:lSendEverydayEvent(15, var);
    end


end

-- 完成教程的人数
function LGlobal:lSendTutorialCompleted()
    g_lglobal:lEfunRequestEvent("finishguide");
    local key = 'TEACHER_EVENT_';
    local isSend = self:lIsSendEvent(key);

    if isSend == true then
        self:lSendEverydayEvent(10, 1);
    end
end

-- 判断是否发送
function LGlobal:lIsSendEvent(key)
    key = key .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local time = DNDUiHelper:getIntegerForKey(key, 0);
    if g_lglobal.iSysTime > time then
        local pNode = LLoginDispose.new();
        DNDUiHelper:setIntegerForKey(key, pNode:lCountRefTimes());
        return true;
    end

    return false;
end

-- 发送计数
function LGlobal:lSendEverydayEvent(iType, level)
    local className = self:lGetTopjoyClassName(level, iType);
    local eventName = self:lGetTopjoyEventName(level, iType);
    local var = 1;
    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        local params = clscast(g_lglobal.pSysMessge, 'DNDSysMessage'):getParamsTpl()
        params.sParamG = className;
        params.sParamH = eventName;
        params.sParamI = "";
        params.sParamJ = "";
        params.iParamA = var;
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_TAPJOY, params)
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        local trackEventParams = className .. "|" .. eventName .. "|" .. " " .. "|" .. " " .. "|" .. var;
        -- CCApplication:sharedApplication():callJavaMethod(10004, "lSendEverydayEvent : " .. trackEventParams);
        CCApplication:sharedApplication():callJavaMethod(200, trackEventParams);
    end
end


function LGlobal:lGetRechargeEvent()

    return "";
    --    local v = g_lglobal.lGetPrizeData('recharge_event');
    --    if v then
    --        return v.param_val;
    --    else
    --        return '';
    --    end
end
---------------

------------------------------------------------- 本地信息 ----------------------------------------------

m.tLocalInfo = { };

-- save 本地信息
function LGlobal:lIosSaveLoccaleInfo(bs, ym, qm)
    g_lglobal.tLocalInfo.bs = bs;
    -- 标识
    g_lglobal.tLocalInfo.ym = ym;
    CCUserDefault:sharedUserDefault():setStringForKey('LOCAL_LANGUAGE', ym)
    -- 语言码
    g_lglobal.tLocalInfo.qm = qm;
    CCUserDefault:sharedUserDefault():setStringForKey('LOCAL_COUNTRY', qm)
    -- 地区码
end

-- get 地区码
function LGlobal:lGetLoaclAreaCode()
    local strCode = CCUserDefault:sharedUserDefault():getStringForKey('DEF_AREA_CODE');
    if strCode ~= nil and strCode ~= '' then
        return strCode;
    end

    if (g_lglobal.tLocalInfo.qm == nil) then
        return g_lglobal:getLocal();
    end

    return g_lglobal.tLocalInfo.qm;
end

-------------------------------------------------- 本地信息 end ------------------------------------

-- 通过ModeId获取地图图标名字
function LGlobal:lGetPVPMapIconNameByModeId(iModeId)
    local curRoomInfo = LSceneHall:getHallRoomInfoById(iModeId);
    if (curRoomInfo ~= nil) then
        return curRoomInfo.icon1;
    end
    return ""
end
-- 通过ModeId获取地图名字
function LGlobal:lGetPVPMapNameByModeId(iModeId)
    local curRoomInfo = LSceneHall:getHallRoomInfoById(iModeId);
    if (curRoomInfo ~= nil) then
        return curRoomInfo.icon2;
    end
    return ""
end

function LGlobal:lGetSkinDataById(skinId)
    for k, v in pairs(g_lglobal.tHeroSkin) do
        if (v.skin_item_id == skinId) then
            return v;
        end
    end
    return nil;
end

-- 根据外装id获取所有的皮肤
function LGlobal:lGetAllSkinsByPretnedId(pretendId)
    local tSkinDataList = { };
    for k, v in pairs(g_lglobal.tHeroSkin) do
        if (v.hero_item_id == pretendId) then
            table.insert(tSkinDataList, v);
        end
    end
    return tSkinDataList;
end

-- 根据唯一id返回对应的背包缓存索引
function LGlobal:lGetBagCacheInfoByUniqId(uniqId)
    local cacheIndex = -1;
    local bagInfo = g_lglobal:getAccount():getBagBaseInfo();
    -- 本地背包缓存

    if bagInfo == nil then
        return cacheIndex;
    end

    -- 创建页
    for i = 0, bagInfo.vUniqId:size() -1 do
        if bagInfo.vUniqId[i] == uniqId then
            cacheIndex = i;
            break;
        end
    end

    return cacheIndex;
end

function LGlobal:lClearRankListCache()
    self.tZLRankListCache = { };
    self.tCFRankListCache = { };
    self.tTTRankListCache = { };

    self.tCFRankListCacheMain = { };
    -- 杀手榜
    self.tZLRankListCacheWeek = { };

    self.tZLRankListCacheMain = { };
    -- 杀手榜
    self.tZLRankListCacheDay = { };
end

function LGlobal:lGetDNDConnectCenter()
    return LConnectCenter.new();

end

function LGlobal:lGetDNDQuery()
    return LDNDQuery.new();
end

function LGlobal:lGetBattleGlobal()
    if nil == self.pBattleGlobal then
        self.pBattleGlobal = LBattleGlobal.new();
    end
    return self.pBattleGlobal
end

function LGlobal:lShowFontImgName(name, pChara, subType)
    return LDNDItemSkill:lShowFontImgName(name, pChara, subType)
end

function LGlobal:lCreateHero(info)
    local pHero = LDNDHero:lBuildHero(info)
    return pHero
end

function LGlobal:lCreateHeroMult(vInfo)
    local pHero = LDNDHero:lBuildHeroMult(vInfo)
    return pHero
end

function LGlobal:lCreatePet(petId, petLevel)
    local pPet = LDNDPet:lCreate(petId, petLevel)
    return _.checkNull(pPet)
end

function LGlobal:lCreatePetByIdAndStarLevel(petId, startLevel)
    local pPet = LDNDPet:lCreateByIdAndStarLevel(petId, startLevel)
    return _.checkNull(pPet)
end

function LGlobal:lCreatePetWithHero(pHero, petId, petLevel, serialId)
    local pPet = LDNDPet:lCreateWithHero(pHero, petId, petLevel, serialId)
    return _.checkNull(pPet)
end

function LGlobal:lCreateBullet(b2Vec2Pos,
        b2Vec2Speed,
        pGameFrontLayer,
        pChara,
        explodeRadius,
        isBigSkill,
        pReGuai,
        battleId,
        pNewSkillParams,
        isQuakeScreen)

    local pBullet = LDNDBullet:lBuildBullet(b2Vec2Pos,
    b2Vec2Speed,
    pGameFrontLayer,
    pChara,
    explodeRadius,
    isBigSkill,
    pReGuai,
    battleId,
    pNewSkillParams,
    isQuakeScreen)
    return pBullet
end

function LGlobal:lCreateItemSkill()
    local pItemSkill = LDNDItemSkill.new()
    return _.checkNull(pItemSkill)
end

function LGlobal:lCreateWeaponSkill()
    local pSkill = LDNDWeaponSkill.new()
    return _.checkNull(pSkill)
end

function LGlobal:lCreateBigSkillLayer(pHero)
    local pBigSkill = LDNDBigSkillLayer:lCreate(pHero)
    return _.checkNull(pBigSkill)
end

function LGlobal:lGetWingIsFly(itemId)
    local goods = g_lglobal:getOriginalGoodsById(itemId);
    if (goods) then
        if (goods.quality >= g_lglobal.tConfig.WINGSTARFLYLEVEL) then
            return true;
        end
    end
    return false;
end


function LGlobal:lGetTaksSceneIsPopup(id)

    local taskInfo = g_lglobal:getTaskInfoById(id);
    if taskInfo then
        if (taskInfo.isAutoFinish == true) then
            return true;
        end
    end

    return false;

end

function LGlobal:lGetIsPopup(id)
    local nowTag = g_lglobal:getNowSceneTag();
    local taskInfo = g_lglobal:getTaskInfoById(id);
    if taskInfo then
        if (taskInfo.isAutoFinish == true) and(nowTag ~= g_lglobal.SCENEID_TASK) then
            return true;
        end
    end

    return false;

end

-- 用来计算是否显示 任务框 -------- 0没有限制 -- 1有限制 -- 2有框
function LGlobal:lSetTaskValue(var)
    g_lglobal.taskValue = var;
end

-- c++ 有调用 勿删   -------- 0没有限制 -- 1有限制 -- 2有框
function LGlobal:lGetTaskValue()
    return g_lglobal.taskValue;
end
-- 获取英雄显示的触控层级
function LGlobal:lGetHroeDonePriority()
    return -102;
end

-- 读取配置信息
function LGlobal:lGetConfig(key)
    if 'fSpringDistance' == key or 'dSpringRoundRate' == key then
        if g_lglobal:lGetBattleGlobal() then
            local mapInfo = g_lglobal:getBattleGlobal():getCurrMapInfo()
            if nil ~= mapInfo and mapInfo.type ~= DEF_MAP_TYPE_PVE then
                if 'fSpringDistance' == key then
                    return 1;
                else
                    return 0.001;
                end
            end
        end
    end

    return g_lglobal.tConfig[key];
end

-- 判断是否是按键式战斗操作模式
function LGlobal:lIsBtnControlMode()
    self.iControlMode = CONTROL_MODEL_DRAG

    if nil ~= self.tSDKConfig.SDK_CONTROL_MODEL then
        self.iControlMode = self.tSDKConfig.SDK_CONTROL_MODEL
    end

    return self.iControlMode == CONTROL_MODEL_BTN
end

-- 全局协议监听
function LGlobal:lOnReceiveInviteCallback(buf)
    if buf.iMainType == CMD_MAIN_PLAYER then
        if buf.iSubType == PLAYER_GetRoulettHeroChipOk then
            local roulettHeroChipCache = g_lglobal:getAccount():getRouletteHeroChipOk();
            roulettHeroChipCache.vPretendItemId = table:toShorts(buf.tPretendItemId);
            roulettHeroChipCache.vPretendLeftTime = table:toInts(buf.tPretendLeftTime);
            roulettHeroChipCache.vPretendAddItem = table:toShorts(buf.tPretendAddItem);
            roulettHeroChipCache.vPretendDays = table:toInts(buf.tPretendDays);
            roulettHeroChipCache.vPretendStar = table:toBytes(buf.tPretendStar);
            roulettHeroChipCache.vPretendZz = table:toBytes(buf.tPretendZz);
            roulettHeroChipCache.vPretendWater = table:toShorts(buf.tPretendWater);

            -- 初始化打开索引
            g_lglobal:getAccount():setCurOpenRoulettHeroIndex(0);

            if g_lglobal:getNowSceneTag() ~= g_lglobal.SCENEID_ROULETTE then
                g_lglobal:getAccount():checkHasRoulettHeroTipBox();
            end

        end
    end
end

-- 是否在等待界面
m.isLoadingScene = false
function LGlobal:lSetIsloadingScene(isExit)
    self.isLoadingScene = isExit
end

function LGlobal:lGetIsloadingScene()
    return self.isLoadingScene
end

-- 每次切换到新场景时触发 lzy
function LGlobal:lOnSceneEnter(currentSceneId)
    local strSceneName = nil;
    for k, v in pairs(self.tSceneIdToName) do
        if g_lglobal[k] == currentSceneId then
            strSceneName = v;
            break;
        end
    end
    if strSceneName ~= nil then
        local pLogManager = DNDLogManager:shareInstance();
        pLogManager:logSceneBegin(strSceneName);
    end
    iLogCurrentSceneId = currentSceneId;
end

-- 每次旧场景退出时触发 lzy
function LGlobal:lOnSceneExit(currentSceneId)
    local strSceneName = nil;

    if currentSceneId == 125 then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFrames();
        CCTextureCache:sharedTextureCache():removeAllTextures();
    end

    for k, v in pairs(self.tSceneIdToName) do
        if g_lglobal[k] == currentSceneId then
            strSceneName = v;
            break;
        end
    end
    if strSceneName ~= nil then
        local pLogManager = DNDLogManager:shareInstance();
        pLogManager:logSceneEnd(strSceneName);
    end
    iLogCurrentSceneId = -1;
end

-- 返回服务器serverId
function LGlobal:lGetCurServerId()
    if self.iServerId == -1 then
        self.iServerId = CCUserDefault:sharedUserDefault():getStringForKey("LASTST_SERVER_ID");
        if self.iServerId == "" then
            self.iServerId = -1;
        else
            self.iServerId = tonumber(self.iServerId);
        end
    end

    if isnumber(self.iServerId) == false then
        self.iServerId = tonumber(self.iServerId);
    end
    return self.iServerId;
end

function LGlobal:lSetCurServerId(serverId)
    self.iServerId = serverId;

    CCUserDefault:sharedUserDefault():setStringForKey("LASTST_SERVER_ID", serverId);
end

-- 获取服务器名称
function LGlobal:lGetCurServerName()
    local serverName = "";

    serverName = CCUserDefault:sharedUserDefault():getStringForKey("SERVER_CACHE_NAME");

    return serverName;
end

-- 任务状态的改变
function LGlobal:lTaskStatusChange(taskId, state)
    if taskId == nil then return; end

    local taksInfo = g_lglobal:getTaskInfoById(taskId);
    if (taksInfo == nil) then return; end
    local group = taksInfo.group;

    if (group == 101) and(state ~= 2) then
        if (g_lglobal.tActivityTaskData ~= nil) then
            for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
                if (taskId == v) then
                    if state > 3 then state = 3 end
                    g_lglobal.tActivityTaskData.tStatus[k] = state;
                    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFCONTINUERECH);
                    break;
                end
            end
        end
    end

    if (state ~= 2) then return; end

    if (g_lglobal.tChritmasTaskData ~= nil) and group == 103 then
        -- 圣诞充值
        for k, v in pairs(g_lglobal.tChritmasTaskData.tIds) do
            if (v == taskId) then
                g_lglobal.tChritmasTaskData.tStatus[k] = state;
                break;
            end
        end
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFSDCZ);
    end

    if (g_lglobal.tKingPvpTaskData ~= nil) and(group == 85 or group == 100 or group == 108) then
        -- 天梯每日
        for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
            if v == taskId then
                g_lglobal.tKingPvpTaskData.tStatus[k] = state;
                break;
            end
        end
    end

    -- 活动
    if (self:lIsActivity(group) == true) then
        if (g_lglobal.tActivityTaskData == nil) then
            g_lglobal.isHasActivity = true;
        else
            for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
                if (taskId == v) then
                    if (g_lglobal.tActivityTaskData.tStatus[k] ~= 3) then
                        g_lglobal.tActivityTaskData.tStatus[k] = 2;
                    end
                    -- 累计消耗奖
                    if (group == 81) or(group == 80) or(group == 109) or(group == 110) then
                        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_AXRIVITYREF);
                    end
                    -- 连续充值
                    if (group == 101) then
                        if (g_lglobal.pRechargeData) then
                            g_lglobal.pRechargeData.isHaveRech = true;
                        end
                        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFCONTINUERECH);
                    end

                    break;
                end
            end
        end
    end
end

-- 是否是活动
function LGlobal:lIsActivity(group)

    if (group == 84) then return false; end

    for k, v in pairs(g_lglobal.tViewActivity) do
        if (v.group == group) then
            return true;
        end
    end
    return false;
end

-- 任务进度的改变
function LGlobal:lTaskProgressChange(taskId, progree)
    if (progree == nil) or(taskId == nil) then return; end

    local taksInfo = g_lglobal:getTaskInfoById(taskId);
    if (taksInfo == nil) then return; end

    local group = taksInfo.group;

    if (g_lglobal.tChritmasTaskData ~= nil) and group == 103 then
        -- 圣诞充值
        for k, v in pairs(g_lglobal.tChritmasTaskData.tIds) do
            if (v == taskId) then
                g_lglobal.tChritmasTaskData.tProgress[k] = progree;
                break;
            end
        end
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_REFSDCZ);
    end

    if (g_lglobal.tKingPvpTaskData ~= nil) and(group == 85 or group == 100 or group == 108) then
        -- 天梯每日
        for k, v in pairs(g_lglobal.tKingPvpTaskData.tIds) do
            if v == taskId then
                g_lglobal.tKingPvpTaskData.tProgress[k] = progree;
                break;
            end
        end
    end

    -- 活动
    if (self:lIsActivity(group) == true) then
        local isRef = false;
        -- 累计充值奖
        if (group == 80) or(group == 109) or(group == 110) then
            isRef = true;
            if (g_lglobal.tActivityTaskData ~= nil) then
                for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
                    if (v == taskId) then
                        g_lglobal.tActivityTaskData.tProgress[k] = progree;
                        break;
                    end
                end
            end
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_AXRIVITYREF);
            -- 累计消耗奖
        elseif (group == 81) then
            isRef = true;
            g_lglobal.iMySubDaim = progree;
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_AXRIVITYREF);
            -- 即时购买
        elseif (group == 84) then
            if (g_lglobal.tActivityTaskData ~= nil) then
                for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
                    if v == taksInfo.id then
                        g_lglobal.tActivityTaskData.tProgress[k] = progree;
                        if (progree >= taksInfo.finishNum) then
                            g_lglobal.tActivityTaskData.tStatus[k] = 3;
                        end
                        break;
                    end
                end
            end
            -- 连续充值
        elseif (group == 101) then
            if (g_lglobal.tActivityTaskData ~= nil) then
                for k, v in pairs(g_lglobal.tActivityTaskData.tIds) do
                    if (v == taskId) then
                        g_lglobal.tActivityTaskData.tProgress[k] = progree;
                        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_UPDATA_HERO_RE);
                        break;
                    end
                end
            end
        end

        if (isRef == true) then
            local countClass = LCountRedDot.new();
            countClass:refGitsData();
        end
    end
end

-- 根据职位id 获取公会对应的 等级
function LGlobal:lGetGuildRoleLevel(roleId)
    for k, v in pairs(g_lglobal.tGuildRole) do
        if (v.id == roleId) then
            return v.level;
        end
    end
    return 0;
end

-- 全局获取玩家是否有公会相应的权限      职位id           权限值
function LGlobal:lIsHaveGuildPermission(roleId, iPermission)

    local data32 = { };
    for i = 1, 32 do
        data32[i] = 2 ^(32 - i);
    end

    local b2d = function(arg)
        local nr = 0
        for i = 1, 32 do
            if arg[i] == 1 then
                nr = nr + 2 ^(32 - i)
            end
        end
        return nr
    end

    local d2b = function(arg)
        local tr = { }
        for i = 1, 32 do
            if arg >= data32[i] then
                tr[i] = 1
                arg = arg - data32[i]
            else
                tr[i] = 0
            end
        end
        return tr
    end

    local _and = function(a, b)
        local op1 = d2b(a)
        local op2 = d2b(b)
        local r = { }

        for i = 1, 32 do
            if op1[i] == 1 and op2[i] == 1 then
                r[i] = 1
            else
                r[i] = 0
            end
        end
        return b2d(r)
    end

    for k, v in pairs(g_lglobal.tGuildRole) do
        if (v.id == roleId) then
            if _and(v.right, iPermission) ~= 0 then
                return true;
            else
                return false;
            end
        end
    end
    return false;
end

-- 检测是否是公会相关的id
function LGlobal:lIsGuildId(id)
    -- 公会抽奖
    if (id == g_lglobal.SCENEID_GUILD_ROULETTE) or
        -- 公会商店
        (id == g_lglobal.SCENEID_GUILDMALL) or
        -- 公会女神
        (id == g_lglobal.SCENEID_GUILDGODDESS) or
        -- 公会竞技
        (id == g_lglobal.SCENEID_GUILD_PVP) or
        -- 公会选择英雄外装界面
        (id == g_lglobal.SCENEID_GUILD_SELECTHERO) or
        -- 公会列表
        (id == g_lglobal.SCENEID_GUILDLIST) or
        -- 公会信息
        (id == g_lglobal.SCENEID_GUILDINFO) or
        -- 公会
        (id == g_lglobal.SCENEID_GUILD) or
        -- 公会竞技
        (id == g_lglobal.SCENEID_GUILD_PVP) or
        -- 任务
        (id == g_lglobal.SCENEID_TASK)
    then
        return true;
    else
        return false;
    end
end

-- 获取公会竞技战斗力
function LGlobal:lGetGuildPvpFightPower(teamIds)
    local fightPower = 0;
    -- 自己的战斗力
    local fight = g_lglobal:getAccount():getPlayer():getFighting();

    local teamIndex = 1;

    for i = 1, #teamIds do
        if teamIds[i] > 0 then
            -- 不是队长加自己战斗力的一办
            if teamIndex == 1 then
                fightPower = fightPower + g_lglobal:getAccount():getMyPretendFight(teamIds[i]) + fight;
            else
                fightPower = fightPower + g_lglobal:getAccount():getMyPretendFight(teamIds[i]) + math.floor(fight / 2);
            end

            teamIndex = teamIndex + 1;
        end
    end
    return fightPower;
end

function LGlobal:lRefGuilPvpTimes()
    -- 减剩余次数
    if g_lglobal.tGuildListCache ~= nil then
        g_lglobal.tGuildListCache.tTreetimes[1] = g_lglobal.tGuildListCache.tTreetimes[1] -1;
    end
end

-- 设置公会活跃度
function LGlobal:lSetGuildAtivityValue(value)
    if g_lglobal.pMyGuildInfo == nil then
        return;
    end
    g_lglobal.pMyGuildInfo:lSetGuildAtivity(value);
end

-- 设置公会魂石（正值增加，负值减少）
function LGlobal:lSetGuildSoulStone(val)
    if g_lglobal.pMyGuildInfo == nil then
        return;
    end
    g_lglobal.pMyGuildInfo:lSetSoulStone(val);
end

-- 设置公会贡献度（正值增加，负值减少）
function LGlobal:lSetGuildProsperous(val)
    if g_lglobal.pMyGuildInfo == nil then
        return;
    end
    g_lglobal.pMyGuildInfo:lSetGuildProsperous(val);
end

-- 获取公会等级
function LGlobal:lGetGuildLevel()
    if g_lglobal.pMyGuildInfo == nil then
        return;
    end
    return g_lglobal.pMyGuildInfo:lGetGuildLevel();
end
-- 去到春节活动界面
function LGlobal:lGotoChristmasEntrance()
    if (g_lglobal.tConfig.IS_SHOW_AV == true) then
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE, nil);
    else
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
    end
    return true;
end
-- 获取抽奖免费次数
function LGlobal:lGetRoulettFreeTimes()
    return self.iRoulettFreeTimes;
end

-- 校验背包数据
function LGlobal:lCheckBageData()

end

function LGlobal:addGetGuildInfoNetEvent()
    g_lgameLogic:AddNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo);
end

function LGlobal:removeGuildInfoNetEvent()
    g_lgameLogic:removeNetEventListener(MAIN_GUILD, GUILD_GetGuildInfo);
end

function LGlobal:lCallBackFrame()
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_CALLBACKSHOW);
end

function LGlobal:addGetPretendNetEvent()
    g_lgameLogic:AddNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
end

function LGlobal:removeGetPretendNetEvent()
    g_lgameLogic:removeNetEventListener(MAIN_TRATE, TRATE_BuyPretendOk);
end

function LGlobal:addGetPetNetEvent()
    g_lgameLogic:AddNetEventListener(MAIN_PET, PET_GetPetOk);
end

function LGlobal:removeGetPetNetEvent()
    g_lgameLogic:removeNetEventListener(MAIN_PET, PET_GetPetOk);
end

-- 公会战报名监听
function LGlobal:addStartGuildMatch()
    g_lgameLogic:AddNetEventListener(MAIN_GUILD, GUILD_StartGuildMatch);
end

function LGlobal:removeStartGuildMatch()
    g_lgameLogic:removeNetEventListener(MAIN_GUILD, GUILD_StartGuildMatch);
end

-- 设置是否在物品信息了显示数量
function LGlobal:lSetIsShowTitleNum(isShow)
    g_lglobal.isShowTitleNum = isShow;
end

-- 抽奖面板是否显示数量
function LGlobal:lIsRouletteTipShowNum(id, itype, parentTag)

    if (g_lglobal.isShowTitleNum == false) then
        return true;
    end

    -- 宠物不显示
    if (itype == 17) or(itype == 41) then
        return true;
    end

    if (id == 29004) or(id == 29000) then
        return true;
    end


    -- 抽奖页面
    if (parentTag == 63) then
        if (id == 961 or id == 27 or id == 958) then
            return true
        else
            return false
        end
        -- 签到页面
    elseif (parentTag == 50) then
        if (itype == 20) then
            if (id == 964 or id == 965 or id == 966 or id == 967 or id == 968) then
                return true
            else
                return false
            end

        else
            if (id == 27 or id == 26) then
                return true
            end
            return false
        end
        -- 其他页面的金币和砖石和体力
    else
        if (id == 26 or id == 27 or id == 9) then
            return true;
        end
        return false;

    end

end


function LGlobal:lOnSdkCall(params)
    -- cclog("lOnSdkCall params = %s", params);
    CCApplication:sharedApplication():callJavaMethod(10004, params)
    local arrSdkParams = string.split(params, '|');
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    -- cclog("lOnSdkCall params = %s", params);
    -- cclog("lOnSdkCall arrSdkParams[1] = %s", arrSdkParams[1]);
    if (arrSdkParams[1] == "giftCodeSuccess") then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_DEIHUANG_SUCCESS"));
    elseif (arrSdkParams[1] == "giftCodeError") then
        DNDUiHelper:showMessage(g_lglobal:getClientText("E_DEIHUANG_FAIL_B"));
    elseif (arrSdkParams[1] == "vnChargeRequest") then
        DNDLogManager:shareInstance():logChargeRequest(arrSdkParams[2], "", arrSdkParams[3], "VN", arrSdkParams[4], 4);
    elseif (arrSdkParams[1] == "showExitGameDialog") then
        -- CCApplication:sharedApplication():callJavaMethod(10004, "sdkmode = " .. sdkmode);
        if (sdkmode == "TW") then
            if g_lglobal:lIsOnBackGotoIsland() == false then
                -- CCApplication:sharedApplication():callJavaMethod(10004, "back false");
                g_lglobal:lGotoScene(g_lglobal.SCENEID_QUIT_GAME, nil);
            else
                g_lglobal:lCallJavaSdkFun(10002, "EXITGAME_DIALOG_CANCEL");
            end
        else
            -- CCApplication:sharedApplication():callJavaMethod(10004, "back TRUE");
            g_lglobal:lGotoScene(g_lglobal.SCENEID_QUIT_GAME, nil);
        end
    elseif (arrSdkParams[1] == "getPriceSuccess") then
        local len = table.length(arrSdkParams)
        local productIds = ""
        local prices = ""

        -- CCApplication:sharedApplication():callJavaMethod(10004, "getPriceSuccess data len:" .. len)

        if (len < 2) then return end


        for i = 2, len do
            local product = string.split(arrSdkParams[i], ":")
            local splitB = "|"
            if (i == len) then
                splitB = ""
            end
            if (table.length(product) == 2) then
                productIds = productIds .. product[1] .. splitB
                prices = prices .. product[2] .. splitB
            end
        end
        -- CCApplication:sharedApplication():callJavaMethod(10004, "productIds:" .. productIds)
        -- CCApplication:sharedApplication():callJavaMethod(10004, "prices:" .. prices)
        g_lglobal:lSaveProductData(productIds, prices, '')
        -- CCApplication:sharedApplication():callJavaMethod(10004, "getPriceSuccess end")
    elseif (arrSdkParams[1] == "getAreaCodeSuccess") then
        if (arrSdkParams[3] ~= nil and arrSdkParams[2] ~= nil) then
            g_lglobal:lIosSaveLoccaleInfo(arrSdkParams[3] .. '-' .. arrSdkParams[2], arrSdkParams[3], arrSdkParams[2])
        end
    elseif (arrSdkParams[1] == "buyingSuccess") then
        CCApplication:sharedApplication():callJavaMethod(10004, "gbuyingSuccess" .. params)

        -- receipt      签名
        -- productId    套餐ID
        -- tId          订单ID
        -- purchaseData google play返回数据
        productId = arrSdkParams[2]
        tId = arrSdkParams[3]
        receipt = arrSdkParams[4]
        purchaseData = arrSdkParams[5]
        g_lglobal:lSendIosPayData(receipt, productId, tId, purchaseData)
    elseif (arrSdkParams[1] == "showGameLoginDialog") then
        -- 登录失败后java回调lua重新显示登录窗口
        CCApplication:sharedApplication():callJavaMethod(10004, "MSG_SDK_SHOWLOGIN");
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_SHOWLOGIN);
    elseif (arrSdkParams[1] == "logoutOnUserCenter") then
        -- SDK退出登录后java回调lua跳转到第一个场景
        g_lglobal:lOnSdkLogout();
    elseif (arrSdkParams[1] == "removeGameLoginDialog") then
        -- SDK登录成功后java回调lua移除游戏的登录界面
        CCApplication:sharedApplication():callJavaMethod(10004, "MSG_SDK_REMOVELOGIN");
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_REMOVELOGIN);
    elseif (arrSdkParams[1] == "boundAccount") then
        CCApplication:sharedApplication():callJavaMethod(10004, "boundAccount");
        g_lglobal:lCheckFBId(arrSdkParams[2]);
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_ACCOUNRBOUND);
    elseif (arrSdkParams[1] == "removeBoundAccountDialog") then
        -- 绑定账号成功后移除绑定界面
        CCApplication:sharedApplication():callJavaMethod(10004, "removeBoundAccountDialog");
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_HIDETl);
    elseif (arrSdkParams[1] == "showBoundAccountDialog") then
        -- 显示绑定账号界面
        CCApplication:sharedApplication():callJavaMethod(10004, "showBoundAccountDialog");
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_SHOWTL);
    elseif (arrSdkParams[1] == "sendInvitedFriendMsgToGame") then
        -- Android发送邀请人的信息到游戏
        -- CCApplication:sharedApplication():callJavaMethod(10004, "sendInvitedFriendMsgToGame");
        -- CCApplication:sharedApplication():callJavaMethod(10004, "id = " .. arrSdkParams[2]);
        -- CCApplication:sharedApplication():callJavaMethod(10004, "areaId = " .. arrSdkParams[3]);
        g_lglobal:lSendFriendData(arrSdkParams[2], arrSdkParams[3]);
    elseif (arrSdkParams[1] == "showGameHintMsg") then
        CCApplication:sharedApplication():callJavaMethod(10004, "ClientText = " .. arrSdkParams[2]);
        DNDUiHelper:showMessage(g_lglobal:getClientText(arrSdkParams[2]));
    elseif (arrSdkParams[1] == "VNSDK-LoginSuccess") then
        -- CCApplication:sharedApplication():callJavaMethod(10004, " VNSDK-LoginSuccess ");
        g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_SDK_VNLOFIN);
    elseif (arrSdkParams[1] == "VN-InvitedFriend") then
        -- CCApplication:sharedApplication():callJavaMethod(10004, "VN-InvitedFriend : " .. arrSdkParams[2] .. " DNDUtil:getAreaId() : " .. DNDUtil:getAreaId());
        local inviteNum = tonumber(arrSdkParams[2]);
        if inviteNum < 5 then
            DNDUiHelper:showMessage("Bạn cần mời tối thiểu 5 người", 2);
        else
            g_lglobal:lSendFriendData(inviteNum, DNDUtil:getAreaId());
        end

    end

end
-- SDK退出登录
function LGlobal:lOnSdkLogout()
    -- cclog("LGlobal:lOnSdkLxxogout");
    g_lglobal:setAccountLogined(0);
    g_lglobal:gotoFirstScene();
    -- cclog("g_lglobal:getNowSceneTag() = " .. g_lglobal:getNowSceneTag());
    -- cclog("g_lglobal.SCENEID_CHOOSEACCOUNT = " .. g_lglobal.SCENEID_CHOOSEACCOUNT);
    --[[if (g_lglobal:getNowSceneTag() ~= g_lglobal.SCENEID_CHOOSEACCOUNT) then
        cclog("LGlobal:lOnSdkLogout  gotoFirstScene");
        g_lglobal:gotoFirstScene();
    end--]]

end
-- SDK充值接口
function LGlobal:lOnSdkPayment()
    -- cclog("LGlobal:lOnSdkPayment");
    local pPlayer = g_lglobal:getAccount():getPlayer();
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    if (sdkmode == "VN") then
        self:lCallJavaSdkFun(2, pPlayer:getPlayerId() .. "|" .. DNDUtil:getServerId());
    end

    -- cclog("LGlobal:lOnSdkPayment finish");
    -- self:onSdkPayment();
end

function LGlobal:lCheckReLoginScene()
    --[[
    local scene = CCDirector:sharedDirector():getRunningScene();
    local sceneId = scene:getTag();
    if  sceneId == -1 or
        sceneId == g_lglobal.SCENEID_PVEGAMESCENE or
        sceneId == g_lglobal.SCENEID_PVPGAMESCENE or
        sceneId == g_lglobal.SCENEID_PVE_GAMEFRONT or
        sceneId == g_lglobal.SCENEID_PVP_GAMEFRONT or
        sceneId == g_lglobal.SCENEID_PVP_LOADING or
        sceneId == g_lglobal.SCENEID_PVEWBOSSBATTILELOADING or
        sceneId == g_lglobal.SCENEID_GVEBATTLELOADING or
        sceneId == g_lglobal.SCENEID_WBATTILELOADING or
        sceneId == g_lglobal.SCENEID_LOADINGPVE or
        sceneId == g_lglobal.SCENEID_GUILDLOADING or
        sceneId == g_lglobal.SCENEID_PVP_LOADING2 or
        sceneId == g_lglobal.SCENEID_LOGIN or
        sceneId == g_lglobal.SCENEID_CHOOSEACCOUNT or
        sceneId == g_lglobal.SCENEID_PVP then
        return false;
    end
    --]]
    return false;
end

function LGlobal:lOnSdkPaymentWithParams(itemId, params)
    local rechargeInfo = g_lglobal:getRechargeInfoById(itemId);
    -- 购买的道具名称
    local itemName = "";
    if (rechargeInfo.diamond ~= 0) then
        itemName = rechargeInfo.diamond .. rechargeInfo.name;
    else
        itemName = rechargeInfo.name;
    end
    -- CCApplication:sharedApplication():callJavaMethod(10004,"itemName = " .. itemName);
    -- local itemName = rechargeInfo.diamond .. rechargeInfo.name;
    local pPlayer = g_lglobal:getAccount():getPlayer();

    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    if (sdkmode == "KZ") then
        self:lCallJavaSdkFun(2, params .. "|" .. itemId .. "|" .. itemName .. "|" .. itemName .. "|" .. "1");
    elseif (sdkmode == "QH") then
        self:lCallJavaSdkFun(2, params .. "|" .. itemName .. "|" .. itemId .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerId());
    elseif (sdkmode == "BD") then
        self:lCallJavaSdkFun(2, params .. "|" .. itemName);
    elseif (sdkmode == "UC") then
        self:lCallJavaSdkFun(2, params .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerId());
    elseif (sdkmode == "MI") then
        self:lCallJavaSdkFun(2, params .. "|" .. self:lGetCurServerName() .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. pPlayer:getVipLevel() .. "|" .. pPlayer:getGuildName() .. "|" .. pPlayer:getTickets());
    elseif (sdkmode == "YJ") then
        self:lCallJavaSdkFun(2, params .. "|" .. itemName .. "|" .. "1");
    elseif (sdkmode == "OAS") then
        self:lCallJavaSdkFun(2, params .. "|" .. itemId);
    end
end

function LGlobal:lBindClass(classKey, ...)
    local cls = self.tBindClass[classKey]
    if nil == cls then
        cls = _G[classKey].new()

        clscast(cls, "CCObject"):retain()
        self.tBindClass[classKey] = cls
    end
    cls:lInit(...)
end

function LGlobal:lUnBindClass(classKey)
    local cls = self.tBindClass[classKey]
    if nil ~= cls then
        CC_SAFE_RELEASE(clscast(cls, 'CCObject'))
        cls = nil
        self.tBindClass[classKey] = nil
    end
end

-- C++调用java
function LGlobal:lCallJavaSdkFun(funType, params)
    -- cclog("LGlobal:lCallJavaSdkFun");
    CCApplication:sharedApplication():callJavaMethod(funType, params);
end
function LGlobal:lSdkShareOnUpdateBagCache(itemId)
    local pGoods = g_lglobal:getOriginalGoodsById(itemId);
    local pPlayer = g_lglobal:getAccount():getPlayer();
    -- 英雄职业ID
    local iJobType = pPlayer:getJobType();

    -- 翅膀获得分享,MainType相同只分享一次
    if (pGoods.type == g_lglobal.tConstant['ITEM_TYPE_WING']) then
        self:lSdkShareByType(1, 1, "shareWing", 0);
    end

    -- 紫装及以上装备获得启动分享
    -- cclog("pGoods name = "..pGoods.name);
    if (pGoods ~= nil and pGoods.border >= 5 and pGoods.bag_type == 1) then
        self:lSdkShareByType(11, iJobType, "ziSeZhuangBeiJiYiShang", 1);
    end
end

-- 神器10
function LGlobal:lSdkShareArtifact(itemId)
    self:lSdkShareByType(10, itemId, "ArtifactShare", 1);
end
-- 排行榜进前10分享
function LGlobal:lSdkShareMyRanking(currentRanking)
    local pPlayer = g_lglobal:getAccount():getPlayer();
    local shareSign = "SH" .. "A" .. pPlayer:getPlayerId() .. "HeroRanking";
    local oldRanking = DNDUiHelper:getIntegerForKey(shareSign);
    DNDUiHelper:setIntegerForKey(shareSign, currentRanking);
    if (currentRanking > 0 and currentRanking <= 10) then
        if (oldRanking > 10) then
            self:lSdkShareByType(12, 1, "heroShareRanking", 0);
        end
    end
end

-- 检测是否需要显示分享按钮
function LGlobal:lCheckShowSdkShare(iMainType, iSubType, targetValue, shareType, pImgFbshare, paramsValue)
    pImgFbshare:setOpacity(0)
    local tShareData = self:lCheckSdkShare(iMainType, iSubType, targetValue, shareType, false)

    if nil ~= tShareData and #tShareData > 0 then
        -- 取分享数据
        local eventId = math.random(1, #tShareData)
        eventData = tShareData[eventId]

        local isShare = false
        local callback = function(pSender, iType)
            if iType ~= TOUCH_EVENT_ENDED or true == isShare then return end

            isShare = true
            if nil == paramsValue then paramsValue = "default" end
            self:lSdkShareByTypeWithParams(iMainType, iSubType, paramsValue, targetValue, shareType, eventData)
            -- 记录分享信息到本地
            self:lCheckSdkShare(iMainType, iSubType, targetValue, shareType, true)

            _.setVisible(pSender, false)
        end

        -- 特效
        local pNumber = LabelBMFont:create()
        local pEffect = DNDSprite:create()
        pEffect:registerCCBNodeObject("txtShu", pNumber)
        DNDUiHelper:createCCBEffect("ui_fb_share.ccbi", pEffect)
        _.setScale(pEffect, 0.9)
        _.addNode(pImgFbshare, pEffect)
        -- 显示物品数量
        local pA = clscast(pNumber:getUserObject(), 'CCLabelBMFont')
        pA:setString(tostring(eventData.item_num))

        _.bindEvent(pImgFbshare, callback)
        pImgFbshare:setVisible(true)
    else
        pImgFbshare:setVisible(false)
    end
end

-- 检测是否需要分享
function LGlobal:lCheckSdkShare(iMainType, iSubType, targetValue, shareType, isSave)
    if g_lglobal.tViewFBe == nil then return end;
    local pPlayer = g_lglobal:getAccount():getPlayer();
    local arrShareEvent = { };
    local shareSign = "SHA" .. pPlayer:getPlayerId();
    local curLocal = g_lglobal:getLocal()

    for k, v in pairs(g_lglobal.tViewFBe) do
        if v.type == iMainType and v.sub_type == iSubType and v.area == curLocal then
            table.insert(arrShareEvent, v);
        end
    end
    -- 若无事件则返回
    if #arrShareEvent == 0 then return nil end;

    -- 是否保存数据
    isSave = nil == isSave and true or isSave
    local isShare = true
    local shareKey = shareSign .. "A" .. iMainType .. "A" .. iSubType;
    local shareVal = DNDUiHelper:getStringForKey(shareKey);
    targetValue = targetValue .. "";

    if (shareType == 0) then
        -- 只分享一次
        if (shareVal ~= "") then
            cclog("lSdkShareByTypeWithParams already shared");
            isShare = false
        else
            if true == isSave then
                DNDUiHelper:setStringForKey(shareKey, targetValue);
            end
        end
    elseif (shareType == 1) then
        -- 每次调用都分享

    elseif (shareType == 2) then
        -- 当target不存在时不进行分享,targetValue改变时进行分享
        if true == isSave then
            DNDUiHelper:setStringForKey(shareKey, targetValue);
        end

        if (shareVal == targetValue or shareVal == "") then
            isShare = false
        end

    elseif (shareType == 3) then
        -- 当targetValue改变时进行分享
        if (shareVal == targetValue) then
            isShare = false
        else
            if true == isSave then
                DNDUiHelper:setStringForKey(shareKey, targetValue);
            end
        end

    elseif (shareType == 4) then
        -- 用于重设targetValue值,不进行分享.
        if true == isSave then
            DNDUiHelper:setStringForKey(shareKey, targetValue);
        end
        isShare = false

    elseif (shareType == 5) then
        -- MainType相同的分享只分享一次.
        local sKey = shareSign .. "A" .. iMainType;
        local val = DNDUiHelper:getStringForKey(sKey);
        if (val ~= "") then
            isShare = false
        else
            if true == isSave then
                DNDUiHelper:setStringForKey(sKey, targetValue);
            end
        end
    elseif shareType == 6 then
        -- 每天分享一次
        local sKey = shareSign .. "A" .. iMainType
        local val = DNDUiHelper:getStringForKey(sKey)
        local today = os.date("%Y-%m-%d", g_lglobal.iSysTime)
        if val ~= "" and val == today then
            isShare = false
        else
            if true == isSave then
                DNDUiHelper:setStringForKey(sKey, today)
            end
        end
    elseif shareType == 7 then
        -- 没有包含targetValue时分享（例如领养宠物时，只分享之前没领养过的宠物）
        local iS = string.find(shareVal, targetValue)
        if nil ~= iS and iS > 0 then
            isShare = false
        else
            if true == isSave then
                targetValue = shareVal .. "|" .. targetValue
                DNDUiHelper:setStringForKey(shareKey, targetValue);
            end
        end
    end

    return(true == isShare and arrShareEvent or nil)
end

-- 根据类型和子类型来进行分享
function LGlobal:lSdkShareByType(iMainType, iSubType, targetValue, shareType, eventData)
    local pPlayer = g_lglobal:getAccount():getPlayer();
    local shareSign = "SH" .. "A" .. pPlayer:getPlayerId() .. "AcurrentTime";
    local lastTime = DNDUiHelper:getIntegerForKey(shareSign);
    local currentTime = os.time();
    local dTime = currentTime - lastTime;
    DNDUiHelper:setIntegerForKey(shareSign, currentTime);
    if (dTime < 10) then
        return;
    end
    self:lSdkShareByTypeWithParams(iMainType, iSubType, "default", targetValue, shareType, eventData);
end

-- 根据类型和子类型来进行分享 
function LGlobal:lSdkShareByTypeWithParams(iMainType, iSubType, paramsValue, targetValue, shareType, eventData)
    local tE = eventData

    if nil == eventData then
        local arrShareEvent = self:lCheckSdkShare(iMainType, iSubType, targetValue, shareType)

        if nil ~= arrShareEvent and #arrShareEvent > 0 then
            local eventId = math.random(1, #arrShareEvent);
            tE = arrShareEvent[eventId];
        end
    end

    if nil ~= tE then
        local title = tE.title;
        local description = tE.description;

        if paramsValue ~= "default" then
            description = string.format(tE.description, paramsValue);
        end
        -- description = string.gsub(description,",","，");
        -- title = string.gsub(title,",","，");
        -- self:lOnSdkShare(tE.pic, title, description, tE.linkage, tE.type, tE.sub_type, targetValue, shareType);
        self:lOnSdkShare(tE.pic, title, description, tE.linkage);
        -- 分享请求奖励
        local pData = LNetGetReward.new()
        pData.iRewardType = 10
        pData.iTaskId = tE.id
        lSend(pData, self, false)
    end
end

-- 需要内置判断的接口
-- sdk分享接口
function LGlobal:lOnSdkShare(imageUri, title, description, contentUrl)
    cclog("LGlobal:lOnSdkShare");
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    if (sdkmode == "VN") or(sdkmode == "TW") or(sdkmode == "OAS") or(sdkmode == "JP") or(sdkmode == "RUS") or(sdkmode == "HK") then
        local splitChar = "|";
        self:lCallJavaSdkFun(10, imageUri .. splitChar .. title .. splitChar .. description .. splitChar .. contentUrl);
    end
end
function LGlobal:lOnSdkGiftCode(giftCode)
    local pPlayer = g_lglobal:getAccount():getPlayer();
    self:lCallJavaSdkFun(11, DNDUtil:getServerId() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. giftCode);
end
-- 显示SDK控件
function LGlobal:lOnSdkShowWidget()
    -- cclog("LGlobal:lOnSdkShowWidget");
    -- cclog("DNDUtil:getServerId() = " .. DNDUtil:getServerId());
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    -- if (sdkmode ~= "NOSDK") then
    local pPlayer = g_lglobal:getAccount():getPlayer();
    self:lCallJavaSdkFun(4, DNDUtil:getServerId() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerCurLevel());
    -- end
end
-- 隐藏SDK控件
function LGlobal:lOnSdkHideWidget()
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    -- if (sdkmode ~= "NOSDK") then
    self:lCallJavaSdkFun(7, "hideWidget");
    -- end
end

function LGlobal:lOnBtnAddDiamondClick()
    -- cclog("LGlobal:lOnBtnAddDiamondClick");
    g_lglobal:lGotoScene(g_lglobal.SCENEID_RECHARGE, nil);
end
-- SDK登录传参
function LGlobal:lOnSdkLogin(loginInfo)
    -- cclog("LGlobal:lOnSdkLogin");
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    -- if (sdkmode ~= "NOSDK") then
    local arrLoginData = string.split(loginInfo, ',');
    if (table.getn(arrLoginData) == 3 and arrLoginData[3] == "switchAccount") then
        g_lglobal:lOnSdkLogout();
    end
    local account = g_lglobal:getAccount();
    if (sdkmode == "HK") then
        clscast(account, 'DNDAccount'):setAccount(arrLoginData[1], arrLoginData[2] .. "," .. arrLoginData[3] .. "," .. arrLoginData[4]);
    else
        clscast(account, 'DNDAccount'):setAccount(arrLoginData[1], arrLoginData[2]);
    end

    -- cclog("arrLoginData[1] = " .. arrLoginData[1] .. " arrLoginData[2] = " .. arrLoginData[2]);
    -- g_lglobal:lGotoScene(g_lglobal.SCENEID_LOGIN, nil);

    -- end

end

function LGlobal:lEfunRequestEvent(eventType)

    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    local pPlayer = g_lglobal:getAccount():getPlayer();
    if (sdkmode ~= "ID") then return; end
    local application = CCApplication:sharedApplication();
    application:callJavaMethod(10004, "LGlobal:lEfunRequestEvent");

    local nowSceneTag = g_lglobal:getNowSceneTag();
    local strUrl = "type=cpsdk&serverCode=" .. DNDUtil:getServerId();
    local sharedUserObj = CCUserDefault:sharedUserDefault();
    if CC_TARGET_PLATFORM == CC_PLATFORM_IOS then
        local idfa = sharedUserObj:getStringForKey("IDIOSIDFA");
        local idiosUid = sharedUserObj:getStringForKey("IDIOSUID");
        local phoneModel = DNDUtil:getDevModel();
        local osVersion = DNDUtil:getSystemVersion();
        if (idfa == nil) then idfa = ""; end
        if (idiosUid == nil) then idiosUid = ""; end
        if (phoneModel == nil) then phoneModel = ""; end
        if (osVersion == nil) then osVersion = ""; end
        strUrl = strUrl .. "&gameCode=iddyxios&idfa=" .. idfa .. "&uid=" .. idiosUid .. "&phoneModel=" .. phoneModel .. "&osVersion=" .. osVersion;
    elseif CC_TARGET_PLATFORM == CC_PLATFORM_ANDROID then
        local imei = sharedUserObj:getStringForKey("IDANDROIDIMEI");
        local androidid = sharedUserObj:getStringForKey("IDANDROIDDEVID");
        local advertisingid = sharedUserObj:getStringForKey("IDANDROIDGOOGLEID");
        local uid = sharedUserObj:getStringForKey("IDANDROIDEFUNID");
        local phoneModel = sharedUserObj:getStringForKey("IDANDROIDPHONEMODE");
        local osVersion = sharedUserObj:getStringForKey("IDANDROIDOSVERSION");
        if (imei == nil) then imei = ""; end
        if (androidid == nil) then androidid = ""; end
        if (advertisingid == nil) then advertisingid = ""; end
        if (uid == nil) then uid = ""; end
        if (phoneModel == nil) then phoneModel = ""; end
        strUrl = strUrl .. "&gameCode=iddyx&imei=" .. imei .. "&androidid=" .. androidid .. "&advertising_id=" .. advertisingid .. "&uid=" .. uid .. "&phoneModel=" .. phoneModel .. "&osVersion=" .. osVersion;
    end

    strUrl = strUrl .. "&roleId=" .. pPlayer:getPlayerId() .. "&roleName=" .. pPlayer:getPlayerName();
    if eventType == "roleLevel" then
        strUrl = strUrl .. "&parentEvent=role&childEvent=upgradeRole";
    elseif eventType == "logoutRole" then
        strUrl = strUrl .. "&parentEvent=role&childEvent=logoutRole";
    elseif eventType == "finishguide" then
        strUrl = strUrl .. "&parentEvent=newRole&childEvent=finishguide";
    elseif nowSceneTag == g_lglobal.SCENEID_CREATEACTOR then
        strUrl = strUrl .. "&parentEvent=newRole&childEvent=createdRole";
    elseif nowSceneTag == g_lglobal.SCENEID_SELECTACTOR then
        strUrl = strUrl .. "&parentEvent=role&childEvent=loginRole";
    end

    strUrl = strUrl .. "&roleLevel=" .. pPlayer:getPlayerCurLevel();
    local temp = string.gsub(strUrl, "([^%w%.%- ])", function(c) return string.format("%%%02X", string.byte(c)) end)
    local encodeUrl = string.gsub(temp, " ", "+");
    local requestUrl = "http://ad.efun.com/ads_events.shtml?" .. encodeUrl;
    application:callJavaMethod(10004, "requestUrl = " .. requestUrl);

    local pHttpConnect = HttpConnection:create(requestUrl);
    pHttpConnect:synConnectUrl();
end


function LGlobal:lOnSdkSelectServer()
    -- cclog("LGlobal:lOnSdkSelectServer");
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    local pPlayer = g_lglobal:getAccount():getPlayer();

    g_lglobal:lEfunRequestEvent("role");

    if (sdkmode == "VN") then
        self:lCallJavaSdkFun(5, DNDUtil:getServerId() .. "");
    elseif (sdkmode == "UC") then
        self:lCallJavaSdkFun(5, self:lGetCurServerName() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerName() .. "|" .. DNDUtil:getServerId() .. "|" .. pPlayer:getPlayerCurLevel());
    elseif (sdkmode == "KZ") then
        self:lCallJavaSdkFun(5, pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. DNDUtil:getServerId() .. "|" .. self:lGetCurServerName() .. "|" .. pPlayer:getTickets() .. "|" .. pPlayer:getVipLevel() .. "|" .. pPlayer:getGuildName());
    elseif (sdkmode == "YJ") then
        self:lCallJavaSdkFun(5, pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. DNDUtil:getServerId() .. "|" .. self:lGetCurServerName());
    elseif (sdkmode == "OAS") then
        self:lCallJavaSdkFun(5, DNDUtil:getServerId() .. "|" .. self:lGetCurServerName() .. "|" .. "all" .. "|" .. pPlayer:getPlayerName() .. "|" .. pPlayer:getPlayerId());
    elseif (sdkmode == "HK") then
        self:lCallJavaSdkFun(5, DNDUtil:getServerId() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. pPlayer:getPlayerName());
    elseif (sdkmode == "ID") then
        self:lCallJavaSdkFun(5, DNDUtil:getServerId() .. "|" .. pPlayer:getPlayerId() .. "|" .. pPlayer:getPlayerCurLevel() .. "|" .. pPlayer:getPlayerName());
    end
end


function LGlobal:lOnPayGetAgentOrderUrl()
    local orderUrl = "http://" .. LConnectCenter:lGetIp() .. ":" .. LConnectCenter:lGetPort() .. "/cn/kongzhongchannel";
    -- return orderUrl;
    -- orderUrl = "http://127.0.0.1:7887/cn/kongzhongchannel";
    return orderUrl;
end


function LGlobal:lAppsFlyerTrack(params)
    CCApplication:sharedApplication():callJavaMethod(10004, "lAppsFlyerTrack : " .. params);
    local arrParams = string.split(params, '|');
    if arrParams[1] == "Tutorial" then
        -- 引导数据采集
        local newTeachId = arrParams[2];
        local newTeachName = nil;
        for k, v in pairs(self.tNewTeachIdToName) do
            if g_lglobal[k] ~= nil then
                local gNewTeachId = g_lglobal[k] .. "";
                if gNewTeachId == newTeachId then
                    newTeachName = v;
                    break;
                end
            end
        end
        if newTeachName ~= nil then
            local newTeachCacheKey = "" .. g_lglobal:getAccount():getPlayer():getPlayerId() .. newTeachName;
            local areadlyLogFlag = DNDUiHelper:getStringForKey(newTeachCacheKey);
            if areadlyLogFlag == nil or areadlyLogFlag == "" then
                DNDUiHelper:setStringForKey(newTeachCacheKey, "Flag");
                CCApplication:sharedApplication():callJavaMethod(10004, "lAppsFlyerTrack : newTeachName = " .. newTeachName);
                CCApplication:sharedApplication():callJavaMethod(150, "tutorial:" .. newTeachName .. "|player_id|" .. g_lglobal:getAccount():getPlayer():getPlayerId());
            end
        end
    elseif arrParams[1] == "pveprogress" and arrParams[2] ~= nil then
        CCApplication:sharedApplication():callJavaMethod(150, "pve_progress:" .. arrParams[2] .. "|player_id|" .. g_lglobal:getAccount():getPlayer():getPlayerId());
    end
end


-- DNDAccount的_OnUpdatePlayerAttributeCallback会回调此方法
function LGlobal:lLogUpdateAttributeNums(itemId, itemNums, currentSceneId)
    local strSceneName = nil;
    if (currentSceneId == -1) then currentSceneId = iLogCurrentSceneId; end
    for k, v in pairs(self.tSceneIdToName) do
        if g_lglobal[k] == currentSceneId then
            strSceneName = v;
            break;
        end
    end
    if strSceneName == nil then
        return;
    end
    local goods = g_lglobal:getOriginalGoodsById(itemId);
    if goods == nil then return; end
    local pLogManager = DNDLogManager:shareInstance();
    if (itemNums > 0) then
        pLogManager:logAddItem(goods.name, itemNums, 0, strSceneName);
    elseif (itemNums < 0) then
        pLogManager:logUseItem(goods.name, -1 * itemNums, strSceneName);
    end
end
-- 道具或钻石数量改变都会调用此方法
function LGlobal:lLogItemNumChange(itemId, itemNum, dwTicket, reason, currentSceneId)
    cclog("/        lLogItemNumChange itemId = " .. itemId);
    -- id为28 经验值则不采集
    if itemId == 28 then return; end
    -- id为26金币 不在此处采集,在DNDAccount的_OnUpdatePlayerAttributeCallback里做特殊处理.
    if itemId == 26 then return; end
    -- id为9体力 不在此处采集,在DNDAccount的_OnUpdatePlayerAttributeCallback里做特殊处理.
    if itemId == 9 then return; end

    if (currentSceneId == -1) then currentSceneId = iLogCurrentSceneId; end
    local strSceneName = nil;
    for k, v in pairs(self.tSceneIdToName) do
        if g_lglobal[k] == currentSceneId then
            strSceneName = v;
            break;
        end
    end
    if strSceneName == nil then
        return;
    end
    local pLogManager = DNDLogManager:shareInstance();

    local goods = nil;
    local goodsName = "";
    goods = g_lglobal:getOriginalGoodsById(itemId);
    if (goods ~= nil) then
        goodsName = goods.name;
    end

    -- id为钻石的情况
    if (itemId == 27 or itemId == 814) then
        -- 非充值渠道增加钻石
        if (itemNum > 0) then
            pLogManager:logAddTicket(itemNum, reason, strSceneName);
        end
    else
        -- 增加道具
        if (itemNum > 0 and goods ~= nil) then
            pLogManager:logAddItem(goodsName, itemNum, dwTicket, strSceneName);
            -- 减少道具
        elseif itemNum < 0 and goods ~= nil then
            pLogManager:logUseItem(goodsName, -1 * itemNum, strSceneName);
            -- 消耗钻石来使用宝箱等等
        elseif goods == nil then
            pLogManager:logAddItem(goodsName, itemNum, dwTicket, strSceneName);
        end
    end
end


-- 每一个cocosui按钮被点击都会触发这个函数
function LGlobal:lOnPressUIButton(pBtnObj)
    local pBtn = clscast(pBtnObj, 'Button');
    local soundName = "btnNormal";
    local pMusic = DNDAudioManager:shareAudio();

    if pBtn == nil then
        pMusic:PlaySound(soundName);
        return;
    end

    local pBtnName = pBtn:getName();

    -- cclog("click button:" .. pBtnName);

    if pBtnName == 'btnClose' or pBtnName == 'btnBack' or pBtnName == 'btnFan' then
        soundName = 'btnClose';
    elseif pBtnName == 'btnZcMail' then
        soundName = 'btnMail';
    elseif pBtnName == 'btnKaizhan' then
        soundName = 'btnChuang';
    elseif pMusic:PlaySound(pBtnName) > 0 then
        return;
    end

    pMusic:PlaySound(soundName);
end

-- 返回当前组队人数（用于判断是否组队中）
function LGlobal:lGetBossMapPartyNum()
    return g_lglobal.partyTable.partyNum;
end

-- 是否在组对情况下可以进入该房间
function LGlobal:lIsOnEnterRoom(chapterType)
    if g_lglobal.partyTable.partyNum > 0 then
        local mapInfo = g_lglobal:getMapInfoById(g_lglobal.partyTable.mapId);
        if mapInfo then
            if (mapInfo.chapterType == chapterType) and(mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP) then
                return true;
            end
            if (mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP) and(mapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR or mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
                return false;
            end

            if (mapInfo.chapterType == DEF_MAP_TYPE_BOSSMAP) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
                return false;
            end

        end
    end
    return true;
end

-- 获取公会战我的战队（返回长度为3的table，外装ID）
function LGlobal:lGetGuildFightTeamIds()
    local tPretendIds = { - 1, - 1, - 1 };
    local strKey = 'GUILD_BATTLE_TEAMIDS_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = DNDUiHelper:getStringForKey(strKey);
    if strData ~= nil and "" ~= strData then
        local tDatas = string.split(strData, ',');
        local len = #tDatas;
        for i = 1, 3 do
            if tDatas[i] == "" then tDatas[i] = -1 end
            if i - len > 0 then
                table.insert(tDatas, -1);
            end
            -- 保证为整形
            tPretendIds[i] = tonumber(tDatas[i]);
        end
    end

    return tPretendIds;
end


-- 保存公会战我的战队（外装ID）
function LGlobal:lSetGuildFightTeamIds(tPretendIds)
    local strKey = 'GUILD_BATTLE_TEAMIDS_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = '';
    local len = #tPretendIds;
    for i = 1, len do
        if i == 1 then
            strData = tPretendIds[i];
        else
            strData = strData .. "," .. tPretendIds[i];
        end
    end
    DNDUiHelper:setStringForKey(strKey, strData);
end

-- 保存战队宠物id
function LGlobal:lSetTeamPetIds(tPetIds)
    local strKey = 'GUILD_TEAMIDS_PETID_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = '';
    local len = #tPetIds;
    for i = 1, len do
        if i == 1 then
            strData = tPetIds[i];
        else
            strData = strData .. "," .. tPetIds[i];
        end
    end
    DNDUiHelper:setStringForKey(strKey, strData);
end

-- 获取战队宠物id
function LGlobal:lGetTeamPetIds()
    local tPetIds = { 0, 0, 0 };
    local strKey = 'GUILD_TEAMIDS_PETID_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = DNDUiHelper:getStringForKey(strKey);
    if strData ~= nil and "" ~= strData then
        local tDatas = string.split(strData, ',');
        local len = #tDatas;
        for i = 1, len do
            if tDatas[i] ~= nil then
                -- 保证为整形
                tPetIds[i] = tonumber(tDatas[i]);
            end
        end
    end

    local str = table.concat(tPetIds, ',') .. ',';
    return str;
end

-- 保存战队宠物等级
function LGlobal:lSetTeamPetLevels(tPetLevels)
    local strKey = 'GUILD_TEAMIDS_PET_LEVEL_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = '';
    local len = #tPetLevels;
    for i = 1, len do
        if i == 1 then
            strData = tPetLevels[i];
        else
            strData = strData .. "," .. tPetLevels[i];
        end
    end
    DNDUiHelper:setStringForKey(strKey, strData);
end

-- 获取战队宠物等级
function LGlobal:lGetTeamPetLevels()
    local tPetLevels = { 0, 0, 0 };
    local strKey = 'GUILD_TEAMIDS_PET_LEVEL_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local strData = DNDUiHelper:getStringForKey(strKey);
    if strData ~= nil and "" ~= strData then
        local tDatas = string.split(strData, ',');
        local len = #tDatas;
        for i = 1, len do
            if tDatas[i] ~= nil then
                -- 保证为整形
                tPetLevels[i] = tonumber(tDatas[i]);
            end
        end
    end

    local str = table.concat(tPetLevels, ',') .. ',';
    return str
end

function LGlobal:lGetGuildFightPetIdsAndPetLevels()

    local tempId = { }
    local a = string.split(g_lglobal:lGetTeamPetIds(), ',');
    local b = string.split(g_lglobal:lGetTeamPetLevels(), ',');
    local tempLv = { };

    for k, v in pairs(a) do
        if k > 3 then break; end
        table.insert(tempId, tonumber(v));
    end

    for k, v in pairs(b) do
        if k > 3 then break; end
        table.insert(tempLv, tonumber(v));
    end


    local tPetItemId = { 0, 0, 0 };
    local tPetLevle = { 0, 0, 0 };
    local petData = g_lglobal:getAccount():getPetBaseInfo();

    if (petData == nil) then
        return tempId, tempLv;
    end

    local vItemId = petData.vPetShopId;

    local size = vItemId:size();

    if (size <= 0) then
        return tempId, tempLv;
    end

    for i = 0, size - 1 do
        local t = { };
        t.itemId = vItemId[i];
        t.level = petData.vPetLevel[i];
        t.position = petData.vPetPos[i];
        if (t.position > -1) and(t.position < 3) then
            tPetItemId[t.position + 1] = t.itemId;
            tPetLevle[t.position + 1] = t.level;
        end
    end

    return tPetItemId, tPetLevle;
end

function LGlobal:lGetGuildFightPetIdsAndPetUuId()
    local tPetItemId = { 0, 0, 0 };
    local tPetUuid = { 0, 0, 0 };
    local petData = g_lglobal:getAccount():getPetBaseInfo();

    if (petData == nil) then
        return tPetItemId, tPetUuid;
    end

    local vItemId = petData.vPetShopId;

    local size = vItemId:size();

    if (size <= 0) then
        return tPetItemId, tPetUuid;
    end

    for i = 0, size - 1 do
        local t = { };
        t.itemId = vItemId[i];
        t.uuId = petData.vPetUniqId[i]
        t.position = petData.vPetPos[i];
        if (t.position > -1) and(t.position < 3) then
            tPetItemId[t.position + 1] = t.itemId;
            tPetUuid[t.position + 1] = t.uuId;
        end
    end

    return tPetItemId, tPetUuid;
end

-- 返回公会外装字符串(用于c++读取)
function LGlobal:lGetGuildFightPretendStr(index)
    local pretendIds = self:lGetGuildFightTeamIds();
    local strData = "";
    for i = 1, #pretendIds do
        if pretendIds[i] ~= -1 then
            strData = strData .. pretendIds[i];
            strData = strData .. ",";
        end
    end

    return strData;
end

-- 获取活跃度宝箱点击tips的id
function LGlobal:lGetActivityBoxTipsId()
    local tTipsId = g_lglobal.tConfig.ActivityBoxTips;
    local strData = "";
    for i = 1, #tTipsId do
        strData = strData .. tTipsId[i];
        strData = strData .. ",";
    end

    return strData;
end

-- 返回公会外装字符串(用于c++读取)
function LGlobal:lGetGuildFightPretendStr2(index)
    local pretendIds = self:lGetGuildFightTeamIds();
    local strData = "";
    for i = 1, #pretendIds do
        strData = strData .. pretendIds[i];
        strData = strData .. ",";
    end

    return strData;
end



-- 公会竞技场快速进入房间
function LGlobal:lGuildPvpQuickStart()

    cclog("LUA::lGuildPvpQuickStart");

    if #g_lglobal.tGuildListCache.tModelId < 1 then
        return;
    end

    -- 发送进入房间协议
    local pQuickGame = LNetQuickGuildGame.new();
    pQuickGame.bIsCreateRoom = false;
    pQuickGame.sModelId = g_lglobal.tGuildListCache.tModelId[1];

    lSend(pQuickGame);

end

-- 判断是否公会混石并更新缓存
function LGlobal:lUpdateGuildCoinCache(tCount, tShopId)

    for k, v in pairs(tShopId) do
        if v == 29000 then
            if g_lglobal.pMyGuildInfo ~= nil and tCount[k] ~= nil then
                g_lglobal.pMyGuildInfo:lSetSoulStone(tCount[k])
                -- 修改公会币数量
            end
        end
    end
end

-- 输出控制台信息
function LGlobal:lLuaLog(msg)
    if msg == "" then
        return;
    end

    -- 过滤
    if self.sConsoleFilter ~= "" then
        if string.find(msg, self.sConsoleFilter) == nil then
            return;
        end
    end

    -- 消息结构
    local msgTab = { };
    msgTab.text = msg;
    msgTab.level = 1;
    msgTab.isShow = false;

    -- error标红
    if string.find(msg, 'error') ~= nil or string.find(msg, 'ERROR') ~= nil then
        msgTab.level = 2;
    end

    table.insert(self.tConsoleListCache, msgTab);

    -- 控制条数
    if #self.tConsoleListCache > self.iConsoleMaxCount then
        table.remove(self.tConsoleListCache, 1);
    end

    -- 派发更新日志消息
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_CONSOLE);

end

-- 天梯竞技场快速进入房间
function LGlobal:lKingPvpQuickStart()
    cclog("LUA::lGuildPvpQuickStart");

    if #g_lglobal.tKingPvpListCache.tModelId < 1 then
        return;
    end

    -- 发送进入房间协议
    local pQuickGame = LNetQuickTianTiGam.new();
    pQuickGame.bIsCreateRoom = false;
    pQuickGame.sModelId = g_lglobal.tKingPvpListCache.tModelId[1];

    lSend(pQuickGame, nil, false);
end

-- 根据物品等级获取资质图片路径
function LGlobal:lGetQualificationByLevel(level)
    local imgPath = "imgZizhi_A-.png";
    if level == 1 then
        imgPath = "imgZizhi_A-.png";
    elseif level == 2 then
        imgPath = "imgZizhi_A.png";
    elseif level == 3 then
        imgPath = "imgZizhi_A+.png";
    elseif level == 4 then
        imgPath = "imgZizhi_S.png";
    elseif level == 5 then
        imgPath = "imgZizhi_SS.png";
    elseif level == 6 then
        imgPath = "imgZizhi_SSS.png";
    elseif level == 7 then
        imgPath = "imgZizhi_4S.png";
    elseif level == 8 then
        imgPath = "imgZizhi_5S.png";
    elseif level == 9 then
        imgPath = "imgZizhi_6S.png";
    elseif level == 10 then
        imgPath = "imgZizhi_7S.png";
    elseif level == 11 then
        imgPath = "imgZizhi_8S.png";
    end

    return imgPath;
end

-- 根据外装id与等级获取战魂当前等级描述信息(要抽到global)
function LGlobal:lGetAdamWarDescByIdAndLevel(pertendId, level)
    local descStr = "";
    local zhInfo = g_lglobal:getZhInfoByPretnedIdAndLevel(pertendId, level);
    if zhInfo == nil then
        if (level > 1) then
            descStr = g_lglobal:getClientText("E_ZH_TITLE5");
        end
        return descStr;
    end

    -- 是否主角属性转化比例
    if zhInfo.isShowRate == true then
        -- 是
        local addRate = zhInfo.iAttrRate / 100;
        descStr = string.format(g_lglobal:getClientText("E_ADAMWAR_ADD_ATTR_RATE"), tonumber(addRate));
    else
        -- 获取战魂id
        local goosInfo = g_lglobal:getOriginalGoodsById(zhInfo.iZhId);
        if goosInfo ~= nil then
            -- 上一级
            local frontAttrInfo = g_lglobal:getEquipmentAttrInfo2(level - 1, goosInfo.type, goosInfo.quality);
            -- 当前级
            local curAttrInfo = g_lglobal:getEquipmentAttrInfo2(level, goosInfo.type, goosInfo.quality);

            -- 获取改变的属性
            local changeName = "";
            local changeVal = 0;
            -- 生命
            if changeVal <= 0 then
                changeVal = curAttrInfo.hp - frontAttrInfo.hp;
                changeName = g_lglobal:getClientText("E_INLAYATTRLAB_HP");
            end
            -- 攻击
            if changeVal <= 0 then
                changeVal = curAttrInfo.attack - frontAttrInfo.attack;
                changeName = g_lglobal:getClientText("E_INLAYATTRLAB_ATTACK");
            end
            -- 防御
            if changeVal <= 0 then
                changeVal = curAttrInfo.defend - frontAttrInfo.defend;
                changeName = g_lglobal:getClientText("E_INLAYATTRLAB_DEFEND");
            end
            -- 暴击
            if changeVal <= 0 then
                changeVal = curAttrInfo.crit - frontAttrInfo.crit;
                changeName = g_lglobal:getClientText("E_INLAYATTRLAB_CRIT");
            end
            -- 幸运
            if changeVal <= 0 then
                changeVal = curAttrInfo.crit_rate - frontAttrInfo.crit_rate;
                changeName = g_lglobal:getClientText("E_INLAYATTRLAB_CRITRATE");
            end

            if changeVal > 0 then
                descStr = string.format(g_lglobal:getClientText("E_ADAMWAR_ADD_ATTR"), changeName, changeVal);
            end

        end
    end

    return descStr;
end

-- 判断天梯竞技结算数据是否已经满了
function LGlobal:isKingPVPSettleSceneFull(num)
    if (num == 1) then
        return true;
    end
    return false;
end

-- 设置战魂事件
function LGlobal:lSetZhTuPo(pretendId)
    g_lglobal.iTuPoPretendId = pretendId;
    g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ZHDOWN);

end

-- 清空玩家缓存
function LGlobal:lClaerGameBuff()

end

-- 清空玩家所以数据
function LGlobal:lClarAllBuffData()
    -- 清空外装
    g_lglobal:lSetGuildFightTeamIds( { - 1, - 1, - 1 });
    g_lglobal:lSetTeamPetIds( { 0, 0, 0 });
    g_lglobal:lSetTeamPetLevels( { 0, 0, 0 });
end


-- 是否进入地精商店
function LGlobal:isGotoSpriteShop()
    local vipLevel = g_lglobal:getAccount():getPlayer():getVipLevel();
    local vipInfo = g_lglobal:getVipInfo(vipLevel);
    if (vipInfo) then
        if (vipInfo.isOpenGoblinShop == false) then
            local time = g_lglobal.iSysTime;
            local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
            if (iNowDayTime < 20 * 3600) or(iNowDayTime > 22 * 3600) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_SHOP_NOT2"));
                return false;
            end
        end
    end

    return true;
end


-- 校验宠物出战的位置
function LGlobal:lCheckPetPosition()
    local t1, t2 = g_lglobal:lGetGuildFightPetIdsAndPetUuId();
    local icon = "";
    local len = #t1;
    local isError = false;
    for k, v in pairs(t1) do
        if isError == true then break; end
        if (v > 0) then
            local goods = g_lglobal:getOriginalGoodsById(v);
            icon = goods.icon;
            for i = k + 1, len do
                if (t1[i] > 0) then
                    goods = g_lglobal:getOriginalGoodsById(t1[i]);
                    if (icon == goods.icon) then
                        isError = true;
                        break;
                    end
                end
            end
        end
    end

    if isError == true then
        for k, v in pairs(t2) do
            if (v > 0) then
                local pData = LNetPetPlayd.new()
                pData.iPetId = v;
                pData.iActionType = 1;
                pData.iSlotIndex = 0;
                lSend(pData, self, false);
                g_lglobal:getAccount():refPetPosByUuidAndPos(v, -1);
            end
        end
    end
end

-- 错误消息处理
function LGlobal:lShowErrorMsg(buf)
    DNDUiHelper:showMessage(buf.sCause);
end

-- 获取排行第一的玩家名字
function LGlobal:lGetRanKingFristName()
    return g_lglobal.sFristName;
end

-- 设置排行第一的名字
function LGlobal:lSetRanKingFristName(name)
    g_lglobal.sFristName = name;
end

-- 把时间转换字符串  大于1day 格式 《%d天%d小时》 小于1day 格式 《23:59:59》
function LGlobal:lGetTiemString(time)
    if time < 0 then time = 0; end
    local dayTime = 24 * 3600;
    if time >= dayTime then
        local day = math.floor(time / dayTime);
        local hour = math.floor((time % dayTime) / 3600);
        if (hour > 0) then
            local str = g_lglobal:getClientText('E_EXCHANGE_ITEM_LIMIT_DAY') .. g_lglobal:getClientText('E_EXCHANGE_ITEM_LIMIT_HOUR');
            return string.format(str, day, hour);
        else
            local str = g_lglobal:getClientText('E_EXCHANGE_ITEM_LIMIT_DAY');
            return string.format(str, day);
        end
    else
        local hour = math.floor(time / 3600);
        local min = math.floor((time % 3600) / 60, time)
        local s = math.floor(time % 60)
        return string.format('%02d:%02d:%02d', hour, min, s);
    end
end

function LGlobal:lGetAdvanceName(advance)
    local strName = "";

    if advance == 2 then
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_BLUE");
    elseif advance == 3 then
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_PURPLE");
    elseif advance == 4 then
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_GOLDEN");
    else
        strName = g_lglobal:getClientText("E_ARTIFACT_STAGE_GREEN");
    end

    return strName;

end


function LGlobal:lParseErrorCause(sCause, isGuildInfo)
    if nil == isGuildInfo then isGuildInfo = false end
    local sr = true == isGuildInfo and ',' or '#'
    local tArr = string.split(sCause, sr)
    local msg = tArr[1]

    local str = g_lglobal:getClientText(msg)
    if str == "" and #tArr == 1 then
        str = msg;
    end

    local strParams = ""
    local tParams = { }
    for k, v in pairs(tArr) do
        if k > 1 then
            local si = string.find(v, 'si_')
            local gt = string.find(v, 'gt_')
            local tt = string.find(v, 'tt_');
            local sq = string.find(v, 'sq_');
            if nil ~= si and si > 0 then
                local siId = string.gsub(v, 'si_', '')
                local goods = g_lglobal:getOriginalGoodsById(tonumber(siId))
                if nil ~= goods then table.insert(tParams, goods.name) end
            elseif nil ~= gt and gt > 0 then
                local gtId = string.gsub(v, 'gt_', '')
                table.insert(tParams, g_lglobal.lGetGuildRoleName(tonumber(gtId)))
            elseif nil ~= tt and tt > 0 then
                local ttId = string.gsub(v, 'tt_', '')
                local data = g_lglobal.lGetKingPhasesData(tonumber(ttId))
                table.insert(tParams, data.name)
            elseif nil ~= sq and sq > 0 then
                local sqId = string.gsub(v, 'sq_', '')
                table.insert(tParams, g_lglobal:lGetAdvanceName(tonumber(sqId)));
            else
                table.insert(tParams, v)
            end
        end
    end

    if true == isGuildInfo then
        for k, v in pairs(tParams) do
            msg = msg .. ',' .. v
        end
        return msg
    end

    local paramCount = #tParams
    if paramCount == 1 then
        msg = string.format(str, tParams[1])
    elseif paramCount == 2 then
        msg = string.format(str, tParams[1], tParams[2])
    elseif paramCount == 3 then
        msg = string.format(str, tParams[1], tParams[2], tParams[3])
    elseif paramCount == 4 then
        msg = string.format(str, tParams[1], tParams[2], tParams[3], tParams[4])
    elseif paramCount == 5 then
        msg = string.format(str, tParams[1], tParams[2], tParams[3], tParams[4], tParams[5])
    else
        msg = str
    end

    return msg
end

-- 判断副本是否在后台等待
function LGlobal:lIsGveBackgroundWait()
    local isBackGround = false;
    if (g_lglobal.partyTable.partyNum > 0) and(g_lglobal.pParty ~= nil) then
        isBackGround = true;
    end

    return isBackGround;
end
    

-- 清掉Tips样式
function LGlobal:lClearTipsStyle(str)

    -- 判断一下是否是表情
    local tMsg = { "#A000", "#A001", "#A002", "#A003", "#A004", "#A005", "#A006", "#A007" };
    local isFace = false;
    for k, v in pairs(tMsg) do
        if (str == v) then
            isFace = true;
            break;
        end
    end
    -- 表情不过滤
    if isFace == true then
        return str;
    end

    -- 字符
    local temp2 = string.split(str, ';');

    if #temp2 == 0 then
        return str;
    end

    local temp0 = string.split(temp2[1], '#');

    if #temp0 == 0 then
        return temp2[1];
    end

    local retSrt = "";
    for i = 1, #temp0 do
        retSrt = retSrt .. temp0[i];
    end

    return retSrt;
end

-- 判断是否有表情
function LGlobal:lIsHaveFace(msg)
    local tMsg = { "#A000", "#A001", "#A002", "#A003", "#A004", "#A005", "#A006", "#A007" };
    local index = -1;
    for k, v in pairs(tMsg) do
        if (msg == v) then
            index = k - 1;
            break;
        end
    end
    return index;
end

-- 获取特效
function LGlobal:lGetFaceCCbi(faceIndx)
    local faceString = "ui_bq08_jing.ccbi";

    if (faceIndx == 1) then
        faceString = "ui_bq01_kelian.ccbi";
    elseif (faceIndx == 2) then
        faceString = "ui_bq02_wuyu.ccbi";
    elseif (faceIndx == 3) then
        faceString = "ui_bq03_nu.ccbi";
    elseif (faceIndx == 4) then
        faceString = "ui_bq04_yun.ccbi";
    elseif (faceIndx == 5) then
        faceString = "ui_bq05_shuai.ccbi";
    elseif (faceIndx == 6) then
        faceString = "ui_bq06_kun.ccbi";
    elseif (faceIndx == 7) then
        faceString = "ui_bq07_xiao.ccbi";
    end
    return faceString;
end

function LGlobal:lParseWeekNumber(iDay)
    local str = "";

    if iDay == 1 then
        str = g_lglobal:getClientText("E_NUMBER_ONE");
    elseif iDay == 2 then
        str = g_lglobal:getClientText("E_NUMBER_TWO");
    elseif iDay == 3 then
        str = g_lglobal:getClientText("E_NUMBER_THREE");
    elseif iDay == 4 then
        str = g_lglobal:getClientText("E_NUMBER_FOUR");
    elseif iDay == 5 then
        str = g_lglobal:getClientText("E_NUMBER_FIVE");
    elseif iDay == 6 then
        str = g_lglobal:getClientText("E_NUMBER_SIX");
    elseif iDay == 7 or iDay == 0 then
        str = g_lglobal:getClientText("E_NUMBER_SUNDAY");
    end

    return str;
end

-- 删除背包里面过期的皮肤
function LGlobal:lDeleteOverdueSkin()
    if (self.isDeleteOverdueSkin == true) then
        return;
    end
    local iSkinType = ITEM_TYPE_SKIN;
    -- 皮肤的类型
    local iHeroType = ITEM_TYPE_PRETEND;
    -- 外装的类型
    local tSkinId = { };
    local tSkinUniqId = { };
    local tHeroId = { };
    local pAccount = g_lglobal:getAccount();
    local bagInfo = pAccount:getBagBaseInfo();
    if (bagInfo == nil) then
        return;
    end
    local bagLen = bagInfo.vItemId:size();
    local goodsLen = g_lglobal:getOriginalNum();

    for i = 0, goodsLen - 1 do
        local goods = g_lglobal:getOriginalGoodsIndex(i);
        if (goods ~= nil) then
            if (goods.type == iSkinType) then
                for j = 0, bagLen - 1 do
                    if (bagInfo.vItemId[j] == goods.id) then
                        local sysTime = g_lglobal.iSysTime;
                        if (bagInfo.vLastNum[j] <= 0 or(bagInfo.vLastTimeMark[j] ~= -1 and bagInfo.vLastTimeMark[j] <= sysTime)) then
                            -- 找出需要删除的皮肤
                            table.insert(tSkinId, bagInfo.vItemId[j]);
                            table.insert(tSkinUniqId, bagInfo.vUniqId[j]);
                        end
                        break;
                    end
                end
            elseif (goods.type == iHeroType) then
                table.insert(tHeroId, goods.id);
            end
        end
    end

    -- 从背包里面删除
    for k, v in pairs(tSkinUniqId) do
        pAccount:refreshBagItemByUniqId2(v, 0);
    end
    -- 删除了皮肤后，如果对应的英雄穿上了该皮肤，应该脱下
    for k, v in pairs(tSkinId) do
        for k1, v1 in pairs(tHeroId) do
            local dress = g_lglobal:getMyDressByItemId(v1);
            if (dress ~= nil and dress.iSkinId == v) then
                g_lglobal:updateDressSkin(dress.uniqId, 0);
            end
        end
    end
    self.isDeleteOverdueSkin = true;
end

-- goto  公会秘境
function LGlobal:lGotoGoulidGve()
    g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GULIDGVE, nil);
end


-- 判断是否在时间段内
function LGlobal:lIsInOpenTime(dayStr, timeStr)
    local isOpen = false;
    -- 获取服务器时间
    local time = g_lglobal.iSysTime;
    -- 转换时间为秒
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    -- 星期几(1-7 : 星期一至日)
    local weekDay = os.date("%w", time);
    if weekDay == "0" then
        weekDay = "7";
    end

    -- 先判断该星期是否开启
    local isOpenDay = false;
    local tWeek = string.split(dayStr, ',');
    for i = 1, table.getn(tWeek) do
        if weekDay == tWeek[i] then
            isOpenDay = true;
            break;
        end
    end

    -- 判断时间段(当天是开启的)
    if isOpenDay then
        local tTimes = LHintClass:countTime(timeStr);
        for i = 1, table.getn(tTimes) do
            if iNowDayTime >= tTimes[i].front and iNowDayTime <= tTimes[i].last then
                isOpen = true;
                break;
            end
        end
    end

    return isOpen;
end

-- facebook 绑定账号
function LGlobal:lCheckFBId(strAccount)
    g_lglobal.sBoundId = strAccount;
end

-- 隐藏HUD层
function LGlobal:lHideHudLayer()
    local hudLayer = self:getGameFrontLayer():getGameScene():getHudLayer();
    if hudLayer ~= nil then
        hudLayer:setScale(0);
    end
end

function LGlobal:lIsMe(iPlayerId)
    if self.iPlayerId == iPlayerId then
        return true;
    end
    return false;
end

m.tDisposeScene = { };
function LGlobal:isLockScene(iSceneId)
    if g_lglobal.tConfig.isShowPretend == true then
        if g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_ISLAND then
            for k, v in pairs(self.tDisposeScene) do
                if v.sceneid == iSceneId then
                    local isLock = false;
                    if v.type == 0 then
                        if g_lglobal:getAccount():getPlayer():getPlayerCurLevel() < v.process then
                            isLock = true;
                        end
                    elseif v.type == 2 then
                        if g_lglobal.iSqStarNum < 0 then
                            return true;
                        end

                        local n = g_lglobal:getDressStarCount();
                        if n <= 0 then
                            n = g_lglobal.iSqStarNum;
                        end

                        if n < v.process then
                            isLock = true;
                        end
                    else
                        if g_lglobal:getAccount():getPveProgress(1) <= v.process then
                            isLock = true;
                        end
                    end
                    if isLock == true then
                        local node = LLayerSceneLock.new();
                        node.iSceneId = iSceneId;
                        node:lInit();
                        return true;
                    end
                end
            end
        end
    end
    return false;
end

-- 处理gotoscene

-- 等于 1是 多人 2是 无差异
m.lGotobattleMode = 0 
function LGlobal:lDisposeScene(iSceneId)

    if self:isLockScene(iSceneId) == true then return false; end

    if (iSceneId == g_lglobal.SCENEID_COPY) then
        if (g_lglobal.partyTable.partyNum > 0) then
            local mapInfo = g_lglobal:getMapInfoById(g_lglobal.partyTable.mapId);
            if (mapInfo.mapType == DEF_MAP_TYPE_BOSSMAP) and(mapInfo.chapterType == DEF_CHAPTER_TYPE_GUILPWAR or mapInfo.chapterType == DEF_CHAPTER_TYPE_CHRISTMAS) then
                DNDUiHelper:showMessage(g_lglobal:getClientText("E_PARTY"), 2);
            else
                g_lglobal.pParty:lEnterPartyIs();
            end
            return false;
        end
    elseif g_lglobal.SCENEID_SPRITEMALL == iSceneId then
        if (g_lglobal:isGotoSpriteShop() == false) then return false; end
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SHOPNEW, nil);
        return false;
    elseif g_lglobal.SCENEID_KINGPVP == iSceneId then
        g_lglobal.lGotobattleMode = 0
        local playerLevle = g_lglobal:getAccount():getPlayer():getPlayerCurLevel();
        if (playerLevle < g_lglobal.tConfig.limitKingPvpLevel) then
            local str = string.format(g_lglobal:getClientText("E_KING_PVP"), g_lglobal.tConfig.limitKingPvpLevel);
            DNDUiHelper:showMessage(str)
            return false;
        end
    elseif g_lglobal.SCENEID_PVP == iSceneId then
        if g_lglobal.lGotobattleMode == 0 then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_KINGPVP, nil);
            return false;
        elseif g_lglobal.lGotobattleMode == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER_TZ then
            -- 挑战
            g_lglobal.lGotobattleMode = 0
            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setParamC(-1001)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams)
            return false
        end
    elseif g_lglobal.SCENEID_GUILD_SELECTHERO == iSceneId then
        local unlockProgress = g_lglobal.tConfig.limitPretendLevel;
        local pveProgress = g_lglobal:getAccount():getPveProgress(1);
        if (pveProgress <(unlockProgress + 1)) then
            local mapChapter = math.floor((unlockProgress - 1) / 10) + 1;
            local mapLevel = unlockProgress % 10;
            if (mapLevel == 0) then
                mapLevel = 10;
            end
            local str = string.format(g_lglobal:getClientText("E_PRETEND_NEED_LEVEL"), mapChapter, mapLevel);
            DNDUiHelper:showMessage(str);
            return false;
        end

        if g_lglobal:getNowSceneTag() == g_lglobal.SCENEID_COPY then
            if g_lglobal:lIsOpenGve(true) == false then
                return false;
            end
        end

    elseif g_lglobal.SCENEID_TASK == iSceneId then
        if g_lglobal.isGrade == true then
            g_lglobal.isGrade = false;
            return false;
        end
    elseif iSceneId == g_lglobal.SCENEID_MYGOTOSTRENGTHEN then
        local nowSceneId = g_lglobal:getNowSceneTag();
        if nowSceneId == g_lglobal.SCENEID_PVEGAMESCENE then
            g_lglobal.isMyBQgotoISLan = true;
        end
    elseif iSceneId == g_lglobal.SCENEID_PVPMALL then
        local pGotoParams = DNDGotoSceneParams:create();
        pGotoParams:setTaskId(2);
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_SHOPNEW, pGotoParams);
        return false;
    elseif iSceneId == g_lglobal.SCENEID_GUILDMALL then
        g_lglobal:lGotoScene(g_lglobal.tSceneId.SCENEID_LUA_GOUILD, nil);
        return false;
    elseif iSceneId == g_lglobal.tSceneId.SCENEID_LUA_CHRISTMASENTRANCE then
        if (g_lglobal.tConfig.IS_SHOW_AV == false) then
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
            return false;
        end

    elseif iSceneId == g_lglobal.SCENEID_ISLAND then
        g_lglobal.lGotobattleMode = 0
    elseif iSceneId == g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP then
        -- 多人pvp
        g_lglobal.lGotobattleMode = g_lglobal.tConstant.PVP_MODE_TYPE_KILLER
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, nil)
        return false
    elseif iSceneId == g_lglobal.tSceneId.SCENEID_LUA_UNDIF_PVP then
        -- 无差异pvp
        g_lglobal.lGotobattleMode = g_lglobal.tConstant.PVP_MODE_TYPE_INDIS
        g_lglobal:lGotoScene(g_lglobal.SCENEID_PVP, nil)
        return false
    elseif iSceneId == g_lglobal.SCENEID_RANKINGS then
        -- 挑战
        if g_lglobal.lGotobattleMode == g_lglobal.tConstant.PVP_MODE_TYPE_KILLER_TZ then
            g_lglobal.lGotobattleMode = 0
            local pGotoParams = DNDGotoSceneParams:create()
            pGotoParams:setParamC(-1001)
            g_lglobal:lGotoScene(g_lglobal.SCENEID_RANKINGS, pGotoParams)
            return false
        end
    elseif iSceneId == g_lglobal.tSceneId.SCENEID_LUA_UNDIF_PVP_TASK or iSceneId == g_lglobal.tSceneId.SCENEID_LUA_SKILL_PVP_TASK then
        local pGotoParams = DNDGotoSceneParams:create()
        pGotoParams:setTaskId(iSceneId)
        pGotoParams:setParamC(-10002)
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, pGotoParams)
        return false
    end

    return true;
end

-- 获取公会人数上限
function LGlobal:lGetGuildMaxNumber(guildlv)
    local len = table.length(g_lglobal.tGuildBaseInfo)
    local result = -1
    for i = 1, len do
        if (g_lglobal.tGuildBaseInfo[i].level == guildlv) then
            result = g_lglobal.tGuildBaseInfo[i].max_member
            break
        end
    end
    return result
end

-- 发送ios
-- receipt      签名
-- productId    套餐ID
-- tId          订单ID
-- purchaseData google play返回数据
function LGlobal:lSendIosPayData(receipt, productId, tId, purchaseData)
    local pData = LNetIosPay.new();
    local itemId = 0;
    local area = g_lglobal:getLocal();
    local dev = DNDUtil:getSystemName();
    for k, v in pairs(g_lglobal.tRechargeDate) do
        if v.product_id == productId and area == v.area and v.dev == dev then
            itemId = v.id;
            break;
        end
    end

    -- 如果发现有充值数据，发送给服务器，发三次,充值成功后清空
    local sharedUserObj = CCUserDefault:sharedUserDefault();
    sharedUserObj:setStringForKey('PAY_TID', tId);
    sharedUserObj:setStringForKey('PAY_AUTHKEY', receipt);
    sharedUserObj:setStringForKey('PAY_ITEMID', tostring(itemId));
    sharedUserObj:setStringForKey('PAY_PURCHASE_DATA', purchaseData == nil and "" or purchaseData);

    pData.transationId = tId;
    pData.authKey = receipt;
    pData.itemId = itemId;
    if (purchaseData ~= nil) then
        pData.purchaseData = purchaseData
    end

    local scene = CCDirector:sharedDirector():getRunningScene();
    local sceneId = scene:getTag();
    if sceneId ~= g_lglobal.SCENEID_SPLASH and
        sceneId ~= g_lglobal.SCENEID_LOGIN and
        sceneId ~= g_lglobal.SCENEID_CREATEACTOR and
        sceneId ~= g_lglobal.SCENEID_CHOOSEACCOUNT and
        sceneId ~= g_lglobal.SCENEID_SELECTACTOR and
        g_lglobal:isAccountLogined() then
        lSend(pData, nil, false);
    end
    return 100;
end

function LGlobal:lGetIsShowRanName()
    local sdkmode = g_lglobal.tSDKConfig.SDK_MODE;
    if (sdkmode == "JP") then
        return false;
    else
        return true;
    end
end

-- 获取天梯胜点
function LGlobal:lGetPvpWinDot()
    return g_lglobal.iPvpWinDot;
end

-- 获取天梯胜点
function LGlobal:lSetPvpWinDot(var)
    g_lglobal.iPvpWinDot = var;
end

-- 是否开启公会秘境
function LGlobal:lIsOpenGuildGve()
    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    local timeStr = '';
    local id = g_lglobal.tConstant.GUILD_ROOM_ID;
    local isOpen = false;
    for k, v in pairs(g_lglobal.tViewPVPModel) do
        if g_lglobal.tViewPVPModel[k].id == id then
            timeStr = g_lglobal.tViewPVPModel[k].double_time;
        end
    end

    local tTimes = LHintClass:countTime(timeStr);
    for i = 1, table.getn(tTimes) do
        if iNowDayTime >= tTimes[i].front and iNowDayTime <= tTimes[i].last then
            isOpen = true;
            break;
        end
    end

    if isOpen == false then
        local str = string.format(g_lglobal:getClientText('E_GUILD_GVE_OPEN'), timeStr);
        DNDUiHelper:showMessage(str, 2);
    end
    return isOpen;
end

m.sGveOpenTiem = "";
-- 是否开启副本秘境
function LGlobal:lIsOpenGve(isTitle)
    local time = g_lglobal.iSysTime;
    local iNowDayTime = os.date("%H", time) * 3600 + os.date("%M", time) * 60 + os.date("%S", time);
    local timeStr = '';
    local id = g_lglobal.tConstant.COPY_ROOM_ID;
    local isOpen = false;
    local tTimes = { };
    if g_lglobal.sGveOpenTiem == "" then
        for k, v in pairs(g_lglobal.tViewPVPModel) do
            if g_lglobal.tViewPVPModel[k].id == id then
                timeStr = g_lglobal.tViewPVPModel[k].double_time;
            end
        end

        g_lglobal.sGveOpenTiem = timeStr;
    else
        timeStr = g_lglobal.sGveOpenTiem;
    end

    tTimes = LHintClass:countTime(timeStr);
    for i = 1, table.getn(tTimes) do
        if iNowDayTime >= tTimes[i].front and iNowDayTime <= tTimes[i].last then
            isOpen = true;
            break;
        end
    end

    if isOpen == false and isTitle == true then
        local str = string.format(g_lglobal:getClientText('E_GVE_OPEN'), timeStr);
        DNDUiHelper:showMessage(str, 2);
    end
    return isOpen;
end

-- 判断时候显示 好友邀请
function LGlobal:lIsShowFirendInvite()
    if g_lglobal.tSDKConfig.SDK_MODE == 'OAS' or g_lglobal.tSDKConfig.SDK_MODE == 'ID' or g_lglobal.tSDKConfig.SDK_MODE == 'VN' then
        return false;
    end
    return true;
end


-- 记录铁匠铺的操作
m.tRecordStreng = { index = 0, itemId = 0 };
-- 强化选择的id
function LGlobal:lSetStrengItemId(id)
    g_lglobal.tRecordStreng.itemId = id;
end

function LGlobal:lSetStrengSelectIndex(index)
    g_lglobal.tRecordStreng.index = index;
end

-- 是否清楚主场景
m.isReleaseIsLand = false;
function LGlobal:lSetIsReleaseIsLand(val)
    if true == val then
        g_lglobal.bindSceneIsLand = nil;
        g_lglobal.pTouchObj = nil;
    end
    g_lglobal.isReleaseIsLand = val;
end

function LGlobal:lGetIsReleaseIsLand()
    if g_lglobal.isReleaseIsLand == true then
        for k, v in pairs(g_lglobal.tFbBtnAnima) do
            CC_SAFE_RELEASE(clscast(v, 'CCNode'))
        end
        g_lglobal.tFbBtnAnima = { }
    end
    return g_lglobal.isReleaseIsLand;
end

m.iDownloadTotalSize = 0
-- 后台资源下载状态
m.isBgDownload = false
function LGlobal:lGetIsBgDownload()
    --    local val = DNDUiHelper:getBoolForKey("is_background_download", false)
    return self.isBgDownload;
end

function LGlobal:lSetIsBgDownload(isBgDownload)
    --    DNDUiHelper:setBoolForKey("is_background_download", isBgDownload);
    self.isBgDownload = isBgDownload
end

function LGlobal:lGetIsDownloadComplete()
    if g_lglobal.bIsCheckDown == nil then
        return false;
    end
    return g_lglobal.bIsCheckDown;
end

function LGlobal:lSetIsDownloadComplete(isComplete)
    g_lglobal.bIsCheckDown = isComplete;
end

-- 时候有找到女神需要祝福的英雄
function LGlobal:lIsFendNvHero(nvId, playerProgress)
    local progress = bit.band(playerProgress, 2)
    if progress ~= 0 then
        return false;
    end

    local blessingData = g_lglobal.getHeroBlessingData(nvId)
    if blessingData == nil then
        return false;
    end

    for i = 1, 4 do
        local key = 'item_id' .. i
        local itemId = blessingData[key]
        if (itemId ~= nil) then
            local dress = g_lglobal:getMyDressByItemId(itemId)
            if (dress ~= nil) then
                return true;
            end
        end
    end
    return false;
end

-- 是否显示春节活动
m.isShowCJActivity = nil;
function LGlobal:lIsShowActivity()
    if g_lglobal.isShowCJActivity ~= nil then
        return g_lglobal.isShowCJActivity;
    end

    local strKey = 'CJ_ACTIVITY_ISSHOW_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local var = DNDUiHelper:getIntegerForKey(strKey, 0);
    if g_lglobal.iSysTime > var then
        g_lglobal.isShowCJActivity = true;
    else
        g_lglobal.isShowCJActivity = false;
    end
    return g_lglobal.isShowCJActivity;
end

function LGlobal:lSetIsShowActivity()
    if g_lglobal.isShowCJActivity == false then
        return;
    end

    g_lglobal.isShowCJActivity = false;
    local strKey = 'CJ_ACTIVITY_ISSHOW_' .. g_lglobal:getAccount():getPlayer():getPlayerId();
    local pNode = LLoginDispose.new();
    DNDUiHelper:setIntegerForKey(strKey, pNode:lCountRefTimes());
end

-- 获取印尼sdk 等级事件
function LGlobal:lIDGetEvent(level)
    local eMain = '';
    local eSub = '';
    if level == 4 then
        eMain = 'newRole';
        eSub = 'finishguide';
    elseif level == 6 or level == 9 or level == 14 then
        eMain = string.format('%dlv', level);
        eSub = eMain;
    else
        return '';
    end
    return eMain .. ',' .. eSub;
end

-- 设置主场景是否有值界面
m.isHaveIsLandLayout = false;
m.isHaveDownloadLayout = false;
function LGlobal:lSetIsLandHaveLayout(isHave)
    --    if isHave == true then
    --        cclog("isHave ........................ true");
    --    else
    --        cclog("isHave ........................ false");
    --    end
    g_lglobal.isHaveIsLandLayout = isHave;
end
-- 设置时候在队列框
m.isInListFrame = false;
function LGlobal:lSetLayoutInListFrame(isHave)
    g_lglobal.isInListFrame = isHave;
end

-- 判断是否跳转到主场景
function LGlobal:lIsOnBackGotoIsland()
    local noSceneId = g_lglobal:getNowSceneTag();
    if noSceneId == g_lglobal.SCENEID_ISLAND then
        if g_lglobal.isHaveIsLandLayout == true then
            if g_lglobal.isInListFrame == true then
                g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_ISLAN_CLEAE_LISTFRAME);
            end
            g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
            return true;
        elseif g_lglobal.isHaveDownloadLayout == true then
            g_lglobal.isHaveDownloadLayout = false
            g_lglobal.pSysMessge:publish(g_lglobal.tConstant.MSG_CLOSE_LAYOUT);
            return true;
        end
    elseif noSceneId == g_lglobal.SCENEID_SHOPMENU or noSceneId == g_lglobal.tSceneId.SCENEID_LUA_NEWROULETTEL or noSceneId == g_lglobal.tSceneId.SCENEID_LUA_CHRISTMAS_RECH or
        noSceneId == g_lglobal.tSceneId.SCENEID_LUA_NEWROULETTEL or

        noSceneId == g_lglobal.SCENEID_PVP or
        noSceneId == g_lglobal.SCENEID_COPY or
        noSceneId == g_lglobal.SCENEID_PVE or
        noSceneId == g_lglobal.SCENEID_TASK or
        noSceneId == g_lglobal.SCENEID_SMITHY or
        noSceneId == g_lglobal.SCENEID_SKILL or
        noSceneId == g_lglobal.SCENEID_PLAYERINFO or
        noSceneId == g_lglobal.SCENEID_RANKINGS or
        noSceneId == g_lglobal.SCENEID_PKBOSS or

        noSceneId == g_lglobal.SCENEID_FRIENDFRAME or
        noSceneId == g_lglobal.SCENEID_MAIL or
        noSceneId == g_lglobal.SCENEID_EXERCISE or
        noSceneId == g_lglobal.SCENEID_ROULETTE or
        noSceneId == g_lglobal.SCENEID_PLAYERITEM or

        noSceneId == g_lglobal.SCENEID_GUILD or
        noSceneId == g_lglobal.SCENEID_GUILDLIST or
        noSceneId == g_lglobal.SCENEID_MALL or

        noSceneId == g_lglobal.SCENEID_KINGPVP or
        noSceneId == g_lglobal.SCENEID_ACTIVITY or
        noSceneId == g_lglobal.SCENEID_PRETEND or
        noSceneId == g_lglobal.SCENEID_PET or
        noSceneId == g_lglobal.tSceneId.SCENEID_LUA_SHOPNEW or
        noSceneId == g_lglobal.SCENEID_ARTIFACT

    then
        g_lglobal:lGotoScene(g_lglobal.SCENEID_ISLAND, nil);
        return true;
    end
    return false
end

--------------------------------------------------- 上面加新的方法 -------------------------------------------------------------
-- 初始化全变量
function lInitGlobal(pGlobal)
    -- 继承c++的global类
    g_lglobal = LGlobal.setsuper(pGlobal);
    -- 初始化ui，网络协议逻辑
    g_lgameLogic:lInit();

    if g_lglobal.pBattleGlobal ~= nil then
        g_lglobal.pBattleGlobal = LBattleGlobal.setsuper(g_lglobal.pBattleGlobal);
    end
    -- 策划配置信息初始化
    local tPlanConfig = g_lglobal:getPlanConfig();
    g_lglobal.tConfig = ldofile("data/LConfig.lua");
    g_lglobal.tConstant = ldofile("data/LTypeDefine.lua");
    for k, v in pairs(g_lglobal.tConfig) do
        tPlanConfig[k] = v;
    end
    -- 重新初始化connectcenter
    DNDConnectCenter:destoryInstant();
    CCLabelBMFont:purgeCachedData();
end

-- 外网不能重载main.lua，暂时放这里
ldofile("lib/timer.lua");
ldofile("lib/vector.lua");
