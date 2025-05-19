% ==========================
% FAKTA SKILL DAN EFEK
% ==========================


% ==========================
% SKILL
% ==========================
% skill(NamaSkill, Tipe, Power, EfekID)
skill(tackle, normal, 35, no_effect).
skill(scracth, normal, 35, no_effect).
skill(ember, fire, 40, burn_effect).
skill(water_gun, water, 40, no_effect).
skill(gust, flying, 30, no_effect).
skill(fire_spin, fire, 35, dot_effect). %dot = damage over time
skill(bubble, water, 30, debuff_atk_effect).
skill(thunder_shock, electric, 40, paralyze_effect).
skill(quick_attack, normal, 30, first_strike_effect).
skill(rock_throw, rock, 50, no_effect).
skill(rest, normal, 0, heal_sleep_effect).
skill(ice_shard, ice, 40, first_strike_effect).

% ==========================
% EFEK DARI SKILL
% ==========================

effectType(burn_effect, burn).
effectType(dot_effect, dot).
effectType(debuff_atk_effect, debuff).
effectType(paralyze_effect, paralyze).
effectType(heal_sleep_effect, heal).
effectType(first_strike_effect, first_strike).
effectType(no_effect, none).

% ==========================
% DETAIL EFEK
% ==========================

effectDetail(burn_effect, burn_data(0.1, 3, 2)).         
effectDetail(dot_effect, dot_data(5, 2)).                
effectDetail(debuff_atk_effect, debuff_data(atk, 0.1, -3)).
effectDetail(paralyze_effect, paralyze_data(0.1, 0.2)).     
effectDetail(heal_sleep_effect, heal_data(0.4, 1)).       


% ==========================
% MODIFIER ANTAR TIPE
% ==========================
% Super Effective (1.5x)
type_modifier(fire, ice, 1.5).
type_modifier(water, fire, 1.5). 
type_modifier(water, rock, 1.5). 
type_modifier(electric, water, 1.5). 
type_modifier(electric, flying, 1.5). 
type_modifier(rock, fire, 1.5). 
type_modifier(rock, flying, 1.5). 
type_modifier(rock, ice, 1.5). 

% Not Effective (0.5x)
type_modifier(fire, water, 0.5).
type_modifier(fire, rock, 0.5).
type_modifier(fire, fire, 0.5).
type_modifier(water, electric, 0.5).
type_modifier(water, water, 0.5).
type_modifier(flying, electric, 0.5).
type_modifier(flying, rock, 0.5).
type_modifier(flying, ice, 0.5).
type_modifier(rock, water, 0.5).
type_modifier(rock, rock, 0.5).
type_modifier(ice, water, 0.5).
type_modifier(ice, fire, 0.5).
type_modifier(ice, rock, 0.5).
type_modifier(ice, water, 0.5).
type_modifier(normal, rock, 0.5).

%  Normal
typeModifier(AttType, DefType, 1):-
    \+ (type_modifier(AttType, DefType, 1.5)),
    \+ (type_modifier(AttType, DefType, 0.5)).


% ==========================
% RULE: HITUNG DAMAGE
% ==========================
% calculateDamage(Skill, TipeTarget, Atk, Def, BaseDamage, TotalDamage)
calculateDamage(Skill, TipeTarget, Atk, Def, BaseDmg, TotalDmg) :-
    skill(Skill, TipeSkill, Power, _),
    BaseDmg is (Power * Atk / Def) * 1/5,
    type_modifier(TipeSkill, TipeTarget, Mod),
    TotalDmg is round(BaseDmg * Mod).

