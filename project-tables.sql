/*============================================================
* NAME:     Jeremy Orona
* ASSIGN:   Final Project, SQL File
* COURSE:   CPSC 321, Fall 2026
* DESC:     Construct and populate D&D database tables.
*============================================================*/

-- Tables
      CREATE TABLE Sourcebook (
            sourcebook_abbr VARCHAR(10) PRIMARY KEY,
            name            VARCHAR(100) NOT NULL
      );      
      
      CREATE TABLE AbilityScore (
            ability_abbr  CHAR(3) PRIMARY KEY,
            ability_name  VARCHAR(50) NOT NULL
      );

      -- caster_type: "none", "full", "half", "third", "pact"
      CREATE TABLE Class (
            class_name    VARCHAR(100) PRIMARY KEY,
            caster_type   VARCHAR(5) NOT NULL
      );

      CREATE TABLE Subclass (
            class_name    VARCHAR(100),
            subclass_name VARCHAR(100),
            caster_type   VARCHAR(5) NOT NULL,
            sourcebook    VARCHAR(10) NOT NULL,
            PRIMARY KEY (class_name, subclass_name),
            FOREIGN KEY (class_name) REFERENCES Class(class_name),
            FOREIGN KEY (sourcebook) REFERENCES Sourcebook(sourcebook_abbr)
      );

      CREATE TABLE Spellslot (
            caster_type   VARCHAR(5), 
            caster_level  INT,
            first_level   INT,
            second_level  INT,
            third_level   INT,
            fourth_level  INT,
            fifth_level   INT,
            sixth_level   INT,
            seventh_level INT,
            eighth_level  INT,
            ninth_level   INT,
            PRIMARY KEY (caster_type, caster_level)
      );

      CREATE TABLE Player (
            p_id          INT PRIMARY KEY,
            player_name   VARCHAR(100) 
      );

      CREATE TABLE PlayerCharacter (
            char_id       INT PRIMARY KEY,
            char_name     VARCHAR(100) NOT NULL,
            p_id          INT NOT NULL,
            FOREIGN KEY (p_id) REFERENCES Player(p_id)
      );

      CREATE TABLE CharacterClass (
            char_id       INT,
            class_name    VARCHAR(100),
            subclass_name VARCHAR(100),
            caster_type   VARCHAR(5) NOT NULL,
            char_level    INT NOT NULL,
            PRIMARY KEY (char_id, class_name),
            FOREIGN KEY (char_id) REFERENCES PlayerCharacter(char_id),
            FOREIGN KEY (class_name, subclass_name) REFERENCES Subclass(class_name, subclass_name)
      );

      CREATE TABLE Spell (
            spell_id      INT PRIMARY KEY,
            name          VARCHAR(100) NOT NULL,
            spell_level   INT NOT NULL,
            sourcebook    VARCHAR(10) NOT NULL,
            school        VARCHAR(15) NOT NULL,
            cast_time     VARCHAR(20) NOT NULL,
            range_type    VARCHAR(10) NOT NULL,
            max_range     INT,
            area_size     INT,
            area_shape    VARCHAR(50),
            duration      VARCHAR(50) NOT NULL,
            concentration BOOLEAN NOT NULL,
            ritual        BOOLEAN NOT NULL,
            has_verbal    BOOLEAN NOT NULL,
            has_somatic   BOOLEAN NOT NULL,
            saving_throw  CHAR(3),
            attack_roll   BOOLEAN NOT NULL,
            spell_desc    TEXT,
            FOREIGN KEY (sourcebook) REFERENCES Sourcebook(sourcebook_abbr),
            FOREIGN KEY (saving_throw) REFERENCES AbilityScore(ability_abbr)
      );

      CREATE TABLE SpellDamage (
            spell_id      INT,
            damage_type   VARCHAR(50) NOT NULL,
            die_count     INT NOT NULL,
            die_type      INT NOT NULL,
            avg_damage    DECIMAL(10, 2),
            half_on_save  BOOLEAN NOT NULL,
            PRIMARY KEY (spell_id, damage_type),
            FOREIGN KEY (spell_id) REFERENCES Spell(spell_id)
      );

      CREATE TABLE SpellScaling (
            spell_id            INT,
            scaling_type        VARCHAR(10),
            upcast_damage_type  VARCHAR(50),
            upcast_die_count    INT,
            upcast_die_type     INT,
            scaling_desc        TEXT,
            PRIMARY KEY (spell_id, scaling_type, upcast_damage_type),
            FOREIGN KEY (spell_id) REFERENCES Spell(spell_id)
      );

      CREATE TABLE SpellMaterial (
            spell_id      INT,
            gp_cost       DECIMAL(10, 2),
            consumed      BOOLEAN NOT NULL,
            spell_desc    TEXT,
            PRIMARY KEY (spell_id),
            FOREIGN KEY (spell_id) REFERENCES Spell(spell_id)
      );

      -- artificer, bard, barbarian, cleric, druid, fighter, monk, paladin, ranger, rogue, sorcerer, warlock, wizard
      CREATE TABLE ClassSpellList (
            spell_id      INT PRIMARY KEY,
            artificer     BOOLEAN NOT NULL,
            bard          BOOLEAN NOT NULL,
            barbarian     BOOLEAN NOT NULL,
            cleric        BOOLEAN NOT NULL,
            druid         BOOLEAN NOT NULL,
            fighter       BOOLEAN NOT NULL,
            monk          BOOLEAN NOT NULL,
            paladin       BOOLEAN NOT NULL,
            ranger        BOOLEAN NOT NULL,
            rogue         BOOLEAN NOT NULL,
            sorcerer      BOOLEAN NOT NULL,
            warlock       BOOLEAN NOT NULL,
            wizard        BOOLEAN NOT NULL,
            FOREIGN KEY (spell_id) REFERENCES Spell(spell_id)
      );

      CREATE TABLE SubclassSpellList (
            class_name    VARCHAR(100),
            subclass_name VARCHAR(100),
            spell_1       INT,
            spell_2       INT,
            spell_3       INT,
            spell_4       INT,
            spell_5       INT,
            spell_6       INT,
            spell_7       INT,
            spell_8       INT,
            spell_9       INT,
            spell_10      INT,
            PRIMARY KEY (class_name, subclass_name),
            FOREIGN KEY (class_name, subclass_name) REFERENCES Subclass(class_name, subclass_name),
            FOREIGN KEY (spell_1) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_2) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_3) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_4) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_5) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_6) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_7) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_8) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_9) REFERENCES Spell(spell_id),
            FOREIGN KEY (spell_10) REFERENCES Spell(spell_id)
      );

-- Data
INSERT INTO Sourcebook VALUES
      ('PHB2014', 'Player''s Handbook 2014'),
      ('DMG', 'Dungeon Master''s Guide'),
      ('XGE', 'Xanathar''s Guide to Everything'),
      ('TCE', 'Tasha''s Cauldron of Everything'),
      ('SCAG', 'Sword Coast Adventurer''s Guide'),
      ('HB', 'Homebrew');

INSERT INTO AbilityScore VALUES
      ('STR', 'Strength'),
      ('DEX', 'Dexterity'),
      ('CON', 'Constitution'),
      ('INT', 'Intelligence'),
      ('WIS', 'Wisdom'),
      ('CHA', 'Charisma');

INSERT INTO Class VALUES
      ('Artificer', 'half'),
      ('Barbarian', 'none'),
      ('Bard', 'full'),
      ('Cleric', 'full'),
      ('Druid', 'full'),
      ('Fighter', 'none'),
      ('Monk', 'none'),
      ('Paladin', 'half'),
      ('Ranger', 'half'),
      ('Rogue', 'none'),
      ('Sorcerer', 'full'),
      ('Warlock', 'pact'),
      ('Wizard', 'full');

INSERT INTO Subclass VALUES
      ('Artificer', 'none', 'half', 'TCE'),
      ('Artificer', 'Alchemist', 'half', 'TCE'),
      ('Artificer', 'Armorer', 'half', 'TCE'),
      ('Artificer', 'Artillerist', 'half', 'TCE'),
      ('Artificer', 'Battle Smith', 'half', 'TCE'),
      ('Barbarian', 'none', 'none', 'PHB2014'),
      ('Barbarian', 'Berserker', 'none', 'PHB2014'),
      ('Barbarian', 'Totem Warrior', 'none', 'PHB2014'),
      ('Bard', 'none', 'full', 'PHB2014'),
      ('Bard', 'College of Lore', 'full', 'PHB2014'),
      ('Bard', 'College of Valor', 'full', 'PHB2014'),
      ('Bard', 'College of Glamour', 'full', 'XGE'),
      ('Bard', 'College of Whispers', 'full', 'XGE'),
      ('Bard', 'College of Endings', 'full', 'HB'),
      ('Cleric', 'none', 'full', 'PHB2014'),
      ('Cleric', 'Knowledge Domain', 'full', 'PHB2014'),
      ('Cleric', 'Life Domain', 'full', 'PHB2014'),
      ('Cleric', 'Light Domain', 'full', 'PHB2014'),
      ('Cleric', 'Nature Domain', 'full', 'PHB2014'),
      ('Cleric', 'Tempest Domain', 'full', 'PHB2014'),
      ('Cleric', 'Trickery Domain', 'full', 'PHB2014'),
      ('Cleric', 'War Domain', 'full', 'PHB2014'), 
      ('Cleric', 'Forge Domain', 'full', 'XGE'),
      ('Cleric', 'Twilight Domain', 'full', 'TCE'),
      ('Druid', 'none', 'full', 'PHB2014'),
      ('Druid', 'Circle of the Land', 'full', 'PHB2014'),
      ('Druid', 'Circle of the Moon', 'full', 'PHB2014'),
      ('Druid', 'Circle of Dreams', 'full', 'XGE'),
      ('Druid', 'Circle of the Shepherd', 'full', 'XGE'),
      ('Druid', 'Circle of Wildfire', 'full', 'TCE'),
      ('Fighter', 'none', 'none', 'PHB2014'),
      ('Fighter', 'Champion', 'none', 'PHB2014'),
      ('Fighter', 'Battle Master', 'none', 'PHB2014'),
      ('Fighter', 'Eldritch Knight', 'third', 'PHB2014'),
      ('Fighter', 'Cavalier', 'none', 'XGE'),
      ('Monk', 'none', 'none', 'PHB2014'),
      ('Monk', 'Way of the Open Hand', 'none', 'PHB2014'),
      ('Monk', 'Way of Shadow', 'none', 'XGE'),
      ('Monk', 'Way of the Four Elements', 'none', 'PHB2014'),
      ('Paladin', 'none', 'half', 'PHB2014'),
      ('Paladin', 'Oath of Devotion', 'half', 'PHB2014'),
      ('Paladin', 'Oath of the Ancients', 'half', 'PHB2014'),
      ('Paladin', 'Oath of Vengeance', 'half', 'PHB2014'),
      ('Paladin', 'Oath of Conquest', 'half', 'XGE'),
      ('Paladin', 'Oath of the Watchers', 'half', 'TCE'),
      ('Ranger', 'none', 'half', 'PHB2014'),
      ('Ranger', 'Hunter', 'half', 'PHB2014'),
      ('Ranger', 'Beast Master', 'half', 'PHB2014'),
      ('Ranger', 'Gloom Stalker', 'half', 'XGE'),
      ('Ranger', 'Horizon Walker', 'half', 'XGE'),
      ('Rogue', 'none', 'none', 'PHB2014'),
      ('Rogue', 'Thief', 'none', 'PHB2014'),
      ('Rogue', 'Assassin', 'none', 'PHB2014'),
      ('Rogue', 'Arcane Trickster', 'third', 'PHB2014'),
      ('Sorcerer', 'none', 'full', 'PHB2014'),
      ('Sorcerer', 'Draconic Bloodline', 'full', 'PHB2014'),
      ('Sorcerer', 'Wild Magic', 'full', 'PHB2014'),
      ('Warlock', 'none', 'pact', 'PHB2014'),
      ('Warlock', 'The Fiend', 'pact', 'PHB2014'),
      ('Warlock', 'The Archfey', 'pact', 'PHB2014'),
      ('Warlock', 'The Great Old One', 'pact', 'PHB2014'),
      ('Warlock', 'The Celestial', 'pact', 'XGE'),
      ('Warlock', 'The Hexblade', 'pact', 'XGE'),
      ('Warlock', 'The Undying', 'pact', 'SCAG'),
      ('Wizard', 'none', 'full', 'PHB2014'),
      ('Wizard', 'School of Abjuration', 'full', 'PHB2014'),
      ('Wizard', 'School of Conjuration', 'full', 'PHB2014'),
      ('Wizard', 'School of Divination', 'full', 'PHB2014'),
      ('Wizard', 'School of Enchantment', 'full', 'PHB2014'),
      ('Wizard', 'School of Evocation', 'full', 'PHB2014'),
      ('Wizard', 'School of Illusion', 'full', 'PHB2014'),
      ('Wizard', 'School of Necromancy', 'full', 'PHB2014'),
      ('Wizard', 'School of Transmutation', 'full', 'PHB2014');

-- Compute half and third casters by multiplying level by 0.5 or 0.33 respectively. 
-- Compute multiclassing by adding levels together after multiplication.
INSERT INTO Spellslot VALUES
      ('full',  1, 2, 0, 0, 0, 0, 0, 0, 0, 0),
      ('full',  2, 3, 0, 0, 0, 0, 0, 0, 0, 0),
      ('full',  3, 4, 2, 0, 0, 0, 0, 0, 0, 0),
      ('full',  4, 4, 3, 0, 0, 0, 0, 0, 0, 0),
      ('full',  5, 4, 3, 2, 0, 0, 0, 0, 0, 0),
      ('full',  6, 4, 3, 3, 0, 0, 0, 0, 0, 0),
      ('full',  7, 4, 3, 3, 1, 0, 0, 0, 0, 0),
      ('full',  8, 4, 3, 3, 2, 0, 0, 0, 0, 0),
      ('full',  9, 4, 3, 3, 3, 1, 0, 0, 0, 0),
      ('full', 10, 4, 3, 3, 3, 2, 0, 0, 0, 0),
      ('full', 11, 4, 3, 3, 3, 2, 1, 0, 0, 0),
      ('full', 12, 4, 3, 3, 3, 2, 1, 0, 0, 0),
      ('full', 13, 4, 3, 3, 3, 2, 1, 1, 0, 0),
      ('full', 14, 4, 3, 3, 3, 2, 1, 1, 0, 0),
      ('full', 15, 4, 3, 3, 3, 2, 1, 1, 1, 0),
      ('full', 16, 4, 3, 3, 3, 2, 1, 1, 1, 0),
      ('full', 17, 4, 3, 3, 3, 2, 1, 1, 1, 1),
      ('full', 18, 4, 3, 3, 3, 3, 1, 1, 1, 1),
      ('full', 19, 4, 3, 3, 3, 3, 2, 1, 1, 1),
      ('full', 20, 4, 3, 3, 3, 3, 2, 2, 1, 1),
      ('pact',  1, 1, 0, 0, 0, 0, 0, 0, 0, 0),
      ('pact',  2, 2, 0, 0, 0, 0, 0, 0, 0, 0),
      ('pact',  3, 0, 2, 0, 0, 0, 0, 0, 0, 0),
      ('pact',  4, 0, 2, 0, 0, 0, 0, 0, 0, 0),
      ('pact',  5, 0, 0, 2, 0, 0, 0, 0, 0, 0),
      ('pact',  6, 0, 0, 2, 0, 0, 0, 0, 0, 0),
      ('pact',  7, 0, 0, 0, 2, 0, 0, 0, 0, 0),
      ('pact',  8, 0, 0, 0, 2, 0, 0, 0, 0, 0),
      ('pact',  9, 0, 0, 0, 0, 2, 0, 0, 0, 0),
      ('pact', 10, 0, 0, 0, 0, 2, 0, 0, 0, 0),
      ('pact', 11, 0, 0, 0, 0, 3, 1, 0, 0, 0),
      ('pact', 12, 0, 0, 0, 0, 3, 1, 0, 0, 0),
      ('pact', 13, 0, 0, 0, 0, 3, 1, 1, 0, 0),
      ('pact', 14, 0, 0, 0, 0, 3, 1, 1, 0, 0),
      ('pact', 15, 0, 0, 0, 0, 3, 1, 1, 1, 0),
      ('pact', 16, 0, 0, 0, 0, 3, 1, 1, 1, 0),
      ('pact', 17, 0, 0, 0, 0, 4, 1, 1, 1, 1),
      ('pact', 18, 0, 0, 0, 0, 4, 1, 1, 1, 1),
      ('pact', 19, 0, 0, 0, 0, 4, 1, 1, 1, 1),
      ('pact', 20, 0, 0, 0, 0, 4, 1, 1, 1, 1);

INSERT INTO Player VALUES
      (1, 'Alice'),
      (2, 'Bob'),
      (3, 'Charlie'),
      (4, 'David'),
      (5, 'Eve'),
      (6, 'Frank'),
      (7, 'Grace'),
      (8, 'Hank'),
      (9, 'Ivy'),
      (10, 'Jeremy');

INSERT INTO PlayerCharacter VALUES
      (1, 'Tyrod the Wise', 1),
      (2, 'Callian Tayn', 2),
      (3, 'Y''rcen of the Talon', 1),
      (4, 'Tulkas Saboth', 7),
      (5, 'Flea', 6),
      (6, 'Myst Flowers', 10),
      (7, 'Roland Metjjak', 10);

INSERT INTO CharacterClass VALUES
      (1, 'Ranger', 'Hunter', 'half', 13),
      (2, 'Rogue', 'Assassin', 'none', 7),
      (2, 'Paladin', 'Oath of Conquest', 'half', 5),
      (3, 'Rogue', 'Arcane Trickster', 'third', 5),
      (3, 'Fighter', 'Battle Master', 'none', 6),
      (4, 'Paladin', 'Oath of Vengeance', 'half', 17),
      (5, 'Warlock', 'The Fiend', 'pact', 6),
      (6, 'Wizard', 'School of Divination', 'full', 6),
      (7, 'Warlock', 'The Hexblade', 'pact', 5),
      (7, 'Bard', 'College of Endings', 'full', 7);

/*Spell(spell_id, name, spell_level, sourcebook, school, cast_time, 
      range_type, max_range, area_size, area_shape, duration, 
      concentration, ritual, has_verbal, has_somatic, saving_throw, 
      attack_roll, spell_desc) */
INSERT INTO Spell VALUES
      ( 1, 'Absorb Elements', 1, 'XGE', 'Abjuration', '1 reaction', 'self', NULL, NULL, NULL, '1 round', 0, 0, 0, 1, NULL, 0, 'The spell captures some of the incoming energy, lessening its effect on you and storing it for your next melee attack. You have resistance to the triggering damage type until the start of your next turn. Also, the first time you hit with a melee attack on your next turn, the target takes an extra 1d6 damage of the triggering type, and the spell ends.'),
      ( 2, 'Alarm', 1, 'PHB2014', 'Abjuration', '1 minute', 'range', 30, 20, 'cube', '8 hours', 0, 1, 1, 1, NULL, 0, 'Sets an alarm against unwanted intrusion.'),
      ( 3, 'Animal Friendship', 1, 'PHB2014', 'Enchantment', '1 action', 'range', 30, NULL, NULL, '24 hours', 0, 0, 1, 1, 'WIS', 0, 'This spell lets you convince a beast that you mean it no harm. Choose a beast that you can see within range. It must see and hear you. If the beast''s Intelligence is 4 or higher, the spell fails. Otherwise, the beast must succeed on a Wisdom saving throw or be charmed by you for the spell''s duration. If you or one of your companions harms the target, the spell ends.'),
      (17, 'Command', 1, 'PHB2014', 'Enchantment', '1 action', 'range', 60, NULL, NULL, '1 round', 0, 0, 1, 0, 'WIS', 0, 'You speak a one-word command to a creature you can see within range. The target must succeed on a Wisdom saving throw or follow the command on its next turn. The spell has no effect if the target is undead, if it doesn''t understand your language, or if your command is directly harmful to it. Some typical commands and their effects follow. You might issue a command other than one described here. If you do so, the DM determines how the target behaves. If the target can''t follow your command, the spell ends. Approach. The target moves toward you by the shortest and most direct route, ending its turn if it moves within 5 feet of you. Drop. The target drops whatever it is holding and then ends its turn. Flee. The target spends its turn moving away from you by the fastest available means. Grovel. The target falls prone and then ends its turn. Halt. The target doesn''t move and takes no actions. A flying creature stays aloft, provided that it is able to do so. If it must move to stay aloft, it flies the minimum distance needed to remain in the air.'),
      (21, 'Cure Wounds', 1, 'PHB2014', 'Evocation', '1 action', 'touch', NULL, NULL, NULL, 'instant', 0, 0, 1, 0, NULL, 0, 'A creature you touch regains hit points equal to 1d8 + your spellcasting ability modifier. This spell has no effect on undead or constructs.'),
      (44, 'Hail of Thorns', 1, 'PHB2014', 'Conjuration', '1 bonus action', 'self', NULL, NULL, NULL, '1 minute', 1, 0, 1, 0, 'DEX', 0, 'The next time you hit a creature with a ranged weapon attack before the spell ends, this spell creates a rain of thorns that sprouts from your ranged weapon or ammunition. In addition to the normal effect of the attack, the target of the attack and each creature within 5 feet of it must make a Dexterity saving throw. A creature takes 1d10 piercing damage on a failed save, or half as much damage on a successful one.');

-- SpellDamage(spell_id, damage_type, die_count, die_type, average_damage, half_on_save)
INSERT INTO SpellDamage VALUES
      (1, 'acid', 1, 6, 3, 0),
      (1, 'cold', 1, 6, 3, 0),
      (1, 'fire', 1, 6, 3, 0),
      (1, 'lightning', 1, 6, 3, 0),
      (1, 'thunder', 1, 6, 3, 0),
      (21, 'healing', 1, 8, 4, 0),
      (44, 'piercing', 1, 10, 5, 1);

/* SpellScaling(spell_id, scaling_type, upcast_damage_type, 
             upcast_die_count, upcast_die_type, 
             scaling_desc) */
-- scaling_type: damage, target
INSERT INTO SpellScaling VALUES
      ( 1, 'damage', 'acid', 1, 6, 'When you cast this spell using a spell slot of 2nd level or higher, the extra damage increases by 1d6 for each slot level above 1st.'),
      ( 1, 'damage', 'cold', 1, 6, 'When you cast this spell using a spell slot of 2nd level or higher, the extra damage increases by 1d6 for each slot level above 1st.'),
      ( 1, 'damage', 'fire', 1, 6, 'When you cast this spell using a spell slot of 2nd level or higher, the extra damage increases by 1d6 for each slot level above 1st.'),
      ( 1, 'damage', 'lightning', 1, 6, 'When you cast this spell using a spell slot of 2nd level or higher, the extra damage increases by 1d6 for each slot level above 1st.'),
      ( 1, 'damage', 'thunder', 1, 6, 'When you cast this spell using a spell slot of 2nd level or higher, the extra damage increases by 1d6 for each slot level above 1st.'),
      ( 3, 'target', 'target', NULL, NULL, 'When you cast this spell using a spell slot of 2nd level or higher, you can affect one additional beast for each slot level above 1st.'),
      (17, 'target', 'target', NULL, NULL, 'When you cast this spell using a spell slot of 2nd level or higher, you can affect one additional creature for each slot level above 1st. The creatures must be within 30 feet of each other when you target them.'),
      (21, 'damage', 'healing', 1, 8, 'When you cast this spell using a spell slot of 2nd level or higher, the healing increases by 1d8 for each slot level above 1st.'),
      (44, 'damage', 'piercing', 1, 10, 'If you cast this spell using a spell slot of 2nd level or higher, the damage increases by 1d10 for each slot level above 1st (to a maximum of 6d10).');

-- SpellMaterial(spell_id, gp_cost, consumed, spell_desc)
INSERT INTO SpellMaterial VALUES
      (2, 0, 0, 'a tiny bell and a piece of fine silver wire'),
      (3, 0, 0, 'a morsel of food');

-- artificer, bard, barbarian, cleric, druid, fighter, monk, paladin, ranger, rogue, sorcerer, warlock, wizard
INSERT INTO ClassSpellList VALUES
      ( 1, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 1),
      ( 2, 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1),
      ( 3, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0),
      (17, 0, 1, 0, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0),
      (21, 1, 1, 0, 1, 1, 0, 0, 1, 1, 0, 0, 0, 0),
      (44, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0);

INSERT INTO SubclassSpellList VALUES
      ('Artificer', 'Alchemist', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Artificer', 'Armorer', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Artificer', 'Artillerist', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Artificer', 'Battle Smith', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Knowledge Domain', 17, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Life Domain', 21, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Light Domain', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Nature Domain', 3, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Tempest Domain', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Trickery Domain', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'War Domain', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Forge Domain', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Cleric', 'Twilight Domain', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Druid', 'Circle of the Land', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Druid', 'Circle of the Moon', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Druid', 'Circle of Dreams', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Druid', 'Circle of the Shepherd', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Druid', 'Circle of Wildfire', 21, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Fighter', 'Eldritch Knight', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Paladin', 'Oath of Devotion', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Paladin', 'Oath of the Ancients', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Paladin', 'Oath of Vengeance', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Paladin', 'Oath of Conquest', 17, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Paladin', 'Oath of the Watchers', 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Ranger', 'Gloom Stalker', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Ranger', 'Horizon Walker', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Rogue', 'Arcane Trickster', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Warlock', 'The Fiend', 17, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Warlock', 'The Archfey', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Warlock', 'The Great Old One', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Warlock', 'The Celestial', 21, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Warlock', 'The Hexblade', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
      ('Warlock', 'The Undying', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);