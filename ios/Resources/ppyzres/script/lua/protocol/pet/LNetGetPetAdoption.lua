--region LNetGetPetAdoption.lua
--Author : Administrator
--Date   : 2014/12/11
--此文件由[BabeLua]插件自动生成
--创建一个网络协议类
LNetGetPetAdoption = class("LNetGetPetAdoption", function()
    return AbstractData:create();
end);
--把协议加入消息队列里面
table.insert(LProtocol, LNetGetPetAdoption);


local m = LNetGetPetAdoption;

--定义变量


--定义主协议和子协议
m.iMainType = MAIN_PET;
m.iSubType = PET_GetPetAdoption;

--接受协议处理
function LNetGetPetAdoption:lOnRecvBuf(buf) 
end

--发送协议处理
function LNetGetPetAdoption:lOnSendBuf(buf)

end



--endregion
