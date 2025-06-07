
% ==========================
% FAKTA SKILL DAN EFEK
% ==========================


% ==========================
% SKILL
% ==========================
% skill(NamaSkill, Tipe, Power, EfekID)
skillPokemon(tackle, normal, 35, no_effect).
skillPokemon(scratch, normal, 35, no_effect) .
skillPokemon(ember, fire, 40, burn_effect).
skillPokemon(water_gun, water, 40, no_effect).
skillPokemon(gust, flying, 30, no_effect).
skillPokemon(fire_spin, fire, 35, dot_effect). %dot = damage over time
skillPokemon(bubble, water, 30, debuff_atk_effect).
skillPokemon(thunder_shock, electric, 40, paralyze_effect).
skillPokemon(quick_attack, normal, 30, first_strike_effect).
skillPokemon(rock_throw, rock, 50, no_effect).
skillPokemon(rest, normal, 0, heal_sleep_effect).
skillPokemon(ice_shard, ice, 40, first_strike_effect).

% ====================================
% FINAL BOSS ADDITION: SKILL POKEMON
% ====================================
skillPokemon(psychic_blast, psychic, 25, confuse_effect).
skillPokemon(mind_shock, psychic, 20, area_damage_effect).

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

% ====================================
% FINAL BOSS ADDITION: EFEK DARI SKILL
% ====================================
effectType(confuse_effect, confuse).
effectType(area_damage_effect, area_damage).

% ==========================
% DETAIL EFEK
% ==========================

effectDetail(burn_effect, burn_data(1.0, 3, 2)).         
effectDetail(dot_effect, dot_data(5, 2)).                
effectDetail(debuff_atk_effect, debuff_data(atk, 1.0, -3)).
effectDetail(paralyze_effect, paralyze_data(1.0, 1.0)).     
effectDetail(heal_sleep_effect, heal_data(0.4, 1)).       

% ====================================
% FINAL BOSS ADDITION: DETAIL EFEK
% ====================================
effectDetail(confuse_effect, confuse_data(0.2, 1)).   
effectDetail(area_damage_effect, area_damage_data(2)).  

% ==========================
% MODIFIER ANTAR TIPE
% ==========================
% Super Effective (1.5x)
modifier(fire, ice, 1.5).
modifier(water, fire, 1.5). 
modifier(water, rock, 1.5). 
modifier(electric, water, 1.5). 
modifier(electric, flying, 1.5). 
modifier(rock, fire, 1.5). 
modifier(rock, flying, 1.5). 
modifier(rock, ice, 1.5). 

% Not Effective (0.5x)
modifier(fire, water, 0.5).
modifier(fire, rock, 0.5).
modifier(fire, fire, 0.5).
modifier(water, electric, 0.5).
modifier(water, water, 0.5).
modifier(flying, electric, 0.5).
modifier(flying, rock, 0.5).
modifier(flying, ice, 0.5).
modifier(rock, water, 0.5).
modifier(rock, rock, 0.5).
modifier(ice, water, 0.5).
modifier(ice, fire, 0.5).
modifier(ice, rock, 0.5).
modifier(ice, water, 0.5).
modifier(normal, rock, 0.5).

%  Normal
modifier(AttType, DefType, 1):-
    \+ (modifier(AttType, DefType, 1.5)),
    \+ (modifier(AttType, DefType, 0.5)).


% ==========================
% RULE: HITUNG DAMAGE
% ==========================
% calculateDamage(Skill, TipeTarget, Atk, Def, BaseDamage, TotalDamage)
calculateDamage(Skill, TipeTarget, Atk, Def, BaseDmg, TotalDmg) :-
    skillPokemon(Skill, TipeSkill, Power, _),
    BaseDmg is (Power * Atk / Def) * 1/5,
    modifier(TipeSkill, TipeTarget, Mod),
    TotalDmg is truncate(BaseDmg * Mod).



% ==========================
% OUTPUT EFEK
% ==========================
evalEffect(Skill, OutputEff):-
    skillPokemon(Skill,_,_, EffectID),
    effectType(EffectID, Type),
    (
        Type = none -> OutputEff = none;
        effectDetail(EffectID, EffectData),
        applyEff(EffectData, Type, OutputEff)
    ).

% applyEff akan mengaplikasikan efek ke target berdasarkan probabilitas
% Fix burn effect application
applyEff(burn_data(Chance, Dmg, Dur), burn, Applied) :-
    active_pokemon(enemy, Target),
    \+ is_status_immune(Target),
    isSucceed(Chance),
    % Store duration with effect
    assertz(status_effect(Target, burn(Dmg, Dur))),
    format('~w was burned! Will take ~w damage for ~w turns~n', [Target, Dmg, Dur]),
    Applied = burn_applied.

% Fix dot effect application
applyEff(dot_data(Dmg, Dur), dot, Applied) :-
    active_pokemon(enemy, Target),
    \+ is_status_immune(Target),
    % Store duration with effect
    assertz(status_effect(Target, dot(Dmg, Dur))),
    format('~w is caught in fire spin! Will take ~w damage for ~w turns~n', [Target, Dmg, Dur]),
    Applied = dot_applied.

applyEff(debuff_data(Stat, Chance, Delta), debuff, Applied) :-
    \+ is_status_immune(Target),
    isSucceed(Chance),
    active_pokemon(enemy, Target),
    assertz(status_effect(Target, debuff(Stat, Delta))),
    Applied = debuff_applied.

applyEff(paralyze_data(Chance, FailChance), paralyze, Applied) :-
    \+ is_status_immune(Target),
    isSucceed(Chance),
    active_pokemon(enemy, Target),
    assertz(status_effect(Target, paralyze(FailChance))),
    Applied = paralyze_applied.

applyEff(heal_data(Percent, Turns), heal, Applied) :-
    active_pokemon(player, Self),
    assertz(status_effect(Self, heal_sleep(Percent, Turns))),
    Applied = heal_applied.

% Menghasilkan true jika angka acak <= Chance
isSucceed(Chance) :-
    random(0.0, 1.0, R),
    R =< Chance.

% ====================================
% FINAL BOSS ADDITION: APPLY EFF
% ====================================

applyEff(confuse_data(Chance, Turns), confuse, Applied) :-
    active_pokemon(enemy, Target),
    \+ is_status_immune(Target),  
    isSucceed(Chance),
    assertz(status_effect(Target, confuse(Turns))),
    Applied = confuse_applied.

applyEff(area_damage_data(Cooldown), area_damage, Applied) :-
    active_pokemon(enemy, Target),  
    Applied = area_damage_queued.  

% ==========================
% GET/SET HP
% ==========================

get_current_hp(Pokemon, HP) :- current_hp(Pokemon, HP).
set_current_hp(Pokemon, NewHP) :-
    retractall(current_hp(Pokemon, _)),
    assertz(current_hp(Pokemon, NewHP)).

% ====================================
% FINAL BOSS ADDITION: MEWTWO IMMUNITY
% ====================================
is_status_immune(mewtwo).  

% Add this after skillPokemon is selected in use_skill
% Display effect information after damage calculation
