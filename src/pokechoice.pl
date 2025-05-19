:- dynamic(pemain/1).
:- dynamic(pokeChoice/2).

% Predikat: pokemon(Name, Rarity, Type, HP, ATK, DEF, Skill1, Skill2, EvolvedForm)
pokemon(charmander, common, fire, 35, 15, 10, scratch, ember, charmeleon).
pokemon(squirtle, common, water, 40, 12, 15, tackle, water_gun, wartotle).
pokemon(pidgey, common, flying, 30, 14, 10, tackle, gust, none).
pokemon(charmeleon, common, fire, 0, 0, 0, ember, fire_spin, none).
pokemon(wartortle, common, water, 0, 0, 0, water_gun, bubble, none).
pokemon(pikachu, rare, electric, 30, 16, 10, shock, quick_attack, none).
pokemon(geodude, rare, rock, 30, 20, 25, tackle, rock_throw, none).
pokemon(snorlax, epic, normal, 70, 30, 20, tackle, rest, none).
pokemon(articuno, legendary, ice, 60, 28, 35, gust, ice_shard, none).

% type_modifier(Attack, Defend, x%Modifier)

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

type_modifier(AttType, DefType, 1):-
    \+ (type_modifier(AttType, DefType, 1.5)),
    \+ (type_modifier(AttType, DefType, 0.5)).

damage_calc(Power, ATK, DEF, AttType, DefType, Damage) :- 
    DEF > 0,
    type_modifier(AttType, DefType, Modifier),
    Raw is (Power * ATK / DEF * 0.2),
    Damage is Raw * Modifier. 


% BaseExpRarity
baseExpRarity(common, 20).
baseExpRarity(rare, 30).
baseExpRarity(epic, 40).
baseExpRarity(legendary, 50).

% EXPDidapat
baseEXPGivenRarity(common, 10).
baseEXPGivenRarity(rare, 20).
baseEXPGivenRarity(epic, 30).
baseEXPGivenRarity(legendary, 40).





