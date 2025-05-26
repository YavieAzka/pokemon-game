% inventory(Item, State, ID).
% State = kosong / terisi
% ID hanya digunakan jika pokeball terisi oleh Pokemon tertentu

:- dynamic(inventory/3).

% Inisialisasi tas dengan 20 pokeball kosong
init_inventory :-
    retractall(inventory(_,_,_)),
    init_empty_pokeballs(20).

init_empty_pokeballs(0).
init_empty_pokeballs(N) :-
    N > 0,
    assertz(inventory(pokeball, kosong, -1)),
    N1 is N - 1,
    init_empty_pokeballs(N1).

showBag :-
    write('===== ISI TAS PEMAIN ====='), nl,
    findall(Display, displayBag(Display), Displays),
    printBag(Displays).

displayBag(Label) :-
    inventory(pokeball, kosong, -1), Label = 'Pokeball Kosong'.
displayBag(Label) :-
    inventory(pokeball, terisi, _), Label = 'Pokeball Terisi'.
displayBag(Label) :-
    inventory(tools, _, _), Label = 'Tools'.

printBag(Items) :-
    write('+----------------+----------------+----------------+----------------+'), nl,
    printRows(Items).

printRows([]).
printRows(Items) :-
    ambil4(Items, Row, Rest),
    printRow(Row),
    printRows(Rest).

ambil4([], [], []).
ambil4([A], [A], []).
ambil4([A,B], [A,B], []).
ambil4([A,B,C], [A,B,C], []).
ambil4([A,B,C,D|Rest], [A,B,C,D], Rest).

printRow(Row) :-
    write('|'),
    printSel(Row),
    fillEmptySel(Row),
    nl,
    write('+----------------+----------------+----------------+----------------+'), nl.

printSel([]).
printSel([Cell|Rest]) :-
    format(' ~w', [Cell]),
    textPad(Cell, 15),
    write(' |'),
    printSel(Rest).

textPad(Text, Width) :-
    atom_length(Text, Len),
    Spasi is Width - Len,
    printSpasi(Spasi).

printSpasi(0) :- !.
printSpasi(N) :-
    N > 0,
    write(' '),
    N1 is N - 1,
    printSpasi(N1).

fillEmptySel(Row) :-
    length(Row, Len),
    Remaining is 4 - Len,
    printSelKosong(Remaining).

printSelKosong(0).
printSelKosong(N) :-
    N > 0,
    write('                |'),
    N1 is N - 1,
    printSelKosong(N1).


% Tambahkan Pokemon ke pokeball
addPokemonInventory(PokemonID) :-
    inventory(pokeball, kosong, -1),
    retract(inventory(pokeball, kosong, -1)),
    assertz(inventory(pokeball, terisi, PokemonID)), !.

% Gagal karena inventory penuh atau tidak ada pokeball kosong
addPokemonInventory(_) :-
    write('Tas penuh atau tidak ada Pokeball kosong!'), nl, fail.

