:- dynamic(inventory/4). % inventory(SlotNumber, Item, State, ID)

% Inisialisasi tas dengan 40 slot total: 20 pokeball kosong + 20 slot kosong
init_inventory :-
    retractall(inventory(_,_,_,_)),
    init_empty_pokeballs(1, 20),
    init_empty_slots(21, 40).

% Inisialisasi pokeball kosong dari slot 1-20
init_empty_pokeballs(SlotNum, MaxSlot) :-
    SlotNum > MaxSlot, !.
init_empty_pokeballs(SlotNum, MaxSlot) :-
    assertz(inventory(SlotNum, pokeball, kosong, -1)),
    NextSlot is SlotNum + 1,
    init_empty_pokeballs(NextSlot, MaxSlot).

% Inisialisasi slot kosong dari slot 21-40
init_empty_slots(SlotNum, MaxSlot) :-
    SlotNum > MaxSlot, !.
init_empty_slots(SlotNum, MaxSlot) :-
    assertz(inventory(SlotNum, empty, none, -1)),
    NextSlot is SlotNum + 1,
    init_empty_slots(NextSlot, MaxSlot).

% Menampilkan tas pemain
showBag :-
    write('===== ISI TAS PEMAIN ====='), nl,
    findall([SlotNum, Display], displayBagWithSlot(SlotNum, Display), SlotDisplays),
    sort(SlotDisplays, SortedSlotDisplays),
    extract_displays(SortedSlotDisplays, Displays),
    printBag(Displays).

displayBagWithSlot(SlotNum, Label) :-
    inventory(SlotNum, pokeball, kosong, -1), Label = 'Pokeball Kosong'.
displayBagWithSlot(SlotNum, PokemonID) :-
    inventory(SlotNum, pokeball, terisi, PokemonID).
displayBagWithSlot(SlotNum, Label) :-
    inventory(SlotNum, tools, _, _), Label = 'Tools'.
displayBagWithSlot(SlotNum, Label) :-
    inventory(SlotNum, empty, none, -1), Label = 'Slot Kosong'.

% Extract displays from sorted slot-display pairs
extract_displays([], []).
extract_displays([[_, Display]|Rest], [Display|RestDisplays]) :-
    extract_displays(Rest, RestDisplays).

printBag(Items) :-
    write('+----------------+----------------+----------------+--------------------+'), nl,
    printRows(Items).

% Mencetak baris-baris tas
printRows([]).
printRows(Items) :-
    ambil4(Items, Row, Rest),
    printRow(Row),
    printRows(Rest).

% Mengambil 4 item dari daftar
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
    write('+----------------+----------------+----------------+--------------------+'), nl.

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

% Mengisi sel kosong jika jumlah item kurang dari 4
fillEmptySel(Row) :-
    length(Row, Len),
    Remaining is 4 - Len,
    printSelKosong(Remaining).

% Mencetak sel kosong
printSelKosong(0).
printSelKosong(N) :-
    N > 0,
    write('                |'),
    N1 is N - 1,
    printSelKosong(N1).

% Tambahkan Pokemon ke pokeball
addPokemonInventory(PokemonID) :-
    findall(SlotNum, inventory(SlotNum, pokeball, kosong, -1), EmptySlots),
    EmptySlots \= [],
    sort(EmptySlots, [FirstSlot|_]),
    retract(inventory(FirstSlot, pokeball, kosong, -1)),
    assertz(inventory(FirstSlot, pokeball, terisi, PokemonID)), !.

% Gagal karena inventory penuh atau tidak ada pokeball kosong
addPokemonInventory(_) :-
    write('Tas penuh atau tidak ada Pokeball kosong!'), nl, fail.

% Hitung jumlah pokeball kosong
count_empty_pokeballs(Count) :-
    findall(_, inventory(_, pokeball, kosong, -1), List),
    length(List, Count).

% Hitung jumlah pokeball terisi
count_filled_pokeballs(Count) :-
    findall(_, inventory(_, pokeball, terisi, _), List),
    length(List, Count).

% Hitung jumlah slot kosong
count_empty_slots(Count) :-
    findall(_, inventory(_, empty, none, -1), List),
    length(List, Count).

% Tambahkan item ke slot kosong pertama yang ditemukan
addItemToEmptySlot(Item) :-
    inventory(SlotNum, empty, none, -1),
    retract(inventory(SlotNum, empty, none, -1)),
    assertz(inventory(SlotNum, Item, active, -1)),
    format('Item ~w ditambahkan ke slot ~d~n', [Item, SlotNum]), !.


% Gagal jika tidak ada slot kosong
addItemToEmptySlot(_) :-
    write('Tidak ada slot kosong!'), nl, fail.

