/* start_game: setup awal permainan */
start_game :-
    write('Masukkan nama pemain: '), read(Name),
    retractall(player(_)), asserta(player(Name)),
    retractall(party(_)), retractall(bag(_)),
    write('Pilih 2 starter pokemon dari daftar berikut: '), nl,
    write('- charmander'), nl,
    write('- squirtle'), nl,
    write('- pidgey'), nl,
    read(Poke1),
    read(Poke2),
    valid_starter(Poke1), valid_starter(Poke2), Poke1 \= Poke2,
    asserta(party([Poke1, Poke2])),
    make_pokeballs(20, Pokeballs),
    asserta(bag(Pokeballs)).

/* Validasi pokemon starter */
valid_starter(charmander).
valid_starter(squirtle).
valid_starter(pidgey).

/* Membuat N pokeball kosong */
make_pokeballs(0, []) :- !.
make_pokeballs(N, [pokeball(kosong)|T]) :-
    N1 is N - 1,
    make_pokeballs(N1, T).

