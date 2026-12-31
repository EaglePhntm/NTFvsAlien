# Combat Overview

Open **Combat Overview** from the admin menu to find fighting in the last five minutes. Orange circles show attack counts at the latest recorded target. A dagger marks a death without recorded attacks. Hover for the fight ID. Larger circles mean more attacks and a skull counts deaths. **Auto** follows the busiest level and lists fights on all levels. Choose a map by name above the image to stay on that level, even when its count is zero.

![Orange fight circles and named level buttons](combat-overview/Circles.png)

Choose **Heat** for the busiest target tiles. Check the age of the last activity before jumping. A quieter location may have more recent fighting.

![The revised overview with three ranked locations and their jump buttons](combat-overview/Heatmap.png)

In this example, **56 attempts** were logged within six tiles of **Central NT Compound (125, 129, 2)**. Fight #10 had **98 attempts** in total and also appears in Central Caves. The map helps distinguish where the fight moved from where it is concentrated now.

## Investigating a report

1. Leave **Auto** on to follow the busiest mapped level. The list covers all matching levels. Click a named level to leave fight detail and limit the map and list to that level. In Fights mode Auto compares totals for matching encounters. In Heat mode it uses retained attempts in the current interval when available.
2. Hover over the heatmap to inspect the nearest recorded target tile, its coordinates and the count on that tile. The white dot under a lettered pin marks its exact target tile. Use **Jump here** on the corresponding hotspot to observe there. A fight card's jump goes to its latest recorded target, which may have moved.
3. Click a hotspot, target tile or fight card to inspect that fight. The map now covers the entire selected fight, including activity outside the overview interval. Click a timestamp under **What happened** to jump to that event. **All fights** restores the filtered overview.
4. Click a bar in **Activity**. The selected interval appears below the bars and above the fight list. The circles and list show only attacks and deaths within that interval. A circle sits at the last recorded event in that interval. Heat uses retained target tiles. Click **Back** to resume the previous time range. The chart follows the current fight filters and map selection. Long rounds group several whole minutes per bar.
5. Search for an area, character, account, faction or exact ID such as `#10`. Combine **Active**, **Deaths** and **Friendly fire** as needed. Use **Most attacks** for the largest fights or **Recent** for the latest activity. NPC-only fights are hidden by default.

In the example below, two hotspots belong to fight #10. A and B account for 56 and 24 attempts. Another 18 were outside both squares. The area totals group those same 98 attempts by named area instead. The combat recorder classified 18 hits and 80 misses using the attack log. A blast in the timeline supplies context and does not itself establish that anybody was hit.

![Fight detail showing the same encounter in two locations, its events and participants](combat-overview/Fight.png)

Use **Fights** from the player row or logs to fill the ordinary Combat Overview search with an exact account such as `@reed`. Edit that text, combine it with an area or fight ID, or remove it to keep the other filters. **Clear** in the title bar closes any selected fight, resets search, time and level, and shows the whole round including NPC-only fights. A player filter includes the actions of everyone in each matching fight.

![Exact account search with three matching fights](combat-overview/PlayerSearch.png)

In this example, clicking the minute starting at 17:59:05 shows 25 attacks. Fight #10 accounts for 21 in Central Caves. Fight #5 accounts for four in South access. Opening a card still shows the entire encounter. The server stores one count and location entry per active fight minute so this works without requesting the per-attack heat overlay.

![The same account and map with one minute selected](combat-overview/MinuteSelected.png)

## Finding a player or body

Open **Player Panel** in the admin menu. **Everyone** includes anyone who connected this round. The **Disconnected** filter narrows that list to players who have left. Search by account, character, earlier names, role or area. Expand a row for the last known location and a shortcut to their fights. The player list keeps the entry even after their mob disappears.

**Humans** includes ghosted humans. **Xenomorphs** works the same way. These filters use the body the observer can return to, or their last controlled body. **Ghosts** still lists both groups. Each account appears once in **Everyone**, so the tab counts overlap. For a row marked **Ghost · Rifleman**, **Jump** and **Follow** target the observer. Expand the row and choose **Jump to body** to investigate the character instead. The body shortcuts require log access.

![An observer listed under Humans with separate body controls](combat-overview/Ghost.png)

The title bar can minimize a panel to a movable strip, maximize it or restore its previous size and position. At smaller widths the roster keeps the panel and jump shortcuts visible. Expand a row to see the full role, previous names, exact connection status, additional controls and authorized identifiers. In a narrow combat window use **Map** and **Details** to change panes.

Use **Compact** for one row per account. **Expanded** adds location, state, faction, idle or disconnect time and any identifiers your permissions allow. At narrow widths these appear below the name. Changing view keeps the window size, search, sort and selected row. The local preference stores only the view choice.

![Compact at 880 by 560](combat-overview/RosterCompact.png)

![Expanded at the same size](combat-overview/RosterExpanded.png)

Ghosts with admin rights get a **PLAY** shortcut next to the five existing HUD controls. **BODY** and **MAP** require log access. **Jump to** in the Bodies tab and Body History uses the current body, then the removal tile, death location or last recorded trail point when the body is gone.

### Investigating a ghost or missing body

1. Open the player's panel. In the sample below, Reed is observing West storage. **Previous body** identifies the dead rifleman. **Jump to body** goes to the body or the last recorded tile. **Ghost at** goes to the observer. If no body can be linked to the account, the panel says so.

![A ghost and the previous body shown separately](combat-overview/GhostPanel.png)

2. Choose **View history**. The same panel shows who controlled the character, where it died and what happened. In this example Finch took over after Reed left. Reading the record leaves the target of admin actions alone. **Logs** in the record follows the body. **Logs** in the player header follows the account when opened from the roster.

![History within the player panel](combat-overview/BodyReview.png)

3. Use **Back to Reed's bodies**. The first life ended in cryo. The second life has the same name with a number. **Act on this one** explicitly changes the panel target and requires an existing body. Use **All bodies** in the roster to browse the round. A direct in-world body link starts on that record, with **Browse all bodies** available.

![The two lives on the same account after returning from the record](combat-overview/AccountBodies.png)

Full cryo records **Cryo'd**, when it happened and where. Temporary **In hypersleep** ends when the same body wakes up. Respawning with the same name adds a separate entry with a number. The newest entry appears first. Numbers apply only to this account's list, so other players still see the character's original name.

![Two previous cryo entries and the active third body](combat-overview/Cryo.png)

When a mob loses its key, admins with log access can still see recorded controllers. If several accounts used it and the last controller is unknown, use **View history** to choose one. A historical key alone gives no reliable login time. These records last for the current round and work without SQL.

![Two successive occupants and the history of a removed body](combat-overview/History.png)

From the other direction, right-click a mob and choose **Show Body History**, or right-click an object and choose **Whose Body Is This**. A tracked piece links to its body. If there is no record on the object, the window looks for bodies, pieces or deaths within seven tiles. History and log views require log access as well as admin access. These records last for the current round. A body keeps its player list and up to 200 recent events.

## Running without a database

The player list, body history, logs and combat map use the current round's in-memory records. They remain available after a disconnect. A restart clears those records. If the body is gone, a newly opened player panel starts on **Account**.

**Connected this round** adds up sessions, including time in the lobby and as a ghost. It excludes time disconnected. If a historical IP or computer ID lookup never returned a result, admins with ban rights can compare the latest identifiers of accounts seen this round. Those buttons say **this round**. Shared identifiers alone do not establish who controlled an account.

When SQL is disabled or disconnected, **Local ban** is available. Saved notes and historical playtime still require SQL. Refreshing the panel does not initiate a database connection. Kicking and muting still require a connected target and the usual rights. The other-server ban lookup has its own configuration.

![Account tab with SQL disabled, showing a shared IP for two fictional accounts this round](combat-overview/AccountOffline.png)

### Local bans and confirmations

With ban rights, open **Account → Local ban**, choose a duration or permanent, and give a reason. **Ban Panel** also accepts a typed account when SQL is offline. The server checks access again and verifies the file before disconnecting anyone. Use **Review local bans** or **Local Bans** to inspect or revoke one, including after SQL returns.

These bans apply to a single account on this host. They survive round changes and restarts when the server retains its data directory. They do not propagate to other hosts or become SQL records. Existing database bans, IP bans, computer ID bans and job bans are not mirrored. Local bans cannot target admins. Keep both files matching `data/admin_bans_*.json` private and back them up together. The server reads the newest valid snapshot. If both are unreadable, local enforcement is unavailable and the server logs the failure. Restore a known good pair before restarting.

Kicks and new bans normally require a final Yes or No. **Ban mode** asks once before skipping that step for five minutes for the current admin, including bulk lobby kicks. Click again to switch it off. Losing the session clears it. Target, rights, reason and duration checks still apply. Unbans keep their separate prompt.

OOC, XOOC, MOOC and LOOC have separate mute controls. A mute on either team channel also blocks the combined XMOOC route.

## Player logs

### Who fired or built it?

Select **Fire support** for all four firing categories, or combine individual filters with chat, attacks and **Construction**. **Combat & surrenders** also includes fire support. Each action shows the account and character at the time. The area button jumps to the ordered target or build site. **Operator** jumps to where the player was standing when the action was recorded. It only appears if the two tiles differ.

| Filter | What gets recorded |
| --- | --- |
| Artillery | Howitzer and multiple rocket launcher orders, plus ship railgun shots |
| OB | An accepted overwatch bombardment order or a direct binocular launch |
| CAS | A dropship or gunship weapon firing, or a direct air support call such as a gun run |
| Mortars | A crewed mortar firing or a direct mortar barrage call |
| Construction | Completed stack-built structures, machinery, barricades, razor wire, walls, tiles, airlocks, deployments, remote FOB and mech builds, resin and hive structures |

Loading a shell, selecting a weapon or marking a target for somebody else does not count as firing. A crewed salvo records the payload counts in one row. Targets show the order before scatter. An OB can still be cancelled after acceptance. Use **Received** and **Attacks** to check for recorded damage separately. Construction records remain after removal. They cover the listed build paths and exclude ordinary inventory crafting.

![Fire support combined with construction, using sample records](combat-overview/Support.png)

![Mixed filters at 540 pixels wide](combat-overview/Combined.png)

### Searching and combining filters

Search defaults to message text. For firing and construction actions it also matches the recorded account and destination area. **Include details** also searches the entry header, including names, locations and internal type paths. Matching headers are displayed so a result can be explained.

**Source** selects the account across bodies or one body across occupants. Under **Combine**, click a type to show it alone, then click more to include them. For example, select **Attacks**, **Received**, **Speech** and **Surrenders** to read those events together in time order. A check marks each selected type. Click again to remove it. Removing the last selection restores **Everything**.

The **Presets** buttons replace the current selection. You can add or remove types from a combat or communication preset. Even a category with zero entries is selectable. Press **Refresh** to check for new entries. Counts refer to the source before text search. The newest 400 matching entries are displayed.

- **Everything** includes all 23 individual log flags, including game, transport and staff activity. Only events sent to the individual logger can appear. A movement, interaction or automatic emote that was never logged cannot be reconstructed.
- **Combat & surrenders** includes outgoing combat logs, incoming combat logs, mecha and surrenders. The combat logger can also record nonviolent interactions that the map excludes.
- **Communication & emotes** includes speech, whispers, speech indicators, prayers, radio, hivemind, deadchat, OOC channels, emotes and surrenders.
- **Surrenders** isolates intentional human surrender and xeno xurrender emotes. These still go to the global emote log. Saying or typing similar words does not trigger the action filter. Individual entries are stored once.

![Four log categories selected together](combat-overview/PlayerLogs.png)

## What changed and why

The previous overview put a single circle at the centre of each fight's bounding box. That point could fall in an empty room when a fight went around a corner. In the original screenshot, several circles overlap and the playable area occupies less than half the map pane's width.

![Earlier overview with overlapping fight markers on Vapor Processing](combat-overview/Before.png)

**Fit action** frames the activity automatically. Drag or zoom to inspect it, or choose **Whole map** to regain your bearings. **Fights** restores the orange circles. Zoom preserves the native minimap pixels. Objects absent from the game minimap will still be absent when magnified. Death-only fights use the recorded death location. The **Blasts** overlay shows heavy explosions on the displayed level during the interval, including ones unrelated to the selected players. Blasts do not add heat.

### Reading the numbers

- The server records the target's tile at the time of each logged attack attempt. Misses and same-side attempts count. The map does not locate the shooter or establish damage or intent. Check hits, misses and the underlying logs before making a moderation decision.
- Colours show relative density in the current view, with brighter colours indicating more activity. Each ranked location is a recorded target tile. Its count and timestamp cover a 13 by 13 square centred on it, including six tiles in each direction. These squares can cross walls and area boundaries.
- The list ranks up to three non-overlapping squares. Ties favour more attempts on the centre tile, then more recent activity there. The fight ID opens the most recent fight on that centre tile. Nearby attempts can belong to multiple fights.
- Filters select fights. The heatmap counts only matching samples in the chosen time period. Fight cards show full totals for encounters that overlap it. **Active** uses the existing 90-second timeout, which can also be extended by a death or explosion. The panel refreshes every ten seconds.
- The server retains up to 4,096 recent target samples for the round, removing the oldest 256 at a time. A warning appears when the requested history may be incomplete. Up to 500 fight summaries are retained separately. When no matching samples remain, Auto uses summary totals and the circles show attack counts.

## Review and verification

### Legacy panel audit

Compared the original regular, extended and single-player panels at `13deaf3d329` against the server links, verb dispatcher and TGUI controls. The two old roster views share one searchable roster. Expand a row instead of hovering for details. Controls still depend on rights, the body type and whether a client is connected.

| Area | Controls checked in source |
| --- | --- |
| Roster | Search, refresh by timer, sort, expand, panel, PM, subtle message, VV, jump, follow, logs, notes, kick all or idle lobby players |
| Account | Rank, IP and computer ID matches, dates, other-server ban lookup, playtime, kick, ban, notes and all eight original mutes plus mute all |
| Care and movement | Heal, sleep or wake, both cookies, ghost jump, follow, jump to, get, send, thunderdome, cryo and send to lobby |
| Body changes | All 45 transformation keys matched the server switch. Also checked gib, contents, offer, give, rank and equipment, appearance, random name and Rouny sprites |
| Additional actions | Freeze or unfreeze, objectives, fingerprints, mark, direct narration, smite, equipment and the xeno panel where applicable |

![Individual actions, including Freeze and Send to Lobby](combat-overview/Actions.png)

This was a source comparison plus focused tests. Live multi-client checks are still needed for prompts, HUD placement, window geometry, actual chat routing, lobby transfers and destructive actions.

### Server checks with BYOND 516.1687

An isolated server saved a synthetic account ban with SQL off. After restarting, the login check rejected that account and the test removed the ban. A third process confirmed the revocation persisted. Separate tests checked expiration, unrelated accounts, freezing without removing other immobilization, and message versus metadata searches.

The timing harness compared the prior and revised attack recorders in one test world. It called each 4,096 times in 64 batches of 64 and measured tick usage. In the stress case, 500 overlapping active fights all contained the same target. The first exact match wins ties so the revised lookup can stop there. This is a best case for the optimization. Non-overlapping fights may still require a full scan.

| Synthetic workload | Prior total | Revised total | Prior slowest batch | Revised slowest batch |
| --- | ---: | ---: | ---: | ---: |
| One fight | 233 ms | 274 ms | 7.9 ms | 8.8 ms |
| 500 overlapping fights | 4,754 ms | 286 ms | 127.7 ms | 10.4 ms |

The first hit took 0.27 ms with SQL off and 0.13 ms with a refused database connection. In the second run the overlapping case took 8,205 ms before and 318 ms after, and the single fight took 247 ms before and 242 ms after. For 500 fights, 12 refreshes averaged 10.2 ms to prepare and encode circles and 23.0 ms with heat enabled. These measurements exclude projectile simulation, networking, rendering and live server load. They cannot identify the cause of a reported one-second stall.

### Database outage checks

The focused admin window test passed in two isolated BYOND 516.1669 worlds. One had SQL disabled. The other enabled SQL and used a closed loopback port, with the connection failure confirmed in the server log. The tests exercise the roster, reconnect timing, restricted identifiers, account matching, account and deleted-body logs, body occupants, and combat tracking. Both worlds used synthetic player records and a test map. The focused build excluded unrelated failing mech and armour tests and a problematic map item. These runs did not connect live players or write to a database.

The screenshot uses the compiled TGUI with synthetic data. For a live check, connect two players with SQL disabled, change bodies, disconnect one player and inspect their **Logs** and **Bodies**. Reconnect and verify that time away was excluded. Repeat with an unreachable database and check that the account panel reports the outage.

The BYOND 516.1687 admin window test with SQL disabled also checked two cryo removals and a respawn, a ghost linked to a body, recovering a controller from ckey history, rejecting an unrelated record, and inspecting an old life without changing the target. The browser walkthrough used simulated server replies in the compiled TGUI. It covered the ghost panel, opening and leaving a record, a disconnected account after cryo, a missing link, two similarly named accounts, clearing search, and empty and busy minutes. These are local checks. Live client routing and network delay still need a connected server.

The screenshots show separate examples using the compiled TGUI with synthetic fights and accounts on game-generated minimaps. They were captured locally in desktop Chrome. The current overview example has six recent fights across two levels, one older fight and two empty levels. The earlier screenshots are historical examples from separate runs. No live player records were used in the screenshots.

- Checked the overview, fight selection, player shortcut view, level switching and empty results visually. The screenshots led to fitting the map to activity, using one radius for both counts and timestamps, and hiding empty hotspot controls.
- The regular Dream Maker build passed with one existing unused-variable warning. The focused admin window test passed, including checks for moving fights, excluded noncombat interactions and exact player matching. Its isolated build omitted unrelated failing mech and armour tests and a helmet in a temporary map copy that caused startup errors. The original map was unchanged.
- Seven tests in `tgui/packages/tgui/combat.test.ts` cover tile aggregation, hotspot separation, time boundaries, fixed intervals, chart ranges, level selection and minimap coordinates. The TGUI build and targeted lint passed. The wider TypeScript check reports unrelated missing `dropshippoints` and `dropshiptotal` fields in Cargo's `StaticMenus.tsx`.
- The overview requires both admin and log permissions. The server checks the active window owner and filters fight details and target samples before sending them. The player shortcut uses the same permissions. Ghost jumps reuse the existing admin jump action.

### Cost of an overview refresh

With one fight and 4,096 retained samples in a local Dream Daemon test, the default view avoided scanning and sending the sample list. Heat mode still loads the matching history so local time and search filters work. Opening one fight in Heat mode limits the samples to that fight. Returning to circles sends an empty array to clear previous coordinates.

| Mode | Mean | Maximum | Dynamic JSON |
| --- | ---: | ---: | ---: |
| Fights | 0.102 ms | 0.128 ms | 403 bytes |
| Heat | 8.641 ms | 8.867 ms | 115,090 bytes |

The test filled the history with repeated attacks at a single target tile and measured combat_data() plus json_encode() using BYOND tick usage. Each mode ran once to warm up and 20 times for measurement, with a tick between calls. This excludes permissions, static minimaps, network latency and drawing. Additional fights, participants and explosion records increase both payloads. The normal refresh interval is ten seconds per open window.

### Earlier load and jump tests, 30 December 2026

![Test Colony with two hotspots, a tile history warning and full fight totals](combat-overview/CombatLoadTest.png)

In each of three Dream Daemon runs, 32 simulated characters generated 136 batches of 32 calls to the combat recorder over 13.6 seconds of game time. The participants shared a faction and generated attacks against targets in two clusters. This exercised recording, grouping and history limits without running projectile physics or connecting 32 players.

| Check | Observed result |
| --- | --- |
| Fight totals | 2,176 attempts in each fight, 4,352 in total |
| Target history | 4,096 retained after trimming the oldest 256. Both hotspots showed 2,048 and the history warning appeared. |
| Recording cost | The slowest 32-attempt batch in each run took 3.49, 2.78 and 2.42 ms respectively, measured using BYOND tick usage. |
| Data preparation | In the third run, 20 builds of the dynamic data and JSON averaged 9.79 ms and peaked at 10.44 ms. The test payload was 124,171 bytes without the static minimaps or client-specific fields. |

The test passed the server's sample data and minimaps to the compiled TGUI in Chrome. Clicking the two **Jump here** buttons produced (112, 128, 2) and (141, 129, 2). The test world checked both against the expected tiles, moved an observer with `forceMove` and verified its position after each move. The original body stayed at its starting tile. This used a test bridge between Chrome and BYOND. It did not exercise a logged-in admin's permissions, conversion to a ghost or window restoration.

All three worlds logged eight helmet overlay errors during map initialization before the combat workload. The last run traced three to line 176 and five to line 187 of `code/modules/clothing/head/helmet.dm`. No additional runtime errors appeared during combat recording or the two observer moves.

For a live check, open Combat Overview as a living admin with log access, jump to one hotspot, confirm the panel reopens, then jump to the other as a ghost. Compare both locations with the displayed coordinates. Multiplayer network latency and the cost of several admins refreshing the panel together require a separate connected-client test.
