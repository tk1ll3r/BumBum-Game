--region LDNDConversationLayer.lua
--Author : sheng
--Date   : 2016/2/23
--对话场景

LDNDConversationLayer = class("LDNDConversationLayer", function()
    return DNDScene:create(999)
end )

local m = LDNDConversationLayer

m.GAME_START = 0
m.GAME_END = 1
m.GAME_MIDFIELD = 2

-- 初始化函数
function LDNDConversationLayer:lInit()
end
--[[
function LDNDConversationLayer:lShowConversation(moment, callback, isWin)
    local result = false

    -- 开始
    if(moment == self.GAME_START and m_stSpeakData.gameStart.size() > 0)
        m_vSpeakData = m_stSpeakData.gameStart
        result = true
    end
    -- 结束
    else if(moment == GAME_END)
    {
        -- 赢
        if(isWin && m_stSpeakData.gameOverWin.size() > 0)
        {
            m_vSpeakData = m_stSpeakData.gameOverWin
            result = true
        }
        -- 输
        else if(!isWin && m_stSpeakData.gameOverFail.size() > 0)
        {
            m_vSpeakData = m_stSpeakData.gameOverFail
            result = true
        }
    }
    else
    {
        result = false
    }

    if(result)
    {
        m_talkLen = m_vSpeakData.size()
        m_talkIndex = 0
        m_endCallback = callback
        m_endCallback->retain()
        initUI()
        showTalk()
    }

    return result
end
--]]
--endregion
