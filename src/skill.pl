:- dynamic (current_hp/2).
:- dynamic (status_effect/2).
% ==========================
% FAKTA SKILL DAN EFEK
% ==========================


% ==========================
% SKILL
% ==========================
% skill(NamaSkill, Tipe, Power, EfekID)
skillPokemon(tackle, normal, 35, no_effect).
skillPokemon(scracth, normal, 35, no_effect).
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
    skill(Skill, TipeSkill, Power, _),
    BaseDmg is (Power * Atk / Def) * 1/5,
    modifier(TipeSkill, TipeTarget, Mod),
    TotalDmg is round(BaseDmg * Mod).



% ==========================
% OUTPUT EFEK
% ==========================
evalEffect(Skill, OutputEff):-
    skill(Skill,_,_, EffectID),
    effectType(EffectID, Type),
    (
        Type = none -> OutputEff = none;
        effectDetail(EffectID, EffectData),
        applyEff(EffectData, Type, OutputEff)
    ).

% applyEff akan mengaplikasikan efek ke target berdasarkan probabilitas

% Menghasilkan true jika angka acak <= Chance
isSuceed(Chance) :-
    random(0.0, 1.0, R),
    R =< Chance.

% ==========================
% GET/SET HP
% ==========================

get_current_hp(Pokemon, HP) :- current_hp(Pokemon, HP).
set_current_hp(Pokemon, NewHP) :-
    retractall(current_hp(Pokemon, _)),
    assertz(current_hp(Pokemon, NewHP)).