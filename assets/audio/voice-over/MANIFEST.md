# Dance of the Devils (Yak Natum) — Story Voiceover Pack

Source text: `sayuru-j/yak-natum` @ commit `996cfe3` (scripts/story.gd, scripts/ui/dojo_home.gd, scripts/ui/results_screen.gd). Every line is the exact on-screen text, unchanged.

## Generation

- **Voice:** Ranbir – Deep and Dramatic Storyteller (`MgKG6W05zBkvXijkNguO`), used for all 25 clips so the first-person narration stays cohesive. Quoted devil/mask lines are read by the same narrator.
- **Model:** `eleven_multilingual_v2`, raw `mp3_44100_128`
- **Settings:** stability 0.45, similarity_boost 0.78, style 0.35, speaker boost on; neighbouring beats passed as `previous_text`/`next_text` for consistent pacing
- **Output:** Ogg Vorbis, mono, 44.1 kHz, q6; leading/trailing silence trimmed (≈50 ms head, ≈150 ms tail kept); peak normalized to −1 dBFS
- **Raw MP3s:** `raw/`

**25 clips, 225.5 s total.**

## Files

| File | Source key | Shown in | Duration | Text |
|---|---|---|---|---|
| `00_prologue_1.ogg` | story.gd INTRO[0] | dojo_home.gd chapter(): prologue page 1 of 4 (story.page==0) | 15.42 s | Ten years ago, Father kept the devils he captured behind seals in his room. One spoke to me in a dream. ‘Just lift the paper. I want to see the Sun.’ I did. |
| `01_prologue_2.ogg` | story.gd INTRO[1] | dojo_home.gd chapter(): prologue page 2 of 4 (story.page==1) | 10.88 s | He killed the Guardian of Rivi and stole the Sun. Chani’s Guardian drove him back before he could steal the Moon. Night settled over our island. |
| `02_prologue_3.ogg` | story.gd INTRO[2] | dojo_home.gd chapter(): prologue page 3 of 4 (story.page==2) | 11.37 s | In their desperation, people took the Devil’s Deal in their sleep. They woke with strange faces and tore down Father’s other seals. One of the freed devils killed him. |
| `03_prologue_4.ogg` | story.gd INTRO[3] | dojo_home.gd chapter(): prologue page 4 of 4 (story.page==3) | 11.67 s | Chani’s Guardian took me in. For ten years we trained by the light of a single oil lamp. Tonight she hands me Father’s book of seals. ‘Bring them home.’ |
| `04_encounter_01_the_reaper.ogg` | story.gd BOUTS[0][3] ("The Reaper") | dojo_home.gd chapter(): encounter screen, story.step==0 | 8.95 s | A farmer stands knee-deep in his field. ‘He promised rain,’ he says. His sickle rises. |
| `05_encounter_02_the_watchman.ogg` | story.gd BOUTS[1][3] ("The Watchman") | dojo_home.gd chapter(): encounter screen, story.step==1 | 7.89 s | A watchman bars the flooded lane. His staff beats out a warning long after the village has gone silent. |
| `06_encounter_03_the_knife_seller.ogg` | story.gd BOUTS[2][3] ("The Knife Seller") | dojo_home.gd chapter(): encounter screen, story.step==2 | 5.12 s | Two blades gleam beneath the last torch. A shadow moves behind their owner. |
| `07_encounter_04_kalu_yaka.ogg` | story.gd BOUTS[3][3] ("Kalu Yaka") | dojo_home.gd chapter(): encounter screen, story.step==3 | 5.67 s | The Shadow Stalker sinks low in the reeds. Watch for quick rushes and sweeps. |
| `08_encounter_05_the_fire_dancer.ogg` | story.gd BOUTS[4][3] ("The Fire Dancer") | dojo_home.gd chapter(): encounter screen, story.step==4 | 5.58 s | A dancer steps through the burning arch. Each turn tightens the devil’s hold. |
| `09_encounter_06_the_drummer.ogg` | story.gd BOUTS[5][3] ("The Drummer") | dojo_home.gd chapter(): encounter screen, story.step==5 | 5.02 s | The Yak Bera falls silent. Its keeper takes up a staff. |
| `10_encounter_07_riri_yaka.ogg` | story.gd BOUTS[6][3] ("Riri Yaka") | dojo_home.gd chapter(): encounter screen, story.step==6 | 4.67 s | The Blood Demon draws a crimson blade. Even a guarded blow draws blood. |
| `11_encounter_08_the_false_student.ogg` | story.gd BOUTS[7][3] ("The False Student") | dojo_home.gd chapter(): encounter screen, story.step==7 | 5.71 s | The first acolyte bows exactly as I do. Even my old teacher’s limp is there. |
| `12_encounter_09_the_long_reach.ogg` | story.gd BOUTS[8][3] ("The Long Reach") | dojo_home.gd chapter(): encounter screen, story.step==8 | 4.98 s | The second acolyte strikes from the far end of the hall. Close the distance. |
| `13_encounter_10_maha_kola_sanniya.ogg` | story.gd BOUTS[9][3] ("Maha Kola Sanniya") | dojo_home.gd chapter(): encounter screen, story.step==9 | 8.30 s | The Lord of Masks chooses a new face each round. First the trickster, then the bruiser, then the spear. |
| `14_encounter_11_the_pale_guard.ogg` | story.gd BOUTS[10][3] ("The Pale Guard") | dojo_home.gd chapter(): encounter screen, story.step==10 | 6.30 s | A cursed swordsman stands beside an open grave. Father’s name is carved on the stone. |
| `15_encounter_12_the_last_sentinel.ogg` | story.gd BOUTS[11][3] ("The Last Sentinel") | dojo_home.gd chapter(): encounter screen, story.step==11 | 3.96 s | Beyond the last grave, a sentinel guards the climb to the peak. |
| `16_encounter_13_mahasona.ogg` | story.gd BOUTS[12][3] ("Mahasona") | dojo_home.gd chapter(): encounter screen, story.step==12 | 7.44 s | My father’s killer raises his weapon. His reach is enormous. Wait for the swing to pass. |
| `17_encounter_14_the_dream_devil.ogg` | story.gd BOUTS[13][3] ("The Dream Devil") | dojo_home.gd chapter(): encounter screen, story.step==13 | 8.63 s | ‘You opened the door once. Open it again.’ The voice is unchanged. A second shadow moves before he strikes. |
| `18_after_act_1_village_of_the_desperate.ogg` | story.gd AFTER[0] | results_screen.gd story_win(): boss of act 1 sealed ("Mask sealed") | 12.99 s | The sickles fall. For the first time in years, the village sleeps without dreaming. A child points across the flooded fields. ‘The others went where the drums are.’ |
| `19_after_act_2_the_blood_tovil.ogg` | story.gd AFTER[1] | results_screen.gd story_win(): boss of act 2 sealed ("Mask sealed") | 12.78 s | Riri’s blood hisses on the coals. Each drumbeat draws fire from Rivi to burn away the strength of Chani’s Guardian. The rhythm leads to the old Walawwa. |
| `20_after_act_3_hall_of_eighteen_masks.ogg` | story.gd AFTER[2] | results_screen.gd story_win(): boss of act 3 sealed ("Mask sealed") | 11.10 s | ‘I remember those little hands lifting the seal,’ the last mask whispers. ‘You want a name? Mahasona killed your father. He waits at Sohona.’ |
| `21_after_act_4_the_graveyard_gate.ogg` | story.gd AFTER[3] | results_screen.gd story_win(): boss of act 4 sealed ("Mask sealed") | 10.83 s | Mahasona falls. I find Father’s blessed Kastane beneath his burial cloth. One stroke cuts through the barrier. A path opens to Eclipse Peak. |
| `22_victory_non_boss.ogg` | results_screen.gd literal | results_screen.gd story_win(): non-boss encounter won | 4.27 s | The deal is broken. Another islander wakes from the nightmare. |
| `ending_pure_dawn.ogg` | story.gd AFTER[4] + dojo_home.gd Pure Dawn suffix | dojo_home.gd chapter(): story.complete() and not story.dealt | 16.17 s | I close the seal with my own hands. The chains break. For the first time in ten years, the sea catches the light of Rivi. My shadow falls behind me. It is mine alone. At the shrine, my teacher finally blows out the lamp. |
| `ending_eclipse_dawn.ogg` | story.gd AFTER[4] + dojo_home.gd Eclipse Dawn suffix | dojo_home.gd chapter(): story.complete() and story.dealt | 19.73 s | I close the seal with my own hands. The chains break. For the first time in ten years, the sea catches the light of Rivi. In the reflection, a dark ring holds fast. From inside my own shadow I hear a familiar voice. ‘A deal is a deal.’ |

## Godot 4 wiring notes

- Copy the `.ogg` files to e.g. `res://assets/audio/voice/`. Import as `AudioStreamOggVorbis` (Loop off).
- Add a dedicated `AudioStreamPlayer` (e.g. bus `Voice`) in `GameManager` so voiceover volume can follow a separate slider from SFX.
- `scripts/ui/dojo_home.gd` → `chapter()`: play the prologue clip for `story.page` (0–3) while `story.page < story.INTRO.size()`; play `04…17_encounter_*` for `story.step` (0–13) on the encounter screen; when `story.complete()`, play `ending_eclipse_dawn.ogg` if `story.dealt`, else `ending_pure_dawn.ogg`.
- `scripts/ui/results_screen.gd` → `story_win(cleared, chapter)`: if `cleared`, play `18…21_after_act_*` for `chapter` 0–3 (the final boss skips this screen and goes straight to the ending); otherwise play `22_victory_non_boss.ogg`.
- Stop the current voice clip when the player presses Continue / Fight / Shrine, or when the page changes.
- Not voiced: the Devil's Deal / Chani choice labels on the encounter screen ("Chani • 1 frame faster…", "Deal • Deal 30% more…", "Cursed +2 chip…") are UI stat text, not narration, and the repo has no separate Devil's Deal dialogue.
