LProtocol = { };
LProtocolList = { };

CMD_MAIN_TASK = 7;
CMD_TASK_TiroTaskOk = 15;
TASK_SendTaskList = 10;
TASK_GetActivityList = 4;
TASK_GetActivityListOk = 5;
TASK_CommitActivityTask = 6;
TASK_CommitActivityTaskOk = 7;

MAIN_EXCHANGECODE = 20;
EXCHANGECODE_SendExchangeCode = 1;
EXCHANGECODE_SendExchangeCodeOk = 2;

-- PVP战斗协议
MAIN_BATTLE = 14;
BATTLE_EndCurRound = 16;
BATTLE_StartCurRound = 17;
BATTLE_PlayerMove = 18;
BATTLE_BigSkill = 23;
BATTLE_Shoot = 25;
BATTLE_Hurt = 27;
BATTLE_Fly = 28;
BATTLE_Pass = 30;
BATTLE_UpdateHP = 43;
BATTLE_BackToRoom = 45;
BATTLE_PlayerLose = 46;
BATTLE_OutOfScene = 47;
BATTLE_QuitBattle = 49;
BATTLE_UseFly = 55;
BATTLE_SendPlayerBattleAttribute = 61;
BATTLE_ChangePosition = 64;
BATTLE_OtherChangePosition = 65;
BATTLE_SynBrokenMark = 67;
BATTLE_SendCountryOk = 69;
BATTLE_LoadingPlayerLose = 71;
BATTLE_GotoBattle = 15;
BATTLE_SynElements = 72;

-- PVE、GVE战斗协议
MAIN_BOSSMAPBATTLE = 15;
BOSSMAPBATTLE_BigSkill = 21;
BOSSMAPBATTLE_Shoot = 23;
BOSSMAPBATTLE_Hurt = 25;
BOSSMAPBATTLE_Fly = 26;
BOSSMAPBATTLE_UpdateHP = 31;
BOSSMAPBATTLE_Dead = 32;
BOSSMAPBATTLE_OutOfScene = 46;
BOSSMAPBATTLE_QuitBattle = 49;
BOSSMAPBATTLE_UseFly = 55;
BOSSMAPBATTLE_ChangePosition = 69;
BOSSMAPBATTLE_OtherChangePosition = 70;
BOSSMAPBATTLE_BackToRoom = 33;
BOSSMAPBATTLE_Reward = 65;

-- 商店相关协议协议
MAIN_BATTLEPVE = 26;
BATTLEPVE_BuyPower = 8;
BATTLEPVE_BuyPowerOk = 10;
BATTLEPVE_GetBuyPower = 9;
BATTLEPVE_GetBuyPowerOk = 11;
BATTLEPVE_ArriveWinPlace = 12

MAIN_TRATE = 13;
TRATE_GetShopList = 4;
TRATE_GetShopListOk = 5;
TRATE_BuyItems = 6;
TRATE_BuyItemsOk = 7;
TRATE_BuyPretendOk = 9;
TRATE_GetMarketListOk = 8;
TRATE_BuyGoldOk = 10;
TRATE_GetPretendSkinInfo = 11;

-- 玩家相关协议
CMD_MAIN_PLAYER = 9;
PLAYER_GetPlayerBodyEquipment = 3;
PLAYER_GetPlayerBodyEquipmentOk = 4;
CMD_PLAYER_UPDATEPLAYERSTOREEQUIPMENTOK = 10;
PLAYER_GetPlayerPretendListOk = 14;
CMD_PLAYER_UpdateFace = 22;
PLAYER_GetPretendGenItem = 24;
PLAYER_GetRoulettHeroChipOk = 26;
PLAYER_GetOnlinePlayer = 17;
PLAYER_SendOnlinePlayer = 18;
PLAYER_GetNoPretendItemList = 25;
PLAYER_CheckPlayerPet = 32;
PLAYER_CheckPlayerPretend = 33;

-- 邮件协议
CMD_MAIN_MAIL = 11;
CMD_MAIL_GETMAILOK = 5;
CMD_MAIL_HasNewMail = 6;


-- 抽奖协议
MAIN_DRAW = 24;
DRAW_GetItemList = 3;
DRAW_GetItemListOk = 4;
DRAW_DrawOk = 8;
DRAW_Draw = 7;
DRAW_GetLogDrawList = 9;
DRAW_GetLogDrawListOK = 10;
DRAW_DrawBagItem = 11;      -- 开启背包中的宝箱


-- 加物品的  test用的
MAIN_PLAYER = 9;
PLAYER_TakeOnEquipment = 1;
PLAYER_TakeOnEquipmentOk = 2;
PLAYER_GetSkillList = 5;
PLAYER_GetSkillListOk = 6;
PLAYER_GetPlayerSkillOk = 8;
PLAYER_AddItemForTest = 11;
PLAYER_Clear = 12;
PLAYER_GetPlayerPretendList = 13;
PLAYER_UpdatePlayerAttribute = 20;
PLAYER_UpdatePlayerLevel = 21;
PLAYER_UpdateTeamInfo = 27;
PLAYER_GetTeamInfo = 28;
PLAYER_SendRecommendBox = 29;
PLAYER_UpdatePlayerCountry = 30;
PLAYER_LogClick = 77;
PLAYER_UpdatePlayerName = 34;

-- 更新技能
MAIN_STRENGTHEN = 19;
STRENGTHEN_UpdateSkillOk = 15;
STRENGTHEN_UpdateSkill = 14;
STRENGTHEN_UpdateWeaponSkill = 16;
STRENGTHEN_UpdateWeaponSkillOk = 17;
STRENGTHEN_Merge = 11;
STRENGTHEN_MergeOk = 12;

-- 系统相关协议
MAIN_SYSTEM = 18;
SYSTEM_GetIslandStateOk = 8;
SYSTEM_CheckNetSpeed = 4;
SYSTEM_UpdateNetSpeed = 11;



-- pve协议
CMD_MAIN_PVE = 26;
CMD_PVE_StartRound = 15;

-- 宠物协议
MAIN_PET = 25;
PET_GetPetList = 1;
PET_GetPetListOk = 2;
PET_PetDetermineCulture = 13;
PET_GetPetAdoption = 28;
PET_GetPetAdoptionOk = 29;
PET_DetermineCultureOk = 30;
PET_GetTaskList = 31;
PET_GetTaskListOk = 32;
PET_GetPetOk = 39;
PET_Played = 17;

-- 验证背包数据 主协议是 MAIN_PLAYER
PLAYER_CheckPlayerItem = 23;

-- 试炼协议
MAIN_TRIAL = 27;
TRIAL_GetTrialListOk = 2;

-- pvp的协议
MAIN_QUALIFYING = 17;
QUALIFYING_EnterRoom = 1;
QUALIFYING_EnterRoomOk = 2;
QUALIFYING_MyRankInfo = 9;
QUALIFYING_MyRankInfoOk = 10;
QUALIFYING_GetGuildRankList = 11;
QUALIFYING_GetTTRankList = 12;
QUALIFYING_GetMyTTRankInfo = 13;
QUALIFYING_GetGoldRankList = 14;
QUALIFYING_GetFightingRankList = 15;
QUALIFYING_GetItemRankList = 16;
QUALIFYING_GetTTCountryRankList = 17;
QUALIFYING_GetGuildBattleRankList = 19;
QUALIFYING_GetGlobalTTRankList = 20;
QUALIFYING_GetGlobalFightingRankList = 25;
QUALIFYING_SendGameDay = 26;
QUALIFYING_GetKillerRankList = 27;
QUALIFYING_StartPvPRankChallenge = 28;

-- pvp 排行榜领取奖励
MAIN_REWARD = 21;
REWARD_GetReward = 3;
REWARD_GetRewardOk = 4;

-- pve 扫荡
BATTLEPVE_CleanOutPveOk = 3;

-- 朋友信息
MAIN_FRIEND = 10;
FRIEND_DeleteFriendOk = 2;
FRIEND_CheckFriendInfo = 3;
FRIEND_CheckFriendInfoOk = 4;
FRIEND_AddFriend = 10
FRIEND_DeleteFriend = 1;
CMD_HASADDFRIEND = 25;
FRIEND_FaceBookInviteFriend = 26;



-- 登入成功
MAIN_ACCOUNT = 5;
ACCOUNT_LoginOk = 2;
ACCOUNT_GetRoleActorList = 6;
ACCOUNT_RoleActorLogin = 3;
ACCOUNT_PlayerLogin = 15;
ACCOUNT_PlayerRegister = 16;
ACCOUNT_LoginFail = 14;
ACCOUNT_KuafuSynOk = 21;
ACCOUNT_AuthOk = 26;

-- 签到
MAIN_TASK = 7;
TASK_SendSignTaskList = 1;
TASK_SendSignTaskListOk = 2;
TASK_Sign = 17;
TASK_CommitTask = 12;
TASK_ShowRewardOk = 3;
TASK_Send7DayLoginTask = 8;
TASK_FinishTask = 20;

-- PVP大厅
MAIN_ROOM = 12;
ROOM_CreateRoom = 5;
ROOM_GetRoomList = 7;
ROOM_GetRoomListOk = 8;
ROOM_EnterRoom = 9;
ROOM_EnterRoomOk = 10;
ROOM_QuitRoom = 11;
ROOM_QuitRoomOK = 12;
ROOM_MakePairOk = 20;
ROOM_BeInvite = 23;
ROOM_QuickGuildGame = 24;   -- 公会竞技场
ROOM_QuickTianTiGame = 25;
ROOM_QuickGame = 16;
ROOM_KuafuStartPvp = 27;
ROOM_GetNewRoomList = 28;
ROOM_SearchRoom = 29;

-- FB
MAIN_BOSSMAPROOM = 8;
BOSSMAPROOM_GetRoomListOk = 7;
BOSSMAPROOM_EnterRoom = 8;
BOSSMAPROOM_EnterRoomOk = 9;
BOSSMAPROOM_BeInvite = 35;
BOSSMAPROOM_GetBossmapItems = 40;
BOSSMAPROOM_SendBossmapItems = 41;
BOSSMAPROOM_GameQueueOk = 42;
BOSSMAPROOM_UpdateHeroInfo = 44;
BOSSMAPROOM_StartKuafuBossmap = 45;
BOSSMAPROOM_QuitRoom = 10;
BOSSMAPROOM_StartKuafuLogin = 46;
BOSSMAPROOM_QuitGame = 15
BOSSMAPROOM_CreateRoom = 5;



-- 聊天
MAIN_CHAT = 6;
CHAT_SendMessage = 1;
CHAT_ReceiveMessage = 2;
CHAT_BattleReceiveMessage = 5;

-- 充值
MAIN_PURCHASE = 16;
PURCHASE_BuySuccess = 17;
PURCHASE_GetVipInfo = 18;
PURCHASE_GetVipInfoOk = 19;
PURCHASE_IosPayCallback = 1


-- 升星
MAIN_STAR = 22;
STAR_Upgrade = 5;
STAR_UpgradeResult = 6;
STAR_UpgradePretend = 9;
STAR_UpgradeMedalOrPretendOk = 8;
STAR_UpgradeNvShen = 12;
STAR_UpgradeNvShenStar = 13
STAR_UpgradeNvShenStarOk = 14;
STAR_UpgradePretendZH = 15;

-- 公会
MAIN_GUILD = 28;
GUILD_GetGuildList = 1;
GUILD_GetApplyList = 2;
GUILD_CancelApply = 3;
GUILD_CreateGuild = 4;
GUILD_ApplyGuild = 5;
GUILD_GetGuildInfo = 6;
GUILD_GetGuildUserList = 7;
GUILD_GetGuildApplyLis = 8;
GUILD_DealGuildApply = 9;
GUILD_ModifyGuildNotice = 10;
GUILD_ChangeGuildJob = 11;
GUILD_GuildQuit = 12;
GUILD_GetGuildNvShenList = 13;
GUILD_GetGuildEventList = 14;
GUILD_InviteGuildPlyaer = 15;
GUILD_GetGuildPveReward = 18;
GUILD_GetGuildPveLogList = 23;
GUILD_QuickGuildPve = 22; -- 开始战斗
GUILD_GetGuildMapInfo = 21;-- 获取守护boss信息
GUILD_GetGuildJfRankList = 20; -- 积分排行榜
GUILD_GetGuildBattleReward = 19;-- 获取0:驻守奖励 1：通关奖励
GUILD_GetGuildPveList = 16;
GUILD_GetGuildBattleRank = 17;
GUILD_GetGuildZhuShouReward = 19; -- 获取奖励
GUILD_GetGuildZhuShouList = 24; -- 获取驻守列表
GUILD_AddGuildZhuShou = 25;  -- 驻守英雄协议
GUILD_StartGuildMatch = 26; -- 公会报名协议
GUILD_GetGuildRobList = 27; -- 抢夺协议
GUILD_StartGuildRobMatch = 28; -- 抢夺
GUILD_GetGuildUserJfList = 29; -- 公会成员排行
GUILD_GetGuildUserMatchRecord = 30; -- 公会战-我的战报
GUILD_CheckCanAvenge = 31; -- 复仇
-- 系统
MAIN_ERROR = -1;
ERROR_ProtocolError = -1;


ldofile("protocol/battle/common/LNetArriveWinPlace.lua")
ldofile("protocol/battle/common/LNetSendCountryOk.lua")
ldofile("protocol/battle/common/LNetUpdateHeroInfo.lua")
ldofile("protocol/battle/common/LNetSynBrokenMark.lua")

ldofile("protocol/battle/pve/LNetPVEBigSkill.lua")
ldofile("protocol/battle/pve/LNetPVEUpdateHP.lua")
ldofile("protocol/battle/pve/LNetPVEHurt.lua")
ldofile("protocol/battle/pve/LNetPVEDead.lua");
ldofile("protocol/battle/pve/LNetPVEShoot.lua");
ldofile("protocol/battle/pve/LNetPVEQuitBattle.lua");
ldofile("protocol/battle/pve/LNetPVEOutOfScene.lua");
ldofile("protocol/battle/pve/LNetPVEUseFly.lua");
ldofile("protocol/battle/pve/LNetPVEFly.lua");
ldofile("protocol/battle/pve/LNetPVEChangePosition.lua");
ldofile("protocol/battle/pve/LNetPVEOtherChangePosition.lua");

ldofile("protocol/battle/pvp/LNetPVPBigSkill.lua")
ldofile("protocol/battle/pvp/LNetPVPUpdateHP.lua")
ldofile("protocol/battle/pvp/LNetPVPHurt.lua")
ldofile("protocol/battle/pvp/LNetPVPQuitBattle.lua");
ldofile("protocol/battle/pvp/LNetPlayerLose.lua");
ldofile("protocol/battle/pvp/LNetPVPShoot.lua");
ldofile("protocol/battle/pvp/LNetPVPPlayerMove.lua");
ldofile("protocol/battle/pvp/LNetPVPUseFly.lua");
ldofile("protocol/battle/pvp/LNetPVPFly.lua");
ldofile("protocol/battle/pvp/LNetPVPPlayerAttribute.lua");
ldofile("protocol/battle/pvp/LNetPVPOutOfScene.lua");
ldofile("protocol/battle/pvp/LNetPVPChangePosition.lua");
ldofile("protocol/battle/pvp/LNetPVPOtherChangePosition.lua");
ldofile("protocol/battle/pvp/LNetPVPEndCurRound.lua");
ldofile("protocol/battle/pvp/LNetPVPPass.lua");
ldofile("protocol/battle/pvp/LNetBattleLoadingPlayerLose.lua");
ldofile("protocol/battle/pvp/LNetPVPSynElements.lua");
ldofile("protocol/battle/pvp/LNetPVPBackToRoom.lua");


ldofile("protocol/task/LNetTaskTiroOk.lua")
ldofile("protocol/task/LNetTaskStateChange.lua")

ldofile("protocol/shop/LNetMallBuyItemsOk.lua")
ldofile("protocol/shop/LNetMallListGetOk.lua")
ldofile("protocol/shop/LNetDrawGetItemListOk.lua")
ldofile("protocol/shop/LNetDrawOk.lua")
ldofile("protocol/shop/LNetDrawGetLogListOk.lua")
ldofile("protocol/shop/LNetDrawGetLogList.lua")
ldofile("protocol/shop/LNetTimeLimitMallBuyItems.lua")
ldofile("protocol/shop/LNetTimeLimitMallBuyItems.lua")
ldofile("protocol/shop/LNetGetBaseStateOK.lua")
ldofile("protocol/shop/LNetGetBaseState.lua")
ldofile("protocol/shop/LNetBuyPower.lua")
ldofile("protocol/shop/LNetBuyGoldOk.lua")
ldofile("protocol/shop/LNetBuyPretendOK.lua")
ldofile("protocol/shop/LNetMallListGet.lua")
ldofile("protocol/shop/LNetRoulettHeroChipOk.lua")
ldofile("protocol/shop/LNetGetRechargeInfo.lua")
ldofile("protocol/shop/LNetGetRechargeInfoOK.lua")
ldofile("protocol/shop/LNetMergeOk.lua")
ldofile("protocol/shop/LNetDrawGetItemList.lua")
ldofile("protocol/shop/LNetDraw.lua")
ldofile("protocol/shop/LNetGetPartBagData.lua")
ldofile("protocol/shop/LNetGetShopList.lua")
ldofile("protocol/shop/LNetGetHeroSkin.lua")
ldofile("protocol/shop/LNetIosPay.lua")

ldofile("protocol/mail/LNetGetMailOk.lua")
ldofile("protocol/mail/LNetMailHasNew.lua")

ldofile("protocol/player/LNetUpdateBagCacheOk.lua")
ldofile("protocol/player/LNetUpdateFace.lua")
ldofile("protocol/player/LNetPlayerTakeOnEequipment.lua")
ldofile("protocol/player/LNetGetBodyEquipment.lua")
ldofile("protocol/player/LNetGetBodyEquipmentOK.lua")
ldofile("protocol/player/LNetPlayerUpdateLevel.lua")
ldofile("protocol/player/LNetDressUpdate.lua")
ldofile("protocol/player/LNetDressUpdateOK.lua")
ldofile("protocol/player/LNetGetOnlinePlayer.lua")
ldofile("protocol/player/LNetGetOnlinePlayerOk.lua")
ldofile("protocol/player/LNetGetTeamInfoOk.lua")
ldofile("protocol/player/LNetPlayerTakeOnEquipmentOk.lua")
ldofile("protocol/player/LNetCheckPlayerPet.lua")
ldofile("protocol/player/LNetCheckPlayerPretend.lua")

-- ldofile( "protocol/player/LNetGetPlayerPretendListOK"
ldofile("protocol/test/LNetTest.lua")
--ldofile("protocol/test/LNetClear.lua")

ldofile("protocol/login/LNetGetIslandStateOK.lua")
ldofile("protocol/login/LNetLoginOK.lua")
ldofile("protocol/login/LNetAccountGetRoleActorList.lua")
ldofile("protocol/login/LNetPlayerLogin.lua")
ldofile("protocol/login/LNetPlayerRegister.lua")
ldofile("protocol/login/LNetArea.lua")
ldofile("protocol/login/LNetSendInvite.lua")
ldofile("protocol/login/LNetLoginFail.lua");
ldofile("protocol/login/LNetAuthOk.lua");

ldofile("protocol/room/LNetPlayerGetSkillListOK.lua")
ldofile("protocol/room/LNetPlayerGetSkillList.lua")
ldofile("protocol/room/LNetUpdateSkillOK.lua")
ldofile("protocol/room/LNetUpdateSkill.lua")
ldofile("protocol/room/LNetUpdateWeaponSkill.lua")
ldofile("protocol/room/LNetUpdateWeaponSkillOK.lua")
ldofile("protocol/room/LNetRoomMakePairOK.lua")
ldofile("protocol/room/LNetEnterRoom.lua")
ldofile("protocol/room/LNetEnterBossRoom.lua")
ldofile("protocol/room/LNetQuickGuildGame.lua")
ldofile("protocol/room/LNetQuickTianTiGam.lua")
ldofile("protocol/room/LNetRoomQuitRoom.lua")
ldofile("protocol/room/LNetRoomQuitRoomOK.lua")
ldofile("protocol/room/LNetAccountKuafuSynOk.lua")
ldofile("protocol/room/LNetAccountKuafuSyn.lua")
ldofile("protocol/room/LNetBossmapRoomQuitRoom.lua")


ldofile("protocol/pet/LNetPetDetermineCulture.lua")
ldofile("protocol/pet/LNetPetDetermineCultureOk.lua")
ldofile("protocol/pet/LNetGetPetAdoption.lua")
ldofile("protocol/pet/LNetGetPetAdoptionOk.lua")
ldofile("protocol/pet/LNetPetGetPetList.lua")
ldofile("protocol/pet/LNetPetGetPetListOk.lua")
ldofile("protocol/pet/LNetPetGetTaskList.lua")
ldofile("protocol/pet/LNetPetGetTaskListOk.lua")
ldofile("protocol/pet/LNetPetGetOK.lua")
ldofile("protocol/pet/LNetPetPlayd.lua")
ldofile("protocol/pet/LNetPetUpdataPetFight.lua")

ldofile("protocol/bag/lNetPlayerCheckPlayerItem.lua")
ldofile("protocol/bag/LNetDrawBagItem.lua");

ldofile("protocol/exercise/LNetGetTrialLIstOK.lua")

ldofile("protocol/hall/LNetGetMyRankInfo.lua")
ldofile("protocol/hall/LNetGetMyRankInfoOK.lua")
ldofile("protocol/hall/LNetGetRoomList.lua")
ldofile("protocol/hall/LNetGetRoomListOK.lua")

ldofile("protocol/pvp/LNetGetReward.lua")
ldofile("protocol/pvp/LNetGetRewardOK.lua")
ldofile("protocol/pvp/LNetGetRankList.lua")
ldofile("protocol/pvp/LNetGetRankListOk.lua")
ldofile("protocol/pvp/LNetGetTTRankList.lua")
-- ldofile("protocol/pvp/LNetGetTTRankListOK.lua")
ldofile("protocol/pvp/LNetGetZLRankList.lua")
ldofile("protocol/pvp/LNetGetCFRankList.lua")
ldofile("protocol/pvp/LNetGetSSRakList.lua")
ldofile("protocol/pvp/LNetChallenge.lua");

ldofile("protocol/pvp/LNetKingPvpTaks.lua")
ldofile("protocol/pvp/LNetKingPvp.lua")
ldofile("protocol/pvp/LNetKingPvpAreaRank.lua")
ldofile("protocol/pvp/LNetKingWinDotRank.lua")
ldofile("protocol/pvp/LNetWorldFrightRank.lua");
ldofile("protocol/pvp/LNetRoomEnterRoomOk.lua");
ldofile("protocol/pvp/LNetGotoBattle.lua");
ldofile("protocol/pvp/LNetGameDay.lua");
ldofile("protocol/pvp/LNetQuickGame.lua");
ldofile("protocol/pvp/LNetPvpKuafuSyn.lua");
ldofile("protocol/pvp/LNetNewGetRoomList.lua");
ldofile("protocol/pvp/LNetFindRoom.lua");
ldofile("protocol/pvp/LNetCreateRoom.lua");

ldofile("protocol/pve/LNetPveCleanOutPveOK.lua")
ldofile("protocol/pve/LNetPveStartRound.lua")

ldofile("protocol/friend/LNetCheckFriendInfo.lua")
ldofile("protocol/friend/LNetCheckFriendInfoOK.lua")
ldofile("protocol/friend/LNetHasAddFriend.lua")
ldofile("protocol/friend/LNetAddFriend.lua")
ldofile("protocol/friend/LNetDeleteFriend.lua")

ldofile("protocol/mainscene/LNetPlayerLogClick.lua")
ldofile("protocol/mainscene/LNetSign.lua")
ldofile("protocol/mainscene/LNetSendSignTaskOk.lua")
ldofile("protocol/mainscene/LNetSendSignTask.lua")
ldofile("protocol/mainscene/LNetSignComnitTask.lua")
ldofile("protocol/mainscene/LNetSignReward.lua")
ldofile("protocol/mainscene/LNetSendRecommendBox.lua")
ldofile("protocol/mainscene/LNetChangeName.lua")

ldofile("protocol/task/LNetGetTaskListOk.lua")

ldofile("protocol/activity/LNetGetActivityTaskList.lua")
ldofile("protocol/activity/LNetGetActivityTaskListOk.lua")
ldofile("protocol/activity/LNetCommitActivityTask.lua")
ldofile("protocol/activity/LNetCommitActivityTaskOk.lua")
ldofile("protocol/activity/LNetSendExchangeCode.lua")
ldofile("protocol/activity/LNetSendExchangeCodeOK.lua")
ldofile("protocol/activity/LNetPayOK.lua")
ldofile("protocol/activity/LNetSendLoginTask.lua");

ldofile("protocol/gve/LNetBossmapRoomSendBossmapItems.lua")
ldofile("protocol/gve/LNetBossmapRoomGetRoomListOk.lua")
ldofile("protocol/gve/LNetBossmapRoomGetBossmapItems.lua")
ldofile("protocol/gve/LNetBossmapRoomEnterRoomOk.lua")
ldofile("protocol/gve/LNetBooseToRoom.lua")
ldofile("protocol/gve/LNetShowSpanSeverLoading.lua")
ldofile("protocol/gve/LNetBossmapRrward.lua")


ldofile("protocol/chat/LNetChatReceiveMessage.lua");
ldofile("protocol/chat/LNetRoomBeInvite.lua");
ldofile("protocol/chat/LNetBoosMapBeInvite.lua");
ldofile("protocol/chat/LNetGameQueueOk.lua");
ldofile("protocol/chat/LNetSendChatMessage.lua");
ldofile("protocol/chat/LNetPvpChatMessage.lua");

ldofile("protocol/system/LNetErrorProtocol.lua");
ldofile("protocol/system/LNetCheckNetSpeed.lua");
ldofile("protocol/system/LNetUpdateNetSpeed.lua");

ldofile("protocol/strengthen/LNetMerge.lua");
ldofile("protocol/strengthen/LNetStarUpgrade.lua");
ldofile("protocol/strengthen/LNetStarUpgradeOk.lua");
ldofile("protocol/hero/LNetGetPlayerPretendList.lua");
ldofile("protocol/hero/LNetGetPretendGenItem.lua");
ldofile("protocol/hero/LNetSendZHTP.lua");
ldofile("protocol/guild/lNetGuildList.lua")
ldofile("protocol/guild/lNetApplyList.lua")
ldofile("protocol/guild/lNetCreateGuild.lua")
ldofile("protocol/guild/lNetCancelApply.lua")
ldofile("protocol/guild/LNetGetGuildInfoOK.lua");
ldofile("protocol/guild/lNetApplyJoinGuild.lua")
ldofile("protocol/guild/LNetGetMemberListOK.lua");
ldofile("protocol/guild/LNetGetApplyListOk.lua")
ldofile("protocol/guild/LNetGetGuildInfo.lua");
ldofile("protocol/guild/lNetDealGuildApply.lua");
ldofile("protocol/guild/lNetUpdateRoleId.lua");
ldofile("protocol/guild/lNetUpdateNotice.lua");
ldofile("protocol/guild/lNetQuitGuild.lua");
ldofile("protocol/guild/lNetGetGoddessList.lua");
ldofile("protocol/guild/lNetUpgradeGoddess.lua");
ldofile("protocol/guild/lNetUpgradeGoddessOk.lua");
ldofile("protocol/guild/lNetUpgradeStarGoddess.lua");
ldofile("protocol/guild/lNetGetEventList.lua");
ldofile("protocol/guild/lNetInvetePlyaerGuild.lua");
ldofile("protocol/guild/LNetGetGuildRankList.lua");
ldofile("protocol/guild/LNetGetGuildRankListOK.lua");
ldofile("protocol/guild/lNetGetGuildBattleRank.lua");
ldofile("protocol/guild/lNetGetGuildPveList.lua");
ldofile("protocol/guildwar/LNetGetGuildZhuShouList.lua");
ldofile("protocol/guildwar/LNetGetGuildZhuShouListOK.lua");
ldofile("protocol/guildwar/LNetAddGuildZhuShou.lua");
ldofile("protocol/guildwar/LNetGetGuildBattleReward.lua");
ldofile("protocol/guildwar/LNetAddGuildZhuShouOk.lua");
ldofile("protocol/guildwar/LNetLootMapData.lua");
ldofile("protocol/guildwar/LNetGotoLoot.lua");
ldofile("protocol/guildwar/LNetGetGuildUserJfListOk.lua");
ldofile("protocol/guildwar/LNetGetGuildBattleRankListOk.lua");
ldofile("protocol/guildwar/LNetGetGuildUserMatchRecord.lua");
ldofile("protocol/guildwar/LNetGetGuildPveLogListOk.lua");
ldofile("protocol/guildwar/LNetGetGuildScoreRewardList.lua");
ldofile("protocol/guildwar/LNetGetGuildScoreReward.lua");
ldofile("protocol/guildwar/LNetGuildMapInfo.lua");
ldofile("protocol/guildwar/LNetGuildJfRankList.lua");
ldofile("protocol/guildwar/LNetGuildBatteReward.lua");
ldofile("protocol/guildwar/LNetQuickGuildPve.lua");
ldofile("protocol/guildwar/LNetStartGuildMatch.lua");
ldofile("protocol/guildwar/LNetCheckCanAvenge.lua");
ldofile("protocol/christmas/LNetGetChristmasBellRankData.lua");

-- 发送网络协议
function lSend(buf, pThis, bShowLoading)
    buf:addWriteCallback( function(pProtocolWriter)
        local pLProtocolWriter = clscast(pProtocolWriter, "ProtocolWriter");
        buf:setMainType(buf.iMainType);
        buf:setSubType(buf.iSubType);
        buf:lOnSendBuf(pLProtocolWriter);
    end );
    if pThis ~= nil and pThis.lSend ~= nil then
        pThis:lSend(buf, false, bShowLoading);
    else
        send(buf);
    end
end

function lGetReaderBuf(buf)
    buf:addWriteCallback( function(pProtocolWriter)
        local pLProtocolWriter = clscast(pProtocolWriter, "ProtocolWriter");
        buf:setMainType(buf.iMainType);
        buf:setSubType(buf.iSubType);
        buf:lOnSendBuf(pLProtocolWriter);
    end );
    return buf:getReaderFromWriteData();
end

-- 接受网络协议
function lOnProcessProtocol(pBuf, pThis, strThisName)
    local castBuf = clscast(pBuf, "ProtocolReader")
    local iMainType = pBuf:getCmdMainType();
    local iSubType = pBuf:getCmdSubType();
    local pLBuf = nil;
    local pLThis = clscast(pThis, strThisName);
    -- [[
    if LProtocolList[iMainType] ~= nil and LProtocolList[iMainType][iSubType] ~= nil then
        if pBuf:getFlag() == -1 then
            pLBuf = LNetErrorProtocol.new();
            pLBuf:lOnRecvBuf(pBuf);
        else
            local clsBuf = LProtocolList[iMainType][iSubType];
            pLBuf = clsBuf.new();
            pLBuf:lOnRecvBuf(pBuf);
        end
    end

    if pLBuf ~= nil and pLThis.lOnNetRecv ~= nil then
        pThis:lOnNetRecv(pLBuf);
    else
        return 0;
    end

    if pLBuf ~= nil then
        clscast(pLBuf, "CCObject"):release();
    end
    -- ]]
    return 1;
end

-- 生成消息队列
for k, v in pairs(LProtocol) do
    if v.iMainType ~= nil and v.iSubType ~= nil then
        local iMainType = tonumber(v.iMainType);
        local iSubType = tonumber(v.iSubType);
        if nil == LProtocolList[iMainType] then
            LProtocolList[iMainType] = { };
        end
        if LProtocolList[iMainType][iSubType] ~= nil then
            -- 检测消息定义有没有重复
            cclog("protocol is same, iMainType=%d iSubType=%d", iMainType, iSubType);
        else
            LProtocolList[iMainType][iSubType] = v;
        end
    end
end
