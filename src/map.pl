:- dynamic(tile/3).  
:- dynamic(player_pos/2).
:- dynamic(moves_left/1).
:- dynamic(pokemon_location/5). % Name, Rarity, X, Y, Level

% Fakta Pokémon
pokemon(charmander, common, fire, 5, 0, 35, 15, 10, scratch, ember, charmeleon).
pokemon(squirtle, common, water, 5, 0, 40, 12, 15, tackle, water_gun, wartotle).
pokemon(pidgey, common, flying, 5, 0, 30, 14, 10, tackle, gust, none).
pokemon(charmeleon, common, fire, 5, 0, 0, 0, 0, ember, fire_spin, none).
pokemon(wartortle, common, water, 5, 0, 0, 0, 0, water_gun, bubble, none).
pokemon(pikachu, rare, electric, 5, 0, 30, 16, 10, shock, quick_attack, none).
pokemon(geodude, rare, rock, 5, 0, 30, 20, 25, tackle, rock_throw, none).
pokemon(snorlax, epic, normal, 5, 0, 70, 30, 20, tackle, rest, none).
pokemon(articuno, legendary, ice, 5, 0, 60, 28, 35, gust, ice_shard, none).

% Inisialisasi jumlah move
init_moves :- 
    retractall(moves_left(_)), 
    assertz(moves_left(20)).

% Inisialisasi posisi pemain
init_player :-
    random(0, 8, X),
    random(0, 8, Y),
    retractall(player_pos(_, _)),
    assertz(player_pos(X, Y)).

% Cek apakah petak kosong (tidak ada tile atau pemain)
is_tile_empty(X, Y) :-
    \+ tile(X, Y, _),
    \+ player_pos(X, Y).

% Cek apakah petak adalah rumput dan belum ditempati Pokémon
is_grass_empty(X, Y) :-
    tile(X, Y, grass),
    \+ pokemon_location(_, _, X, Y, _).

% Inisialisasi rumput dengan batas percobaan
init_grass(0, _) :- !.
init_grass(N, Tries) :-
    Tries > 0,
    random(0, 8, X),
    random(0, 8, Y),
    is_tile_empty(X, Y),  
    assertz(tile(X, Y, grass)),
    N1 is N - 1,
    Tries1 is Tries - 1,
    init_grass(N1, Tries1).
init_grass(N, Tries) :-
    Tries > 0,
    Tries1 is Tries - 1,
    init_grass(N, Tries1).
init_grass(_, 0) :- 
    write('Error: Gagal menempatkan rumput, tidak cukup petak kosong!'), nl,
    fail.

% Inisialisasi Pokémon common dengan batas percobaan
init_common(0, _) :- !.
init_common(N, Tries) :-
    Tries > 0,
    random(0, 8, X),
    random(0, 8, Y),
    is_tile_empty(X, Y),
    assertz(tile(X, Y, common)),
    N1 is N - 1,
    Tries1 is Tries - 1,
    init_common(N1, Tries1).
init_common(N, Tries) :-
    Tries > 0,
    Tries1 is Tries - 1,
    init_common(N, Tries1).
init_common(_, 0) :- 
    write('Error: Gagal menempatkan Pokémon common, tidak cukup petak kosong!'), nl,
    fail.

% Menghitung panjang daftar
length_list([], 0).
length_list([_|T], N) :-
    length_list(T, N1),
    N is N1 + 1.

% Mengambil elemen ke-N dari daftar (0-based indexing)
get_nth(0, [H|_], H) :- !.
get_nth(N, [_|T], E) :-
    N > 0,
    N1 is N - 1,
    get_nth(N1, T, E).

% Memilih elemen acak dari daftar
random_select(Element, List) :-
    length_list(List, Len),
    Len > 0,
    random(0, Len, Index),
    get_nth(Index, List, Element).

% Memilih Pokémon secara acak berdasarkan rarity
select_pokemon_by_rarity(Rarity, Name) :-
    findall(Name, pokemon(Name, Rarity, _, _, _, _, _, _, _, _, _), PokemonList),
    PokemonList \= [],
    random_select(Name, PokemonList).

% Inisialisasi Pokémon dengan rarity tertentu di petak rumput dengan batas percobaan
init_pokemon_rarity(0, _, _) :- !.
init_pokemon_rarity(N, Rarity, Tries) :-
    Tries > 0,
    findall([X, Y], is_grass_empty(X, Y), GrassList),
    GrassList \= [],
    random_select([X, Y], GrassList),
    select_pokemon_by_rarity(Rarity, Name),
    random(3, 16, Level),
    assertz(pokemon_location(Name, Rarity, X, Y, Level)),
    N1 is N - 1,
    Tries1 is Tries - 1,
    init_pokemon_rarity(N1, Rarity, Tries1).
init_pokemon_rarity(N, Rarity, Tries) :-
    Tries > 0,
    Tries1 is Tries - 1,
    init_pokemon_rarity(N, Rarity, Tries1).
init_pokemon_rarity(_, _, 0) :- 
    write('Error: Gagal menempatkan Pokémon, tidak cukup petak rumput kosong!'), nl,
    fail.

% Inisialisasi semua Pokémon dengan rarity di atas common
init_pokemon :-
    init_pokemon_rarity(1, legendary, 100),
    init_pokemon_rarity(3, epic, 100),
    init_pokemon_rarity(5, rare, 100).

% Inisialisasi peta
init_map :-
    randomize,
    retractall(tile(_, _, _)),
    retractall(pokemon_location(_, _, _, _, _)),
    init_moves,
    init_player,
    init_grass(32, 1000),
    init_common(10, 1000),
    init_pokemon.

% Simbol untuk peta
symbol(grass, '#').
symbol(common, 'C').
symbol(player, 'P').
symbol(empty, '-').

% Cetak baris peta
print_row(8, _) :- nl, !.
print_row(X, Y) :-
    (player_pos(X, Y) -> symbol(player, Sym);
     tile(X, Y, T) -> symbol(T, Sym);
     symbol(empty, Sym)),
    write(Sym), write(' '),
    X1 is X + 1,
    print_row(X1, Y).

% Cetak seluruh peta
print_map(8) :- !.
print_map(Y) :-
    print_row(0, Y),        
    Y1 is Y + 1,
    print_map(Y1).

% Tampilkan peta
showMap :-
    moves_left(T), 
    write('Move left: '), write(T), nl, nl,
    print_map(0).

% Tampilkan lokasi Pokémon untuk debugging
show_pokemon_locations :-
    pokemon_location(Name, Rarity, X, Y, Level),
    write('Pokemon: '), write(Name), write(', Rarity: '), write(Rarity), 
    write(', Location: ('), write(X), write(', '), write(Y), write('), Level: '), write(Level), nl,
    fail.
show_pokemon_locations.

% Validasi dan proses pergerakan
move(w) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    Y1 is Y - 1,
    (Y1 >= 0 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(X, Y1)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke atas'), nl,
        write('Move left: '), write(M1), nl,
        check_tile(X, Y1)
    ;
        write('Gagal bergerak ke atas! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl
    ).

move(a) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    X1 is X - 1,
    (X1 >= 0 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(X1, Y)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke kiri'), nl,
        write('Move left: '), write(M1), nl,
        check_tile(X1, Y)
    ;
        write('Gagal bergerak ke kiri! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl
    ).

move(s) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    Y1 is Y + 1,
    (Y1 < 8 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(X, Y1)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke bawah'), nl,
        write('Move left: '), write(M1), nl,
        check_tile(X, Y1)
    ;
        write('Gagal bergerak ke bawah! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl
    ).

move(d) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    X1 is X + 1,
    (X1 < 8 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(X1, Y)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke kanan'), nl,
        write('Move left: '), write(M1), nl,
        check_tile(X1, Y)
    ;
        write('Gagal bergerak ke kanan! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl
    ).

% Cek petak yang dimasuki pemain
check_tile(X, Y) :-
    (tile(X, Y, grass) ->
        (pokemon_location(Name, Rarity, X, Y, Level) ->
            write('Kamu memasuki semak-semak!'), nl,
            write('Kamu menemukan '), write(Name), write(' dengan rarity '), write(Rarity), write('! Pilih opsi:'), nl,
            write('1. Bertarung'), nl,
            write('2. Tangkap'), nl,
            write('3. Kabur (noob)'), nl
        ;
            write('Kamu memasuki semak-semak!'), nl,
            write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl
        )
    ;
        (tile(X, Y, common) ->
            write('Kamu menemukan Pokemon common! Pilih opsi:'), nl,
            write('1. Bertarung'), nl,
            write('2. Tangkap'), nl,
            write('3. Kabur (noob)'), nl
        ;
            true % Petak kosong, tidak ada aksi khusus
        )
    ),
    heal_pokemon.

% Dummy predicate untuk pemulihan HP
heal_pokemon :-
    write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'), nl.

% Validasi input pengguna
valid_input(w).
valid_input(a).
valid_input(s).
valid_input(d).
valid_input(['EXIT']).

% Membaca input pengguna
read_input(Input) :-
    write('Masukkan arah (W/A/S/D) atau [EXIT] untuk keluar: '),
    read(Input).

% Loop utama permainan
game_loop :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Masukkan [EXIT] untuk keluar.'), nl,
        showMap,
        read_input(Input),
        (Input = ['EXIT'] ->
            write('Permainan selesai!'), nl
        ;
            write('Langkah habis! Hanya [EXIT] yang diperbolehkan.'), nl,
            game_loop
        )
    ;
        read_input(Input),
        (Input = ['EXIT'] ->
            write('Permainan selesai!'), nl
        ;
            (valid_input(Input) ->
                move(Input),
                showMap,
                game_loop
            ;
                write('Input salah! Harap masukkan W, A, S, D, atau [EXIT].'), nl,
                showMap,
                game_loop
            )
        )
    ).

% Mulai permainan
moveStart :-
    init_map,
    write('Permainan dimulai! Gunakan W (atas), A (kiri), S (bawah), D (kanan) untuk bergerak.'), nl,
    showMap,
    game_loop.