% boss.pl
:- dynamic(opponent_pokemon/6).

% -----------------------------
% Landing Message Final Boss Battle
% -----------------------------
start_boss_battle :-
    nl, typewriter_print('Final Boss: Mewtwo has appeared!'),
    typewriter_print('Prepare for the ultimate battle!'),
    countdown(3),
    select_player_pokemon(PlayerPokemon),
    start_battle(PlayerPokemon, mewtwo).

% -----------------------------
% Display Countdown 
% -----------------------------
countdown(0) :- write('>> BATTLE START! <<'), nl, !.
countdown(N) :-
    format('Battle begins in... ~w~n', [N]),
    sleep(1),
    N1 is N - 1,
    countdown(N1).

% -----------------------------
% Typewriter Printing
% -----------------------------
typewriter_print(Text) :-
    atom_chars(Text, Chars),
    typewriter_chars(Chars), nl.

typewriter_chars([]).
typewriter_chars([Char|Rest]) :-
    write(Char),
    flush_output,
    sleep(0.03),
    typewriter_chars(Rest).
