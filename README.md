# Layer Anarchy OCE

A Preferred Play region-aware fork of [srhinos/LayerAnarchy](https://github.com/srhinos/LayerAnarchy) for WoW Forever, built to prevent cross-region snap-backs (e.g. Oceanic `1.5` accounts getting bounced back after leaving NA `1.1`/`1.2` host groups).

## What's different in LayerAnarchyOCE

- **Auto-leave ON = strict region matching:**
  - Online guildmates in your current zone are queried immediately via silent `LayerSwap` addon whispers (bypassing the 50-player `/who` cap while leaving manual guild invites untouched).
  - Crowded zones that hit the 50-player `/who` cap split follow-up searches by your level bracket (below 60), combined `60-60` (only splitting `60-60` by class if `60-60` itself hits 50), and whole-zone single-class slices, resetting cleanly after 60s idle.
  - **Slow-transfer & bounce recovery:** If an unknown-region host takes `>= 2.3s` to transfer you (a cross-region bounce signature), a warning with a one-click **Keep group** button lets you cancel auto-leave for that swap. If you do bounce back with Auto-leave on, a one-click **Stay grouped** button flips Auto-leave off and retries immediately.
  - Known mismatched-region hosts (e.g. `1.1`/`1.2` when you're `1.5`) are skipped instead of whispered and declined if they invite you.
  - Previously bounced hosts are remembered across reloads/sessions (7 days for unknown/mismatched hosts, 1 hour for matching-`pref` hosts temporarily sitting on a bouncing shard, scoped to your current Preferred Play setting).
  - First-time hosts with unknown region wait up to `0.75s` before auto-accept so their accompanying LayerSwap `"pref"` whisper can arrive—catching and declining mismatched hosts before joining (and leaving immediately if a late mismatch arrives before transfer) so you don't burn your 10/hr zone swap cap.
  - `VoidNet` and `Forever Layer Hop` (which don't carry Preferred Play tags) stagger 4 seconds behind `LayerSwap` so matching-region hosts get first shot, while still serving as fallback.
- **Auto-leave OFF = off-peak temporary hop mode:**
  - Unticking **Leave the host's group automatically** relaxes region/bounce filtering and network stagger so you can still borrow a cross-region layer during OCE off-peak hours while staying grouped.
- **Host-side region matching:** When hosting for others on LayerSwap, asks carrying a mismatched `pref` tag are skipped cleanly (`heard ...|s`) instead of inviting players who will bounce back.
- **Smart host pausing:** Automatically pauses hosting (`Paused (campfire)`) while the `Welcoming Campfire` aura is active, and adds a **Host in combat** option (default On) to pause hosting during combat (`Paused (combat)`).
- **Bugfixes:**
  - Temporarily paused LayerSwap hosts (`flag == "p"`) are no longer evicted (`host = false`) from the known-host cache.
  - Ghost cross-region layers created right before a bounce-back are dropped cleanly instead of lingering in the layer dropdown.
  - AutoLayer channel joins are off by default (`askAutoLayer = false`) and lazy 12s-fallback only when enabled, avoiding 4 refused chat channel slots on login (guild-chat `layer` hosting still works).
- **Standalone addon package:** Uses `LayerAnarchyOCEDB`, `LayerAnarchyOCE*` frame/binding names, and `/la` (`/lao`, `/layeranarchyoce`). Automatically disables itself if original `LayerAnarchy` is also enabled.

---

## Original Layer Anarchy Overview

![Layer Anarchy](.github/hero.png)

Every layer addon on Forever runs its own network, so you only reach the hosts who use the same addon you do. The most popular one also decides when you're allowed to swap: not in combat, not while dead, not right after a fight, and only as many times an hour as the addon thinks you should.

I wanted one that talks to all of them and stays out of my way, so I made **Layer Anarchy**.

**Turn off your other layer addon first.** Layer Anarchy stays off while LayerSwap, Bulo Layer Forever, AutoLayer or another layer addon that sends or accepts invites is loaded, so the two don't fight over invites. Its window tells you which one and has a button that disables it for you.

## How it works

- **Swap** asks for an invite on LayerSwap's network (Bulo Layer Forever and Forever Simple Layer use it too), VoidNet and Forever Layer Hop at the same time, then keeps asking more players every few seconds until it finds a host or runs out of people. It takes the first invite that can move you, checks that your layer actually changed, and leaves the group.
- **AutoLayer** hosts only listen to public chat, and Forever doesn't let addons post there. After about 12 seconds an **Ask AutoLayer** button puts the request in your chat box; you press Enter to send it.
- **Hosting** is on by default for all of those networks, flight paths included. Both can be turned off.

## Going back to a layer

- Layer Anarchy recognises layers from the creatures around you, so a layer you come back to keeps its letter: *Layer B · back after 4m*. A "?" means it hasn't confirmed which layer yet. Right after you phase, nameplates blink on for a moment to read the creatures around you.
- Click the layer name for a list of the layers in your zone, when you were last on each, and the hosts known to be there. Pick one to swap straight back to it.

## Swap limits

- Nothing is blocked. Swap in combat, while dead or right after a fight.
- The game moves you about 10 times in a zone, then refuses and moves the host over to you instead. Layer Anarchy counts your swaps in each zone. Once a zone is used up the window says *Capped in Felwood · reset in ~15m*, and Swap asks for a second press, since another swap there would only pull a host off their layer. Another zone has its own swaps.
- If you want to cap how many invites you send per hour as a host, there's a slider for it, off by default.

## The window

- One status line for what's happening right now: *Hosting (moved Bram)*, *Asking 23/59 – 1 found*, *Refused – host pulled to you*. The border colour follows it.
- **Bars:** how many players each network has, and how your swaps and hosting have gone, for the last hour or the session.
- **Cog:** options.
- **Minimize:** a slim bar with your layer, what's happening and a **Swap** button. Click the bar to open the window again.
- **Minimap button:** optional, off by default. Turn it on in the options.
- **Opacity:** an option for how solid the window looks while your mouse is away from it. It goes fully solid whenever you're on it or a panel is open.
- **Controller:** bind *Controller focus* to put the controller on the box.

## Commands

- `/la` shows or hides the window
- `/la swap` swaps
- `/la focus` puts the controller on the window
- `/la diag` (or **Diagnostics** in the options) opens a report to copy into bug reports

To swap with a key, bind **Swap layer** in the game's Keybindings, under Layer Anarchy.

## Source

GPL-3.0, written from scratch. The bundled libraries (LibStub, CallbackHandler, LibDataBroker, LibDBIcon) keep their own licences. Bugs and ideas go to [GitHub](https://github.com/srhinos/LayerAnarchy).
