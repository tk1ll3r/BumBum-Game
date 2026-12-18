#include "BattleEngine.hpp"

#include <algorithm>

namespace bumchiu {

bool BattleEngine::start(const std::string& stageId, const std::string& characterId) {
    if (stageId.empty() || characterId.empty()) return false;
    state_ = BattleState{};
    state_.stageId = stageId;
    state_.characterId = characterId;
    state_.started = true;
    return true;
}

bool BattleEngine::applyPlayerDamage(int damage) {
    if (!state_.started || state_.finished || damage <= 0) return false;
    state_.enemyHp = std::max(0, state_.enemyHp - damage);
    ++state_.turn;
    if (state_.enemyHp == 0) {
        state_.finished = true;
        state_.victory = true;
        return true;
    }
    // Deterministic placeholder damage. Replace with the decoded battle
    // formulas and protocol events during the gameplay port phase.
    state_.playerHp = std::max(0, state_.playerHp - std::max(1, damage / 10));
    if (state_.playerHp == 0) {
        state_.finished = true;
        state_.victory = false;
    }
    return true;
}

bool BattleEngine::attack(int damage) {
    return applyPlayerDamage(damage);
}

bool BattleEngine::useSkill(int damage) {
    return applyPlayerDamage(damage);
}

}  // namespace bumchiu
