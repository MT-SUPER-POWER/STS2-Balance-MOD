---
date: "2026-12-11"
version: "v0.115.0"
title: "Beta Patch Notes - v0.115.0"
source: "https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1851729137116760"
author: "demileaf"
---

![](https://clan.fastly.steamstatic.com/images/44971832/64c59d89976094c5e531e45c8fe80e9bd961276b.png)

We've got a gift for our beta Slayers today--a new patch! Barring any necessary hotfixes, this will be the last patch our team puts out before our holiday break.

This patch includes various balance changes, reworks, new assets, UI/UX updates, big bug fixes, and the long-awaited boss theme for Aeonglass! We've also included some modding-related updates. For those of you waiting for your mods to be approved on Steam Workshop, we appreciate your patience! We have implemented a new system to help mitigate mod security issues going forward which comes with some new modding rules. You can check out the full breakdown on our [modding rules](https://megacrit.com/sts2-mod-rules).

## CONTENT & BALANCE:

**Enemies:**

- Nerfed **Fossil Stalker** enemy: now only gains Strength when it damages a player, not **Osty** or **Wuppy**

**Necrobinder:**

- Reworked **Fear** card: now a Skill instead of an Attack. Common - Skill - Cost 1 - "Ethereal. Apply 2(3) Vulnerable."
- Changed **Death March** card:
  - Cost decreased from 1 → 0
  - Damage decreased from 8(9) → 4(6)

- Buffed **Sculpting Strike** card: upgrade now adds Ethereal to 2 cards in your Hand instead of 1
- Buffed **Blight Strike** card: damage increased from 8(10) → 9(11)
- Changed **Sow** card:
  - Cost increased from 1 → 2
  - Damage increased from 8(11) → 12(16)

**Fool:**

- Buffed **Show Off** card: Rare - Skill - Cost 0 - "Gain 5 Aim. If your next Shot kills an enemy, permanently increase this card's Aim by 3(4). Exhaust."
  - The **Show Off** power stays on you until your next Shot is fired

- Buffed **Locked In** card:
  - Cost decreased from 1 → 0
  - Now has Exhaust
  - Upgrade changed from cost decreased to 0 → loses Exhaust

- Reworked **Steady Cadence** card: Uncommon - Skill - Cost 0 - "Draw a card for each Melody you have. Lose all Melodies. Exhaust. (Lose Exhaust.)"
- Buffed **Harmonic Shield** card: Uncommon - Skill - Cost 1 - "Gain 5(7) Block. Gain Block an additional time for each Melody you have."
  - Block increased from 4(6) → 5(7)
  - Each Block gain now counts as a separate instance, so it works with Stretch

- Reworked **Tune** card: Uncommon - Power - Cost 2 - "Whenever you gain a Ki Melody, gain 8(11) Aim."
- Reworked **Violent Chord** card:
  - Cost decreased from 1 → 0
  - Now hits a random enemy instead of ALL enemies

- Buffed **Cho Chorus** card:
  - Cost decreased from 3 → 2
  - Block decreased from 14(18) → 10(14)

- Buffed **Yah** card:
  - No longer only triggers the first time each turn
  - Upgrade changed from 1 additional Energy → cost decreased to 0

- Buffed **Optimism** card:
  - No longer has Exhaust
  - Upgrade now increases card draw from 1(1) → 1(2)

- Buffed **Dislike You** card: "The enemy takes 50%(75%) additional damage from Shots this turn." → "The enemy takes 50%(75%) additional damage from the next Shot."
  - In multiplayer, any player's Shot triggers this

- Buffed **Ki Verse** card: no longer limited to "this turn"; its effect now persists across turns
- Buffed **Compost** card: "Whenever an enemy dies" → "Whenever ANYONE dies"
- Buffed **Simpleton** card: cost decreased from 2 → 1
- Buffed **Anguish** card: upgraded damage and additional damage increased from 6(7) → 6(8)
- Buffed **Growth** card: Block increased from 8(11) → 9(12)
- Buffed **Lullaby** card: Block increased from 12(16) → 16(20)
- Buffed **Arrow Stab** card: damage increased from 13(15) → 14(17)
- Buffed **Epic Retrieval** card: damage increased from 15(20) → 16(21)
- Buffed **Timber** card: damage increased from 20(25) → 22(27)
- Buffed **Coda** card: damage increased from 40(55) → 45(60)
- Buffed **Twin Shot** card: damage increased from 7(10) → 8(11)
- Buffed **Blossom Shot** card: damage increased from 11(14) → 14(18)
- Buffed **Trick Shot** card: damage increased from 12(14) → 13(15)
- Buffed **Nail** card: damage increased from 20(25) → 25(30)
- Nerfed **Hobbling Shot** card: damage decreased from 13(14) → 12(14)

## USER INTERFACE & EXPERIENCE:

- Blitz runs no longer award badges
- Dread runs in Run History now show the win streak on the chain icon
- Added a controller hotkey for the Dread rotation tickbox
- When a hover tip would show 2 or more Melody tips, it now shows a single Melody tip with all three icons
- **Necrobinder** now has a unique speech bubble color
- The Timeline is even faster in fast mode

## ART:

- Added Epoch art for:
  - Lonely Fools
  - Consequences
  - Excited. Ignited.

- Added icon for **Show Off** power
- Updated art for **Song Bow** and **Storyteller** relics
- Added animation and VFX for **Wuppy** being restored at a rest site
- **Wuppy** now occasionally twitches while dead
- Updated the resolution of The Fool in the Merchant scene

## AUDIO:

- Added background music for **Aeonglass** boss
- Characters other than The Fool no longer say "Wah", "Cho", and "Ki" when playing those cards; they use the buff sound effect instead (placeholder)

## WRITING:

- Updated translations for various languages

## BUG FIXES:

**General:**

- Dread now unlocks after beating Ascension 10 with every character, instead of Ascension 9
- Stats now count only standard singleplayer runs for Fastest Win and Best Streak, and character stats also for wins, losses and current streak. Totals from before this patch are kept
- In Blitz, **The Hunt** now gives Uncommon card rewards from Elites
- Tainted stacks now reset when you take an extra turn
- Fixed card previews staying off-center for the rest of the run if combat ended during a Forge animation
- Fixed a card added to a pile right before combat ends flying to the top left corner of the screen (also fixes **Sovereign Blades** forged outside your Hand)
- Fixed a path from the start of the map sometimes running underneath the room next to it, making two separate starting rooms look connected
- The Merchant no longer greets you after you close the shop, or twice when you reopen it quickly
- Fixed modded games on Linux and Steam Deck crashing on errors the game would otherwise recover from
- The game no longer fails to start when an installed mod's manifest has an empty dependency entry
- The Bestiary now lists monsters in alphabetical order in Chinese, Japanese, Polish and Turkish
- Fixed Ancient and Dread name banners using the wrong dotted and dotless i in Turkish
- The Timeline no longer stops short of its end after being dragged past it at a 24 or 30 FPS cap
- Map icon hover and **Void Form** glow animations no longer change speed with the frame rate

**Enemies:**

- Killing an enemy with Thorns no longer leaves it at 0 HP, lets **Gremlin Merc** steal Gold, or lets **Waterfall Giant** keep its powers
- **Fabricator** no longer summons a bot if it dies to reflected damage while attacking
- **Soul Fysh**'s Beckon from Dominion no longer counts toward **Supermassive**
- Poison's damage preview is now correct on enemies with Hardened Shell that already took damage this turn
- **Exoskeletons** show their Poison preview again
- **Lagavulin Matriarch**'s music now ends when it dies
- Fixed **Rocket**'s arrows going off screen in the **Kaiser Crab** fight

**Defect:**

- **Claw** card no longer shows 0 damage after it kills an enemy and **Feral** returns it to your Hand

**Fool:**

- **Timber** card's ALL-enemy damage in its description no longer changes with the targeted enemy
- **Wah Hammer** card now glows gold when an enemy is Impaled
- **Repeat Shot** card now uses The Fool's arrow shoot animation
- The Fool's card icons in the Run History deck list now use The Fool's color instead of red
- Fixed upgraded **Self Deprecate** card showing the Joy count twice in Russian

**Multiplayer:**

- Fixed a relic bought at the shop sometimes having no effect when the party moved on while you were making a choice for it. Buying something now takes back your map vote
- Closing the shop and pressing proceed no longer lets you vote on the map before your purchase finishes
- Fixed a desync after a shop when someone bought something as the party was leaving
- Fixed a desync after Welcome to Wongo's when a player earned the Customer Appreciation Badge
- Fixed a desync when a player made several choices in a row in an event, such as Neow's modifier choices in a custom run
- Fixed a desync when **Burn** or another end of turn card triggered **Centennial Puzzle** with a nearly full Hand
- Fixed a state divergence when a teammate voted on the map while you were still finishing a fight
- Fixed a state divergence that could happen if an end of turn effect triggered a player choice
- Fixed a state divergence that could happen if **Simpleton** triggered a player choice

**Controller:**

- Fixed controller navigation between cards in the unlocked cards screen
- Picking up the controller after viewing a card and sorting the deck no longer leaves nothing selected or selects a random card

## PERFORMANCE:

- Optimized keyboard, mouse, and controller input
- Optimized card text updates
- Optimized enemy and Orb trail VFX
- Effects for Form cards, **Grand Finale**, **Rolling Boulder**, The Fool's arrows and Melodies, and a few enemies now load before the fight instead of the first time they play

## MODDING:

- Mods now have read-only access to progress, run history, game version, loaded mods, and the game log
- Mods can now read and list the game's own files
- Added ModStorage for mod settings, saves, and shipped files
- Added ModHelper.OpenLink for opening https links
- Mods can now list extra DLLs and PCKs in their manifest
- Mod ids that look like paths are now refused
