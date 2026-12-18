#pragma once

#include <string>

namespace bumchiu {

struct BattleState {
    std::string stageId;
    std::string characterId;
    int playerHp = 1000;
    int enemyHp = 1000;
    int turn = 0;
    bool started = false;
    bool finished = false;
    bool victory = false;
};

class BattleEngine {
public:
    bool start(const std::string& stageId, const std::string& characterId);
    bool attack(int damage);
    bool useSkill(int damage);
    const BattleState& state() const { return state_; }

private:
    bool applyPlayerDamage(int damage);
    BattleState state_;
};

}  // namespace bumchiu
