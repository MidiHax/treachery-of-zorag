# The Treachery of Zorag

## [▶ Play now!](https://midihax.github.io/treachery-of-zorag/)

An Eamon Deluxe text adventure (an epic quest, 350+ places), playable in the browser. Nothing to install.

> A second moon has risen, blood red, foretelling the return of an ancient power. Zorag, the wizard the Druids imprisoned long ago, may be free again. King Raulos is gathering the land's greatest heroes in Behlos, and the whole Guild has turned to point at you.

## Playing

Click the screen so it hears your keys, then pick a ready-made hero or roll your own and visit the shops.

| | |
|---|---|
| Move | `N` `S` `E` `W` `U` `D` `NE` `NW` `SE` `SW` |
| Look | `LOOK`, `EXAMINE` something, `INVENTORY`, `STATUS` |
| Act | `GET`, `DROP`, `OPEN`, `READ`, `WEAR`, `USE`, `GIVE`, `SAY`... |
| Fight | `READY` a weapon, `ATTACK`, `FLEE`; spells `BLAST`, `HEAL`, `SPEED`, `POWER` |
| Stuck? | `HINTS` |
| Save | `SAVE` and `RESTORE` keep five saved games; the game also saves itself every turn |
| Leave | `QUIT` leaves your hero in the adventure; `QUIT HALL` brings them home |

Your heroes, their gold and your saved games are kept in your browser, so you can close the page and carry on later.

## What's here

* `index.html`: the game's page. It loads the [QBJS+](https://github.com/MidiHax/qbjs-plus) engine and runs `START.BAS` in the browser.
* `START.BAS`: the Guild Hall, where you choose or roll a hero, shop, and continue a saved game. `INTRO.BAS`: the adventure's introduction. `MAINPGM.BAS`: the adventure itself.
* `*.DAT`, `*.DSC`: the rooms, artifacts, monsters, effects, hints, shops, synonyms and other data.

## Credits

Adventure by Derek C. Jeter. Eamon was created by Donald Brown in 1980; Eamon Deluxe is by Frank Black Productions. Runs on [QBJS+](https://github.com/MidiHax/qbjs-plus), a fork of [QBJS](https://github.com/boxgaming/qbjs).

Also by the author: [The Stronghold of Kahr-Dur](https://github.com/MidiHax/stronghold-of-kahr-dur).
