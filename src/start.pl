:- dynamic(party/1).
:- dynamic(player/1).

/* start_game: setup awal permainan */
start_game :-
    write('Masukkan nama pemain: '), read(Name),
    retractall(player(_)), asserta(player(Name)),
    retractall(party(_)),
    write('Pilih 2 starter pokemon dari daftar berikut:'), nl,
    write('1. charmander'), nl,
    write('2. squirtle'), nl,
    write('3. pidgey'), nl,
    pilih_starter(Poke1, Poke2),
    asserta(party([Poke1, Poke2])),
    init_inventory,
    init_map,
    write('Permainan dimulai! Gunakan perintah: moveRight, moveLeft, moveUp, moveDown, showBag, showStats, heal, switchPokemon.'), nl,
    showMap.

/* Mapping angka ke nama pokemon */
starter_by_choice(1, charmander).
starter_by_choice(2, squirtle).
starter_by_choice(3, pidgey).

/* Pengulangan input jika salah */
pilih_starter(Poke1, Poke2) :-
    write('Pilih Pokemon pertama (1-3): '), read(C1),
    write('Pilih Pokemon kedua (1-3): '), read(C2),
    starter_by_choice(C1, Poke1),
    starter_by_choice(C2, Poke2),
    Poke1 \= Poke2, !.
pilih_starter(Poke1, Poke2) :-
    write('Pilihan tidak valid atau duplikat. Coba lagi.'), nl,
    pilih_starter(Poke1, Poke2).