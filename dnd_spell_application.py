#!/usr/bin/env python3
"""
D&D Spell Database - console application (CPSC 321, Fall 2026)

Use cases
  2.1  Search Spells by Criteria        (search)
  2.2  Level Up Characters              (update)
  2.3  Determine Castable Spells        (analyze)

Requires:  pip install psycopg2-binary
First run: python dnd_spell_application.py --init --dbname dnd --user jerem
           (creates the tables and loads project-tables.sql)
"""
import argparse
import getpass
import os
import re
import sys
import textwrap

import psycopg2
import psycopg2.extras


# SQL (parameters use %s)

# 5.1 / use case 2.1
SEARCH_SQL = """
SELECT s.spell_id, s.name, s.spell_level, s.school, s.cast_time, s.range_type,
       s.max_range, s.duration, s.concentration, s.saving_throw,
       (SELECT MAX(d.avg_damage)
        FROM SpellDamage d
        WHERE d.spell_id = s.spell_id
          AND d.damage_type <> 'healing') AS max_avg_damage
FROM Spell s
WHERE (%s IS NULL OR s.spell_level = %s)
  AND (%s IS NULL OR s.school = %s)
  AND (%s IS NULL OR s.concentration = %s)
  AND (%s IS NULL OR s.saving_throw = %s)
  AND (%s IS NULL OR EXISTS (SELECT 1
                             FROM ClassSpellList csl
                             WHERE csl.spell_id = s.spell_id
                               AND CASE %s
                                   WHEN 'Artificer' THEN csl.artificer WHEN 'Barbarian' THEN csl.barbarian
                                   WHEN 'Bard'      THEN csl.bard      WHEN 'Cleric'    THEN csl.cleric
                                   WHEN 'Druid'     THEN csl.druid     WHEN 'Fighter'   THEN csl.fighter
                                   WHEN 'Monk'      THEN csl.monk      WHEN 'Paladin'   THEN csl.paladin
                                   WHEN 'Ranger'    THEN csl.ranger    WHEN 'Rogue'     THEN csl.rogue
                                   WHEN 'Sorcerer'  THEN csl.sorcerer  WHEN 'Warlock'   THEN csl.warlock
                                   WHEN 'Wizard'    THEN csl.wizard END))
ORDER BY s.spell_level, s.name
"""

# 5.2 / use case 2.2 (choose which class to raise)
LEVEL_OPTIONS_SQL = """
SELECT c.class_name, c.subclass_name, c.caster_type, c.char_level,
       c.char_level + 1 AS next_level,
       (SELECT SUM(t.char_level)
        FROM CharacterClass t
        WHERE t.char_id = c.char_id) AS total_level,
       CASE WHEN c.char_level < 20
             AND (SELECT SUM(t.char_level)
                  FROM CharacterClass t
                  WHERE t.char_id = c.char_id) < 20
            THEN 1 ELSE 0 END AS can_level_up
FROM CharacterClass c
WHERE c.char_id = %s
ORDER BY c.char_level DESC, c.class_name
"""

# 2.2 (apply the level-up; the cap is re-checked so the update is safe on its own)
LEVEL_UP_SQL = """
UPDATE CharacterClass
SET char_level = char_level + 1
WHERE char_id = %s
  AND class_name = %s
  AND char_level < 20
  AND (SELECT SUM(char_level) FROM CharacterClass WHERE char_id = %s) < 20
"""

# 5.3 / use case 2.3
CASTABLE_SQL = """
SELECT x.spell_id, x.name, x.spell_level, x.school, x.cast_time,
       x.class_name AS casting_class, x.on_class_list, x.from_subclass
FROM (
    SELECT s.spell_id, s.name, s.spell_level, s.school, s.cast_time,
           c.class_name, c.subclass_name,
           EXISTS (SELECT 1
                   FROM ClassSpellList csl
                   WHERE csl.spell_id = s.spell_id
                     AND (CASE c.class_name
                              WHEN 'Artificer' THEN csl.artificer WHEN 'Barbarian' THEN csl.barbarian
                              WHEN 'Bard'      THEN csl.bard      WHEN 'Cleric'    THEN csl.cleric
                              WHEN 'Druid'     THEN csl.druid     WHEN 'Fighter'   THEN csl.fighter
                              WHEN 'Monk'      THEN csl.monk      WHEN 'Paladin'   THEN csl.paladin
                              WHEN 'Ranger'    THEN csl.ranger    WHEN 'Rogue'     THEN csl.rogue
                              WHEN 'Sorcerer'  THEN csl.sorcerer  WHEN 'Warlock'   THEN csl.warlock
                              WHEN 'Wizard'    THEN csl.wizard END
                          OR (c.caster_type = 'third' AND csl.wizard))) AS on_class_list,
           EXISTS (SELECT 1
                   FROM SubclassSpellList sl
                   WHERE sl.class_name = c.class_name
                     AND sl.subclass_name = c.subclass_name
                     AND s.spell_id IN (sl.spell_1, sl.spell_2, sl.spell_3, sl.spell_4, sl.spell_5,
                                        sl.spell_6, sl.spell_7, sl.spell_8, sl.spell_9, sl.spell_10)) AS from_subclass
    FROM CharacterClass c, Spell s
    WHERE c.char_id = %s
      AND c.caster_type <> 'none'
      AND s.spell_level <=
          (SELECT MAX(CASE WHEN ss.ninth_level > 0 THEN 9   WHEN ss.eighth_level > 0 THEN 8
                           WHEN ss.seventh_level > 0 THEN 7 WHEN ss.sixth_level > 0 THEN 6
                           WHEN ss.fifth_level > 0 THEN 5   WHEN ss.fourth_level > 0 THEN 4
                           WHEN ss.third_level > 0 THEN 3   WHEN ss.second_level > 0 THEN 2
                           WHEN ss.first_level > 0 THEN 1   ELSE 0 END)
           FROM Spellslot ss
           WHERE (ss.caster_type = 'full'
                  AND ss.caster_level =
                      (SELECT COALESCE(SUM(CASE
                                WHEN k.caster_type = 'full' THEN k.char_level
                                WHEN k.caster_type IN ('half', 'third')
                                     AND (SELECT COUNT(*)
                                          FROM CharacterClass n
                                          WHERE n.char_id = k.char_id
                                            AND n.caster_type IN ('full', 'half', 'third')) > 1
                                  THEN CASE WHEN k.class_name = 'Artificer' THEN FLOOR((k.char_level + 1) / 2)
                                            WHEN k.caster_type = 'half'     THEN FLOOR(k.char_level / 2)
                                            ELSE FLOOR(k.char_level / 3) END
                                WHEN k.caster_type = 'half'
                                     AND (k.class_name = 'Artificer' OR k.char_level >= 2)
                                  THEN FLOOR((k.char_level + 1) / 2)
                                WHEN k.caster_type = 'third' AND k.char_level >= 3
                                  THEN FLOOR((k.char_level + 2) / 3)
                                ELSE 0 END), 0)
                       FROM CharacterClass k
                       WHERE k.char_id = c.char_id))
              OR (ss.caster_type = 'pact'
                  AND ss.caster_level = (SELECT p.char_level
                                         FROM CharacterClass p
                                         WHERE p.char_id = c.char_id
                                           AND p.caster_type = 'pact')))
) AS x
WHERE x.on_class_list OR x.from_subclass
ORDER BY x.spell_level, x.name
"""

# Helper statements
CHARACTERS_SQL = """
SELECT c.char_id, c.char_name, p.player_name
FROM PlayerCharacter c JOIN Player p ON p.p_id = c.p_id
ORDER BY c.char_id
"""

# Small helpers

def fetch(cur, sql, params=()):
    cur.execute(sql, params)
    return cur.fetchall()


def show(rows, cols, headers=None):
    """Print rows (list of dicts) as an aligned text table."""
    if not rows:
        print("  (no rows)")
        return
    headers = headers or cols
    data = [["" if r[c] is None else str(r[c]) for c in cols] for r in rows]
    widths = [max(len(h), *(len(d[i]) for d in data)) for i, h in enumerate(headers)]
    line = "  ".join(h.ljust(w) for h, w in zip(headers, widths))
    print("  " + line)
    print("  " + "  ".join("-" * w for w in widths))
    for d in data:
        print("  " + "  ".join(v.ljust(w) for v, w in zip(d, widths)))


def choose(prompt, options, blank="any"):
    """Ask for one of `options` (case-insensitive); a blank answer returns None."""
    options = [str(o) for o in options]
    print(f"{prompt} [{', '.join(options)}] (blank = {blank})")
    while True:
        ans = input("  > ").strip()
        if not ans:
            return None
        for o in options:
            if o.lower() == ans.lower():
                return o
        print("  Please pick one of the listed values, or press Enter for any.")


def ask_int(prompt, valid):
    while True:
        ans = input(prompt).strip()
        if ans.isdigit() and int(ans) in valid:
            return int(ans)
        print(f"  Enter one of: {', '.join(map(str, sorted(valid)))}")


def pick_character(cur):
    chars = fetch(cur, CHARACTERS_SQL)
    show(chars, ["char_id", "char_name", "player_name"], ["ID", "Character", "Player"])
    return ask_int("Character ID: ", {c["char_id"] for c in chars})


def range_text(r):
    if r["range_type"] == "range":
        return f"{r['max_range']} ft"
    return r["range_type"].capitalize()

# Use cases

def search_spells(cur):
    """Use case 2.1 - Search Spells by Criteria."""
    print("\n-- Search spells (press Enter to skip any filter) --")
    level = choose("Spell level", [r["spell_level"] for r in fetch(cur, "SELECT DISTINCT spell_level FROM Spell ORDER BY 1")])
    school = choose("School", [r["school"] for r in fetch(cur, "SELECT DISTINCT school FROM Spell ORDER BY 1")])
    conc = choose("Requires concentration", ["yes", "no"])
    save = choose("Saving throw", [r["ability_abbr"] for r in fetch(cur, "SELECT ability_abbr FROM AbilityScore")])
    cls = choose("Class", [r["class_name"] for r in fetch(cur, "SELECT class_name FROM Class ORDER BY 1")])

    level = int(level) if level is not None else None
    conc = None if conc is None else (conc == "yes")
    rows = fetch(cur, SEARCH_SQL, (level, level, school, school, conc, conc, save, save, cls, cls))

    for r in rows:
        r["range"] = range_text(r)
        r["conc"] = "Y" if r["concentration"] else "N"
    print(f"\n{len(rows)} spell(s) found")
    show(rows, ["spell_id", "name", "spell_level", "school", "cast_time", "range", "duration", "conc", "saving_throw", "max_avg_damage"],
         ["ID", "Name", "Lvl", "School", "Cast time", "Range", "Duration", "Conc", "Save", "Max avg dmg"])

    if rows:
        ans = input("\nSpell ID for full details (Enter to skip): ").strip()
        if ans.isdigit() and int(ans) in {r["spell_id"] for r in rows}:
            spell_details(cur, int(ans))


def spell_details(cur, spell_id):
    s = fetch(cur, "SELECT name, has_verbal, has_somatic, attack_roll, spell_desc FROM Spell WHERE spell_id = %s", (spell_id,))[0]
    dmg = fetch(cur, "SELECT damage_type, die_count, die_type, half_on_save FROM SpellDamage WHERE spell_id = %s", (spell_id,))
    mat = fetch(cur, "SELECT gp_cost, consumed, spell_desc FROM SpellMaterial WHERE spell_id = %s", (spell_id,))
    comps = [c for c, on in (("V", s["has_verbal"]), ("S", s["has_somatic"])) if on] + (["M"] if mat else [])
    print(f"\n{s['name']}  (components: {', '.join(comps) or 'none'})")
    for d in dmg:
        print(f"  {d['die_count']}d{d['die_type']} {d['damage_type']}" + (" (half on save)" if d["half_on_save"] else ""))
    for m in mat:
        print(f"  Material: {m['spell_desc']}" + (f" ({m['gp_cost']} gp{', consumed' if m['consumed'] else ''})" if m["gp_cost"] else ""))
    print(textwrap.fill(s["spell_desc"] or "", 78, initial_indent="  ", subsequent_indent="  "))


def level_up(conn, cur):
    """Use case 2.2 - Level Up Characters."""
    print("\n-- Level up a character --")
    char_id = pick_character(cur)
    rows = fetch(cur, LEVEL_OPTIONS_SQL, (char_id,))
    for r in rows:
        r["ok"] = "yes" if r["can_level_up"] else "no"
    print(f"\nTotal level: {rows[0]['total_level']}")
    show(rows, ["class_name", "subclass_name", "caster_type", "char_level", "next_level", "ok"],
         ["Class", "Subclass", "Caster", "Level", "Next", "Can level up"])

    eligible = [r["class_name"] for r in rows if r["can_level_up"]]
    if not eligible:
        print("\nThis character cannot level up (level 20 cap).")
        return
    cls = choose("\nClass to level up", eligible, "cancel")
    if cls is None:
        print("Cancelled.")
        return
    cur.execute(LEVEL_UP_SQL, (char_id, cls, char_id))
    if cur.rowcount == 0:
        print("Level up rejected (level cap reached).")
        return
    conn.commit()
    new = fetch(cur, LEVEL_OPTIONS_SQL, (char_id,))
    lvl = next(r["char_level"] for r in new if r["class_name"] == cls)
    print(f"\n{cls} is now level {lvl} (total level {new[0]['total_level']}).")
    if input("Show spells now available to this character? (y/n): ").strip().lower() == "y":
        castable_for(cur, char_id)


def castable_for(cur, char_id):
    rows = fetch(cur, CASTABLE_SQL, (char_id,))
    for r in rows:
        r["class_list"] = "yes" if r["on_class_list"] else ""
        r["subclass"] = "yes" if r["from_subclass"] else ""
    print()
    if not rows:
        print("No castable spells: the character has no spell slots yet, or no matching spells are in the database.")
        return
    show(rows, ["spell_level", "name", "school", "cast_time", "casting_class", "class_list", "subclass"],
         ["Lvl", "Spell", "School", "Cast time", "Casting class", "Class list", "Subclass"])


def castable(cur):
    """Use case 2.3 - Determine Castable Spells."""
    print("\n-- Castable spells --")
    castable_for(cur, pick_character(cur))

# Setup and main loop

def init_database(conn, path):
    """Recreate all tables and data from the project SQL file.

    The file starts with DROP TABLE statements, then the CREATE TABLE and INSERT
    statements. Everything from the "-- Queries" marker on is reference SQL with
    %s placeholders, so it is not executed here.
    """
    with open(path, encoding="utf-8") as f:
        script = f.read().split("-- Queries", 1)[0]
    with conn.cursor() as cur:
        cur.execute(script)
    conn.commit()
    print("Database initialized from", path)


def main():
    ap = argparse.ArgumentParser(description="D&D Spell Database (PostgreSQL)")
    ap.add_argument("--host", default=os.environ.get("PGHOST", "localhost"))
    ap.add_argument("--port", default=os.environ.get("PGPORT", "5432"))
    ap.add_argument("--dbname", default=os.environ.get("PGDATABASE", "dnd"))
    ap.add_argument("--user", default=os.environ.get("PGUSER", getpass.getuser()))
    ap.add_argument("--password", default=os.environ.get("PGPASSWORD"))
    ap.add_argument("-W", "--ask-password", action="store_true", help="prompt for the password")
    ap.add_argument("--init", action="store_true", help="drop and recreate tables from the SQL file")
    ap.add_argument("--sql", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "project-tables.sql"))
    a = ap.parse_args()

    password = getpass.getpass("Password: ") if a.ask_password else a.password
    try:
        conn = psycopg2.connect(host=a.host, port=a.port, dbname=a.dbname, user=a.user, password=password)
    except psycopg2.Error as e:
        sys.exit(f"Could not connect: {e}")

    if a.init:
        init_database(conn, a.sql)

    cur = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
    menu = {"1": ("Search spells (2.1)", lambda: search_spells(cur)),
            "2": ("Level up a character (2.2)", lambda: level_up(conn, cur)),
            "3": ("Castable spells for a character (2.3)", lambda: castable(cur))}
    while True:
        print("\n=== D&D Spell Database ===")
        for k, (label, _) in menu.items():
            print(f"  {k}. {label}")
        print("  q. Quit")
        choice = input("Choose: ").strip().lower()
        if choice in ("q", "quit"):
            break
        if choice not in menu:
            continue
        try:
            menu[choice][1]()
        except (psycopg2.Error, EOFError) as e:
            conn.rollback()
            if isinstance(e, EOFError):
                break
            print("Database error:", str(e).strip())
    conn.close()


if __name__ == "__main__":
    main()
