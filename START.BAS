'============================================================================
'  START.BAS - The Guild Hall
'
'  The start program of the standalone edition of this adventure. It takes
'  the place of the Eamon Deluxe Main Hall:
'    * choose a ready-made hero, or roll your own and buy weapons, armor and
'      spells;
'    * continue a game in progress: the autosave (GAME0.SAV) or a saved game;
'    * keep a roster of your adventurers between adventures.
'
'  The rules are those of the Eamon Deluxe 5.0 Main Hall (FRNTDESK.BAS and
'  MAINHALL.BAS): 3d7 attributes, 200 gold, the same weapons, armor, spells
'  and prices.
'
'  Files
'    PLAYERS.DAT   the roster: 200-byte RECORDs, as in Eamon Deluxe.
'                  Status: 1 = in the guild, 2 = dead, 0 = retired.
'    NEW-MEAT      the adventurer now on the adventure; its Status is the
'                  roster record to write back to.
'    GAMEDIR.DAT   the names of the saved games GAME1.SAV to GAME5.SAV;
'                  GAME0.SAV is the autosave the adventure writes each turn.
'    RESUME.DAT    tells the adventure which saved game to load.
'    RESULT.DAT    left by the adventure: the roster record, and how it ended.
'    SETTINGS.DAT  Eamon Deluxe system settings, made here if missing.
'
'  The constants below are all that differ between the adventures.
'============================================================================
CONST ADVENTURE$ = "The Treachery of Zorag"
CONST AUTHOR$ = "Derek C. Jeter"
CONST MAINPGM$ = "MAINPGM" ' the adventure's main program (INTRO runs it)

TYPE RECORD
  CNAME AS STRING * 40: Status AS INTEGER: A1 AS INTEGER: A2 AS INTEGER
  A3 AS INTEGER: SP1 AS INTEGER: SP2 AS INTEGER: SP3 AS INTEGER
  SP4 AS INTEGER: WA1 AS INTEGER: WA2 AS INTEGER: WA3 AS INTEGER
  WA4 AS INTEGER: WA5 AS INTEGER: ae AS INTEGER: sex AS INTEGER: gold AS LONG
  bank AS LONG: ac AS INTEGER: WN1 AS STRING * 20: WN2 AS STRING * 20
  WN3 AS STRING * 20: WN4 AS STRING * 20: WCOMPLX1 AS INTEGER
  WCOMPLX2 AS INTEGER: WCOMPLX3 AS INTEGER: WCOMPLX4 AS INTEGER
  WTYPE1 AS INTEGER: WTYPE2 AS INTEGER: WTYPE3 AS INTEGER: WTYPE4 AS INTEGER
  WDICE1 AS INTEGER: WDICE2 AS INTEGER: WDICE3 AS INTEGER: WDICE4 AS INTEGER
  WSIDES1 AS INTEGER: WSIDES2 AS INTEGER: WSIDES3 AS INTEGER
  WSIDES4 AS INTEGER
END TYPE
DIM SHARED z AS RECORD

' The adventurer being outfitted: name, sex (0 = male, 1 = female), hardiness,
' agility, charisma, gold, bank, armor class (armor x 2 + shield), armor
' expertise, roster record, weapon skills (axe, bow, club, spear, sword),
' spell skills (blast, heal, speed, power), and up to 4 weapons: name, class
' (1-5, as the skills), complexity, dice and sides.
DIM SHARED hn$, hsex, hd, ag, ch, gold, bank, hac, hae, hrec
DIM SHARED wa(5), sp(4), wn$(4), wt(4), wc(4), wd(4), ws(4)
DIM SHARED blurb$, q$, arm$(4), wcls$(5), spl$(4), spcost(4)
DIM SHARED gm$(5), row

q$ = CHR$(34)
RESTORE Names
FOR i = 0 TO 4: READ arm$(i): NEXT
FOR i = 1 TO 5: READ wcls$(i): NEXT
FOR i = 1 TO 4: READ spl$(i), spcost(i): NEXT
RANDOMIZE TIMER
_TITLE ADVENTURE$
SCREEN 0
CALL MakeSettings
IF FileThere("RESULT.DAT") THEN CALL ShowResult
DO
  IF FileThere("NEW-MEAT") THEN CALL InProgress ELSE CALL GuildHall
LOOP

Names:
DATA "Clothes", "Leather armor", "Chain mail", "Plate mail", "Magic armor"
DATA "Axe", "Bow", "Club/Mace", "Spear", "Sword"
DATA "Blast", 1000, "Heal", 500, "Speed", 4000, "Power", 100

' Marcos Cavielli's weapons: name, price, class, sides (all 1 die)
Weapons:
DATA Axe, 25, 1, 6, Bow, 40, 2, 6, Mace, 20, 3, 4, Spear, 25, 4, 5, Sword, 30, 5, 8

' The ready-made heroes. For each: name, sex (0 = male, 1 = female),
' hardiness, agility, charisma, gold; weapon skills (axe, bow, club, spear,
' sword); spell skills (blast, heal, speed, power); armor class (armor x 2 +
' shield), armor expertise, description; then weapons (name, class,
' complexity, dice, sides), ending with "".
Heroes:
DATA 4
DATA "Aldric Stormborn", 0, 23, 15, 13, 100
DATA 20, 0, 25, 15, 35, 0, 0, 0, 0, 5, 20
DATA "A towering swordsman of the northern clans, very hard to kill."
DATA "broadsword", 5, 15, 2, 6, "spear", 4, 10, 1, 5, ""
DATA "Wren Ashwood", 1, 17, 21, 16, 150
DATA 10, 40, 5, 15, 25, 0, 25, 40, 0, 2, 10
DATA "A ranger of the green marches, quick and deadly with a bow."
DATA "longbow", 2, 15, 1, 8, "short sword", 5, 10, 1, 6, ""
DATA "Brother Halvard", 0, 20, 13, 19, 120
DATA 15, -10, 40, 10, 5, 0, 50, 0, 30, 3, 15
DATA "A battle-priest of the old faith: healer and hammer in one."
DATA "war hammer", 3, 15, 1, 8, ""
DATA "Ysolde the Grey", 1, 16, 16, 18, 250
DATA 5, 10, 20, 25, 10, 45, 40, 25, 50, 0, 0
DATA "A wandering sorceress: frail in a melee, fearsome with spells."
DATA "quarterstaff", 3, 10, 1, 6, ""

'----------------------------------------------------------------------------
'  The hall, when no adventurer is on the adventure
'----------------------------------------------------------------------------
SUB GuildHall
  n = LivingCount
  CALL Banner("The Hall of the Guild of Free Adventurers")
  row = 8
  CALL Say("Firelight dances on the old banners of the Guild Hall. Adventurers trade tall tales over tankards of ale, and a burly Irishman sits behind the front desk with an enormous book.", 3)
  row = row + 1
  CALL Say("Word has come of a new quest: " + ADVENTURE$ + ". Who will answer the call?", 2)
  row = 15
  CALL MenuItem("1", "Choose a ready-made hero")
  CALL MenuItem("2", "Roll a new adventurer")
  IF n > 0 THEN
    t$ = "Call on one of your adventurers (" + LTRIM$(STR$(n)) + " in the guild)"
    CALL MenuItem("3", t$)
    v$ = "1234"
  ELSE
    v$ = "124"
  END IF
  CALL MenuItem("4", "How to play")
  CALL Footer("Press the number of your choice")
  SELECT CASE Choice$(v$)
    CASE "1": CALL ChooseHero
    CASE "2": CALL RollHero
    CASE "3": CALL Roster
    CASE "4": CALL HowToPlay
  END SELECT
END SUB

'----------------------------------------------------------------------------
'  An adventurer is on the adventure: continue, restore, restart or abandon
'----------------------------------------------------------------------------
SUB InProgress
  OPEN "NEW-MEAT" FOR RANDOM AS #1 LEN = 200: GET #1, 1, z: CLOSE #1
  CALL FromRecord
  hrec = z.Status
  nsaved = SavedGames
  auto = FileThere("GAME0.SAV")
  CALL Banner("An adventure in progress")
  row = 8
  CALL Say(hn$ + " is in the middle of " + ADVENTURE$ + ".", 15)
  row = row + 1
  v$ = "34" + CHR$(27)
  IF auto THEN CALL MenuItem("1", "Continue where you left off"): v$ = v$ + "1"
  IF nsaved > 0 THEN
    t$ = "Restore a saved game (" + LTRIM$(STR$(nsaved)) + " saved)"
    CALL MenuItem("2", t$): v$ = v$ + "2"
  END IF
  CALL MenuItem("3", "Start the adventure over")
  CALL MenuItem("4", "Abandon the adventure: " + hn$ + " returns to the hall")
  CALL Footer("Press the number of your choice")
  SELECT CASE Choice$(v$)
    CASE "1"
      CALL Resume("GAME0.SAV")
    CASE "2"
      CALL Banner("Restore a saved game")
      row = 8
      FOR i = 1 TO nsaved
        CALL MenuItem(LTRIM$(STR$(i)), gm$(i))
      NEXT
      CALL Footer("Press the number of a saved game, or Esc to go back")
      k$ = Choice$(LEFT$("12345", nsaved) + CHR$(27))
      IF k$ <> CHR$(27) THEN CALL Resume("GAME" + k$ + ".SAV")
    CASE "3"
      IF Confirm("Start over? Your saved games for this adventure will be lost.") THEN
        CALL ClearGames
        RUN "INTRO"
      END IF
    CASE "4"
      t$ = "Abandon the adventure? " + hn$ + " goes back to the hall as before it began, and the saved games are lost."
      IF Confirm(t$) THEN
        CALL ClearGames
        KILL "NEW-MEAT"
      END IF
  END SELECT
END SUB

' Runs the adventure, loading saved game f$ (the adventure reads RESUME.DAT)
SUB Resume (f$)
  OPEN "RESUME.DAT" FOR OUTPUT AS #1: PRINT #1, f$: CLOSE #1
  CALL Banner("")
  CALL Center(12, "The adventure continues...", 2)
  RUN MAINPGM$
END SUB

'----------------------------------------------------------------------------
'  Back from the adventure
'----------------------------------------------------------------------------
SUB ShowResult
  OPEN "RESULT.DAT" FOR INPUT AS #1: INPUT #1, r, died: CLOSE #1
  KILL "RESULT.DAT"
  IF r < 1 OR r > RosterSize THEN EXIT SUB
  CALL LoadRecord(r)
  IF died = 1 THEN
    CALL Banner("The Wall of the Fallen")
    row = 8
    CALL Center(row, "+--------------------+", 7): row = row + 1
    CALL Center(row, "|      HERE LIES     |", 7): row = row + 1
    CALL Center(row, "|" + SPACE$(20) + "|", 7): row = row + 1
    t$ = LEFT$(hn$, 20)
    t$ = SPACE$((20 - LEN(t$)) \ 2) + t$
    CALL Center(row, "|" + LEFT$(t$ + SPACE$(20), 20) + "|", 15): row = row + 1
    CALL Center(row, "|" + SPACE$(20) + "|", 7): row = row + 1
    CALL Center(row, "|   Fell in battle   |", 7): row = row + 1
    CALL Center(row, "+--------------------+", 7): row = row + 2
    CALL Say("The Guild mourns. " + hn$ + "'s name is carved on the Wall of the Fallen, among the many who went before.", 3)
  ELSE
    CALL Banner("Return to the Guild Hall")
    row = 8
    IF died = -1 THEN
      CALL Say(hn$ + " left the adventure and is back in the Guild Hall, just as before setting out.", 3)
    ELSE
      CALL Say(hn$ + " is back from " + ADVENTURE$ + "! The hall falls quiet to hear the tale.", 3)
    END IF
    row = row + 1
    CALL Sheet
  END IF
  CALL PressKey
END SUB

'----------------------------------------------------------------------------
'  Choosing an adventurer
'----------------------------------------------------------------------------
SUB ChooseHero
  RESTORE Heroes: READ n
  DO
    CALL Banner("Ready-made heroes")
    row = 8
    RESTORE Heroes: READ n
    FOR i = 1 TO n
      CALL ReadHero
      t$ = hn$ + "  (HD" + STR$(hd) + "  AG" + STR$(ag) + "  CH" + STR$(ch) + ")"
      CALL MenuItem(LTRIM$(STR$(i)), t$)
      LOCATE row, 12: COLOR 7: PRINT LEFT$(blurb$, 66);
      row = row + 2
    NEXT
    CALL Footer("Press the number of a hero, or Esc to go back")
    k$ = Choice$(LEFT$("123456789", n) + CHR$(27))
    IF k$ = CHR$(27) THEN EXIT SUB
    RESTORE Heroes: READ n
    FOR i = 1 TO VAL(k$): CALL ReadHero: NEXT
    CALL Banner(hn$)
    row = 8
    CALL Say(blurb$, 2)
    row = row + 1
    CALL Sheet
    IF Confirm("Take " + hn$ + " on this adventure?") THEN
      hrec = NewRecord
      CALL SaveRecord
      CALL Prepare
      EXIT SUB
    END IF
  LOOP
END SUB

' Reads the next ready-made hero from the DATA
SUB ReadHero
  READ hn$, hsex, hd, ag, ch, gold
  FOR j = 1 TO 5: READ wa(j): NEXT
  FOR j = 1 TO 4: READ sp(j): NEXT
  READ hac, hae, blurb$
  bank = 0
  FOR j = 1 TO 4: wn$(j) = "": NEXT
  j = 0
  DO
    READ w$
    IF w$ = "" THEN EXIT DO
    j = j + 1
    wn$(j) = w$
    READ wt(j), wc(j), wd(j), ws(j)
  LOOP
END SUB

SUB RollHero
  CALL Banner("The front desk")
  row = 8
  CALL Say("The Irishman looks you over and opens his enormous book. " + q$ + "Welcome to the Guild, stranger. What be yer name?" + q$, 3)
  row = row + 1
  DO
    LOCATE row, 3: COLOR 15: LINE INPUT "Your name (Enter alone to go back): "; n$
    t$ = ""
    FOR i = 1 TO LEN(n$)
      c$ = MID$(n$, i, 1)
      IF c$ <> "," AND c$ <> ":" AND c$ <> q$ THEN t$ = t$ + c$
    NEXT
    n$ = LEFT$(LTRIM$(RTRIM$(t$)), 40)
    IF n$ = "" THEN EXIT SUB
    taken = 0
    FOR r = 1 TO RosterSize
      CALL LoadRecord(r)
      IF z.Status = 1 AND UCASE$(hn$) = UCASE$(n$) THEN taken = -1
    NEXT
    IF NOT taken THEN EXIT DO
    row = row + 1
    CALL Say(q$ + "Ye can't be impersonating anybody! There's already a " + n$ + " in the guild." + q$, 12)
    row = row + 1
  LOOP
  hn$ = n$
  row = row + 2
  CALL Say(q$ + "And be ye male or female?" + q$ + "  (M or F)", 3)
  hsex = ABS(Choice$("MF") = "F")

  ' attributes: three throws of a seven-sided die, rerolled until they make a
  ' fit adventurer (as the EDX front desk does)
  DO
    CALL Banner("The front desk")
    row = 8
    CALL Say("An elf behind the desk casts the bones to read your fate...", 3)
    FOR spin = 1 TO 14
      CALL RollAttributes
      CALL ShowAttributes(12, 8)
      _LIMIT 20
    NEXT
    DO
      CALL RollAttributes
    LOOP WHILE hd < 15 OR ag < 12 OR hd + ag + ch < 42
    CALL ShowAttributes(12, 15)
    row = 17
    CALL Say("Hardiness is how much damage you can take, and ten times it is how much you can carry. Agility helps you hit and dodge. Charisma sways the people and creatures you meet.", 7)
    CALL Footer("[K] Keep these    [R] Roll again")
  LOOP UNTIL Choice$("KR") = "K"

  ' a new adventurer: the EDX starting skills and 200 gold
  wa(1) = 5: wa(2) = -10: wa(3) = 20: wa(4) = 10: wa(5) = 0
  FOR i = 1 TO 4: sp(i) = 0: wn$(i) = "": NEXT
  gold = 200: bank = 0: hac = 0: hae = 0
  hrec = NewRecord
  CALL SaveRecord
  CALL Banner("Welcome, " + hn$)
  row = 8
  CALL Say(q$ + "Here's 200 gold pieces to start ye off," + q$ + " says the Irishman. " + q$ + "Ye'll want a weapon and some armor before ye go anywhere. Marcos Cavielli down the hall will sell ye both, and Hokas Tokas at the bar teaches spells, for a price." + q$, 3)
  CALL PressKey
  CALL Prepare
END SUB

SUB RollAttributes
  hd = Roll3: ag = Roll3: ch = Roll3
END SUB

FUNCTION Roll3
  Roll3 = INT(RND * 7) + INT(RND * 7) + INT(RND * 7) + 3
END FUNCTION

SUB ShowAttributes (r, fg)
  LOCATE r, 22: COLOR 7: PRINT "Hardiness  ";: COLOR fg: PRINT RIGHT$("  " + LTRIM$(STR$(hd)), 2);
  LOCATE r, 38: COLOR 7: PRINT "Agility  ";: COLOR fg: PRINT RIGHT$("  " + LTRIM$(STR$(ag)), 2);
  LOCATE r, 52: COLOR 7: PRINT "Charisma  ";: COLOR fg: PRINT RIGHT$("  " + LTRIM$(STR$(ch)), 2);
END SUB

' The adventurers in the guild (status 1)
SUB Roster
  DIM recs(15)
  DO
    CALL Banner("Your adventurers")
    row = 8: n = 0
    FOR r = 1 TO RosterSize
      CALL LoadRecord(r)
      IF z.Status = 1 AND n < 15 THEN
        n = n + 1: recs(n) = r
        t$ = LEFT$(hn$ + SPACE$(30), 30) + "HD" + STR$(hd) + "  AG" + STR$(ag) + "  CH" + STR$(ch) + "   " + LTRIM$(STR$(gold)) + " gold"
        CALL MenuItem(CHR$(64 + n), t$)
      END IF
    NEXT
    IF n = 0 THEN EXIT SUB
    CALL Footer("Press the letter of an adventurer, or Esc to go back")
    k$ = Choice$(LEFT$("ABCDEFGHIJKLMNO", n) + CHR$(27))
    IF k$ = CHR$(27) THEN EXIT SUB
    hrec = recs(ASC(k$) - 64)
    CALL LoadRecord(hrec)
    CALL Prepare
    IF FileThere("NEW-MEAT") THEN EXIT SUB
  LOOP
END SUB

'----------------------------------------------------------------------------
'  Getting ready: shops, then off on the adventure
'----------------------------------------------------------------------------
SUB Prepare
  DO
    CALL Banner("Preparing for the quest")
    row = 8
    CALL Sheet
    row = row + 1
    CALL MenuItem("1", "Set out for " + ADVENTURE$)
    CALL MenuItem("2", "Visit Marcos Cavielli's weapons and armor shop")
    CALL MenuItem("3", "Learn spells from Hokas Tokas, the wizard")
    CALL MenuItem("4", "Retire " + hn$ + " from adventuring")
    CALL Footer("Press the number of your choice, or Esc to go back to the hall")
    SELECT CASE Choice$("1234" + CHR$(27))
      CASE "1"
        ok = -1
        IF WeaponCount = 0 THEN ok = Confirm(hn$ + " has no weapon! Set out anyway?")
        IF ok THEN CALL SetOut
      CASE "2": CALL Shop
      CASE "3": CALL Wizard
      CASE "4"
        IF Confirm("Retire " + hn$ + "? They leave the guild for good.") THEN
          CALL SaveRecord
          z.Status = 0
          OPEN "PLAYERS.DAT" FOR RANDOM AS #1 LEN = 200: PUT #1, hrec, z: CLOSE #1
          EXIT SUB
        END IF
      CASE CHR$(27): EXIT SUB
    END SELECT
  LOOP
END SUB

' Off to the adventure: the character goes in NEW-MEAT, any old saved games go
SUB SetOut
  CALL SaveRecord
  z.Status = hrec
  OPEN "NEW-MEAT" FOR RANDOM AS #1 LEN = 200: PUT #1, 1, z: CLOSE #1
  CALL ClearGames
  CALL Banner("")
  CALL Center(12, hn$ + " sets out for " + ADVENTURE$ + "...", 2)
  RUN "INTRO"
END SUB

' Marcos Cavielli's weapons and armor shop (prices from the EDX Main Hall)
SUB Shop
  DO
    CALL Banner("Marcos Cavielli's Weapons & Armor Shoppe")
    row = 8
    CALL Say(q$ + "Well, as I live and breathe, if it isn't my old pal, " + hn$ + "! What do you need?" + q$, 3)
    row = row + 1
    CALL Sheet
    row = row + 1
    CALL MenuItem("1", "Buy a weapon")
    CALL MenuItem("2", "Sell a weapon")
    CALL MenuItem("3", "Buy armor")
    CALL MenuItem("4", "Buy a shield (50 gold)")
    CALL Footer("Press the number of your choice, or Esc to leave the shop")
    SELECT CASE Choice$("1234" + CHR$(27))
      CASE "1": CALL BuyWeapon
      CASE "2": CALL SellWeapon
      CASE "3": CALL BuyArmor
      CASE "4"
        IF hac MOD 2 = 1 THEN
          CALL Notice(q$ + "You already have a shield, " + hn$ + "!" + q$)
        ELSEIF gold < 50 THEN
          CALL Notice(q$ + "I see you can't afford it. See me again when you can." + q$)
        ELSE
          gold = gold - 50: hac = hac + 1: CALL SaveRecord
          CALL Notice("Marcos takes your gold and gives you a shield.")
        END IF
      CASE CHR$(27): EXIT SUB
    END SELECT
  LOOP
END SUB

SUB BuyWeapon
  IF WeaponCount = 4 THEN
    CALL Notice(q$ + "You know the law: no more than four weapons per person! Sell me one first." + q$)
    EXIT SUB
  END IF
  CALL Banner("Marcos Cavielli's Weapons & Armor Shoppe")
  row = 8
  CALL Say(q$ + "Good! I gotta the best. What kind do you want?" + q$, 3)
  row = row + 1
  RESTORE Weapons
  FOR i = 1 TO 5
    READ w$, p, tp, si
    t$ = LEFT$(w$ + SPACE$(8), 8) + "1D" + LTRIM$(STR$(si)) + "   " + RIGHT$("   " + LTRIM$(STR$(p)), 3) + " gold    your skill: " + Pct$(wa(tp))
    CALL MenuItem(LTRIM$(STR$(i)), t$)
  NEXT
  CALL Footer("You have" + STR$(gold) + " gold.  Press 1-5, or Esc to go back")
  k$ = Choice$("12345" + CHR$(27))
  IF k$ = CHR$(27) THEN EXIT SUB
  RESTORE Weapons
  FOR i = 1 TO VAL(k$): READ w$, p, tp, si: NEXT
  IF gold < p THEN
    CALL Notice(q$ + "I can let you have it for" + STR$(p) + " gold pieces... but I see you can't afford that much." + q$)
    EXIT SUB
  END IF
  w$ = LCASE$(w$)
  DO ' two weapons with one name get a "#", as in EDX
    same = 0
    FOR i = 1 TO 4
      IF LCASE$(wn$(i)) = w$ THEN same = -1
    NEXT
    IF same THEN w$ = w$ + "#"
  LOOP WHILE same
  i = WeaponCount + 1
  wn$(i) = w$: wt(i) = tp: wc(i) = 10: wd(i) = 1: ws(i) = si
  gold = gold - p: CALL SaveRecord
  CALL Notice("Marcos hands you your new " + w$ + " and takes the price from you.")
END SUB

SUB SellWeapon
  n = WeaponCount
  IF n = 0 THEN CALL Notice(q$ + "You don't have any weapons to sell, " + hn$ + "." + q$): EXIT SUB
  CALL Banner("Marcos Cavielli's Weapons & Armor Shoppe")
  row = 8
  CALL Say(q$ + "Which weapon do you wanna sell?" + q$, 3)
  row = row + 1
  FOR i = 1 TO n
    t$ = LEFT$(wn$(i) + SPACE$(22), 22) + LTRIM$(STR$(wd(i))) + "D" + LTRIM$(STR$(ws(i))) + "   worth" + STR$(WeaponValue(i)) + " gold"
    CALL MenuItem(LTRIM$(STR$(i)), t$)
  NEXT
  CALL Footer("Press the number of a weapon, or Esc to go back")
  k$ = Choice$(LEFT$("1234", n) + CHR$(27))
  IF k$ = CHR$(27) THEN EXIT SUB
  i = VAL(k$): p = WeaponValue(i)
  IF Confirm("Sell your " + wn$(i) + " for" + STR$(p) + " gold?") THEN
    gold = gold + p
    FOR j = i TO 3
      wn$(j) = wn$(j + 1): wt(j) = wt(j + 1): wc(j) = wc(j + 1): wd(j) = wd(j + 1): ws(j) = ws(j + 1)
    NEXT
    wn$(4) = ""
    CALL SaveRecord
    CALL Notice("Marcos gives you your money and takes your weapon.")
  END IF
END SUB

FUNCTION WeaponValue (i)
  p = 15
  IF wc(i) > 10 THEN p = p + 25
  IF wd(i) * ws(i) > 15 THEN p = p + 50
  IF wd(i) * ws(i) > 25 THEN p = p + 200
  WeaponValue = p
END FUNCTION

SUB BuyArmor
  a = hac \ 2: sh = hac MOD 2
  tradein = a * 30 + 10
  IF tradein > 100 THEN tradein = 450
  IF tradein = 40 THEN tradein = 25
  IF tradein = 10 THEN tradein = 0
  tradein = tradein \ 2
  CALL Banner("Marcos Cavielli's Weapons & Armor Shoppe")
  row = 8
  t$ = "Marcos shows you suits of leather, chain and plate armor. " + q$ + "I can fit you in any of these pretty cheaply." + q$
  IF tradein > 0 THEN t$ = t$ + " " + q$ + "And I'll give you" + STR$(tradein) + " gold for your old " + LCASE$(arm$(a)) + "." + q$
  CALL Say(t$, 3)
  row = row + 1
  CALL MenuItem("1", "Leather armor   100 gold   absorbs 1 hit point,  -10% to hit")
  CALL MenuItem("2", "Chain mail      250 gold   absorbs 3 hit points, -20% to hit")
  CALL MenuItem("3", "Plate mail      500 gold   absorbs 5 hit points, -60% to hit")
  CALL Footer("You have" + STR$(gold) + " gold.  Press 1-3, or Esc to go back")
  k$ = Choice$("123" + CHR$(27))
  IF k$ = CHR$(27) THEN EXIT SUB
  na = VAL(k$)
  p = 100: IF na > 1 THEN p = 250
  IF na = 3 THEN p = 500
  IF gold + tradein < p THEN CALL Notice(q$ + "I don't give credit!" + q$): EXIT SUB
  gold = gold + tradein - p
  hac = na * 2 + sh
  CALL SaveRecord
  CALL Notice("Marcos takes your gold and helps you into your new " + LCASE$(arm$(na)) + ".")
END SUB

' Hokas Tokas teaches the four spells (prices from the EDX Main Hall)
SUB Wizard
  DO
    CALL Banner("Hokas Tokas, the wizard")
    row = 8
    CALL Say("The old wizard looks up from his Double Dragon Blomb. " + q$ + "Spells, is it? Magic doesn't come cheap, youngster." + q$, 3)
    row = row + 1
    FOR i = 1 TO 4
      t$ = LEFT$(spl$(i) + SPACE$(8), 8) + RIGHT$("    " + LTRIM$(STR$(spcost(i))), 4) + " gold   "
      IF sp(i) > 0 THEN t$ = t$ + "(known: " + Pct$(sp(i)) + ")"
      CALL MenuItem(LEFT$(spl$(i), 1), t$)
    NEXT
    row = row + 1
    CALL Say("Blast hurts your enemies, Heal mends your wounds, Speed doubles your agility for a while, and Power... does something different everywhere.", 7)
    CALL Footer("You have" + STR$(gold) + " gold.  Press B, H, S or P, or Esc to go back")
    k$ = Choice$("BHSP" + CHR$(27))
    IF k$ = CHR$(27) THEN EXIT SUB
    i = INSTR("BHSP", k$)
    IF sp(i) > 0 THEN
      CALL Notice(q$ + "Haven't you forgotten something? I already taught you that spell!" + q$)
    ELSEIF gold < spcost(i) THEN
      CALL Notice("When Hokas sees you can't pay him, he stalks back to the bar, muttering about youngsters who should be turned into frogs.")
    ELSE
      gold = gold - spcost(i): sp(i) = INT(RND * 50) + 26
      CALL SaveRecord
      CALL Notice("Hokas teaches you " + spl$(i) + " (" + LTRIM$(STR$(sp(i))) + "%), takes his fee, and returns to his stool at the bar.")
    END IF
  LOOP
END SUB

SUB HowToPlay
  CALL Banner("How to play")
  row = 8
  CALL Say("You play by typing commands, such as GO NORTH (or just N), GET LAMP, EXAMINE DOOR, READY SWORD or ATTACK ORC, then Enter.", 7)
  row = row + 1
  CALL Say("Moving: N, S, E, W, U, D, NE, NW, SE, SW.  Looking: LOOK, EXAMINE.  Things: GET, DROP, OPEN, CLOSE, READ, WEAR, REMOVE, USE, EAT, DRINK, PUT, GIVE, FREE.", 7)
  row = row + 1
  CALL Say("Fighting: READY a weapon, ATTACK, FLEE.  Spells: BLAST, HEAL, SPEED, POWER.  Talking: SAY, REQUEST, SMILE.  About you: INVENTORY, STATUS.  Stuck? HINTS.", 7)
  row = row + 1
  CALL Say("SAVE and RESTORE keep up to five saved games. The game also saves itself every turn, so if you close the page you can continue where you left off. QUIT leaves your adventurer in the adventure; QUIT HALL brings them back to the hall.", 7)
  CALL PressKey
END SUB

'----------------------------------------------------------------------------
'  The character sheet, from row
'----------------------------------------------------------------------------
SUB Sheet
  LOCATE row, 3: COLOR 15: PRINT hn$;
  COLOR 7: IF hsex = 1 THEN PRINT " (female)";  ELSE PRINT " (male)";
  t$ = LTRIM$(STR$(gold)) + " gold"
  LOCATE row, 79 - LEN(t$): COLOR 14: PRINT t$;
  row = row + 1
  CALL ShowAttributes(row, 10)
  row = row + 1
  a = hac \ 2: IF a > 4 THEN a = 4
  t$ = arm$(a): IF hac MOD 2 = 1 THEN t$ = t$ + " and shield"
  LOCATE row, 3: COLOR 7: PRINT "Armor: ";: COLOR 11: PRINT t$;
  LOCATE row, 50: COLOR 7: PRINT "Armor expertise: ";: COLOR 11: PRINT Pct$(hae);
  row = row + 1
  LOCATE row, 3: COLOR 7: PRINT "Skill:";
  FOR i = 1 TO 5
    COLOR 7: PRINT "  "; wcls$(i); " ";: COLOR 11: PRINT Pct$(wa(i));
  NEXT
  row = row + 1
  LOCATE row, 3: COLOR 7: PRINT "Spells:";
  FOR i = 1 TO 4
    COLOR 7: PRINT "  "; spl$(i); " ";: COLOR 11
    IF sp(i) > 0 THEN PRINT Pct$(sp(i));  ELSE PRINT "--";
  NEXT
  row = row + 1
  LOCATE row, 3: COLOR 7: PRINT "Weapons:";
  IF WeaponCount = 0 THEN COLOR 12: PRINT " none";
  FOR i = 1 TO WeaponCount
    t$ = LTRIM$(STR$(wd(i))) + "D" + LTRIM$(STR$(ws(i)))
    IF POS(0) + LEN(wn$(i)) + LEN(t$) + 4 > 78 THEN row = row + 1: LOCATE row, 11
    COLOR 11: PRINT "  "; wn$(i);: COLOR 7: PRINT " ("; t$; ")";
  NEXT
  row = row + 1
END SUB

FUNCTION Pct$ (n)
  Pct$ = LTRIM$(STR$(n)) + "%"
END FUNCTION

FUNCTION WeaponCount
  n = 0
  FOR i = 1 TO 4
    IF wn$(i) <> "" THEN n = i
  NEXT
  WeaponCount = n
END FUNCTION

'----------------------------------------------------------------------------
'  The roster file and the character record
'----------------------------------------------------------------------------
FUNCTION RosterSize
  OPEN "PLAYERS.DAT" FOR BINARY AS #1: n = LOF(1): CLOSE #1
  ' (a RECORD is 192 bytes: the last one in the file isn't padded to 200)
  RosterSize = (n + 199) \ 200
END FUNCTION

FUNCTION LivingCount
  n = 0
  FOR r = 1 TO RosterSize
    OPEN "PLAYERS.DAT" FOR RANDOM AS #1 LEN = 200: GET #1, r, z: CLOSE #1
    IF z.Status = 1 THEN n = n + 1
  NEXT
  LivingCount = n
END FUNCTION

' A record for a new adventurer: one left by a retired or dead one, or a new one
FUNCTION NewRecord
  n = RosterSize
  FOR r = 1 TO n
    OPEN "PLAYERS.DAT" FOR RANDOM AS #1 LEN = 200: GET #1, r, z: CLOSE #1
    IF z.Status <> 1 THEN NewRecord = r: EXIT FUNCTION
  NEXT
  NewRecord = n + 1
END FUNCTION

SUB LoadRecord (r)
  OPEN "PLAYERS.DAT" FOR RANDOM AS #1 LEN = 200: GET #1, r, z: CLOSE #1
  CALL FromRecord
END SUB

' Writes the adventurer to their roster record (hrec), as one in the guild
SUB SaveRecord
  z.CNAME = hn$: z.Status = 1: z.sex = hsex
  z.A1 = hd: z.A2 = ag: z.A3 = ch
  z.SP1 = sp(1): z.SP2 = sp(2): z.SP3 = sp(3): z.SP4 = sp(4)
  z.WA1 = wa(1): z.WA2 = wa(2): z.WA3 = wa(3): z.WA4 = wa(4): z.WA5 = wa(5)
  z.ae = hae: z.gold = gold: z.bank = bank: z.ac = hac
  FOR i = 1 TO 4
    w$ = wn$(i): IF w$ = "" THEN w$ = "NONE"
    SELECT CASE i
      CASE 1: z.WN1 = w$: z.WTYPE1 = wt(i): z.WCOMPLX1 = wc(i): z.WDICE1 = wd(i): z.WSIDES1 = ws(i)
      CASE 2: z.WN2 = w$: z.WTYPE2 = wt(i): z.WCOMPLX2 = wc(i): z.WDICE2 = wd(i): z.WSIDES2 = ws(i)
      CASE 3: z.WN3 = w$: z.WTYPE3 = wt(i): z.WCOMPLX3 = wc(i): z.WDICE3 = wd(i): z.WSIDES3 = ws(i)
      CASE 4: z.WN4 = w$: z.WTYPE4 = wt(i): z.WCOMPLX4 = wc(i): z.WDICE4 = wd(i): z.WSIDES4 = ws(i)
    END SELECT
  NEXT
  OPEN "PLAYERS.DAT" FOR RANDOM AS #1 LEN = 200: PUT #1, hrec, z: CLOSE #1
END SUB

' The adventurer from the record in z
SUB FromRecord
  hn$ = RTRIM$(z.CNAME): hsex = z.sex
  hd = z.A1: ag = z.A2: ch = z.A3
  sp(1) = z.SP1: sp(2) = z.SP2: sp(3) = z.SP3: sp(4) = z.SP4
  wa(1) = z.WA1: wa(2) = z.WA2: wa(3) = z.WA3: wa(4) = z.WA4: wa(5) = z.WA5
  hae = z.ae: gold = z.gold: bank = z.bank: hac = z.ac
  wn$(1) = z.WN1: wt(1) = z.WTYPE1: wc(1) = z.WCOMPLX1: wd(1) = z.WDICE1: ws(1) = z.WSIDES1
  wn$(2) = z.WN2: wt(2) = z.WTYPE2: wc(2) = z.WCOMPLX2: wd(2) = z.WDICE2: ws(2) = z.WSIDES2
  wn$(3) = z.WN3: wt(3) = z.WTYPE3: wc(3) = z.WCOMPLX3: wd(3) = z.WDICE3: ws(3) = z.WSIDES3
  wn$(4) = z.WN4: wt(4) = z.WTYPE4: wc(4) = z.WCOMPLX4: wd(4) = z.WDICE4: ws(4) = z.WSIDES4
  ' the weapons in use come first; "NONE" (or an empty name) is no weapon
  n = 0
  FOR i = 1 TO 4
    w$ = RTRIM$(wn$(i))
    IF UCASE$(w$) <> "NONE" AND w$ <> "" AND ASC(w$ + " ") <> 0 THEN
      n = n + 1
      wn$(n) = w$: wt(n) = wt(i): wc(n) = wc(i): wd(n) = wd(i): ws(n) = ws(i)
    END IF
  NEXT
  FOR i = n + 1 TO 4: wn$(i) = "": NEXT
END SUB

'----------------------------------------------------------------------------
'  Saved games and settings
'----------------------------------------------------------------------------
' How many saved games there are (their names go in gm$())
FUNCTION SavedGames
  n = 0
  IF FileThere("GAMEDIR.DAT") THEN
    OPEN "GAMEDIR.DAT" FOR INPUT AS #1: INPUT #1, n
    FOR i = 1 TO 5: LINE INPUT #1, gm$(i): NEXT
    CLOSE #1
  END IF
  IF n < 0 OR n > 5 THEN n = 0
  SavedGames = n
END FUNCTION

' No saved games: as the adventure's own ending leaves them
SUB ClearGames
  OPEN "GAMEDIR.DAT" FOR OUTPUT AS #1: PRINT #1, -1
  FOR i = 1 TO 5: PRINT #1, "(none)": NEXT
  CLOSE #1
  FOR i = 0 TO 5
    f$ = "GAME" + LTRIM$(STR$(i)) + ".SAV"
    IF FileThere(f$) THEN KILL f$
  NEXT
END SUB

' The Eamon Deluxe system settings the adventure reads: delay, the three
' "press a key" spinner steps, and ten switches (3 is the text color)
SUB MakeSettings
  IF FileThere("SETTINGS.DAT") THEN EXIT SUB
  OPEN "SETTINGS.DAT" FOR OUTPUT AS #1
  PRINT #1, 3056; 184; 368; 552
  PRINT #1, 7: PRINT #1, 1: PRINT #1, 7
  FOR i = 4 TO 10: PRINT #1, 0: NEXT
  CLOSE #1
END SUB

' Whether file f$ exists and isn't empty. (OPEN ... FOR BINARY makes an empty
' file when there's none, so that one is removed again. QBJS's _FILEEXISTS
' would ask the web server for a missing file.)
FUNCTION FileThere (f$)
  OPEN f$ FOR BINARY AS #9: n = LOF(9): CLOSE #9
  IF n = 0 THEN
    KILL f$
    FileThere = 0
  ELSE
    FileThere = -1
  END IF
END FUNCTION

'----------------------------------------------------------------------------
'  Screen
'----------------------------------------------------------------------------
' Clears the screen and draws the adventure's title, and t$ under it
SUB Banner (t$)
  COLOR 7, 0: CLS
  COLOR 6
  LOCATE 1, 1: PRINT CHR$(201); STRING$(78, 205); CHR$(187);
  LOCATE 2, 1: PRINT CHR$(186); SPACE$(78); CHR$(186);
  LOCATE 3, 1: PRINT CHR$(186); SPACE$(78); CHR$(186);
  LOCATE 4, 1: PRINT CHR$(200); STRING$(78, 205); CHR$(188);
  CALL Center(2, UCASE$(ADVENTURE$), 14)
  CALL Center(3, "by " + AUTHOR$, 3)
  IF t$ <> "" THEN
    CALL Center(6, CHR$(15) + "  " + t$ + "  " + CHR$(15), 11)
  END IF
END SUB

SUB Center (r, t$, fg)
  LOCATE r, (80 - LEN(t$)) \ 2 + 1: COLOR fg: PRINT t$;
END SUB

' Word-wraps t$ from column 3 to 77, starting at row (row moves past it)
SUB Say (t$, fg)
  COLOR fg
  w$ = t$
  DO
    IF LEN(w$) <= 75 THEN
      LOCATE row, 3: PRINT w$;
      row = row + 1
      EXIT DO
    END IF
    cp = 76
    DO WHILE cp > 1 AND MID$(w$, cp, 1) <> " "
      cp = cp - 1
    LOOP
    IF cp = 1 THEN cp = 76
    LOCATE row, 3: PRINT RTRIM$(LEFT$(w$, cp - 1));
    row = row + 1
    w$ = LTRIM$(MID$(w$, cp))
  LOOP
END SUB

SUB MenuItem (k$, t$)
  LOCATE row, 8: COLOR 6: PRINT "[";: COLOR 14: PRINT k$;: COLOR 6: PRINT "] ";
  COLOR 15: PRINT LEFT$(t$, 66);
  row = row + 1
END SUB

SUB Footer (t$)
  LOCATE 23, 1: COLOR 6: PRINT STRING$(80, 196);
  LOCATE 24, 1: PRINT SPACE$(79);
  CALL Center(24, t$, 8)
END SUB

' Shows message t$ near the bottom and waits for a key
SUB Notice (t$)
  ' (it takes the place of the menu, rows 17 to 22)
  COLOR 7
  FOR r = 17 TO 22: LOCATE r, 1: PRINT SPACE$(80);: NEXT
  row = 18
  CALL Say(t$, 10)
  CALL Footer("Press any key")
  k$ = GetKey$
END SUB

SUB PressKey
  CALL Footer("Press any key to continue")
  k$ = GetKey$
END SUB

' Asks a yes or no question at the bottom of the screen
FUNCTION Confirm (t$)
  LOCATE 20, 1: COLOR 7: PRINT SPACE$(80);: LOCATE 21, 1: PRINT SPACE$(80);: LOCATE 22, 1: PRINT SPACE$(80);
  row = 20
  CALL Say(t$, 15)
  CALL Footer("[Y] Yes    [N] No")
  Confirm = (Choice$("YN" + CHR$(27)) = "Y")
END FUNCTION

' Waits for one of the keys in v$ (letters in upper case) and returns it
FUNCTION Choice$ (v$)
  DO
    k$ = GetKey$
  LOOP UNTIL LEN(k$) = 1 AND INSTR(v$, k$) > 0
  Choice$ = k$
END FUNCTION

FUNCTION GetKey$
  DO
    k$ = INKEY$
    _LIMIT 60
  LOOP UNTIL k$ <> ""
  GetKey$ = UCASE$(k$)
END FUNCTION
