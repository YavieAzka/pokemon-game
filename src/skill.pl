% Fakta skill
% skill(nama_skill, tipe, damage, efek).
skill(tackle, normal, 35, none).
skill(scracth, normal, 35, none).
skill(ember, fire, 40, burn(0.1, 3, 2)).        % 10% burn, -3 HP per turn, 2 turn
skill(water_gun, water, 40, none).
skill(gust, flying, 30, none).
skill(fire_spin, fire, 35, damage_over_time(5, 2)). % -5 HP/turn selama 2 turn
skill(bubble, water, 30, debuff(atk, 0.1, -3)). % 10% chance turunkan ATK -3 permanen
skill(thunder_shock, electric, 40, paralyze(0.1, 0.2)). % 10% paralyze, target 20% gagal serang
skill(quick_attack, normal, 30, first_strike).
skill(rock_throw, rock, 50, none).
skill(rest, normal, 0, heal(0.4, 1)).          % Pulihkan 40% HP, tidur 1 turn
skill(ice_shard, ice, 40, first_strike).


