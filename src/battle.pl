:- [skill].
:- [pokechoice].
:- [map].
:- [start].

% Select pokemon from party 
select_pokemon(Pokemon) :- 
    pokemon(Pokemon, _, _, _, _, _, _, _, _, _, _),
    format('You selected ~w.~n', [Pokemon]).

% Choice: Attack 
attack(PlayerPokemon, OpponentPokemon) :- 
    pokemon(PlayerPokemon, _, PlayerType, _, _, PlayerHP, PlayerATK, _, PlayerSkill1, PlayerSkill2, _),
    pokemon(OpponentPokemon, _, OpponentType, _, OpponentHP, OpponentATK, _, OpponentSkill1, OpponentSkill2, _),
    format('~w attacks ~w!~n', [PlayerPokemon, OpponentPokemon]),
    calculate_damage(Power, PlayerATK, OpponentType, Damage),
    NewOpponentHP is OpponentHP - Damage,
    format('~w takes ~w damage! HP: ~w -> ~w~n', [OpponentPokemon, Damage, OpponentHP, NewOpponentHP]),
    (NewOpponentHP =< 0 ->
        format('~w has fainted!~n', [OpponentPokemon])
    ; 
        format('~w is still standing with HP: ~w~n', [OpponentPokemon, NewOpponentHP])
    ),
    !.


% Choice: Defend 
defend(Pokemon) :-
    format('~w is defending!~n', [Pokemon]),
    % Defend effect will be applied next attack, reduce 30% damage
    assertz(status_effect(Pokemon, defend)).

% Choice 3: Use Skill
useSkill(PlayerPokemon, OpponentPokemon, Skill) :-
    pokemon(PlayerPokemon, _, PlayerType, _, _, PlayerHP, PlayerATK, _, PlayerSkill1, PlayerSkill2, _),
    pokemon(OpponentPokemon, _, OpponentType, _, OpponentHP, OpponentATK, _, OpponentSkill1, OpponentSkill2, _),
    (Skill = PlayerSkill1 ; Skill = PlayerSkill2),
    skillPokemon(Skill, SkillType, Power, EffectID),
    format('~w uses ~w!~n', [PlayerPokemon, Skill]),
    calculate_damage(Power, PlayerATK, OpponentType, Damage),
    NewOpponentHP is OpponentHP - Damage,
    format('~w takes ~w damage! HP: ~w -> ~w~n', [OpponentPokemon, Damage, OpponentHP, NewOpponentHP]),
    (NewOpponentHP =< 0 ->
        format('~w has fainted!~n', [OpponentPokemon])
    ; 
        format('~w is still standing with HP: ~w~n', [OpponentPokemon, NewOpponentHP])
    ),
    apply_effect(EffectID, PlayerPokemon, OpponentPokemon),
    !.

% Is Alive boolean 
isAlive(Pokemon) :-
    pokemon(Pokemon, _, _, _, HP, _, _, _, _, _, _),
    HP > 0.

% Battle Loop 
battle_loop(PlayerPokemon, OpponentPokemon) :-
    isAlive(PlayerPokemon),
    isAlive(OpponentPokemon),
    format('~nYour turn! Choose an action:~n'),
    format('1. Attack~n'),
    format('2. Defend~n'),
    format('3. Use Skill~n'),
    read(Action),
    (Action = 1 -> 
        attack(PlayerPokemon, OpponentPokemon)
    ; Action = 2 -> 
        defend(PlayerPokemon)
    ; Action = 3 -> 
        format('Choose a skill: ~w or ~w~n', [PlayerSkill1, PlayerSkill2]),
        read(Skill),
        useSkill(PlayerPokemon, OpponentPokemon, Skill)
    ; 
        format('Invalid action! Please choose again.~n')
    ),
    % Opponent turn
    isAlive(OpponentPokemon),
    format('Opponent\'s turn! ~w attacks!~n', [OpponentPokemon]),
    attack(OpponentPokemon, PlayerPokemon),
    battle_loop(PlayerPokemon, OpponentPokemon).

% Start Battle
start_battle(PlayerPokemon, OpponentPokemon) :-
    format('A wild ~w appears!~n', [OpponentPokemon]),
    select_pokemon(PlayerPokemon),
    format('Battle starts between ~w and ~w!~n', [PlayerPokemon, OpponentPokemon]),
    battle_loop(PlayerPokemon, OpponentPokemon),
    format('Battle ended!~n').


% Tambahkan Pokemon ke pokeball
add_pokemon_to_inventory(PokemonID) :-
    inventory(pokeball, kosong, -1),
    retract(inventory(pokeball, kosong, -1)),
    assertz(inventory(pokeball, terisi, PokemonID)), !.

% Gagal karena inventory penuh atau tidak ada pokeball kosong
add_pokemon_to_inventory(_) :-
    write('Tas penuh atau tidak ada Pokeball kosong!'), nl, fail.


% switch(idxDeck, idxTas)
switch(IdxDeck, IdxInv) :-
    findall(ID, inventory(pokeball, terisi, ID), List),
    nth1(IdxInv, List, NewPokemon),
    retract(inventory(pokeball, terisi, NewPokemon)),
    assertz(inventory(pokeball, kosong, -1)),

    % Ganti Pokémon aktif di deck
    switch_active_pokemon(IdxDeck, NewPokemon),
    write('Pokemon berhasil ditukar!'), nl.
