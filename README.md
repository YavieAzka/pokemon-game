# Pokemon Game - Prolog Edition

**By: DoaRestuIbu**

## Deskripsi

Pokemon Game - Prolog Edition adalah implementasi game Pokemon sederhana yang dibuat menggunakan bahasa pemrograman Prolog. Game ini merupakan projek praktikum untuk mata kuliah IF1221 Logika Komputasional. Pemain akan menjelajahi peta, menangkap Pokemon, bertarung, dan menghadapi boss terakhir yaitu Mewtwo.

## Fitur Utama

### 🎮 Gameplay
- **Eksplorasi Peta**: Jelajahi peta 8x8 dengan berbagai jenis tile (rumput, Pokemon Center, dll.)
- **Sistem Turn**: 20 langkah untuk menjelajahi peta sebelum menghadapi boss terakhir
- **Battle System**: Sistem pertarungan turn-based dengan aksi Attack, Defend, dan Use Skill
- **Pokemon Capture**: Tangkap Pokemon liar dengan sistem catch rate berdasarkan rarity
- **Final Boss**: Pertarungan epik melawan Mewtwo sebagai boss terakhir

### 🐾 Pokemon System
- **Starter Pokemon**: Pilih 2 dari 3 Pokemon starter (Charmander, Squirtle, Pidgey)
- **Pokemon Rarity**: Common, Rare, Epic, Legendary
- **Level System**: Pokemon dapat naik level dan berevolusi
- **Stats System**: HP, Attack, Defense yang meningkat seiring level
- **Skill System**: Setiap Pokemon memiliki 2 skill dengan efek khusus

### 🎒 Inventory & Party Management
- **Inventory**: 40 slot dengan 20 Pokeball dan 20 slot kosong
- **Party System**: Maksimal 4 Pokemon aktif dalam party
- **Pokemon Storage**: Pokemon yang tertangkap disimpan di inventory
- **Switch Pokemon**: Ganti Pokemon dalam party dengan yang ada di inventory

### 🏥 Healing System
- **Pokemon Center**: Healing point di peta untuk memulihkan semua Pokemon
- **Auto Heal**: 20% HP recovery setiap bergerak
- **Limited Heal**: 2 kali kesempatan heal di Pokemon Center

## Struktur File

```
src/
├── main.pl           # Entry point program
├── start.pl          # Setup awal game dan input pemain
├── map.pl            # Sistem peta, movement, dan tile management
├── battle.pl         # Sistem pertarungan dan combat mechanics
├── inventory.pl      # Manajemen inventory dan Pokeball
├── pokechoice.pl     # Database Pokemon dan sistem level/evolusi
├── skill.pl          # Database skill dan efek-efeknya
├── boss.pl           # Final boss battle dengan Mewtwo
└── test.pl           # File testing
```

## Cara Menjalankan

### Prerequisites
- SWI-Prolog terinstall di sistem
- Terminal/Command Prompt

### Langkah-langkah
1. Buka terminal/command prompt
2. Navigate ke folder `src/`
3. Jalankan SWI-Prolog:
   ```bash
   swipl
   ```
4. Load file utama:
   ```prolog
   ?- [main].
   ```
5. Mulai game:
   ```prolog
   ?- main.
   ```

## Gameplay Guide

### Setup Awal
1. Masukkan nama pemain (hanya huruf dan spasi)
2. Pilih 2 Pokemon starter yang berbeda
3. Game akan menginisialisasi peta secara random

### Controls
- `moveUp` - Bergerak ke atas
- `moveDown` - Bergerak ke bawah  
- `moveLeft` - Bergerak ke kiri
- `moveRight` - Bergerak ke kanan
- `showBag` - Lihat isi inventory
- `showStats` - Lihat statistik party Pokemon
- `heal` - Heal di Pokemon Center
- `switchPokemon` - Ganti Pokemon dalam party

### Combat System
Saat bertemu Pokemon liar, pilih:
1. **Bertarung** - Mulai battle
2. **Tangkap** - Coba tangkap langsung
3. **Kabur** - Lari dari pertarungan

### Battle Actions
1. **Attack** - Serangan dasar
2. **Defend** - Kurangi damage 30% untuk turn berikutnya
3. **Use Skill** - Gunakan skill khusus Pokemon

### Cheat Codes
- `xd0412357031b03` - Tampilkan lokasi semua Pokemon
- `give_me_more_turns_please_T_T` - Tambah 10 turn
- `HESOYAM` - Heal semua Pokemon ke HP penuh
- `fly_me_to_the_moon(X, Y)` - Teleport ke koordinat (X,Y)

## Pokemon Database

### Starter Pokemon
| Pokemon    | Type     | HP | ATK | DEF | Evolusi   |
|------------|----------|----|----|-----|-----------|
| Charmander | Fire     | 35 | 15  | 10  | Charmeleon|
| Squirtle   | Water    | 40 | 12  | 15  | Wartortle |
| Pidgey     | Flying   | 30 | 14  | 10  | -         |

### Pokemon Liar
| Pokemon   | Rarity    | Type     | HP | ATK | DEF |
|-----------|-----------|----------|----|----|-----|
| Charmeleon| Common    | Fire     | 53 | 24  | 19  |
| Wartortle | Common    | Water    | 58 | 21  | 24  |
| Pikachu   | Rare      | Electric | 30 | 16  | 10  |
| Geodude   | Rare      | Rock     | 30 | 20  | 25  |
| Snorlax   | Epic      | Normal   | 70 | 30  | 20  |
| Articuno  | Legendary | Ice      | 60 | 28  | 35  |

### Final Boss
| Pokemon | Type    | Level | HP  | ATK | DEF |
|---------|---------|-------|-----|-----|-----|
| Mewtwo  | Psychic | 20    | 250 | 300 | 250 |

## Skill System

### Skill Types & Effects
- **Normal**: Tackle, Scratch - Damage biasa
- **Elemental**: Ember (Fire), Water Gun (Water), Thunder Shock (Electric) - Damage + efek
- **Status**: Rest (Heal + Sleep), Quick Attack (First Strike)
- **Special**: Psychic Blast (Confuse), Mind Shock (Area Damage)

### Status Effects
- **Burn**: Damage over time
- **Paralyze**: Chance gagal menyerang
- **Confuse**: Kemungkinan menyerang diri sendiri
- **First Strike**: Serang duluan
- **Area Damage**: Damage ke semua Pokemon dalam party

## Sistem Leveling

### Experience System
- Gain EXP setelah menang battle
- EXP yang didapat = Base EXP Rarity + (Enemy Level × 2)
- EXP yang dibutuhkan = Current Level × Base EXP Rarity

### Evolution
- Charmander → Charmeleon (Level 10)
- Squirtle → Wartortle (Level 10)
- Stats meningkat signifikan setelah evolusi

## Tips & Strategy

1. **Eksplorasi Awal**: Jelajahi semua area untuk menangkap Pokemon sebelum turn habis
2. **Catch Rate**: Pokemon rarity tinggi lebih sulit ditangkap, prioritaskan bertarung untuk EXP
3. **Party Balance**: Gabungkan Pokemon dengan type dan skill yang beragam
4. **Resource Management**: Gunakan heal dengan bijak (hanya 2x kesempatan)
5. **Level Grinding**: Bertarung melawan Pokemon level tinggi untuk EXP maksimal
6. **Final Boss Prep**: Pastikan semua Pokemon level tinggi sebelum turn habis

## Technical Details

### Dynamic Predicates
- `player/1` - Data pemain
- `party/1` - Pokemon dalam party
- `player_pos/2` - Posisi pemain di peta
- `moves_left/1` - Sisa turn
- `pokemon_location/5` - Lokasi Pokemon di peta
- `inventory/4` - Data inventory
- `player_pokemon/6` - Stats Pokemon pemain

### Main Algorithms
- **Map Generation**: Random placement dengan validasi collision
- **Battle System**: Turn-based dengan damage calculation
- **Catch Mechanism**: Probability-based berdasarkan rarity
- **Level System**: EXP threshold dengan stat progression

## Credits

**Dikembangkan oleh**: DoaRestuIbu  
**Mata Kuliah**: IF1221 Logika Komputasional  
**Platform**: SWI-Prolog  

---

*Nikmati petualangan Pokemon Anda dan semoga berhasil mengalahkan Mewtwo!* 🎮⚡
