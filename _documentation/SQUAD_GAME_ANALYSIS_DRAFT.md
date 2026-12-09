# Squad game - questions and risks (DRAFT, not reviewed)

Written 9 Dec 2026 ahead of time: Ben asked for the analysis to wait. Nothing
here has been read or agreed by him. It is parked so the work is not lost.
Redo it against SQUAD_GAME_DESIGN.md when he asks for the analysis - the
design may have moved. Section numbers in brackets refer to that file as it
stood on 9 Dec 2026.

## Questions to answer

Each has a recommendation. Nothing here is decided. Agents stop on these.

### Before week 1 (they shape the first code)

- **Q1. What happens to the squad when one friend dies?** The dead player
  starts again at level 1 while the others are level 20. Scaling down does
  not help them. Without an answer, permadeath splits friend groups - the
  biggest design problem in the concept. Options: (a) quests scale low
  characters up as well as down; (b) the squad power-levels the newcomer on
  a hunting ground, which is "train together" and can be fun if it takes
  under an hour; (c) a new character starts at a share of your best level.
  Recommend (b) backed by (a): level sync both ways inside a quest, so the
  friend can rejoin tonight, and levels gate which quests you may enter.
- **Q2. What does a level give, if quests sync levels?** Recommend: levels
  unlock skills, skill levels and quest tiers. Raw stats matter on hunting
  grounds and are evened out inside a quest.
- **Q3. What carries over between your characters, besides the bank?**
  Re-levelling on the same grounds after every death is the long grind coming
  back. Recommend: bank only for the prototype; measure how re-levelling
  feels at gate C before adding account-level unlocks.
- **Q4. Who decides that a player was hit?** With the host deciding, a
  client can die to lag. Recommend: each player's own game decides hits on
  that player; the host decides everything about mobs. Lag then never kills
  a character unfairly.
- **Q5. HP numbers or hearts, and how many hits kill?** Permadeath needs a
  clear answer. Recommend: no one-hit kills from full health, ever.
- **Q6. Do stat points stay?** `rework` has points per level with free
  respec. Recommend: keep them, with the role setting the base, since they
  are built and Ben asked for real customisation.

### Before gate B (they shape the netcode and the carry)

- **Q7. What happens to characters when the host quits or a player drops?**
  Recommend: nobody dies from a disconnect; everyone returns to their own
  town with what they had at the last stage.
- **Q8. Can players undo a death by copying the save file or quitting as
  they die?** Local saves make this possible. Recommend: accept it, write
  the death to disk the moment HP hits zero, and do not police further.
- **Q9. Strangers and griefing.** A stranger can refuse to carry you, throw
  your body in a pit, or pull the boss and leave. Recommend: friends-only
  lobbies by default, public lobbies opt-in.
- **Q10. MP, or cooldowns only?** Recommend cooldowns only, as Deployables
  does, unless the prototype shows a need.
- **Q11. Can bosses be knocked back?** If not, the physics goes quiet in the
  most important fight. Recommend: bosses have a stagger meter, and their
  minions can be launched into them for damage.
- **Q12. How does a fighter "hold" a boss?** A tank needs a rule for who the
  boss targets. Recommend: the boss turns on whoever hit it hardest
  recently, and the fighter has a taunt.
- **Q13. Can living squad mates be carried and thrown too?** It would let a
  fighter throw a ninja across a gap, and it is the same code as the carry.
  Recommend: try it in the gate B build.
- **Q14. What does a dead player do for the rest of the quest?** Recommend:
  watch, and control the camera. Quests are short.

### Before gate C (they shape the first full quest)

- **Q15. How does every role get through a platforming stage without the
  double jump?** Recommend: every stage has a route for any role; the ninja's
  jump is a shortcut or opens a bonus.
- **Q16. Is every role fun alone?** The healer most of all. Recommend: every
  role has a real attack; no pure support.
- **Q17. Who gets the drop?** One hat on the floor for four players.
  Recommend: shared physical drops as Ben described (hand it to the ninja),
  since lobbies are friends by default.
- **Q18. Do hats need a level to wear?** Otherwise a banked top hat goes on a
  level 1 character and the hat stops showing progress. Recommend: yes, a
  level per tier, as MapleStory had.
- **Q19. What do coins buy?** Recommend: potions, starter hats and bank
  slots. Boss hats are never sold, or they mean nothing.
- **Q20. How do puzzles work solo or with two?** AI squad mates cannot solve
  puzzles. Recommend: each stage has a one-to-two player layout and a
  three-to-four player layout.
- **Q21. Healing while grinding.** Recommend: slow regen out of combat, so
  potions are a quest matter.
- **Q22. AI squad mates for solo and short squads:** in the first quest, or
  later? Recommend later; solo layouts cover it first.
- **Q23. The fourth role.**
- **Q24. Does Deployables' cast become the roles?** The sprites are already
  side view and are Ben's. Recommend yes for the prototype: it removes the
  ripped player art at no cost.

### Before the application

- **Q25. Price.** Friend-group co-op games sit low (guess: $8 to $12).
- **Q26. How many quests make a game worth that price?** Guess: four or five
  quests, each with harder tiers.
- **Q27. Is there a mode without permadeath?** It bears on accessibility and
  on younger players. Ben decided permadeath is the default for every
  character; an option is a separate question.
- **Q28. Which tier to apply at,** and whether this game or Deployables gets
  the August round if February does not open.
- **Q29. Do `rework`'s open phase 2 items (item rebuild, forge, quest
  skeleton) stop,** or get cut down to what this game needs? Recommend: forge
  and per-instance item ids stop; the input layer and controller support
  stay.
- **Q30. Name.**


## Risks

| # | Risk | How bad | What reduces it |
|---|---|---|---|
| R1 | **Permadeath splits friend groups** (Q1). One death and a friend cannot play with the squad tonight. | High - it attacks the reason people buy the game | Level sync both ways in quests; fast re-levelling; the carry |
| R2 | **Hits feel soft for everyone but the host.** Mobs live on the host, so a joining player's hit shows late. The weight of hits is the game's core. | High | Show the hit reaction at once on the hitter's screen, then correct to the host. Prove it at gate B before building content |
| R3 | **Two games at once.** The Deployables demo (about 1 Mar 2027) and this prototype share January and February. | High - both can slip | Gates A and B are stop points. Decide at each whether to carry on |
| R4 | **Ripped art and no sound.** The player and both dragons on `rework` are MapleStory rips, and audio is out. Neither can appear in a grant video or build. | High for the grant | Deployables' cast and sounds for the prototype (Q24); replace the boss first |
| R5 | **The timeline is tight.** Four roles, co-op and a full quest in six weeks. | Medium | Two roles and one quest are enough for gate C; the prototype tier is the fallback |
| R6 | **Content runs thin.** Each quest is hand-made and each stage needs two layouts. | Medium | Random parts, harder tiers, a low price |
| R7 | **Needs friends.** Empty lobbies at launch. | Medium | Solo is a real mode; friends-only is the default anyway |
| R8 | **Griefing in public lobbies** (Q9). | Medium | Friends-only by default |
| R9 | **Derivative read by assessors** (section 15a). | Medium | Own cast, town and tone; the pitch does not lean on MapleStory |
| R10 | **No grant round in February.** The date is a guess. | Medium | The build is worth having regardless; August is the next guess |
| R11 | **The carry does not survive testing,** and the pitch hook goes with it. | Low - the test comes before the pitch | Fallback line in section 11 |
| R12 | **AI-art backlash** on Steam or with a funder. | Unknown | Check Screen Queensland's position; keep one consistent style |
| R13 | **Edited saves and save copying** weaken permadeath's stakes. | Low - it only affects the player doing it | Accepted (Q8) |
| R14 | **Support load.** Online bugs and desyncs reported to one person. | Low now, real after launch | Steam's relay for connections; a version check on join |
| R15 | **Steamworks extension on runtime 2026.1** is unverified, and testing needs two accounts and two machines. | Low | Check in week 1; keep a plain-socket route for one-machine tests |
