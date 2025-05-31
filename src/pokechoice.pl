:- dynamic(pokemon/11).
:- dynamic(evolution_level/3).


% ==================
% FAKTA: pokemon(Name, Rarity, Type, Level, EXP, HP, ATK, DEF, Skill1, Skill2, EvolvedForm)
% ==================

pokemon(charmander, common, fire, 5, 0, 35, 15, 10, scratch, ember, charmeleon).
pokemon(squirtle, common, water, 5, 0, 40, 12, 15, tackle, water_gun, wartotle).
pokemon(pidgey, common, flying, 5, 0, 30, 14, 10, tackle, gust, none).
pokemon(charmeleon, common, fire, 5, 0, 0, 0, 0, ember, fire_spin, none).
pokemon(wartortle, common, water, 5, 0, 0, 0, 0, water_gun, bubble, none).
pokemon(pikachu, rare, electric, 5, 0, 30, 16, 10, shock, quick_attack, none).
pokemon(geodude, rare, rock, 5, 0, 30, 20, 25, tackle, rock_throw, none).
pokemon(snorlax, epic, normal, 5, 0, 70, 30, 20, tackle, rest, none).
pokemon(articuno, legendary, ice, 5, 0, 60, 28, 35, gust, ice_shard, none).

% ====================================
% FINAL BOSS ADDITION: FAKTA POKEMON
% ====================================

% Define Mewtwo as boss Pokemon
pokemon(mewtwo, legendary, psychic, 20, 0, 250, 300, 250, psychic_blast, mind_shock, none).

% ==================
% FAKTA: baseExpRarity(Rarity, BaseExpRarity)
% ==================
baseExpRarity(common, 20).
baseExpRarity(rare, 30).
baseExpRarity(epic, 40).
baseExpRarity(legendary, 50).

% ==================
% FAKTA: baseEXPGivenRarity(Rarity, BaseExpGivenRarity)
% ==================
baseEXPGivenRarity(common, 10).
baseEXPGivenRarity(rare, 20).
baseEXPGivenRarity(epic, 30).
baseEXPGivenRarity(legendary, 40).


% ==================
% RULE: RequiredEXP 
% ==================
required_exp(Rarity, CurrentLevel, ExpNeeded) :- 
    baseExpRarity(Rarity, BaseExpRarity),
    ExpNeeded is CurrentLevel * BaseExpRarity.

% ==================
% RULE: GivenExp
% ==================
given_exp(Rarity, EnemyLevel, ExpGiven):-
    baseEXPGivenRarity(Rarity, BaseExpGivenRarity),
    ExpGiven is BaseExpGivenRarity + (EnemyLevel * 2).

% ==================
% RULE: CanLevelUp
% ==================
can_level_up(CurrentExp, Rarity, CurrentLevel) :- 
    required_exp(Rarity, CurrentLevel, ExpNeeded),
    CurrentExp >= ExpNeeded. 


% ==================
% RULE: get_skill2
% ==================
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

% ==================
% Rule: Level Up
% ==================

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
    retract(pokemon(Name, Rarity, Type, _, _, _, _, _, _, _, _)),
    assertz(pokemon(Name, Rarity, Type, NewLevel, NewExp, NewHP, NewATK, NewDEF, NewSkill1, NewSkill2, EvolvedForm)),
    format('~w leveled up to level ~w!~n', [Name, NewLevel]),
    format('HP: ~w -> ~w, ATK: ~w -> ~w, DEF: ~w -> ~w~n', [CurrentHP, NewHP, CurrentATK, NewATK, CurrentDEF, NewDEF]),
    format('Skill1: ~w, Skill2: ~w~n', [NewSkill1, NewSkill2]), !.

level_up(Name, _, _, _, _, _, _, _, _, _, _) :-
    format('Cannot level up ~w: insufficient EXP or invalid pokemon. ~n', [Name]),
    !.
% ==================
% Rule: Level Up Pokemon
% ==================
level_up_pokemon(Name) :-
    pokemon(Name, Rarity, Type, Level, Exp, HP, ATK, DEF, Skill1, Skill2, EvolvedForm),
    ( level_up(Name, Rarity, Type, Level, Exp, HP, ATK, DEF, Skill1, Skill2, EvolvedForm) ->
        evolve(Name, _)
    ; true).

% ==================
% FAKTA: evolution_level(PokemonName, TargetEvolutionName, RequiredLevel)
% ==================
evolution_level(charmander, charmeleon, 15).
evolution_level(squirtle, wartortle, 15).

% % ==================
% % RULE: can_evolve
% % ================== 
% can_evolve(Name, CurrentLevel, EvolvedForm):- 
%     evolution_level(Name, EvolvedForm, RequiredLevel),
%     CurrentLevel >= RequiredLevel.

% ==================
% RULE: Evolve
% ==================
evolve(Name, NewName) :-
    pokemon(Name, Rarity, Type, Level, Exp, HP, ATK, DEF, _, _, EvolvedForm),
    EvolvedForm \= none, 
    evolution_level(Name, EvolvedForm, RequiredLevel),
    Level >= RequiredLevel,
    pokemon(EvolvedForm, _, _, _, _, _, _, _, EvolvedSkill1, EvolvedSkill2, _),
    retract(pokemon(Name, Rarity, Type, _, _, _, _, _, _, _, _)),
    assertz(pokemon(EvolvedForm, Rarity, Type, Level, Exp, HP, ATK, DEF, EvolvedSkill1, EvolvedSkill2, none)),
    NewName = EvolvedForm,
    format('~w berevolusi menjadi ~w!~n', [Name, EvolvedForm]), !.

evolve(Name, _) :-
    format('Cannot evolve ~w: level too low or no evolved form', [Name]), !.
