:- dynamic(skill_cooldown/3).  

% Check if a Pokemon is alive (has HP > 0)
isAlive(Pokemon) :-
    player_pokemon(Pokemon, _, HP, _, _, _),
    HP > 0.

% ===========================
% Typewriter Effect (no centering, revised with [Head|Tail])
% ===========================
typewriter_print(Text) :-
    atom_chars(Text, Chars),
    typewriter_chars(Chars), nl.

typewriter_chars([]).
typewriter_chars([Char|Rest]) :-
    write(Char),
    flush_output,
    sleep(0.03),
    typewriter_chars(Rest).

% ===========================
% Countdown Before Battle
% ===========================
countdown(0) :-
    write('>> Battle Start! <<'), nl, nl, !.
countdown(N) :-
    format('Battle begins in... ~w~n', [N]),
    sleep(1),
    N1 is N - 1,
    countdown(N1).

% ===========================
% Final Battle
% ===========================

start_boss_battle :-
    typewriter_print('Final Boss: Mewtwo has appeared!'),
    typewriter_print('Prepare for the ultimate battle!'),
    nl, countdown(3),
    select_player_pokemon(PlayerPokemon),
    assertz(player_pokemon(mewtwo, 20, 250, 250, 300, 250)),
    battle_boss_loop(PlayerPokemon).

battle_boss_loop(PlayerPokemon) :-
    (   \+ isAlive(PlayerPokemon) ->
        % Check if there are any other alive Pokémon
        findall(Poke, (player_pokemon(Poke, _, HP, _, _, _), HP > 0, Poke \= PlayerPokemon), AliveOthers),
        (   AliveOthers = [] ->
            write('Yahh, semua Pokemonmu sudah pingsan! Kamu kalah dari Mewtwo...'), nl
        ;   write('Pokemonmu pingsan! Pilih Pokemon lain untuk bertarung:'), nl,
            write(AliveOthers), nl,
            read(NewPoke),
            (   member(NewPoke, AliveOthers) ->
                battle_boss_loop(NewPoke)
            ;   write('Pilihan tidak valid, coba lagi.'), nl,
                battle_boss_loop(PlayerPokemon)
            )
        )

    ;   \+ isAlive(mewtwo) ->
        write('Puhh sepuhh final bossnya kalah puh... Kamu menang!'), nl
        
    ;   % Show stats and options
        show_pokemon_stats(PlayerPokemon, mewtwo),
        write('Pilih langkah anda (1. Attack, 2. Defend, 3. Use Skill, 4. Switch): '), read(Action),
        player_turn(Action, PlayerPokemon, NewPlayerPokemon),
        boss_turn(NewPlayerPokemon),
        tick_cooldowns(mewtwo),
        battle_boss_loop(NewPlayerPokemon)
    ).

player_turn(1, P, P) :- attack(P, mewtwo).
player_turn(2, P, P) :- defend(P).
player_turn(3, P, P) :- 
    write('Masukkan skill yang inin digunakan: '), read(Skill), 
    useSkill(P, mewtwo, Skill).
player_turn(4, _, New) :- 
    write('Ganti ke Pokemon: '), read(New),
    select_pokemon(New).  % assumes it sets as active

% Boss randomly chooses action
boss_turn(PlayerPokemon) :-
    isAlive(mewtwo),
    random(1, 4, Choice),
    (   Choice = 1 -> boss_attack(PlayerPokemon)
    ;   Choice = 2 -> boss_skill(PlayerPokemon)
    ;   Choice = 3 -> defend(mewtwo)
    ).

% Regular attack
boss_attack(PlayerPokemon) :-
    attack(mewtwo, PlayerPokemon).

% Use one of two skills (if not on cooldown)
boss_skill(PlayerPokemon) :-
    ( skill_cooldown(mewtwo, mind_shock, N), N > 0 ->
        write('Mind Shock is on cooldown. Using Psychic Blast...'), nl,
        useSkill(mewtwo, PlayerPokemon, psychic_blast)
    ;   random(0, 2, R),
        (R = 0 ->
            useSkill(mewtwo, PlayerPokemon, psychic_blast)
        ;
            useMindShock
        )
    ).

useMindShock :-
    findall(P, player_pokemon(P, _, Cur, _, _, _), Party),
    write('Mewtwo uses Mind Shock!'), nl,
    forall(member(P, Party),
        (   player_pokemon(P, L, HP, Max, ATK, DEF),
            calculate_damage(300, 300, DEF, Dmg),  % boss ATK is 300
            NewHP is max(0, HP - Dmg),
            retract(player_pokemon(P, L, HP, Max, ATK, DEF)),
            assertz(player_pokemon(P, L, NewHP, Max, ATK, DEF)),
            write(P), write(' takes '), write(Dmg), write(' damage!'), nl
        )
    ),
    assertz(skill_cooldown(mewtwo, mind_shock, 2)).

% Tick down cooldowns
tick_cooldowns(Pokemon) :-
    forall(skill_cooldown(Pokemon, Skill, T),
        (   T1 is T - 1,
            retract(skill_cooldown(Pokemon, Skill, T)),
            (T1 > 0 -> assertz(skill_cooldown(Pokemon, Skill, T1)); true)
        )
    ).
