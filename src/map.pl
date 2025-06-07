:- dynamic(tile/3).  
:- dynamic(player_pos/2).
:- dynamic(moves_left/1).
:- dynamic(pokemon_location/5).
:- dynamic(inventory/4).
:- dynamic(player_pokemon/6).
:- dynamic(heal_count/1).   
:- dynamic(base_catch_rate/1).

base_catch_rate(0).
/* Initialize heal count */
init_heal_count :-
    retractall(heal_count(_)),
    assertz(heal_count(2)).

/* Initialize moves */
init_moves :-
    retractall(moves_left(_)),
    assertz(moves_left(20)).

/* Initialize player position */
init_player :-
    random(0, 8, X),
    random(0, 8, Y),
    retractall(player_pos(_, _)),
    assertz(player_pos(X, Y)).

/* Initialize Pokemon Center */
init_pokecenter :-
    random(0, 8, X),
    random(0, 8, Y),
    isTileEmpty(X, Y),
    assertz(tile(X, Y, pokecenter)),
    !.
init_pokecenter :-
    init_pokecenter.

/* Initialize players Pokemon based on party */
init_player_pokemon :-
    retractall(player_pokemon(_, _, _, _, _, _)),
    party(PokemonList),
    init_pokemon_from_list(PokemonList).

init_pokemon_from_list([]).
init_pokemon_from_list([Name|Rest]) :-
    pokemon(Name, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    (   pokemon_location(Name, _, _, _, Level) ->
        true
    ;   Level = 1
    ),
    assertz(player_pokemon(Name, Level, MaxHP, MaxHP, ATK, DEF)),
    init_pokemon_from_list(Rest).

/* Check if tile is empty */
isTileEmpty(X, Y) :-
    \+ tile(X, Y, _),
    \+ player_pos(X, Y).

/* Check if tile is grass and empty */
is_grass_empty(X, Y) :-
    tile(X, Y, grass),
    \+ pokemon_location(_, _, X, Y, _).

/* Check if tile is valid for common Pokemon */
is_valid_for_common(X, Y) :-
    (tile(X, Y, grass); \+ tile(X, Y, _)),
    \+ player_pos(X, Y),
    \+ pokemon_location(_, _, X, Y, _).

/* Initialize grass tiles */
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

/* Initialize common Pokemon */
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

/* List length */
length_list([], 0).
length_list([_|T], N) :-
    length_list(T, N1),
    N is N1 + 1.

/* Get nth element (0-based) */
get_nth(0, [H|_], H) :- !.
get_nth(N, [_|T], E) :-
    N > 0,
    N1 is N - 1,
    get_nth(N1, T, E).

/* Randomly select from list */
random_select(Element, List) :-
    length_list(List, Len),
    Len > 0,
    random(0, Len, Index),
    get_nth(Index, List, Element).

/* Select Pokemon by rarity */
select_pokemon_by_rarity(Rarity, Name) :-
    findall(PkmnName,
            (pokemon(PkmnName, Rarity, _, _, _, _, _, _, _, _, _), PkmnName \== mewtwo),
            PokemonList),
    PokemonList \= [],
    random_select(Name, PokemonList).

/* Initialize Pokemon with rarity */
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

/* Initialize all Pokemon */
init_pokemon :-
    init_pokemon_rarity(1, legendary, 100),
    init_pokemon_rarity(3, epic, 100),
    init_pokemon_rarity(5, rare, 100).

/* Show party stats */
show_party_stats :-
    nl, write('--- Statistik Party Pokemon ---'), nl,
    (   party(PartyList), PartyList \= [] ->
        display_stats_for_each_pokemon_in_list(PartyList)
    ;   write('Party Anda kosong.'), nl
    ),
    write('-----------------------------'), nl, nl.

display_stats_for_each_pokemon_in_list([]).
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

/* Initialize map */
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
    init_pokemon,
    init_pokecenter,
    init_heal_count.

/* Symbols for map */
symbol(grass, '#').
symbol(common, 'C').
symbol(player, 'P').
symbol(pokecenter, 'H').
symbol(empty, '-').

/* Print map */
print_horizontal_line_big :-
    write('+-----+-----+-----+-----+-----+-----+-----+-----+'), nl.

print_cell_line(8, _, _) :-
    write('|'), nl, !.
print_cell_line(X, Y, LineType) :-
    write('|'),
    (   LineType == symbol_line ->
        (   player_pos(X, Y) -> symbol(player, Sym)
        ;   tile(X, Y, pokecenter) -> symbol(pokecenter, Sym)
        ;   tile(X, Y, grass) -> symbol(grass, Sym)
        ;   pokemon_location(_, common, X, Y, _),
            \+ tile(X, Y, grass) -> symbol(common, Sym)
        ;   symbol(empty, Sym)
        ),
        format('  ~w  ', [Sym])
    ;   write('     ')
    ),
    X1 is X + 1,
    print_cell_line(X1, Y, LineType).

print_map_big_blocks(8) :-
    print_horizontal_line_big, !.
print_map_big_blocks(Y) :-
    print_horizontal_line_big,
    print_cell_line(0, Y, empty_line_above),
    print_cell_line(0, Y, symbol_line),
    print_cell_line(0, Y, empty_line_below),
    Y1 is Y + 1,
    print_map_big_blocks(Y1).

/* Show map */
showMap :-
    moves_left(T),
    write('Move left: '), write(T), nl, nl,
    print_map_big_blocks(0).

/* Show Pokemon locations for debugging */
show_pokemon_locations :-
    pokemon_location(Name, Rarity, X, Y, Level),
    write('Pokemon: '), write(Name), write(', Rarity: '), write(Rarity),
    write(', Location: ('), write(X), write(', '), write(Y), write('), Level: '), write(Level), nl,
    fail.
show_pokemon_locations.

/* Heal all Pokemon */
heal :-
    player_pos(X, Y),
    tile(X, Y, pokecenter),
    heal_count(Count),
    Count > 0,
    /* Heal party Pokemon */
    findall([Name, Level, _, MaxHP, ATK, DEF],
            player_pokemon(Name, Level, _, MaxHP, ATK, DEF),
            PartyPokemonList),
    heal_all_pokemon(PartyPokemonList),
    /* Heal bag Pokemon */
    findall(PokemonID, inventory(_, pokeball, terisi, PokemonID), BagPokemonList),
    heal_bag_pokemon(BagPokemonList),
    NewCount is Count - 1,
    retract(heal_count(Count)),
    assertz(heal_count(NewCount)),
    write('Seluruh Pokemon dalam party dan bag telah dipulihkan!'), nl,
    write('Heal tersisa: '), write(NewCount), nl,
    moves_left(T),
    write('Turn tersisa: '), write(T), nl,
    showMap,
    !.
heal :-
    player_pos(X, Y),
    \+ tile(X, Y, pokecenter),
    write('Kamu tidak berada di PokeCenter! Cari petak dengan simbol H.'), nl,
    showMap,
    fail.
heal :-
    heal_count(Count),
    Count =< 0,
    write('Kamu sudah menggunakan semua kesempatan heal!'), nl,
    showMap,
    fail.

/* Helper to heal all party Pokemon */
heal_all_pokemon([]).
heal_all_pokemon([[Name, Level, _, MaxHP, ATK, DEF]|Rest]) :-
    retractall(player_pokemon(Name, Level, _, MaxHP, ATK, DEF)),
    assertz(player_pokemon(Name, Level, MaxHP, MaxHP, ATK, DEF)),
    heal_all_pokemon(Rest).

/* Helper to heal all bag Pokemon */
heal_bag_pokemon([]).
heal_bag_pokemon([Name|Rest]) :-
    pokemon(Name, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    (   pokemon_location(Name, _, _, _, Level) ->
        true
    ;   Level = 5
    ),
    retractall(player_pokemon(Name, _, _, _, _, _)),
    assertz(player_pokemon(Name, Level, MaxHP, MaxHP, ATK, DEF)),
    heal_bag_pokemon(Rest).

/* Validate and process movement */
moveUp :-
    moves_left(M),
    (   M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl, nl,
        start_boss_battle, !
    ;   player_pos(X, Y),
        Y1 is Y - 1,
        (   Y1 >= 0 ->
            retract(player_pos(X, Y)),
            assertz(player_pos(X, Y1)),
            M1 is M - 1,
            retract(moves_left(M)),
            assertz(moves_left(M1)),
            write('Bergerak ke atas.'), nl,
            heal_player_pokemon_on_move,       
            check_tile(X, Y1, _)
        ;   write('Gagal bergerak ke atas! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
            showMap
        )
    ).

moveLeft :-
    moves_left(M),
    (   M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl, nl,
        start_boss_battle, !
    ;   player_pos(X, Y),
        X1 is X - 1,
        (   X1 >= 0 ->
            retract(player_pos(X, Y)),
            assertz(player_pos(X1, Y)),
            M1 is M - 1,
            retract(moves_left(M)),
            assertz(moves_left(M1)),
            write('Bergerak ke kiri.'), nl,
            heal_player_pokemon_on_move,       
            check_tile(X1, Y, _)
        ;   write('Gagal bergerak ke kiri! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
            showMap
        )
    ).

moveDown :-
    moves_left(M),
    (   M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl, nl,
        start_boss_battle, !
    ;   player_pos(X, Y),
        Y1 is Y + 1,
        (   Y1 < 8 ->
            retract(player_pos(X, Y)),
            assertz(player_pos(X, Y1)),
            M1 is M - 1,
            retract(moves_left(M)),
            assertz(moves_left(M1)),
            write('Bergerak ke bawah.'), nl,
            heal_player_pokemon_on_move,       
            check_tile(X, Y1, _)
        ;   write('Gagal bergerak ke bawah! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
            showMap
        )
    ).

moveRight :-
    moves_left(M),
    (   M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl, nl,
        start_boss_battle, !
    ;   player_pos(X, Y),
        X1 is X + 1,
        (   X1 < 8 ->
            retract(player_pos(X, Y)),
            assertz(player_pos(X1, Y)),
            M1 is M - 1,
            retract(moves_left(M)),
            assertz(moves_left(M1)),
            write('Bergerak ke kanan.'), nl,
            heal_player_pokemon_on_move,       
            check_tile(X1, Y, _)
        ;   write('Gagal bergerak ke kanan! Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'), nl,
            showMap
        )
    ).


/* Catch Pokemon */
catch_pokemon(Name, Rarity) :-
    count_empty_pokeballs(EmptyCount),
    EmptyCount > 0,
    (Rarity = common -> BaseRate is 40;
     Rarity = rare -> BaseRate is 30;
     Rarity = epic -> BaseRate is 25;
     Rarity = legendary -> BaseRate is 20),
    random(0, 36, RandomRate),
    base_catch_rate(B),
    CatchRate is BaseRate + RandomRate + B,
    write('Hasil catch rate: '), write(CatchRate), nl,
    (CatchRate > 50 ->
        write('Kamu berhasil menangkap '), write(Name), write('!'), nl,
        pokemon(Name, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
        pokemon_location(Name, Rarity, X, Y, Level),
        addPokemonInventory(Name),
        retract(pokemon_location(Name, Rarity, X, Y, _)),
        (tile(X, Y, common) -> retract(tile(X, Y, common)); true),
        showMap,
        !
    ;
        write('Kamu gagal menangkap '), write(Name), write('!'), nl,
        write('Persiapkan dirimu! Pertarungan dimulai!'), nl,
        select_player_pokemon(PlayerPokemon),
        start_battle(PlayerPokemon, Name),
        !
    ).
catch_pokemon(Name, _) :-
    write('Kamu gagal menangkap '), write(Name), write('! Tidak ada Pokeball kosong!'), nl,
    showMap,
    !.

show_battle_pokemon_stats(PokemonName) :-
    player_pokemon(PokemonName, Level, CurrentHP, MaxHP, ATK, DEF),
    pokemon(PokemonName, Rarity, Type, _, _, _, _, _, Skill1, Skill2, _),
    write('----------------------------------------'), nl,
    format('~w (Level ~w)~n', [PokemonName, Level]),
    format('Type: ~w~n', [Type]),
    format('Rarity: ~w~n', [Rarity]),
    format('HP: ~w/~w~n', [CurrentHP, MaxHP]),
    format('Attack: ~w~n', [ATK]),
    format('Defense: ~w~n', [DEF]),
    write('Skills:'), nl,
    % Handle skills properly
    format('1. ~w~n', [Skill1]),
    (Skill2 \= none -> 
        format('2. ~w~n', [Skill2])
    ; true),
    write('----------------------------------------'), nl.

/* Select player's Pokemon for battle */
select_player_pokemon(PlayerPokemon) :-
    party(PokemonList),
    (PokemonList \= [] ->
        write('Available Pokemon:'), nl,
        % Show stats for each Pokemon in party
        forall(member(Pokemon, PokemonList), 
            show_battle_pokemon_stats(Pokemon)
        ),
        write('Choose your Pokemon (type the name): '),
        read(PlayerPokemon),
        (member(PlayerPokemon, PokemonList) ->
            format('You chose ~w!~n', [PlayerPokemon])
        ;   
            write('Invalid choice! Please select a Pokemon from your party.'), nl,
            fail
        )
    ;   
        write('You have no Pokemon in your party!'), nl,
        fail
    ).

/* Interact with Pokemon */
interact(Name, Rarity, Status) :-
    write('Pilih opsi (1 untuk Bertarung, 2 untuk Tangkap, 3 untuk Kabur): '), 
    read(Choice), 
    nl,
    (Choice = 1 ->
        select_player_pokemon(PlayerPokemon),
        start_battle(PlayerPokemon, Name),
        Status = battle
    ; Choice = 2 ->
        catch_pokemon(Name, Rarity),
        Status = no_battle
    ; Choice = 3 ->
        write('Kamu kabur seperti noob!'), nl,
        Status = no_battle,
        showMap
    ;
        write('Pilihan salah! Masukkan 1, 2, atau 3.'), nl,
        interact(Name, Rarity, Status)
    ).

/* Heal 20% HP of all Pokemon */
heal_player_pokemon_on_move :-
    player_pokemon(Name, Level, CurrentHP, MaxHP, ATK, DEF), 
    HealAmount is round(MaxHP * 0.20),
    NewHP_Uncapped is CurrentHP + HealAmount,
    NewHP is min(MaxHP, NewHP_Uncapped),
    (   CurrentHP \= NewHP ->
        retract(player_pokemon(Name, Level, CurrentHP, MaxHP, ATK, DEF)),
        assertz(player_pokemon(Name, Level, NewHP, MaxHP, ATK, DEF))
    ;   true
    ),
    fail.
heal_player_pokemon_on_move :-
    write('HP Pokemon pemain telah dipulihkan hingga 20% dari Max HP masing-masing.'), nl.

/* Check tile */
check_tile(X, Y, Status) :-
    (tile(X, Y, pokecenter) ->
        write('Kamu berada di PokeCenter! Gunakan perintah "heal" untuk memulihkan semua Pokemon.'), nl,
        Status = no_battle,
        showMap
    ; tile(X, Y, grass),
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
            Status = no_battle,
            showMap
        )
    ;
        (tile(X, Y, common), pokemon_location(Name, Rarity, X, Y, Level) ->
            write('Kamu menemukan '), write(Name), write(' dengan rarity '), write(Rarity), write('! Pilih opsi:'), nl,
            write('1. Bertarung'), nl,
            write('2. Tangkap'), nl,
            write('3. Kabur (noob)'), nl,
            interact(Name, Rarity, Status)
        ;
            Status = no_battle,
            showMap
        )
    ).

/* Top-level commands */
moveRight :- process_command(moveRight).
moveLeft :- process_command(moveLeft).
moveUp :- process_command(moveUp).
moveDown :- process_command(moveDown).
showBag :- process_command(showBag).
showStats :- process_command(showStats).
heal :- process_command(heal).
switchPokemon :- process_command(switchPokemon).

/* Cheat Code */
xd0412357031b03 :- show_pokemon_locations.
give_me_more_turns_please_T_T :-
    moves_left(M),
    Mn is M + 10,
    retract(moves_left(M)),
    assertz(moves_left(Mn)),
    write('Kamu diberikan 10 é langkah tambahan!'), nl.
hesoyam :- 
    /* Heal party Pokemon */
    findall([Name, Level, _, MaxHP, ATK, DEF],
            player_pokemon(Name, Level, _, MaxHP, ATK, DEF),
            PartyPokemonList),
    heal_all_pokemon(PartyPokemonList),
    /* Heal bag Pokemon */
    findall(PokemonID, inventory(_, pokeball, terisi, PokemonID), BagPokemonList),
    heal_bag_pokemon(BagPokemonList),
    write('Seluruh Pokemon dalam party dan bag telah dipulihkan!'), nl.
fly_me_to_the_moon(NewX, NewY) :-
    (NewX >= 0, NewX < 8, NewY >= 0, NewY < 8 ->
        retract(player_pos(X, Y)),
        assertz(player_pos(NewX, NewY)),
        write('Teleporting to '),
        format('~d ~d', [NewX, NewY]), nl,
        check_tile(NewX, NewY, _)
    ;
        write('Invalid Coordinate!'), nl
    ).

nee_pokemon_onegai :-  
    base_catch_rate(B),
    B1 is B + 50,
    retract(base_catch_rate(B)),       
    assertz(base_catch_rate(B1)),      
    write('Catch rate pokemon set to 100%'),
    nl.
/* Process a single command */
process_command(moveRight) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        moveRight
    ).

process_command(moveLeft) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        moveLeft
    ).

process_command(moveUp) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        moveUp
    ).

process_command(moveDown) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        moveDown
    ).

process_command(showBag) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        showBag,
        showMap
    ).

process_command(showStats) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        show_party_stats
    ).

process_command(heal) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;
        (heal ->
            true
        ;
            true
        )
    ).

process_command(switchPokemon) :-
    moves_left(M),
    (M = 0 ->
        write('Langkah yang tersisa sudah habis! Saatnya menghadapi bos terakhir...'), nl,
        start_boss_battle
    ;        write('--- Party Pokemon ---'), nl,
        party(PartyList),
        length(PartyList, PartyLen),
        (PartyList \= [] -> print_party(PartyList, 1); write('Party kosong.'), nl),
        write('Ukuran party: '), write(PartyLen), write('/4'), nl,
        write('--- Bag Pokemon ---'), nl,
        findall(PokemonID, inventory(_, pokeball, terisi, PokemonID), BagList),
        (BagList \= [] -> print_party(BagList, 1); write('Bag kosong.'), nl),
        (BagList \= [] ->
            (PartyLen < 4 ->
                write('Pilih opsi:'), nl,
                write('1. Tukar Pokemon di party dengan Pokemon di bag'), nl,
                write('2. Tambah Pokemon dari bag ke party'), nl,
                read(Choice),
                (Choice = 1, PartyList \= [] ->
                    write('Masukkan indeks party (0-based): '), read(IdxParty),
                    write('Masukkan indeks bag (0-based): '), read(IdxBag),
                    (setParty(IdxParty, IdxBag) ->
                        showMap
                    ;
                        write('Gagal menukar Pokemon! Coba lagi.'), nl,
                        showMap
                    )
                ; Choice = 2 ->
                    write('Masukkan indeks bag (0-based): '), read(IdxBag),
                    (setParty(-1, IdxBag) ->
                        showMap
                    ;
                        write('Gagal menambah Pokemon! Coba lagi.'), nl,
                        showMap
                    )
                ; Choice = 1, PartyList = [] ->
                    write('Party kosong! Gunakan opsi 2 untuk menambah Pokemon.'), nl,
                    showMap
                ;
                    write('Pilihan tidak valid!'), nl,
                    showMap
                )
            ; PartyList \= [] ->
                write('Party sudah penuh (4/4)! Hanya bisa menukar Pokemon.'), nl,
                write('Masukkan indeks party (0-based): '), read(IdxParty),
                write('Masukkan indeks bag (0-based): '), read(IdxBag),
                (setParty(IdxParty, IdxBag) ->
                    showMap
                ;
                    write('Gagal menukar Pokemon! Coba lagi.'), nl,
                    showMap
                )
            ;
                write('Party penuh dan kosong? Error tidak seharusnya terjadi.'), nl,
                showMap            )
        ;
            write('Bag kosong! Tidak ada Pokemon untuk ditambah atau ditukar.'), nl,
            showMap
        )
    ).

/* Helper to print party or bag with numbering */
print_party([], _).
print_party([Pokemon|Rest], N) :-
    format('~d. ~w~n', [N, Pokemon]),
    N1 is N + 1,
    print_party(Rest, N1).

/* Start game */
moveStart :-
    start_game.

% Cheat code:
% xd0412357031b03 : show every pokemon location
% give_me_more_turns_please_T_T: add 10 additional moves to player
% HESOYAM: heal 100% all pokemon party in party and bag
% fly_me_to_the_moon(X, Y): teleport to tile (X, Y)