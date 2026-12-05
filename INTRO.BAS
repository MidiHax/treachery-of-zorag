'ษอออออออออออ THE MARVELOUS WORLD OF EAMON DELUXE v5.0 อออออออออออป
'บ                  by Frank Black Productions                    บ
'บ                                                                บ
'บ      Originally based upon the classic Eamon                   บ
'บ              computerized fantasy role-playing system          บ
'บ                                                                บ
'บ                BASE ADVENTURE INTRO PROGRAM 5.0                บ
'บ                                                                บ
'บ The Treachery of Zorag                   Revision: 29 FEB 2012 บ
'บ   by Derek C. Jeter                        Update: 05 MAR 2012 บ
'บ                                                                บ
'ศออออออออออ ALL NON-COMMERCIAL DISTRIBUTION ENCOURAGED ออออออออออผ

' Standalone edition: plays on its own, without the Eamon Deluxe system. START.BAS
' takes the place of the Main Hall. Changes from the EDX release are marked
' "Standalone".

DECLARE SUB EDXMenuM (c, c1, be, en, tc1, tc2)
DIM SHARED adventure$, author$, q$, sex
ON ERROR GOTO ErrHandler

'  -->  Put your name and the name of the adventure here  <--
'
adventure$ = "The Treachery of Zorag": author$ = "Derek C. Jeter"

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
DIM SHARED Z AS RECORD

DIM SHARED dly#, CC1#, CC2#, CC3#, s%(10)
OPEN "SETTINGS.DAT" FOR INPUT AS #1
    INPUT #1, dly#, CC1#, CC2#, CC3#: FOR x = 1 TO 10: INPUT #1, s%(x): NEXT
CLOSE

' Init choices for EDXMenuM
DIM SHARED em0: RESTORE EDXMenuStrings: READ em0: DIM SHARED em$(em0)
FOR x = 1 TO em0: READ em$(x): NEXT: em$(0) = CHR$(13) + CHR$(32) + CHR$(27) '(Enter, Space, Escape)
'(DATA Format: Total number of choices followed by names of each)
EDXMenuStrings:
DATA 5
DATA Choice 1,Choice 2,Choice 3,Choice 4,Choice 5

'  Load useful character data
OPEN "NEW-MEAT" FOR RANDOM AS #1 LEN = 200: GET #1, 1, Z: CLOSE
name$ = LTRIM$(RTRIM$(Z.CNAME$)): sex = Z.sex: q$ = CHR$(34)

SCREEN 0: WIDTH 80: CLS : GOSUB Title

OPEN "GAMEDIR.DAT" FOR INPUT AS #1: INPUT #1, a: CLOSE
IF ASC(MID$(name$, 1)) = 0 THEN
  COLOR 15: PRINT "WARNING! This adventure has a corrupt file. Repairing the ";
  PRINT "file and returning to": PRINT "Main System Menu...": GOSUB KeyWait
  OPEN "GAMEDIR.DAT" FOR OUTPUT AS #1:  PRINT #1, -1
      FOR m = 1 TO 5: PRINT #1, "(none)": NEXT
  CLOSE : RUN "START" ' Standalone
END IF
IF a = -1 THEN
  OPEN "GAMEDIR.DAT" FOR OUTPUT AS #1
      a = -2: PRINT #1, a: FOR m = 1 TO 5: PRINT #1, "(none)": NEXT
  CLOSE
END IF
IF a = -2 THEN GOTO Intro
PRINT "Welcome back to "; adventure$; "!": PRINT
PRINT "Do you want to read the intro story again? (Y/N):"; : GOSUB KeyWait3
IF k$ <> "Y" THEN GOTO IntroDone


Intro:
'(Contact eamondeluxe@gmail.com to recieve an official EDX adventure number)
'GOSUB Title: a$ = "This is Official Eamon Deluxe Adventure #000"
'LOCATE 7: COLOR 2: GOSUB Center: LOCATE 20: GOSUB KeyWait

'
'           ---> Put your intro story here <---
'
PRINT "While milling about the Hall of the Guild of Free Adventurers, you hear a loud"
PRINT "rapping sound that draws everyone's attention to a Knight from the nearby city"
PRINT "of Behlos. He clears his throat and begins to speak, ";q$;"I will not waste your"
PRINT "time. We have all seen the rise of a 2nd moon, blood red, that foretells the" 
PRINT "rise of an ancient power. You know of what I speak.";q$;" He pauses for a moment,"
PRINT "the room silent as a tomb, and continues."
PRINT q$;"Zorag"q$
GOSUB KeyWait
PRINT "There is a collective gasp in the Hall. You have heard the legends of a"
PRINT "powerful wizard who continously sought greater power by unnatural means and was"
PRINT "eventually imprisoned by a benevolent order of Druids. Unfortunately, the order"
PRINT "faded over time and the magic that held Zorag in captivity waned. Rumors"
PRINT "circulated for years that he was free and was drawing all power and evil to"
PRINT "him, but many dismissed this as mere speculation. Some didn't even believe he"
PRINT "really existed. Most believed he had died while being held by the Druids."
PRINT "The Knight continues, ";q$;"King Raulos is assembling a party of this land's"
PRINT "greatest heroes to investigate the possibility of Zorag's return and defeat"
PRINT "him if he has indeed returned. One of you must join this quest. Who is this"
PRINT "Guild's greatest warrior?";q$
GOSUB KeyWait
PRINT "Without hesitation, everyone turns and points to you!"
PRINT "Some yell out, ";q$;name$;"!";q$;
PRINT "with excitement and others say it with relief that they will not be burdened"
PRINT "with this errand."
PRINT "You step forward to the Knight and announce yourself. The Knight"
PRINT "looks at you with doubt, and perhaps even a bit of fear. Finally, he"
PRINT "says, ";q$;"You have one day to gather your equipment and say goodbye to loved ones."
PRINT "You are to take the King's Road to Behlos and meet at the King's Hall at"
PRINT "sunrise on the second day. To fail to appear or to be late will be considered"
PRINT "treason to the realm, punishable by death. That is all.";q$
PRINT "With that, he briskly walks away."
	 
GOSUB KeyWait

'GOSUB KeyWait
'GOSUB KeyWait '<-- Used between description text screens
'GOSUB KeyWait
'GOSUB KeyWait
'GOSUB KeyWait

IntroDone:
PRINT "(Waking up the monsters...)": FOR x# = 1 TO dly# * 3: NEXT
RUN "MAINPGM"

'                     ----------------------
'                       USEFUL SUBROUTINES
'                     ----------------------
KeyWait:
COLOR 3
KeyWait1:
PRINT : PRINT
KeyWait2:
PRINT "Press any key to continue...";
KeyWait3:
' The spinner is timed with TIMER, not by counting loop passes, so it turns at
' the same speed on any machine (about 7 frames a second)
k$ = INKEY$: BS = POS(0): spinF = 0: spinT# = TIMER
DO
   IF s%(4) <> 1 THEN
     IF TIMER < spinT# THEN spinT# = TIMER   ' TIMER went back to 0 at midnight
     IF TIMER - spinT# >= .15 THEN
       spinF = spinF MOD 3 + 1: spinT# = TIMER
       PRINT MID$("/" + CHR$(179) + "\", spinF, 1): LOCATE CSRLIN - 1, BS
     END IF
   END IF
   k$ = UCASE$(INKEY$)
LOOP UNTIL k$ <> ""

Title:
COLOR 3
Title1:
CLS : a$ = adventure$: GOSUB Center: a$ = "by " + author$: GOSUB Center
PRINT STRING$(80, 196): PRINT : RETURN

Center:
PRINT SPC(INT((80 - LEN(a$)) / 2)); a$: RETURN

MenuExample:
c = 10: c1 = 15
CALL EDXMenuM(c, c1, 1, 5, 3, 0)
' (Selection keypress codes: 1=Enter 2=Space 3=Escape)
PRINT : PRINT "Selection"; c; "was picked with keypress code"; c1
GOSUB KeyWait: RETURN


'                       -----------
'                        Error Pit
'                       -----------
ErrHandler:
COLOR 15: PRINT : PRINT SPACE$(15);
PRINT "UH-OH, A PROGRAM ERROR JUST POPPED UP! (CODE"; STR$(ERR); ")": PRINT
k$ = "try and continue": IF ERR > 51 THEN k$ = "exit to Main Menu"
PRINT SPACE$(20); "Hit any key to "; k$; "...": k$ = INKEY$: k$ = ""
DO
  k$ = INKEY$
LOOP UNTIL k$ <> ""
PRINT : IF ERR > 51 THEN RUN "START" ' Standalone
PRINT "ATTEMPTING TO CONTINUE...": PRINT : l = 0: COLOR 7: RESUME NEXT

SUB EDXMenuM (c, c1, be, en, tc1, tc2)
' // Compact version of standard Eamon Deluxe selection menu
'      Allows only a single row of choices and has no error checking
' (Updated with VI Mode alternate numeric menu: 09 JAN 2012)
'
'  Arguments passed to EDXMenuM:
'     c - Vertical cursor position to begin at (0=CSRLIN)
'    c1 - Horizontal cursor position to begin at  (0=POS)
'    be - Location in em$ array to begin at
'    en - Location in em$ array to end
'   tc1 - Text foreground color of menu
'   tc2 - Text background color of menu
'
' Values returned by EDXMenuM:
'     c - The number of the choice relative to the amount of choices
'    c1 - This holds the exit key code (Standard:1=Enter,2=Space,3=Escape)
'    en - The actual array number of em$() that was chosen
'
'  Required SHARED variables:        (same as EDXMenu)
'
'   em$() - An array which holds all available choices.  em$(0) must
'           contain exit keys
'    em0 - The maximum dimension of the em$() array.
'   s%() - Eamon Deluxe system settings. s%(4) = 1 is flag for VI Mode
'
'   Upon exit, the cursor will locate to the row just beneath the last
'   choice (or 25 if it exceeds screen), at column 1

' VI Mode Numeric Menu
EDXMenuMCVI:
IF s%(4) = 1 THEN
  CLS : l = 0
  FOR x = be TO en
     PRINT x; ": "; em$(x): l = l + 1
     IF l = 22 THEN
       PRINT "Hit any key to continue...";
       DO
       LOOP UNTIL INKEY$ <> ""
       l = 0
     END IF
  NEXT
  PRINT : LINE INPUT "Enter the number of your choice (0 to Exit):"; k$
  c = INT(VAL(k$)):  c1 = c + (be - 1)
  IF c = 0 THEN c = be: c1 = 3: EXIT SUB
  IF c1 < be OR c1 > en THEN CLS : GOTO EDXMenuMCVI
  en = c1: c1 = 1: EXIT SUB
END IF

' Standard Menu
IF c = 0 THEN c = CSRLIN
IF c1 = 0 THEN c1 = POS(0)
v = c: v1 = c: h = c1: c = be: c1 = 0: ad = en - (en - be) - 1: COLOR tc1, tc2
FOR x = be TO en: LOCATE v, h: PRINT em$(x); : v = v + 1: NEXT

EDXMenuM:
IF c < be THEN c = en
IF c > en THEN c = be
v = c - ad + v1 - 1
LOCATE v, h: COLOR tc2, tc1: PRINT em$(c);
DO
  k$ = INKEY$
LOOP UNTIL k$ <> ""
c1 = INSTR(em$(0), RIGHT$(k$, 1)): k = ASC(RIGHT$(k$, 1))
LOCATE v, h: COLOR tc1, tc2: PRINT em$(c);

IF LEN(k$) > 1 THEN
  IF k = 71 THEN c = be
  IF k = 79 THEN c = en
  IF k = 72 OR k = 75 THEN c = c - 1
  IF k = 80 OR k = 77 THEN c = c + 1
  GOTO EDXMenuM
END IF

IF c1 = 0 THEN GOTO EDXMenuM
LOCATE en - ad + v1 - 1: PRINT : en = c: c = c - be + 1: EXIT SUB
END SUB

