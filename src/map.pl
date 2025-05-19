:- dynamic(tile/3).  
:- dynamic(player_pos/2).
:- dynamic(moves_left/1).

init_moves :- retractall(moves_left(_)), assertz(moves_left(20)).

init_player :-
    random(0, 8, X),
    random(0, 8, Y),
    retractall(player_pos(_, _)),
    assertz(player_pos(X, Y)).

init_grass(0) :- !.
init_grass(N) :-
    random(0, 8, X),
    random(0, 8, Y),
    \+ tile(X, Y, _),  % hanya isi jika belum ada
    assertz(tile(X, Y, grass)),
    N1 is N - 1,
    init_grass(N1).
init_grass(N) :-
    init_grass(N).  

init_common(0) :- !.
init_common(N) :-
    random(0, 8, X),
    random(0, 8, Y),
    \+ tile(X, Y, _),
    \+ (player_pos(X, Y)),
    assertz(tile(X, Y, common)),
    N1 is N - 1,
    init_common(N1).
init_common(N) :-
    init_common(N).  

init_map :-
    retractall(tile(_, _, _)),
    init_moves,
    init_player,
    init_grass(32),
    init_common(10).

symbol(grass, '#').
symbol(common, 'C').
symbol(player, 'P').
symbol(empty, '-').

print_row(8, _) :- nl, !.
print_row(X, Y) :-
    (player_pos(X, Y) -> symbol(player, Sym);
     tile(X, Y, T) -> symbol(T, Sym);
     symbol(empty, Sym)),
    write(Sym), write(' '),
    X1 is X + 1,
    print_row(X1, Y).

print_map(8) :- !.
print_map(Y) :-
    print_row(0, Y),
    Y1 is Y + 1,
    print_map(Y1).

showMap :-
    moves_left(T), format('Move left: ~w~n~n', [T]),
    print_map(0).
