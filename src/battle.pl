
:- dynamic(player_pokemon/6).
:- dynamic(status_effect/2).


% Select pokemon from party 
select_pokemon(Pokemon) :- 
    player_pokemon(Pokemon, Level, CurrentHP, MaxHP, ATK, DEF),
    write('You selected '), write(Pokemon), write('.'), nl.

% Cek apakah Pokémon hidup
isAlive(Pokemon) :-
    player_pokemon(Pokemon, _, CurrentHP, _, _, _),
    CurrentHP > 0.

% Choice: Attack 
attack(PlayerPokemon, OpponentPokemon) :- 
    player_pokemon(PlayerPokemon, _, _, _, PlayerATK, _),
    player_pokemon(OpponentPokemon, Level, OpponentHP, MaxHP, _, DEF),
    pokemon(PlayerPokemon, _, PlayerType, _, _, _, _, _, _, _, _),
    pokemon(OpponentPokemon, _, OpponentType, _, _, _, _, _, _, _, _),

    (   status_effect(OpponentPokemon, defend) ->
        % Calculate damage with reduced effect by 30% when defending
        calculate_damage(20, PlayerATK, OpponentDEF, Damage),
        ReducedDamage is Damage * 0.7,  % Reduce damage by 30%
        write(OpponentPokemon), write(' is defending! The damage is reduced by 30%.'), nl
    ;   % If not defending, calculate normal damage
        calculate_damage(20, PlayerATK, OpponentDEF, Damage),
        ReducedDamage is Damage
    ),

    NewOpponentHP is OpponentHP - ReducedDamage,
    write(PlayerPokemon), write(' attacks '), write(OpponentPokemon), write('!'), nl,
    write(OpponentPokemon), write(' takes '), write(ReducedDamage), write(' damage! HP: '), 
    write(OpponentHP), write(' -> '), write(NewOpponentHP), nl,

    retract(player_pokemon(OpponentPokemon, Level, OpponentHP, MaxHP, ATK, DEF)),
    assertz(player_pokemon(OpponentPokemon, Level, NewOpponentHP, MaxHP, ATK, DEF)).
    

% Choice: Defend 
defend(Pokemon) :-
    write(Pokemon), write(' is defending!'), nl,
    assertz(status_effect(Pokemon, defend)).

% Choice: Use Skill
useSkill(PlayerPokemon, OpponentPokemon, Skill) :-
    player_pokemon(PlayerPokemon, _, _, _, PlayerATK, _),
    player_pokemon(OpponentPokemon, Level, OpponentHP, MaxHP, _, DEF),
    pokemon(PlayerPokemon, _, PlayerType, _, _, _, _, _, PlayerSkill1, PlayerSkill2, _),
    (Skill = PlayerSkill1 ; Skill = PlayerSkill2),
    skillPokemon(Skill, SkillType, Power, EffectID),
    write(PlayerPokemon), write(' uses '), write(Skill), write('!'), nl,
    calculate_damage(Power, PlayerATK, OpponentType, Damage),
    NewOpponentHP is OpponentHP - Damage,
    write(OpponentPokemon), write(' takes '), write(Damage), write(' damage! HP: '), 
    write(OpponentHP), write(' -> '), write(NewOpponentHP), nl,
    retract(player_pokemon(OpponentPokemon, Level, OpponentHP, MaxHP, ATK, DEF)),
    assertz(player_pokemon(OpponentPokemon, Level, NewOpponentHP, MaxHP, ATK, DEF)),
    (NewOpponentHP =< 0 ->
        write(OpponentPokemon), write(' has fainted!'), nl
    ; 
        write(OpponentPokemon), write(' is still standing with HP: '), write(NewOpponentHP), nl
    ),
    apply_effect(EffectID, PlayerPokemon, OpponentPokemon),
    !.

battle_loop(PlayerPokemon, OpponentPokemon) :-
    % First, check if either Pokémon has fainted
    (   \+ isAlive(PlayerPokemon) ->  
        write('Your '), write(PlayerPokemon), write(' has fainted! Battle lost!'), nl
    ;   \+ isAlive(OpponentPokemon) ->  
        write(OpponentPokemon), write(' has fainted! You win!'), nl
    ;   % If both Pokémon are alive, continue the battle
        show_pokemon_stats(PlayerPokemon, OpponentPokemon),
        write('Your turn! Choose an action:'), nl,
        write('1. Attack'), nl,
        write('2. Defend'), nl,
        write('3. Use Skill'), nl,
        read(Action),
        write('Action received: '), write(Action), nl, % Logging
        (Action = 1 -> 
            attack(PlayerPokemon, OpponentPokemon),
            opponent_turn(PlayerPokemon, OpponentPokemon),
            battle_loop(PlayerPokemon, OpponentPokemon)
        ; Action = 2 -> 
            defend(PlayerPokemon),
            opponent_turn(PlayerPokemon, OpponentPokemon),
            battle_loop(PlayerPokemon, OpponentPokemon)
        ; Action = 3 -> 
            pokemon(PlayerPokemon, _, _, _, _, _, _, _, PlayerSkill1, PlayerSkill2, _),
            write('Choose a skill: '), write(PlayerSkill1), write(' or '), write(PlayerSkill2), nl,
            read(Skill),
            useSkill(PlayerPokemon, OpponentPokemon, Skill),
            opponent_turn(PlayerPokemon, OpponentPokemon),
            battle_loop(PlayerPokemon, OpponentPokemon)
        ; 
            write('Invalid action! Please choose again.'), nl,
            battle_loop(PlayerPokemon, OpponentPokemon)
        )
    ).

% Giliran lawan
opponent_turn(PlayerPokemon, OpponentPokemon) :-
    isAlive(OpponentPokemon),
    write('Opponent\'s turn! '), write(OpponentPokemon), write(' attacks!'), nl,
    attack(OpponentPokemon, PlayerPokemon),
    retract(status_effect(PlayerPokemon, defend)).
opponent_turn(_, _).

% Start Battle
start_battle(PlayerPokemon, OpponentPokemon) :-
    write('A wild '), write(OpponentPokemon), write(' appears!'), nl,
    select_pokemon(PlayerPokemon),
    write('Battle starts between '), write(PlayerPokemon), write(' and '), write(OpponentPokemon), write('!'), nl,
    % Inisialisasi lawan
    pokemon(OpponentPokemon, _, _, Level, _, MaxHP, ATK, DEF, _, _, _),
    assertz(player_pokemon(OpponentPokemon, Level, MaxHP, MaxHP, ATK, DEF)),
    battle_loop(PlayerPokemon, OpponentPokemon),
    % Bersihkan lawan
    retractall(player_pokemon(OpponentPokemon, _, _, _, _, _)),
    write('Battle ended!'), nl.


% Tambahkan Pokemon ke pokeball
add_pokemon_to_inventory(PokemonID) :-
    inventory(pokeball, kosong, -1),
    retract(inventory(pokeball, kosong, -1)),
    assertz(inventory(pokeball, terisi, PokemonID)), !.

% Gagal karena inventory penuh atau tidak ada pokeball kosong
add_pokemon_to_inventory(_) :-
    write('Tas penuh atau tidak ada Pokeball kosong!'), nl, fail.

/* Switch Pokemon between party and inventory */
setParty(IdxParty, IdxBag) :-
    party(PartyList),
    length(PartyList, PartyLen),
    PartyLen >= 1, PartyLen =< 4, /* Party size between 1 and 4 */
    IdxParty >= 0, IdxParty < PartyLen,
    findall(PokemonID, inventory(pokeball, terisi, PokemonID), BagList),
    length(BagList, BagLen),
    IdxBag >= 0, IdxBag < BagLen,
    nth0(IdxParty, PartyList, OldPokemon),
    nth0(IdxBag, BagList, NewPokemon),
    replace_nth0(PartyList, IdxParty, NewPokemon, NewPartyList),
    retract(party(PartyList)),
    assertz(party(NewPartyList)),
    retract(inventory(pokeball, terisi, NewPokemon)),
    assertz(inventory(pokeball, terisi, OldPokemon)),
    /* Update player_pokemon facts for consistency */
    retractall(player_pokemon(OldPokemon, _, _, _, _, _)),
    retractall(player_pokemon(NewPokemon, _, _, _, _, _)),
    pokemon(NewPokemon, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    (   pokemon_location(NewPokemon, _, _, _, Level) ->
        true
    ;   Level = 5
    ),
    assertz(player_pokemon(NewPokemon, Level, MaxHP, MaxHP, ATK, DEF)),
    write('Pemain menukar '), write(OldPokemon), write(' di party dengan '), write(NewPokemon), write(' di bag.'), nl,
    write('Pokemon yang ada di party saat ini:'), nl,
    print_party(NewPartyList, 1),
    !.
setParty(_, _) :-
    write('Invalid index for party or bag, or party size is not between 1 and 4!'), nl,
    fail.

% Helper to replace nth element in list (0-based)
replace_nth0([_|T], 0, X, [X|T]).
replace_nth0([H|T], N, X, [H|R]) :- N > 0, N1 is N - 1, replace_nth0(T, N1, X, R).

% Helper to print party with numbering
print_party([], _).
print_party([Pokemon|Rest], N) :-
    format('~d. ~w~n', [N, Pokemon]),
    N1 is N + 1,
    print_party(Rest, N1).

% Dummy calculate_damage untuk pengujian
calculate_damage(Power, ATK, _, Damage) :-
    Damage is Power + (ATK // 2).

% Dummy apply_effect untuk pengujian
apply_effect(_, _, _) :- true.

% Dummy skillPokemon untuk pengujian
skillPokemon(scratch, normal, 20, none).
skillPokemon(ember, fire, 25, none).

show_pokemon_stats(PlayerPokemon, OpponentPokemon) :-
    player_pokemon(PlayerPokemon, _, PlayerCurrentHP, MaxHP, ATK, DEF),
    player_pokemon(OpponentPokemon, _, OpponentCurrentHP, _, _, _),
    write('--- Current Stats ---'), nl,
    write('Player Pokemon: '), write(PlayerPokemon), nl,
    write('HP: '), write(PlayerCurrentHP), write('/'), write(MaxHP), nl,
    write('ATK: '), write(ATK), nl,
    write('DEF: '), write(DEF), nl,
    write('Opponent Pokemon: '), write(OpponentPokemon), nl,
    write('HP: '), write(OpponentCurrentHP), nl,
    nl.