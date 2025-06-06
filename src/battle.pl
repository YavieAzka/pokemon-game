:- dynamic(player_pokemon/6).
:- dynamic(status_effect/2).


% Select pokemon from party 
select_pokemon(Pokemon) :- 
    player_pokemon(Pokemon, Level, CurrentHP, MaxHP, ATK, DEF),
    write('You selected '), write(Pokemon), write('.'), nl.

% Cek apakah Pokémon hidup
isAlive(Pokemon) :-
    player_pokemon(Pokemon, _, CurrentHP, _, _, _),
    CurrentHP > 0.

% Choice: Defend 
defend(Pokemon) :-
    write(Pokemon), write(' is defending!'), nl,
    assertz(status_effect(Pokemon, defend)).

% Choice: Use Skill
useSkill(PlayerPokemon, OpponentPokemon, Skill) :-
    player_pokemon(PlayerPokemon, _, _, _, PlayerATK, _),
    player_pokemon(OpponentPokemon, Level, OpponentHP, MaxHP, _, DEF),
    pokemon(PlayerPokemon, _, _, _, _, _, _, _, PlayerSkill1, PlayerSkill2, _),
    (Skill = PlayerSkill1 ; Skill = PlayerSkill2),
    skillPokemon(Skill, _, Power, EffectID),
    
    write(PlayerPokemon), write(' uses '), write(Skill), write('!'), nl,
    
    pokemon(OpponentPokemon, _, OpponentType, _, _, _, _, _, _, _, _),
    calculateDamage(Skill, OpponentType, PlayerATK, DEF, _, Damage),
    
    NewOpponentHP is OpponentHP - Damage,
    write(OpponentPokemon), write(' takes '), write(Damage), write(' damage! HP: '),
    write(OpponentHP), write(' -> '), write(NewOpponentHP), nl,
    
    retract(player_pokemon(OpponentPokemon, Level, OpponentHP, MaxHP, _, DEF)),
    assertz(player_pokemon(OpponentPokemon, Level, NewOpponentHP, MaxHP, PlayerATK, DEF)),
    
    (NewOpponentHP =< 0 ->
        write(OpponentPokemon), write(' has fainted!'), nl
    ;
        write(OpponentPokemon), write(' is still standing with HP: '), write(NewOpponentHP), nl
    ),
    apply_effect(Skill, PlayerPokemon, OpponentPokemon),
    !.

% Apply effect setelajh menggunakan skill
apply_effect(SkillUsed, PlayerPokemon, OpponentPokemon) :-
    retractall(active_pokemon(_, _)),
    assertz(active_pokemon(player, PlayerPokemon)),
    assertz(active_pokemon(enemy, OpponentPokemon)),
    evalEffect(SkillUsed, _),
    retractall(active_pokemon(_, _)).

battle_loop(PlayerPokemon, OpponentPokemon) :-
    (   \+ isAlive(PlayerPokemon) ->  
        write('Your '), write(PlayerPokemon), write(' has fainted! Battle lost!'), nl
    ;   \+ isAlive(OpponentPokemon) ->  
        write(OpponentPokemon), write(' has fainted! You win!'), nl,
        add_pokemon_to_inventory(OpponentPokemon)
    ;   % If both Pokémon are alive, continue the battle
        show_pokemon_stats(PlayerPokemon, OpponentPokemon),
        write('Your turn! Choose an action:'), nl,
        write('1. Use Skill'), nl,
        write('2. Defend'), nl,
        read(Action),
        write('Action received: '), write(Action), nl, % Logging
        (Action = 1 -> 
            pokemon(PlayerPokemon, _, _, _, _, _, _, _, PlayerSkill1, PlayerSkill2, _),
            write('Choose a skill: '), write(PlayerSkill1), write(' or '), write(PlayerSkill2), nl,
            read(Skill),
            useSkill(PlayerPokemon, OpponentPokemon, Skill),
            opponent_turn(PlayerPokemon, OpponentPokemon),
            battle_loop(PlayerPokemon, OpponentPokemon)
        ; Action = 2 -> 
            defend(PlayerPokemon),
            opponent_turn(PlayerPokemon, OpponentPokemon),
            battle_loop(PlayerPokemon, OpponentPokemon)
        ; 
            write('Invalid action! Please choose again.'), nl,
            battle_loop(PlayerPokemon, OpponentPokemon)
        )
    ).

% Giliran lawan
opponent_turn(PlayerPokemon, OpponentPokemon) :-
    isAlive(OpponentPokemon),
    write('Opponent\'s turn! '), write(OpponentPokemon), write(' attacks!'), nl,
    pokemon(OpponentPokemon, _, _, _, _, _, _, _, OpponentSkill1, OpponentSkill2, _),
    useSkill(OpponentPokemon, PlayerPokemon, OpponentSkill1),
    retract(status_effect(PlayerPokemon, defend)).
opponent_turn(_, _).

% Start Battle
start_battle(PlayerPokemon, OpponentPokemon) :-
    write('A wild '), write(OpponentPokemon), write(' appears!'), nl,
    select_pokemon(PlayerPokemon),
    write('Battle starts between '), write(PlayerPokemon), write(' and '), write(OpponentPokemon), write('!'), nl,
    % Inisialisasi lawan
    pokemon(OpponentPokemon, _, _, Level, _, MaxHP, ATK, DEF, _, _, _),
    assertz(player_pokemon(OpponentPokemon, Level, MaxHP, MaxHP, ATK, DEF)),
    battle_loop(PlayerPokemon, OpponentPokemon),
    % Bersihkan lawan
    retractall(player_pokemon(OpponentPokemon, _, _, _, _, _)),
    write('Battle ended!'), nl.


% Tambahkan Pokemon ke pokeball
add_pokemon_to_inventory(PokemonID) :-
    findall(SlotNum, inventory(SlotNum, pokeball, kosong, -1), EmptySlots),
    EmptySlots \= [],
    sort(EmptySlots, [FirstSlot|_]),
    retract(inventory(FirstSlot, pokeball, kosong, -1)),
    assertz(inventory(FirstSlot, pokeball, terisi, PokemonID)), !.

% Gagal karena inventory penuh atau tidak ada pokeball kosong
add_pokemon_to_inventory(_) :-
    write('Tas penuh atau tidak ada Pokeball kosong!'), nl, fail.

% Tambahkan Pokemon ke party (maksimal 4)
addToParty(PokemonID) :-
    party(PartyList),
    length(PartyList, PartyLen),
    PartyLen < 4,
    inventory(SlotNum, pokeball, terisi, PokemonID),
    % Update player_pokemon
    pokemon(PokemonID, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    (   pokemon_location(PokemonID, _, _, _, Level) -> true
    ;   Level = 5
    ),
    retractall(player_pokemon(PokemonID, _, _, _, _, _)),
    assertz(player_pokemon(PokemonID, Level, MaxHP, MaxHP, ATK, DEF)),
    % Add ke party
    append(PartyList, [PokemonID], NewPartyList),
    retract(party(PartyList)),
    assertz(party(NewPartyList)),
    % Hapus dari inventory
    retract(inventory(SlotNum, pokeball, terisi, PokemonID)),
    assertz(inventory(SlotNum, pokeball, kosong, -1)),
    write('Pokemon '), write(PokemonID), write(' berhasil ditambahkan ke party!'), nl,
    write('Ukuran party saat ini: '), write(PartyLen + 1), write('/4'), nl,!.

addToParty(_) :-
    party(PartyList),
    length(PartyList, PartyLen),
    PartyLen >= 4,
    write('Party sudah penuh! Maksimal 4 Pokemon di party.'), nl,
    fail.

addToParty(_) :-
    write('Pokemon tidak ditemukan di bag!'), nl,
    fail.

/* Switch Pokemon dari party dan inventory */
% Jika IdxParty = -1, berarti menambah Pokemon ke party
setParty(-1, IdxBag) :-
    party(PartyList),
    length(PartyList, PartyLen),
    (PartyLen >= 4 ->
        write('Party sudah penuh! Maksimal 4 Pokemon di party.'), nl,
        fail
    ;
        findall([SlotNum, PokemonID], inventory(SlotNum, pokeball, terisi, PokemonID), BagListWithSlots),
        length(BagListWithSlots, BagLen),
        IdxBag >= 0, IdxBag < BagLen,
        nth0(IdxBag, BagListWithSlots, [SlotNum, NewPokemon]),
        addToParty(NewPokemon)
    ),
    !.

% Tukar Pokemon di party dengan Pokemon di bag
setParty(IdxParty, IdxBag) :-
    IdxParty >= 0,  
    party(PartyList),
    length(PartyList, PartyLen),
    IdxParty < PartyLen,
    findall([SlotNum, PokemonID], inventory(SlotNum, pokeball, terisi, PokemonID), BagListWithSlots),
    length(BagListWithSlots, BagLen),
    IdxBag >= 0, IdxBag < BagLen,
    nth0(IdxParty, PartyList, OldPokemon),
    nth0(IdxBag, BagListWithSlots, [SlotNum, NewPokemon]),
    % Update player_pokemon untuk NewPokemon dan OldPokemon
    pokemon(NewPokemon, _, _, _, _, NewMaxHP, NewATK, NewDEF, _, _, _),
    (   pokemon_location(NewPokemon, _, _, _, NewLevel) -> true
    ;   NewLevel = 5
    ),
    retractall(player_pokemon(NewPokemon, _, _, _, _, _)),
    assertz(player_pokemon(NewPokemon, NewLevel, NewMaxHP, NewMaxHP, NewATK, NewDEF)),
    pokemon(OldPokemon, _, _, _, _, OldMaxHP, OldATK, OldDEF, _, _, _),
    (   pokemon_location(OldPokemon, _, _, _, OldLevel) -> true
    ;   OldLevel = 5
    ),
    retractall(player_pokemon(OldPokemon, _, _, _, _, _)),
    assertz(player_pokemon(OldPokemon, OldLevel, OldMaxHP, OldMaxHP, OldATK, OldDEF)),
    % Update party dan inventory
    replace_nth0(PartyList, IdxParty, NewPokemon, NewPartyList),
    retract(party(PartyList)),
    assertz(party(NewPartyList)),
    retract(inventory(SlotNum, pokeball, terisi, NewPokemon)),
    assertz(inventory(SlotNum, pokeball, terisi, OldPokemon)),
    write('Pemain menukar '), write(OldPokemon), write(' di party dengan '), write(NewPokemon), write(' di bag.'), nl,
    write('Pokemon yang ada di party saat ini:'), nl,
    print_party(NewPartyList, 1),
    !.
setParty(_, _) :-
    write('Invalid index for party or bag!'), nl,
    fail.

% Mengganti elemen ke-N dari list
replace_nth0([_|T], 0, X, [X|T]).
replace_nth0([H|T], N, X, [H|R]) :- N > 0, N1 is N - 1, replace_nth0(T, N1, X, R).

% print party dengan numbering
print_party([], _).
print_party([Pokemon|Rest], N) :-
    format('~d. ~w~n', [N, Pokemon]),
    N1 is N + 1,
    print_party(Rest, N1).

show_pokemon_stats(PlayerPokemon, OpponentPokemon) :-
    player_pokemon(PlayerPokemon, _, PlayerCurrentHP, MaxHP, ATK, DEF),
    player_pokemon(OpponentPokemon, _, OpponentCurrentHP, _, _, _),
    write('--- Current Stats ---'), nl,
    write('Player Pokemon: '), write(PlayerPokemon), nl,
    write('HP: '), write(PlayerCurrentHP), write('/'), write(MaxHP), nl,
    write('ATK: '), write(ATK), nl,
    write('DEF: '), write(DEF), nl,
    write('Opponent Pokemon: '), write(OpponentPokemon), nl,
    write('HP: '), write(OpponentCurrentHP), nl,
    nl.