:- dynamic(in_battle/1).
:- dynamic(active_pokemon/2).      
:- dynamic(pokemon_hp/2).          
:- dynamic(defending/1).           
:- dynamic(current_turn/1).        
:- dynamic(status_effect/2).  
:- dynamic(turn_counter/1).
:- dynamic(opponent_pokemon_stats/4).


debug_msg(Msg) :-
    write('[DEBUG] '), write(Msg), nl.


start_battle(PlayerPokemon, OpponentPokemon) :-
    PlayerPokemon = OpponentPokemon,
    !,
    show_border,
    write('You cannot battle against the same Pokemon type!'), nl,
    write('Choose a different Pokemon from your party.'), nl,
    select_player_pokemon(NewPokemon),
    (NewPokemon = OpponentPokemon ->
        write('You must choose a different Pokemon!'), nl,
        fail
    ;
        start_battle(NewPokemon, OpponentPokemon)
    ).

start_battle(PlayerPokemon, OpponentPokemon) :-
    retractall(turn_counter(_)),
    assertz(turn_counter(1)),
    player_pokemon(PlayerPokemon, Level, PHP, MaxHP, PATK, PDEF),

    (PlayerPokemon = OpponentPokemon ->
        atom_concat('enemy_', OpponentPokemon, EnemyName)
    ;
        EnemyName = OpponentPokemon
    ),

    pokemon(OpponentPokemon, _, Type, _, _, BaseHP, BaseATK, BaseDEF, Skills, _, _),
    (pokemon_location(OpponentPokemon, _, _, _, OLevel) -> true ; OLevel = 1),
    

    OMaxHP is BaseHP + (OLevel * 2),
    OATK is BaseATK + OLevel,
    ODEF is BaseDEF + OLevel,
    retractall(opponent_pokemon_stats(_, _, _, _)),
    assertz(opponent_pokemon_stats(EnemyName, OMaxHP, OATK, ODEF)),


    retractall(in_battle(_)),
    retractall(active_pokemon(_, _)),
    retractall(pokemon_hp(_, _)),
    retractall(defending(_)),
    retractall(current_turn(_)),

    assertz(in_battle(EnemyName)),
    assertz(active_pokemon(player, PlayerPokemon)),
    assertz(active_pokemon(opponent, EnemyName)),
    assertz(pokemon_hp(PlayerPokemon, PHP)),
    assertz(pokemon_hp(EnemyName, OMaxHP)),
    assertz(current_turn(player)),

    show_border,
    format('           BATTLE START!           ~n', []),
    show_border,
    battle_loop.


handle_mirror_match(2, OpponentPokemon) :-
    format('You ran away from the wild ~w!~n', [OpponentPokemon]).

handle_mirror_match(_, _) :-
    write('Invalid choice! Battle cancelled.'), nl,
    fail.


battle_loop :-
    check_if_battle_over ->
        handle_battle_end
    ;
    current_turn(Turn),
    (Turn = player ->
        active_pokemon(player, PlayerID),
        pokemon_hp(PlayerID, PHP),
        
        (PHP =< 0 ->
            
            show_border,
            write('Your '), write(PlayerID), write(' fainted!'), nl,
              party(PartyList),
            findall(Pokemon, 
                (member(Pokemon, PartyList), 
                 Pokemon \= PlayerID,   % Gunakan battle HP jika ada, jika tidak gunakan HP asli untuk validasi
                 (pokemon_hp(Pokemon, BattleHP) ->
                    BattleHP > 0
                 ;
                    player_pokemon(Pokemon, _, OriginalHP, _, _, _),
                    OriginalHP > 0
                 )),
                AlivePokemon),
            
            (AlivePokemon = [] ->
                write('No more Pokemon available! You lost!'), nl,
                retractall(last_battle_result(_)),
                assertz(last_battle_result(lose)),
                handle_battle_end            ;
                format('Available Pokemon: ~w~n', [AlivePokemon]),
                write('Do you want to run ("kabur") or switch to another Pokemon? '), 
                read(Choice),
                handle_fainted_pokemon_choice(Choice, AlivePokemon, PlayerID)
            )
        ;
        
            print_battle_status,
            show_action_menu,
            read(Action),
            (handle_player_action(Action) ->
                change_turn
            ;   
                battle_loop 
            )
        )
    ; 
        handle_enemy_turn,
        change_turn
    ),
    battle_loop.

change_turn :-
    current_turn(Turn),
    (Turn = player ->
        retractall(current_turn(_)),
        assertz(current_turn(opponent))
    ;
        retractall(current_turn(_)),
        assertz(current_turn(player)),
       
        turn_counter(Current),
        NewTurn is Current + 1,
        retractall(turn_counter(_)),
        assertz(turn_counter(NewTurn))
    ).

% Menangani pilihan Pokemon ketika Pokemon saat ini pingsan
handle_fainted_pokemon_choice(kabur, _, _) :-
    write('You ran away from battle!'), nl,
    retractall(last_battle_result(_)),
    assertz(last_battle_result(lose)),
    handle_battle_end.

handle_fainted_pokemon_choice(Choice, AlivePokemon, PlayerID) :-
    Choice \= kabur,
    (member(Choice, AlivePokemon) ->
        %Periksa HP pokemon, jika tidak ada battle HP, gunakan original HP        (pokemon_hp(Choice, BattleHP) ->
            % Pokemon sudah digunakan dalam pertarungan, gunakan battle HP
            current_HP = BattleHP
        ;
            % Pokemon belum digunakan dalam pertarungan, gunakan HP asli
            player_pokemon(Choice, _, OriginalHP, _, _, _),
            current_HP = OriginalHP
        ),        (current_HP > 0 ->
            % Pilihan valid - ganti Pokemon
            % Simpan HP Pokemon saat ini terlebih dahulu (jika masih punya HP)
            (pokemon_hp(PlayerID, CurrentBattleHP) ->
                (CurrentBattleHP > 0 ->
                    true  % HP sudah tersimpan
                ;
                    % Pokemon pingsan, HP sudah 0
                    true
                )
            ; true),
              retract(active_pokemon(player, PlayerID)),
            assertz(active_pokemon(player, Choice)),
            % Inisialisasi HP untuk Pokemon baru dalam konteks pertarungan
            retractall(pokemon_hp(Choice, _)),
            assertz(pokemon_hp(Choice, current_HP)),
            % Dapatkan lawan saat ini dan periksa apakah cocok dengan Pokemon baru  
            active_pokemon(opponent, CurrentOpponentID),
            (Choice = CurrentOpponentID ->
                % Perlu mengubah nama lawan untuk menghindari nama yang sama
                atom_concat('enemy_', Choice, NewOpponentID),
                retract(active_pokemon(opponent, CurrentOpponentID)),
                assertz(active_pokemon(opponent, NewOpponentID))
            ; true),
            format('Go, ~w!~n', [Choice])
            % Pertarungan akan berlanjut secara alami setelah ini        ;
            % Pokemon punya 0 HP - tanya lagi
            format('~w has 0 HP and cannot battle! Choose another Pokemon.~n', [Choice]),
            party(PartyList),
            findall(Pokemon, 
                (member(Pokemon, PartyList), 
                 Pokemon \= PlayerID,
                 % Gunakan battle HP jika ada, jika tidak gunakan HP asli untuk validasi
                 (pokemon_hp(Pokemon, CurrentBattleHP) ->
                    CurrentBattleHP > 0
                 ;
                    player_pokemon(Pokemon, _, CurrentOriginalHP, _, _, _),
                    CurrentOriginalHP > 0
                 )), 
                UpdatedAlivePokemon),
            (UpdatedAlivePokemon = [] ->
                write('No more Pokemon available! You lost!'), nl,
                retractall(last_battle_result(_)),
                assertz(last_battle_result(lose)),
                handle_battle_end
            ;
                format('Available Pokemon: ~w~n', [UpdatedAlivePokemon]),
                write('Do you want to run ("kabur") or switch to another Pokemon? '), 
                read(NewChoice),
                handle_fainted_pokemon_choice(NewChoice, UpdatedAlivePokemon, PlayerID)
            )
        )    ;
        % Pilihan tidak valid - tanya lagi
        write('Invalid choice! Choose from available Pokemon or type "kabur"'), nl,
        party(PartyList),
        findall(Pokemon, 
            (member(Pokemon, PartyList), 
             Pokemon \= PlayerID,
             player_pokemon(Pokemon, _, CurrentHP, _, _, _),
             CurrentHP > 0), 
            UpdatedAlivePokemon),
        (UpdatedAlivePokemon = [] ->
            write('No more Pokemon available! You lost!'), nl,
            retractall(last_battle_result(_)),
            assertz(last_battle_result(lose)),
            handle_battle_end
        ;
            format('Available Pokemon: ~w~n', [UpdatedAlivePokemon]),
            write('Do you want to run ("kabur") or switch to another Pokemon? '), 
            read(NewChoice),
            handle_fainted_pokemon_choice(NewChoice, UpdatedAlivePokemon, PlayerID)
        )
    ).


show_action_menu :-
    show_border,
    write('Choose your action:'), nl,
    write('1. Attack'), nl,
    write('2. Defend'), nl,
    write('3. Use Skill'), nl,
    show_border.


handle_player_action(Action) :-
    (var(Action) ->
        write('Please enter a number between 1-3.'), nl,
        fail
    ; \+ number(Action) ->
        write('Invalid input! Please enter a number.'), nl,
        fail
    ; Action < 1 ->
        write('Please enter a number between 1-3.'), nl,
        fail
    ; Action > 3 ->
        write('Please enter a number between 1-3.'), nl,
        fail
    ;
        execute_action(Action)
    ).


execute_action(1) :- !, player_attack.
execute_action(2) :- !, player_defend.
execute_action(3) :- 
    !,
    active_pokemon(player, PlayerID),
    pokemon(PlayerID, _, _, _, _, _, _, _, Skills, _, _),
    (Skills = [] ->
        format('~w has no skills available!~n', [PlayerID]),
        fail
    ;
        use_skill
    ).


player_attack :-
    active_pokemon(player, PlayerID),
    active_pokemon(opponent, OpponentID),
    player_pokemon(PlayerID, _, _, _, PATK, _),
    opponent_pokemon_stats(OpponentID, _, _, ODEF),
    pokemon(OpponentID, _, Type, _, _, _, _, _, _, _, _),
    
    calculate_basic_damage(PATK, ODEF, Type, Damage),
    pokemon_hp(OpponentID, CurrentHP),
    NewHP is max(0, CurrentHP - Damage),
    retract(pokemon_hp(OpponentID, CurrentHP)),
    assertz(pokemon_hp(OpponentID, NewHP)),
    format('~w deals ~w damage to ~w!~n', [PlayerID, Damage, OpponentID]).

player_defend :-
    active_pokemon(player, PlayerID),
    retractall(defending(PlayerID)),
    assertz(defending(PlayerID)),
    write(PlayerID), write(' takes defensive stance!'), nl,
    write('Next attack damage will be reduced by 30%'), nl.

use_skill :-
    active_pokemon(player, PlayerID),
    active_pokemon(opponent, OpponentID),
    player_pokemon(PlayerID, Level, _, _, PATK, _),
    opponent_pokemon_stats(OpponentID, _, _, ODEF),
    pokemon(OpponentID, _, DefType, _, _, _, _, _, _, _, _),
    pokemon(PlayerID, _, _, _, _, _, _, _, Skill1, Skill2, _),
    
    show_border,
    format('Available skills for ~w:~n', [PlayerID]),
    format('1. ~w~n', [Skill1]),
    (Level >= 2, Skill2 \= none -> 
        format('2. ~w~n', [Skill2]),
        MaxChoice = 2
    ; 
        MaxChoice = 1
    ),
    format('Choose skill number (1-~w): ', [MaxChoice]),
    read(Choice),
    
    (Choice = 1 -> SelectedSkill = Skill1
    ; Choice = 2, Level >= 2, Skill2 \= none -> SelectedSkill = Skill2
    ; write('Invalid skill choice!'), nl, fail),

    calculateDamage(SelectedSkill, DefType, PATK, ODEF, BaseDmg, TotalDmg),
    skillPokemon(SelectedSkill, SkillType, _, EffectID),
    modifier(SkillType, DefType, TypeMod),
    
    pokemon_hp(OpponentID, CurrentHP),
    NewHP is max(0, CurrentHP - TotalDmg),
    retract(pokemon_hp(OpponentID, CurrentHP)),
    assertz(pokemon_hp(OpponentID, NewHP)),
    
    format('~w uses ~w!~n', [PlayerID, SelectedSkill]),
    (TypeMod > 1 -> write('It\'s super effective!'), nl
    ; TypeMod < 1 -> write('It\'s not very effective...'), nl
    ; TypeMod = 1 -> write('Attack has normal effectiveness...!'), nl
    ; true),
    format('Deals ~w damage to ~w!~n', [TotalDmg, OpponentID]),

    effectType(EffectID, EffectType),
    (EffectType \= none ->
        debug_msg(format('Applying effect: ~w', [EffectType])),
        effectDetail(EffectID, EffectData),
        retractall(active_pokemon(enemy, _)),
        assertz(active_pokemon(enemy, OpponentID)),
        applyEff(EffectData, EffectType, Applied),
        (Applied \= none ->
            format('~w was affected by ~w!~n', [OpponentID, EffectType])
        )
    ; debug_msg('No effects to apply')),
    !.


show_border :-
    write('----------------------------------------'), nl.

calculate_basic_damage(ATK, DEF, TargetType, FinalDamage) :-
    PowerSkill is 1,
    BaseDamage is (PowerSkill * ATK) / (DEF * 0.2),
    modifier(normal, TargetType, TypeMod),

    active_pokemon(player, PlayerID),
    active_pokemon(opponent, OpponentID),

    (defending(PlayerID) ->

        DefenseMod is 0.7,  
        retractall(defending(PlayerID))  
    ;   
        DefenseMod is 1.0
    ),
    FinalDamage is max(1, truncate(BaseDamage * TypeMod * DefenseMod)).


process_status_effects(PokemonID) :-
 
    forall(status_effect(PokemonID, Effect),
        process_effect(PokemonID, Effect)).

process_effect(PokemonID, burn(Dmg, Dur)) :-
    turn_counter(CurrentTurn),
    (CurrentTurn > Dur + 1-> 
        retract(status_effect(PokemonID, burn(Dmg, Dur))),
        format('~w is no longer burned!~n', [PokemonID])
    ;
        current_turn(Turn),
        (Turn = player -> 
            pokemon_hp(PokemonID, CurrentHP),
            NewHP is max(0, CurrentHP - Dmg),
            retract(pokemon_hp(PokemonID, CurrentHP)),
            assertz(pokemon_hp(PokemonID, NewHP)),
            format('~w took ~w burn damage!~n', [PokemonID, Dmg])
        ; true)
    ).
process_effect(PokemonID, dot(Dmg, Dur)) :-
    pokemon_hp(PokemonID, CurrentHP),
    NewHP is max(0, CurrentHP - Dmg),
    retract(pokemon_hp(PokemonID, CurrentHP)),
    assertz(pokemon_hp(PokemonID, NewHP)),
    NewDur is Dur - 1,
    (NewDur =< 0 ->
        retract(status_effect(PokemonID, dot(Dmg, Dur))),
        format('~w is no longer affected by damage over time!~n', [PokemonID])
    ;
        retract(status_effect(PokemonID, dot(Dmg, Dur))),
        assertz(status_effect(PokemonID, dot(Dmg, NewDur))),
        format('~w took ~w damage over time!~n', [PokemonID, Dmg])
    ).
process_effect(PokemonID, debuff(Stat, Delta)) :-
    format('~w\'s ~w is reduced by ~w!~n', [PokemonID, Stat, abs(Delta)]).

process_effect(PokemonID, paralyze(FailChance)) :-
    (random(0.0, 1.0, R), R =< FailChance ->
        format('~w is paralyzed and cannot move!~n', [PokemonID])
    ; true).

process_effect(PokemonID, heal_sleep(Percent, Turns)) :-
    pokemon_hp(PokemonID, CurrentHP),
    player_pokemon(PokemonID, _, _, MaxHP, _, _),
    HealAmount is round(MaxHP * Percent),
    NewHP is min(MaxHP, CurrentHP + HealAmount),
    retract(pokemon_hp(PokemonID, CurrentHP)),
    assertz(pokemon_hp(PokemonID, NewHP)),
    NewTurns is Turns - 1,
    (NewTurns =< 0 ->
        retract(status_effect(PokemonID, heal_sleep(Percent, Turns))),
        format('~w woke up!~n', [PokemonID])
    ;
        retract(status_effect(PokemonID, heal_sleep(Percent, Turns))),
        assertz(status_effect(PokemonID, heal_sleep(Percent, NewTurns))),
        format('~w is sleeping and restored ~w HP!~n', [PokemonID, HealAmount])
    ).
process_effect(PokemonID, confuse(Turns)) :-
    NewTurns is Turns - 1,
    (NewTurns =< 0 ->
        retract(status_effect(PokemonID, confuse(Turns))),
        format('~w is no longer confused!~n', [PokemonID])
    ;
        retract(status_effect(PokemonID, confuse(Turns))),
        assertz(status_effect(PokemonID, confuse(NewTurns))),
        format('~w is confused!~n', [PokemonID])
    ).

process_effect(PokemonID, area_damage(Cooldown)) :-
    format('~w is affected by area damage!~n', [PokemonID]).

% Giliran musuh
% Perbarui handle_enemy_turn untuk menggunakan aksi acak
handle_enemy_turn :-
    show_border,
    write('Enemy turn!'), nl,
    active_pokemon(opponent, OpponentID),
    (OpponentID = mewtwo ->
        handle_boss_turn
    ;
        enemy_attack
    ).

% Tambah aksi defend musuh
enemy_defend :-
    active_pokemon(opponent, OpponentID),
    retractall(defending(OpponentID)),
    assertz(defending(OpponentID)),
    format('~w takes defensive stance!~n', [OpponentID]),
    write('Next attack damage will be reduced by 30%'), nl.

% Tambah penggunaan skill musuh
enemy_use_skill :-
    active_pokemon(opponent, OpponentID),
    active_pokemon(player, PlayerID),
    (atom_concat('enemy_', OriginalName, OpponentID) -> 
        PokemonForSkills = OriginalName 
    ; 
        PokemonForSkills = OpponentID
    ),
    pokemon(PokemonForSkills, _, _, _, _, _, _, _, Skill1, Skill2, _),
    (Skill2 \= none ->
        random(1, 3, SkillChoice),
        (SkillChoice = 1 -> SelectedSkill = Skill1 ; SelectedSkill = Skill2)
    ;
        SelectedSkill = Skill1    ),
    % Dapatkan stats untuk kalkulasi damage
    opponent_pokemon_stats(OpponentID, _, OATK, _),
    player_pokemon(PlayerID, _, _, _, _, PDEF),
    pokemon(PlayerID, _, DefType, _, _, _, _, _, _, _, _),
    
    % Hitung dan terapkan damage
    calculateDamage(SelectedSkill, DefType, OATK, PDEF, BaseDmg, TotalDmg),
    pokemon_hp(PlayerID, CurrentHP),
    NewHP is max(0, CurrentHP - TotalDmg),
    retract(pokemon_hp(PlayerID, CurrentHP)),
    assertz(pokemon_hp(PlayerID, NewHP)),
    
    % Tampilkan pesan penggunaan skill
    format('~w uses ~w!~n', [OpponentID, SelectedSkill]),
    format('Deals ~w damage!~n', [TotalDmg]).

enemy_attack :-
    active_pokemon(opponent, OpponentID),
    active_pokemon(player, PlayerID),

    opponent_pokemon_stats(OpponentID, _, OATK, _),
    player_pokemon(PlayerID, _, _, _, _, PDEF),
 
    calculate_basic_damage(OATK, PDEF, Type, Damage),
 
    pokemon_hp(PlayerID, CurrentHP),
    NewHP is max(0, CurrentHP - Damage),

    retract(pokemon_hp(PlayerID, CurrentHP)),
    assertz(pokemon_hp(PlayerID, NewHP)),

    format('~w attacks ~w!~n', [OpponentID, PlayerID]),
    (defending(PlayerID) ->
        format('Defense reduced damage to ~w!~n', [Damage])
    ;
        format('Deals ~w damage!~n', [Damage])
    ).


check_if_battle_over :-
    % Periksa apakah lawan dikalahkan
    (active_pokemon(opponent, OpponentID),
    pokemon_hp(OpponentID, OHP),
    OHP =< 0) ->
        retractall(last_battle_result(_)),
        assertz(last_battle_result(win)),
        true
    % Hanya periksa untuk party wipeout lengkap
    ; (active_pokemon(player, PlayerID),
       party(PartyList),
       % Periksa apakah ada Pokemon di party yang masih hidup
       \+ (member(Pokemon, PartyList),
           player_pokemon(Pokemon, _, HP, _, _, _),
           HP > 0)) ->
        retractall(last_battle_result(_)),
        assertz(last_battle_result(lose)),
        true
    ; false.


handle_battle_end :-
    show_border,
    (last_battle_result(win) ->
        write('You won the battle!'), nl,
        active_pokemon(opponent, OpponentID),
        active_pokemon(opponent, OpponentID),
        (OpponentID = mewtwo ->
            typewriter_print('You defeated the legendary Mewtwo...'),
            typewriter_print('Peace returns to the world of Pokémon.'),
            typewriter_print('Congratulations, Champion!')
        ;
            write('You won the battle!'), nl
        ),
        
        pokemon(OpponentID, Rarity, Type, _, _, BaseHP, BaseATK, BaseDEF, Skills, Skill2, EvolvedForm),        
        % Perbarui experience party
        party(PartyList),
        update_party_exp(PartyList, Rarity, 1),  
        
        % Set stats awal untuk Pokemon yang ditangkap
        Level is 1,  
        NewHP is BaseHP + (Level * 2),
        NewATK is BaseATK + Level,
        NewDEF is BaseDEF + Level,
        
        % Coba tambahkan ke inventory
        (add_pokemon_to_inventory(OpponentID) ->
            % Setup stats player Pokemon
            retractall(player_pokemon(OpponentID, _, _, _, _, _)),
            assertz(player_pokemon(OpponentID, Level, NewHP, NewHP, NewATK, NewDEF)),
            format('You captured ~w!~n', [OpponentID]),
            
            % Periksa apakah bisa ditambahkan ke party
            party(PartyList),
            length(PartyList, Len),
            (Len < 4 ->
                format('Your party has space. Add ~w to party?~n', [OpponentID]),
                addToParty(OpponentID)
            ;
                format('Party is full! ~w stays in your inventory.~n', [OpponentID])
            )
        ;
            write('Failed to capture Pokemon - inventory is full!'), nl
        )
    ; last_battle_result(lose) ->
        active_pokemon(opponent, OpponentID),
        (OpponentID = mewtwo ->
            typewriter_print('All your Pokémon have fainted...'),
            typewriter_print('You were defeated by the power of Mewtwo.'),
            typewriter_print('The world remains under his shadow.')
        ;
            write('You lost the battle!'), nl
        )
    ),
    cleanup_battle_state,
    retractall(opponent_pokemon_stats(_, _, _, _)).


print_battle_status :-
    show_border,
    active_pokemon(player, PlayerID),
    active_pokemon(opponent, OpponentID),
    pokemon_hp(PlayerID, PHP),
    pokemon_hp(OpponentID, OHP),
    player_pokemon(PlayerID, Level, _, MaxHP, ATK, DEF),
    format('~w (Lv.~w)~n', [PlayerID, Level]),
    format('HP: ~w/~w~n', [PHP, MaxHP]),
    format('~w~n', [OpponentID]),
    format('HP: ~w~n', [OHP]),
    show_border.


show_border :-
    write('----------------------------------------'), nl.




show_pokemon_stats(PlayerPokemon, OpponentPokemon) :-
    player_pokemon(PlayerPokemon, _, PlayerCurrentHP, PlayerMaxHP, PlayerATK, PlayerDEF), 
    opponent_pokemon(OpponentPokemon, _, OpponentCurrentHP, _, _, _), 
    write('--- Current Stats ---'), nl,
    write('Player Pokemon: '), write(PlayerPokemon), nl,
    write('HP: '), write(PlayerCurrentHP), write('/'), write(PlayerMaxHP), nl,
    write('ATK: '), write(PlayerATK), nl,
    write('DEF: '), write(PlayerDEF), nl,
    write('Opponent Pokemon: '), write(OpponentPokemon), nl,
    write('HP: '), write(OpponentCurrentHP), nl,
    nl.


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

    pokemon(NewPokemon, _, _, _, _, NewMaxHP, NewATK, NewDEF, _, _, _),
    (   pokemon_location(NewPokemon, _, _, _, NewLevel) -> true
    ;   NewLevel = 1
    ),
    retractall(player_pokemon(NewPokemon, _, _, _, _, _)),
    assertz(player_pokemon(NewPokemon, NewLevel, NewMaxHP, NewMaxHP, NewATK, NewDEF)),
    pokemon(OldPokemon, _, _, _, _, OldMaxHP, OldATK, OldDEF, _, _, _),
    (   pokemon_location(OldPokemon, _, _, _, OldLevel) -> true
    ;   OldLevel = 1
    ),
    retractall(player_pokemon(OldPokemon, _, _, _, _, _)),
    assertz(player_pokemon(OldPokemon, OldLevel, OldMaxHP, OldMaxHP, OldATK, OldDEF)),
   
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


replace_nth0([_|T], 0, X, [X|T]).
replace_nth0([H|T], N, X, [H|R]) :- N > 0, N1 is N - 1, replace_nth0(T, N1, X, R).


print_party([], _).
print_party([Pokemon|Rest], N) :-
    format('~d. ~w~n', [N, Pokemon]),
    N1 is N + 1,
    print_party(Rest, N1).


random_select(Element, List) :-
    length(List, Len),
    Len > 0,
    random(0, Len, Index),
    nth0(Index, List, Element).

add_pokemon_to_inventory(PokemonID) :-
    findall(SlotNum, inventory(SlotNum, pokeball, kosong, -1), EmptySlots),
    EmptySlots \= [],
    sort(EmptySlots, [FirstSlot|_]),    % Dapatkan level dan stats lawan
    (pokemon_location(PokemonID, _, _, _, OLevel) -> true ; OLevel = 1),
    pokemon(PokemonID, _, _, _, _, BaseHP, _, _, _, _, _),
    
    % Hitung HP berdasarkan level
    MaxHP is BaseHP + (OLevel * 2),

    % Perbarui inventory
    retract(inventory(FirstSlot, pokeball, kosong, -1)),
    assertz(inventory(FirstSlot, pokeball, terisi, PokemonID)),
    
    % Perbarui lokasi pokemon dengan level sebenarnya
    retractall(pokemon_location(PokemonID, _, _, _, _)),
    assertz(pokemon_location(PokemonID, FirstSlot, MaxHP, MaxHP, OLevel)),
    !.

add_pokemon_to_inventory(_) :-
    write('Tas penuh atau tidak ada Pokeball kosong!'), nl, fail.

addToParty(PokemonID) :-
    party(PartyList),
    length(PartyList, PartyLen),
    PartyLen < 4,
    inventory(SlotNum, pokeball, terisi, PokemonID),    % Dapatkan level Pokemon baru
    (pokemon_location(PokemonID, _, _, _, NewLevel) -> true ; NewLevel = 1),
    
    % Check if Pokemon already exists in party
    (member(PokemonID, PartyList) ->
        % Get existing Pokemons level
        player_pokemon(PokemonID, ExistingLevel, _, _, _, _),        % Bandingkan level
        (NewLevel > ExistingLevel ->
            format('A stronger ~w (Level ~w) was found! Replace the existing one (Level ~w)? (y/n): ', 
                   [PokemonID, NewLevel, ExistingLevel]),
            read(Choice),
            handle_replace_choice(Choice, PokemonID, NewLevel, SlotNum, PartyList)
        ;
            format('You already have a stronger ~w (Level ~w) in your party!~n', 
                   [PokemonID, ExistingLevel]),
            fail
        )
    ;
        % Alur normal menambah Pokemon baru ke party
        format('Do you want to add ~w (Level ~w) to your party? (y/n): ', [PokemonID, NewLevel]),
        read(Choice),
        handle_new_pokemon_choice(Choice, PokemonID, NewLevel, SlotNum, PartyList)
    ).

% Predicate helper untuk menangani pilihan penggantian
handle_replace_choice(y, PokemonID, NewLevel, SlotNum, PartyList) :-
    % Dapatkan stats Pokemon baru
    pokemon(PokemonID, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    % Perbarui player_pokemon dengan stats baru
    retractall(player_pokemon(PokemonID, _, _, _, _, _)),
    assertz(player_pokemon(PokemonID, NewLevel, MaxHP, MaxHP, ATK, DEF)),
    % Perbarui inventory
    retract(inventory(SlotNum, pokeball, terisi, PokemonID)),
    assertz(inventory(SlotNum, pokeball, kosong, -1)),
    format('Replaced weaker ~w with stronger one (Level ~w)!~n', [PokemonID, NewLevel]),
    !.

handle_replace_choice(n, PokemonID, _, _, _) :-
    format('Keeping existing ~w in party.~n', [PokemonID]),
    !.

handle_replace_choice(_, PokemonID, _, _, _) :-
    write('Invalid choice! Please enter y or n.'), nl,
    fail.

% Predicate helper untuk menangani pilihan Pokemon baru
handle_new_pokemon_choice(y, PokemonID, NewLevel, SlotNum, PartyList) :-
    % Dapatkan stats Pokemon baru
    pokemon(PokemonID, _, _, _, _, MaxHP, ATK, DEF, _, _, _),
    % Tambahkan ke player_pokemon
    retractall(player_pokemon(PokemonID, _, _, _, _, _)),
    assertz(player_pokemon(PokemonID, NewLevel, MaxHP, MaxHP, ATK, DEF)),% Perbarui party
    append(PartyList, [PokemonID], NewPartyList),
    retract(party(PartyList)),
    assertz(party(NewPartyList)),
    % Perbarui inventory
    retract(inventory(SlotNum, pokeball, terisi, PokemonID)),
    assertz(inventory(SlotNum, pokeball, kosong, -1)),
    write('Pokemon '), write(PokemonID), write(' added to party!'), nl,
    write('Party size: '), write(PartyLen + 1), write('/4'), nl,
    !.

handle_new_pokemon_choice(n, PokemonID, _, _, _) :-
    format('~w stays in your inventory.~n', [PokemonID]),
    !.

handle_new_pokemon_choice(_, _, _, _, _) :-
    write('Invalid choice! Please enter y or n.'), nl,
    fail.


cleanup_battle_state :-
   
    active_pokemon(player, PlayerID),
    pokemon_hp(PlayerID, BattleHP),

    player_pokemon(PlayerID, Level, _, MaxHP, ATK, DEF),
    retract(player_pokemon(PlayerID, Level, _, MaxHP, ATK, DEF)),
    assertz(player_pokemon(PlayerID, Level, BattleHP, MaxHP, ATK, DEF)),
        party(PartyList),
    update_party_pokemon_hp(PartyList),
    
    % Bersihkan facts khusus pertarungan
    retractall(in_battle(_)),
    retractall(active_pokemon(_, _)),
    retractall(pokemon_hp(_, _)),
    retractall(defending(_)),
    retractall(current_turn(_)),
    retractall(status_effect(_, _)).


update_party_pokemon_hp([]).
update_party_pokemon_hp([PokemonName|Rest]) :-
    % Perbarui HP untuk semua Pokemon di party berdasarkan battle HP jika ada
    (pokemon_hp(PokemonName, BattleHP) ->
        player_pokemon(PokemonName, Level, _, MaxHP, ATK, DEF),
        retract(player_pokemon(PokemonName, Level, _, MaxHP, ATK, DEF)),
        assertz(player_pokemon(PokemonName, Level, BattleHP, MaxHP, ATK, DEF)),
        format('~w HP updated to ~w after battle.~n', [PokemonName, BattleHP])
    ; true),
    update_party_pokemon_hp(Rest).

update_party_exp([PokemonName|Rest], OpponentRarity, OpponentLevel) :-

    player_pokemon(PokemonName, Level, CurrentHP, MaxHP, ATK, DEF),
    pokemon(PokemonName, Rarity, Type, _, CurrentExp, _, _, _, Skill1, CurrentSkill2, EvolvedForm),
    
    given_exp(OpponentRarity, OpponentLevel, ExpGain),
    NewExp is CurrentExp + ExpGain,
    format('~w gained ~w experience!~n', [PokemonName, ExpGain]),
    

    required_exp(Rarity, Level, RequiredExp),
    (NewExp >= RequiredExp ->

        NewLevel is Level + 1,
        RemainingExp is NewExp - RequiredExp,
        NewHP is MaxHP + 2,
        NewATK is ATK + 1,
        NewDEF is DEF + 1,
        
        (NewLevel >= 5 ->
            pokemon(PokemonName, _, _, _, _, _, _, _, _, NewSkill2, _),
            (NewSkill2 \= CurrentSkill2 ->
                format('~w learned ~w!~n', [PokemonName, NewSkill2])
            ; true)
        ;
            NewSkill2 = none
        ),
        

        retract(player_pokemon(PokemonName, _, _, _, _, _)),
        assertz(player_pokemon(PokemonName, NewLevel, CurrentHP, NewHP, NewATK, NewDEF)),
        

        retract(pokemon(PokemonName, Rarity, Type, _, _, _, _, _, _, _, EvolvedForm)),
        assertz(pokemon(PokemonName, Rarity, Type, NewLevel, RemainingExp, NewHP, NewATK, NewDEF, Skill1, NewSkill2, EvolvedForm)),
        
        format('~w leveled up to level ~w!~n', [PokemonName, NewLevel]),
        

        check_party_evolution,

        update_party_exp(Rest, OpponentRarity, OpponentLevel)
    ;

        retract(pokemon(PokemonName, Rarity, Type, Level, _, HP, ATK, DEF, Skill1, CurrentSkill2, EvolvedForm)),
        assertz(pokemon(PokemonName, Rarity, Type, Level, NewExp, HP, ATK, DEF, Skill1, CurrentSkill2, EvolvedForm))
    ),
    update_party_exp(Rest, OpponentRarity, OpponentLevel).

check_party_evolution :-
    party(PartyList),
    check_party_evolution_helper(PartyList).

check_party_evolution_helper([]).
check_party_evolution_helper([Pokemon|Rest]) :-
    % Ambil level dan bentuk evolusi Pokemon
    player_pokemon(Pokemon, Level, _, _, _, _),
    pokemon(Pokemon, _, _, _, _, _, _, _, _, _, EvolvedForm),
    
    % Periksa apakah Pokemon bisa berevolusi
    (EvolvedForm \= none ->
        % Periksa level yang diperlukan untuk evolusi
        (evolution_level(Pokemon, EvolvedForm, RequiredLevel) ->
            % Evolusi jika level mencukupi
            (Level >= RequiredLevel ->
                evolve(Pokemon, _)
            ; true)
        ; true)
    ; true),
    
    % Lanjutkan ke Pokemon berikutnya
    check_party_evolution_helper(Rest).

evolve(OldPokemon, NewPokemon) :-
    % Ambil data Pokemon lama
    player_pokemon(OldPokemon, Level, CurrentHP, _, _, _),
    pokemon(OldPokemon, Rarity, _, _, Exp, _, _, _, _, _, EvolvedForm),
    
    % Tentukan Pokemon baru
    NewPokemon = EvolvedForm,
    
    % Ambil stats Pokemon yang sudah berevolusi
    pokemon(EvolvedForm, _, NewType, _, _, BaseHP, BaseATK, BaseDEF, NewSkill1, NewSkill2, FinalForm),
    
    % Perbarui player_pokemon dengan Pokemon baru
    retract(player_pokemon(OldPokemon, _, _, _, _, _)),
    assertz(player_pokemon(NewPokemon, Level, CurrentHP, BaseHP, BaseATK, BaseDEF)),
    
    % Perbarui database pokemon
    retract(pokemon(OldPokemon, _, _, _, _, _, _, _, _, _, _)),
    assertz(pokemon(NewPokemon, Rarity, NewType, Level, Exp, BaseHP, BaseATK, BaseDEF, NewSkill1, NewSkill2, FinalForm)),
    
    % Ganti Pokemon di party
    party(PartyList),
    replace_pokemon_in_party(PartyList, OldPokemon, NewPokemon, NewPartyList),
    retract(party(PartyList)),
    assertz(party(NewPartyList)),
    
    % Tampilkan pesan evolusi
    format('~w is evolving!~n', [OldPokemon]),
    format('Congratulations! ~w evolved into ~w!~n', [OldPokemon, NewPokemon]),
    !.

replace_pokemon_in_party([], _, _, []).
replace_pokemon_in_party([Old|Rest], Old, New, [New|NewRest]) :-
    replace_pokemon_in_party(Rest, Old, New, NewRest).
replace_pokemon_in_party([Other|Rest], Old, New, [Other|NewRest]) :-
    Other \= Old,
    replace_pokemon_in_party(Rest, Old, New, NewRest).

%%====== TAMBAHAN RULES UNTUK BOSS ======%%

% AI khusus boss: mewtwo akan memilih aksi acak (attack, skill, defend)
handle_boss_turn :-
    active_pokemon(opponent, mewtwo),
    random(1, 4, Choice),
    (
        Choice = 1 -> enemy_attack;
        Choice = 2 -> boss_use_skill;
        Choice = 3 -> enemy_defend
    ).

% Eksekusi skill boss (psychic_blast atau mind_shock), dengan cooldown untuk mind_shock
boss_use_skill :-
    active_pokemon(opponent, mewtwo),
    active_pokemon(player, PlayerID),
    pokemon(PlayerID, _, DefType, _, _, _, _, _, _, _, _),
    player_pokemon(PlayerID, _, _, _, _, PDEF),
    opponent_pokemon_stats(mewtwo, _, OATK, _),

    random(1, 3, N),
    (N = 1 -> ChosenSkill = psychic_blast ; ChosenSkill = mind_shock),

    calculateDamage(ChosenSkill, DefType, OATK, PDEF, BaseDmg, TotalDmg),
    pokemon_hp(PlayerID, CurrentHP),
    NewHP is max(0, CurrentHP - TotalDmg),
    retract(pokemon_hp(PlayerID, CurrentHP)),
    assertz(pokemon_hp(PlayerID, NewHP)),

    format('Mewtwo uses ~w!~n', [ChosenSkill]),
    format('Deals ~w damage to ~w!~n', [TotalDmg, PlayerID]),

    skillPokemon(ChosenSkill, _, _, EffectID),
    effectType(EffectID, EffectType),
    (EffectType \= none ->
        effectDetail(EffectID, EffectData),
        retractall(active_pokemon(enemy, _)),
        assertz(active_pokemon(enemy, PlayerID)),
        applyEff(EffectData, EffectType, _)
    ; true).


