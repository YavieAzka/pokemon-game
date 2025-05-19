% Predikat: pokemon(Name, Rarity, Type, Level, EXP HP, ATK, DEF, Skill1, Skill2, EvolvedForm)
pokemon(charmander, common, fire, 5, 0, 35, 15, 10, scratch, ember, charmeleon).
pokemon(squirtle, common, water, 5, 0, 40, 12, 15, tackle, water_gun, wartotle).
pokemon(pidgey, common, flying, 5, 0, 30, 14, 10, tackle, gust, none).
pokemon(charmeleon, common, fire, 5, 0, 0, 0, 0, ember, fire_spin, none).
pokemon(wartortle, common, water, 5, 0, 0, 0, 0, water_gun, bubble, none).
pokemon(pikachu, rare, electric, 5, 0, 30, 16, 10, shock, quick_attack, none).
pokemon(geodude, rare, rock, 5, 0, 30, 20, 25, tackle, rock_throw, none).
pokemon(snorlax, epic, normal, 5, 0, 70, 30, 20, tackle, rest, none).
pokemon(articuno, legendary, ice, 5, 0, 60, 28, 35, gust, ice_shard, none).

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

% Kebutuhan EXP 
required_exp(Rarity, CurrentLevel, ExpNeeded) :- 
    baseExpRarity(Rarity, BaseExpRarity),
    ExpNeeded is CurrentLevel * BaseExpRarity.

% EXP didapatkan dari mengalahkan lawan
given_exp(Rarity, EnemyLevel, ExpGiven):-
    baseEXPGivenRarity(Rarity, BaseExpGivenRarity),
    ExpGiven is BaseExpGivenRarity + (EnemyLevel * 2).

% Cek apakah bisa level up
can_level_up(CurrentExp, Rarity, CurrentLevel) :- 
    required_exp(Rarity, CurrentLevel, ExpNeeded),
    CurrentExp >= ExpNeeded. 


% Mengambil Skill2
get_skill2(Name, Level, Skill2) :- 
    (
        Level >= 10,
        (Name = charmander, Skill2 = ember
        ; Name = squirtle, Skill2 = water_gun
        ; Name = pidgey, Skill2 = gust
        ; Name = charmeleon, Skill2 = fire_spin
        ; Name = wartortle, Skill2 = bubble
        ; Name = pikachu, Skill2 = quick_attack
        ; Name = geodude, Skill2 = rock_throw
        ; Name = snorlax, Skill2 = rest
        )
    ; Skill2 = none
    ).




% evolution_level(PokemonName, TargetEvolutionName, RequiredLevel)
evolution_level(charmander, charmeleon, 15).
evolution_level(squirtle, wartortle, 15).

% cek can evolve or not 
can_evolve(Name, CurrentLevel, EvolvedForm):- 
    evolution_level(Name, EvolvedForm, RequiredLevel),
    CurrentLevel >= RequiredLevel.


evolve(Name, NewName) :-
    pokemon(Name, Rarity, Type, Level, Exp, HP, ATK, DEF, _Skill1, _Skill2, _),
    can_evolve(Name, Level, EvolvedForm),
    pokemon(EvolvedForm, _, _, _, _, _, _, _, EvolvedSkill1, EvolvedSkill2, _),
    retract(pokemon(Name, Rarity, Type, _, _, _, _, _, _, _, _)),
    assertz(pokemon(EvolvedForm, Rarity, Type, Level, Exp, HP, ATK, DEF, EvolvedSkill1, EvolvedSkill2, none)),
    NewName = EvolvedForm,
    format('~w berevolusi menjadi ~w!~n', [Name, EvolvedForm]).


level_up_pokemon(Name) :-
    pokemon(Name, Rarity, Type, Level, Exp, HP, ATK, DEF, Skill1, Skill2, EvolvedForm),
    level_up(Name, Rarity, Type, Level, Exp, HP, ATK, DEF, Skill1, Skill2, EvolvedForm).

% Level up 
level_up(Name, Rarity, Type, CurrentLevel, CurrentExp, CurrentHP, CurrentATK, CurrentDEF, CurrentSkill1, _CurrentSkill2, EvolvedForm):-
    can_level_up(CurrentExp, Rarity, CurrentLevel),
    required_exp(Rarity, CurrentLevel, ExpNeeded),
    NewLevel is CurrentLevel + 1, 
    NewExp is CurrentExp - ExpNeeded,
    NewHP is CurrentHP + 2, 
    NewATK is CurrentATK + 1, 
    NewDEF is CurrentDEF + 1, 
    NewSkill1 = CurrentSkill1,
    get_skill2(Name, NewLevel, NewSkill2), 
    NewEvolvedForm = EvolvedForm,
    retract(pokemon(Name, Rarity, Type, _, _, _, _, _, _, _, _)),
    assertz(pokemon(NewEvolvedForm, Rarity, Type, NewLevel, NewExp, NewHP, NewATK, NewDEF, NewSkill1, NewSkill2, EvolvedForm)),

    format('HP: ~w -> ~w, ATK: ~w -> ~w, DEF: ~w -> ~w~n', [CurrentHP, NewHP, CurrentATK, NewATK, CurrentDEF, NewDEF]),
    format('Skill1: ~w, Skill2: ~w~n', [NewSkill1, NewSkill2]).
