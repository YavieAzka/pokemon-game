:- initialization(main).

main :-
    consult('start.pl'),
    consult('map.pl'),
    consult('inventory.pl'),
    consult('pokechoice.pl'),
    consult('skill.pl'),
    consult('boss.pl'),
    consult('battle.pl'),
    write('               ______ _____ _   __ ________  ________ _   _'), nl,
    write('               | ___ \\  _  | | / /|  ___|  \\/  |  _  | \\ | |'), nl,
    write('               | |_/ / | | | |/ / | |__ | .  . | | | |  \\| |'), nl,
    write(' (\\__/)        |  __/| | | |    \\ |  __|| |\\/| | | | | . ` |'), nl,
    write(' (o^.^)        | |   \\ \\_/ / |\\  \\| |___| |  | \\ \\_/ / |\\  |'), nl,
    write(' z(_(")(")     \\_|    \\___/\\_| \\_/\\____/\\_|  |_/\\___/\\_| \\_/'), nl,
    write('               P R O L O G   E D I T I O N  -by-  DoaRestuIbu'), nl,
    write('1. Start Game'), nl,
    write('2. Exit'), nl,
    write('Pilih opsi: '), read(O),
    handle_menu(O).

handle_menu(1) :-
    start_game.
handle_menu(2) :-
    write('Bye!'), nl.
handle_menu(_) :-
    write('Pilihan tidak valid.'), nl,
    main.