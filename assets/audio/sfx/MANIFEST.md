# Yak Natum — ElevenLabs Sound Effects

Generated 20 Dec 2026 (Colombo time) with the ElevenLabs Sound Effects API (`POST /v1/sound-generation`, `prompt_influence` 0.45) for `sayuru-j/yak-natum` at commit `996cfe3`.

## How audio works in the repo today
All sound is procedural. `scripts/autoload/game_manager.gd` synthesizes **4 cue IDs** into `AudioStreamWAV` at 22.05 kHz in `_ready()`:
```gdscript
for id in ["hit","guard","slash","menu"]:
```
`GameManager.sound(id)` plays `sounds[id]` on a temporary `AudioStreamPlayer`, applies the `sfx` volume and a random pitch of 0.89–1.08. The `music` setting exists (Settings → Audio → Music) but nothing plays music yet.

**Drop-in replacement:** put `hit.wav`, `guard.wav`, `slash.wav` and `menu.wav` in `res://assets/audio/` and load them in `GameManager._ready()` instead of synthesizing them:
```gdscript
for id in ["hit","guard","slash","menu"]:
	sounds[id] = load("res://assets/audio/%s.wav" % id)
```
Godot imports WAV as `AudioStreamWAV`, so no other code changes are needed. Every other file below is a **new cue** for events that currently make no sound. Each one needs a `sounds[id]` entry and a `GameManager.sound("...")` call at the hook listed.

## Files

| File | Cue / key | Where it maps in `sayuru-j/yak-natum` | Status |
|---|---|---|---|
| `hit.wav` | `hit` | `scripts/match.gd` ~L151: `GameManager.sound("guard" if blocked else "hit")` | Drop-in replacement |
| `guard.wav` | `guard` | `scripts/match.gd` ~L151, played when a strike is blocked | Drop-in replacement |
| `slash.wav` | `slash` | `scripts/match.gd` ~L129: `GameManager.sound("slash")` when `f.fsm.frame == f.move.startup_frames` (any attack becomes active) | Drop-in replacement |
| `menu.wav` | `menu` | `scripts/ui/base.gd` L58, `scripts/ui/ink_menu.gd` L24, `scripts/ui/ink_page.gd` L82: `b.pressed.connect(GameManager.sound.bind("menu"))` | Drop-in replacement |
| `slash_unarmed.wav` | swing, Angampora | Variant of `slash`; pick by `f.weapon.style == "unarmed"` at match.gd ~L129 | New |
| `slash_kastane.wav` | swing, Kastane | Variant of `slash`, `weapon.style == "kastane"` | New |
| `slash_kinissa.wav` | swing, Twin Kinissa | Variant of `slash`, `weapon.style == "kinissa"` (double swish) | New |
| `slash_lansa.wav` | thrust, Lansa | Variant of `slash`, `weapon.style == "lansa"` | New |
| `slash_keththa.wav` | swing, Keththa | Variant of `slash`, `weapon.style == "keththa"` (heavy whoosh) | New |
| `slash_ethunu.wav` | swing, Ethunu Kaduwa | Variant of `slash`, `weapon.style == "ethunu"` (whip whistle) | New |
| `slash_pandam.wav` | swing, Dual Pandam | Variant of `slash`, `weapon.style == "pandam"` (fire whoosh) | New |
| `hit_blade.wav` | weapon hit | Variant of `hit` when `move.animation_name in [light_neutral, light_forward, heavy_neutral, heavy_low]` (the `blade` check in `fighter.gd strike()`) | New |
| `hit_heavy.wav` | heavy hit | Variant of `hit` when `animation_name` begins with `heavy` or `f.devil_form` (the `hot` check at match.gd ~L135) | New |
| `hit_fire.wav` | Pandam burn hit | Variant of `hit` when `weapon.style == "pandam"` (applies `o.burn = 45`) | New |
| `throw.wav` | throw connect | `hit` path when `move.animation_name == &"throw_move"` (throws ignore guard) | New |
| `guard_break.wav` | Keththa guard break | `fighter.gd strike()`: `broken = blocked and weapon.style == "keththa" and move.animation_name == &"heavy_neutral"` | New |
| `knockdown.wav` | knockdown / body fall | When the victim enters `S.KNOCKDOWN` (`move.causes_knockdown` or guard break) | New |
| `jump.wav` | jump | `fighter.gd`: entering `S.JUMP` (~L147/L158) | New |
| `land.wav` | landing | `fighter.gd`: leaving `S.JUMP` when `position.y` returns to 0 | New |
| `round_start.wav` | `ROUND n` banner | `match.gd begin()`, `hud.display("ROUND "+...)` ~L56 | New |
| `fight_bell.wav` | `FIGHT!` banner | `match.gd` intro, `if wait==31: hud.display("FIGHT!")` ~L84 | New |
| `ko.wav` | `K.O.!` / finish | `match.gd` ~L182: `hud.display("TIME OVER" if time<=0 else "K.O.!")` | New |
| `devil_deal.wav` | Devil's Deal chosen | `scripts/story.gd` ~L123 `game.a.attune(choice==1)` when cursed; `dojo_home.gd fight(deal)` | New |
| `chani_bless.wav` | Chani blessing | `story.gd` ~L123 `attune(false)`; `fighter.gd attune(cursed)` sets `blessing = 1` | New |
| `yakku_form.wav` | Yakku / Devil Form | `fighter.gd set_devil(on)` / `attune()`; `devil_form` flag (bosses also `set_devil(boss())`) | New |
| `moonlit_shrine_ambience.ogg` | music/ambience loop | No music player exists yet; route to a Music bus driven by `GameManager.music` (home screen `dojo_home`, arenas) | New, loopable |
| `yak_bera_drums.ogg` | Yak Bera drum loop | No music player exists yet; fight music candidate, on the Music bus | New, loopable |

## Format
- Short SFX: WAV, PCM 16-bit, 44.1 kHz, mono. Leading silence is trimmed, trailing silence is trimmed, there's a 2 ms fade-in and 20 ms fade-out, and peaks are normalized to −1 dBFS.
- Loops: OGG Vorbis, 44.1 kHz, stereo. `yak_bera_drums.ogg` is cut on the beat (6.5 s, a whole number of drum phrases) with a 15 ms seam crossfade. `moonlit_shrine_ambience.ogg` (6.6 s) uses a 1 s equal-power crossfade. In Godot, enable **Loop** in the import settings.
- `raw/` holds the original ElevenLabs MP3 responses, plus the quiet first attempts that were regenerated (`*_try*_quiet.mp3`).
