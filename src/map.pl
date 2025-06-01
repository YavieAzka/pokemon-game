:- dynamic(tile/3).  
:- dynamic(player_pos/2).
:- dynamic(moves_left/1).
:- dynamic(pokemon_location/5). % Name, Rarity, X, Y, Level
:- dynamic(inventory/3). % pokeball, kosong/terisi, PokemonID
:- dynamic(player_pokemon/6). % Name, Level, CurrentHP, MaxHP, ATK, DEF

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

% Inisialisasi Pokémon pemain berdasarkan party
init_player_pokemon :-
    retractall(player_pokemon(_, _, _, _, _, _)),
    party(PokemonList),
    init_pokemon_from_list(PokemonList).

init_pokemon_from_list([]).
init_pokemon_from_list([Name|Rest]) :-
    pokemon(Name, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    pokemon_location(Name, _, _, _, Level),
    assertz(player_pokemon(Name, Level, MaxHP, MaxHP, ATK, DEF)),
    init_pokemon_from_list(Rest).
init_pokemon_from_list([Name|Rest]) :-
    pokemon(Name, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    \+ pokemon_location(Name, _, _, _, _),
    assertz(player_pokemon(Name, 5, MaxHP, MaxHP, ATK, DEF)),
    init_pokemon_from_list(Rest).

% Cek apakah petak kosong (tidak ada tile atau pemain)
isTileEmpty(X, Y) :-
    \+ tile(X, Y, _),
    \+ player_pos(X, Y).

% Cek apakah petak adalah rumput dan belum ditempati Pokémon
is_grass_empty(X, Y) :-
    tile(X, Y, grass),
    \+ pokemon_location(_, _, X, Y, _).

% Cek apakah petak valid untuk Pokémon common (kosong atau rumput, belum ditempati)
is_valid_for_common(X, Y) :-
    (tile(X, Y, grass); \+ tile(X, Y, _)),
    \+ player_pos(X, Y),
    \+ pokemon_location(_, _, X, Y, _).

% Inisialisasi rumput dengan batas percobaan
init_grass(0, _) :- !.
init_grass(N, Tries) :-
    Tries > 0,
    random(0, 8, X),
    random(0, 8, Y),
    isTileEmpty(X, Y),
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
    is_valid_for_common(X, Y),
    select_pokemon_by_rarity(common, Name),
    random(3, 16, Level),
    assertz(tile(X, Y, common)),
    assertz(pokemon_location(Name, common, X, Y, Level)),
    N1 is N - 1,
    Tries1 is Tries - 1,
    init_common(N1, Tries1).
init_common(N, Tries) :-
    Tries > 0,
    Tries1 is Tries - 1,
    init_common(N, Tries1).
init_common(_, 0) :-
    write('Error: Gagal menempatkan Pokemon common, tidak cukup petak kosong atau rumput!'), nl,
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
    findall(PkmnName, % Using PkmnName for clarity within findall
            (pokemon(PkmnName, Rarity, _, _, _, _, _, _, _, _, _), PkmnName \== mewtwo),
            PokemonList),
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
    write('Error: Gagal menempatkan Pokemon, tidak cukup petak rumput kosong!'), nl,
    fail.

% Inisialisasi semua Pokémon dengan rarity di atas common
init_pokemon :-
    init_pokemon_rarity(1, legendary, 100),
    init_pokemon_rarity(3, epic, 100),
    init_pokemon_rarity(5, rare, 100).

show_party_stats :-
    nl, write('--- Statistik Party Pokemon ---'), nl,
    (   party(PartyList), PartyList \= [] -> % Check if party/1 fact exists and is not empty
        display_stats_for_each_pokemon_in_list(PartyList)
    ;   write('Party Anda kosong.'), nl
    ),
    write('-----------------------------'), nl, nl.

display_stats_for_each_pokemon_in_list([]). % Base case: No more Pokemon in the list
display_stats_for_each_pokemon_in_list([PokemonName|Rest]) :-
    (   player_pokemon(PokemonName, Level, CurrentHP, MaxHP, ATK, DEF) ->
        format('~n ~w (Level ~w):~n', [PokemonName, Level]),
        format('   HP : ~w/~w~n', [CurrentHP, MaxHP]),
        format('   ATK: ~w~n', [ATK]),
        format('   DEF: ~w~n', [DEF])
    ;   
        format('~n ~w: Stats tidak ditemukan dalam data pemain.~n', [PokemonName])
    ),
    display_stats_for_each_pokemon_in_list(Rest).

% Inisialisasi peta
init_map :-
    randomize,
    retractall(tile(_, _, _)),
    retractall(pokemon_location(_, _, _, _, _)),
    init_moves,
    init_player,
    init_inventory,
    init_player_pokemon,
    init_grass(32, 1000),
    init_common(10, 1000),
    init_pokemon.

% Simbol untuk peta
symbol(grass, '#').
symbol(common, 'C').
symbol(player, 'P').
symbol(empty, '-').

% Cetak baris peta
% Helper to print the horizontal border lines of the table
print_horizontal_line_big :-
    write('+-----+-----+-----+-----+-----+-----+-----+-----+'), nl.

% Print one line of a multi-line map cell (either top padding, symbol line, or bottom padding)
% LineType can be: empty_line_above, symbol_line, empty_line_below
print_cell_line(8, _, _) :- % End of a map row cells
    write('|'), nl, !.
print_cell_line(X, Y, LineType) :-
    write('|'), % Left border of a cell
    (   LineType == symbol_line -> % If this is the line where the symbol should appear
        (   player_pos(X, Y) -> symbol(player, Sym)                 % Priority 1: Player 'P'
        ;   tile(X, Y, grass) -> symbol(grass, Sym)                  % Priority 2: Grass '#', hides anything underneath [cite: 38]
        ;   pokemon_location(_, common, X, Y, _),                   % Priority 3: Common Pokemon 'C'
            \+ tile(X, Y, grass) -> symbol(common, Sym)              %              only if not on a grass tile [cite: 40]
        ;   symbol(empty, Sym)                                       % Priority 4: Empty '-' or other
        ),
        format('  ~w  ', [Sym]) % Formats the symbol centered within 5 spaces (e.g., "  P  ")
    ;   % For empty_line_above or empty_line_below
        write('     ')         % Print 5 spaces for padding lines within the cell
    ),
    X1 is X + 1,
    print_cell_line(X1, Y, LineType).

% Prints the entire map with bigger, bordered cells
print_map_big_blocks(8) :- % After the last row (row 7) has been processed
    print_horizontal_line_big, !.
print_map_big_blocks(Y) :-
    print_horizontal_line_big,
    print_cell_line(0, Y, empty_line_above), % Top padding line for the current map row
    print_cell_line(0, Y, symbol_line),      % Line with the actual symbols for the current map row
    print_cell_line(0, Y, empty_line_below), % Bottom padding line for the current map row
    Y1 is Y + 1,
    print_map_big_blocks(Y1).

% Tampilkan peta
showMap :-
    moves_left(T),
    write('Move left: '), write(T), nl, nl,
    print_map_big_blocks(0). % Starts printing the map from row 0

% Tampilkan lokasi Pokémon untuk debugging
show_pokemon_locations :-
    pokemon_location(Name, Rarity, X, Y, Level),
    write('Pokemon: '), write(Name), write(', Rarity: '), write(Rarity),
    write(', Location: ('), write(X), write(', '), write(Y), write('), Level: '), write(Level), nl,
    fail.
show_pokemon_locations.

% Validasi dan proses pergerakan
move(w, Status) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    Y1 is Y - 1,
    (   Y1 >= 0 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(X, Y1)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke atas.'), nl,
        heal_player_pokemon_on_move,       
        check_tile(X, Y1, Status)
    ;
        write('Gagal bergerak ke atas! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
        Status = no_battle
    ).

move(a, Status) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    X1 is X - 1,
    (   X1 >= 0 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(X1, Y)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke kiri.'), nl,
        heal_player_pokemon_on_move,       
        check_tile(X1, Y, Status)
    ;
        write('Gagal bergerak ke kiri! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
        Status = no_battle
    ).

move(s, Status) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    Y1 is Y + 1,
    (   Y1 < 8 -> % Map size 0-7
        retract(player_pos(X, Y)),
        assertz(player_pos(X, Y1)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke bawah.'), nl,
        heal_player_pokemon_on_move,       
        check_tile(X, Y1, Status)
    ;
        write('Gagal bergerak ke bawah! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
        Status = no_battle
    ).

move(d, Status) :-
    moves_left(M), M > 0,
    player_pos(X, Y),
    X1 is X + 1,
    (   X1 < 8 -> % Map size 0-7
        retract(player_pos(X, Y)),
        assertz(player_pos(X1, Y)),
        M1 is M - 1,
        retract(moves_left(M)),
        assertz(moves_left(M1)),
        write('Bergerak ke kanan.'), nl,
        heal_player_pokemon_on_move,       
        check_tile(X1, Y, Status)
    ;
        write('Gagal bergerak ke kanan! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
        Status = no_battle
    ).

% Menangkap Pokémon
catch_pokemon(Name, Rarity) :-
    (Rarity = common -> BaseRate is 40;
     Rarity = rare -> BaseRate is 30;
     Rarity = epic -> BaseRate is 25;
     Rarity = legendary -> BaseRate is 20),
    random(0, 36, RandomRate),
    CatchRate is BaseRate + RandomRate,
    write('Hasil catch rate: '), write(CatchRate), nl,
    (CatchRate > 50 ->
        write('Kamu berhasil menangkap '), write(Name), write('!'), nl,
        pokemon(Name, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
        pokemon_location(Name, Rarity, X, Y, Level),
        addPokemonInventory(Name),
        assertz(player_pokemon(Name, Level, MaxHP, MaxHP, ATK, DEF)),
        retract(pokemon_location(Name, Rarity, X, Y, _)),
        (tile(X, Y, common) -> retract(tile(X, Y, common)); true)
    ;
        write('Kamu gagal menangkap '), write(Name), write('!'), nl,
        write('Persiapkan dirimu! Pertarungan dimulai!'), nl,
        select_player_pokemon(PlayerPokemon),
        start_battle(PlayerPokemon, Name)
    ).

% Memilih Pokémon pemain untuk bertarung
select_player_pokemon(PlayerPokemon) :-
    party(PokemonList),
    (PokemonList \= [] ->
        write('Pilih Pokemon untuk bertarung: '), write(PokemonList), nl,
        read(PlayerPokemon),
        member(PlayerPokemon, PokemonList),
        write('Kamu memilih '), write(PlayerPokemon), write('!'), nl
    ;
        write('Kamu tidak memiliki Pokemon di party!'), nl,
        fail
    ).

% Interaksi dengan Pokémon
interact(Name, Rarity, Status) :-
    write('Pilih opsi (1 untuk Bertarung, 2 untuk Tangkap, 3 untuk Kabur): '), read(Choice), nl,
    (Choice = 1 ->
        select_player_pokemon(PlayerPokemon),
        start_battle(PlayerPokemon, Name),
        Status = battle
    ; Choice = 2 ->
        catch_pokemon(Name, Rarity),
        Status = no_battle
    ; Choice = 3 ->
        write('Kamu kabur seperti noob!'), nl,
        Status = no_battle
    ;
        write('Pilihan salah! Masukkan 1, 2, atau 3.'), nl,
        interact(Name, Rarity, Status)
    ).

% Memulihkan 20% HP semua Pokémon
% Memulihkan HP semua Pokémon pemain setelah bergerak
heal_player_pokemon_on_move :-
    player_pokemon(Name, Level, CurrentHP, MaxHP, ATK, DEF), 
    HealAmount is round(MaxHP * 0.20), % Calculate 20% of Max HP, ensure integer
    NewHP_Uncapped is CurrentHP + HealAmount,
    NewHP is min(MaxHP, NewHP_Uncapped), % Cap HP at MaxHP
    (   CurrentHP \= NewHP -> % Only update if HP actually changes
        retract(player_pokemon(Name, Level, CurrentHP, MaxHP, ATK, DEF)),
        assertz(player_pokemon(Name, Level, NewHP, MaxHP, ATK, DEF))
    ;   true % No change in HP for this Pokemon
    ),
    fail. % Fail to backtrack and process the next player_pokemon fact
heal_player_pokemon_on_move :- % This clause is reached after all player_pokemon have been processed
    write('HP Pokemon pemain telah dipulihkan hingga 20% dari Max HP masing-masing.'), nl.

% Cek petak yang dimasuki pemain
check_tile(X, Y, Status) :-
    (tile(X, Y, grass) ->
        (pokemon_location(Name, Rarity, X, Y, Level) ->
            write('Kamu memasuki semak-semak!'), nl,
            write('Kamu menemukan '), write(Name), write(' dengan rarity '), write(Rarity), write('! Pilih opsi:'), nl,
            write('1. Bertarung'), nl,
            write('2. Tangkap'), nl,
            write('3. Kabur (noob)'), nl,
            interact(Name, Rarity, Status)
        ;
            write('Kamu memasuki semak-semak!'), nl,
            write('Sepertinya tidak ada tanda-tanda kehidupan disini...'), nl,
            Status = no_battle
        )
    ;
        (tile(X, Y, common), pokemon_location(Name, Rarity, X, Y, Level) ->
            write('Kamu menemukan '), write(Name), write(' dengan rarity '), write(Rarity), write('! Pilih opsi:'), nl,
            write('1. Bertarung'), nl,
            write('2. Tangkap'), nl,
            write('3. Kabur (noob)'), nl,
            interact(Name, Rarity, Status)
        ;
            Status = no_battle
        )
    ).

% Validasi input pengguna
valid_input(w).
valid_input(a).
valid_input(s).
valid_input(d).
valid_input(i).
valid_input('I').
valid_input('stats').

% Membaca input pengguna
read_input(Input) :-
    write('Masukkan arah (W/A/S/D), I (inventaris), atau STATS (lihat party): '), % Updated
    read(Input).

% Loop utama permainan
% Loop utama permainan - REVISED for robust command handling
game_loop :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        read_input(Input),
        ((Input = i ; Input = 'I') ->
            showBag,
            showMap,
            game_loop
        ; Input == 'stats' ->
            show_party_stats,
            showMap,
            game_loop
        ; valid_input(Input) ->
            move(Input, Status),
            (Status = no_battle -> showMap; true),
            game_loop
        ;
            write('Input salah! Harap masukkan W, A, S, D, atau I.'), nl,
            showMap,
            game_loop
        )
    ).
% Mulai permainan
moveStart :-
    start_game,
    init_map,
    write('Permainan dimulai! Gunakan W (atas), A (kiri), S (bawah), D (kanan), atau I (lihat inventaris).'), nl,
    showMap,
    game_loop.