# Dance of the Devils (Yak Natum)

Open **build/Yak Natum.exe** on Windows x64, install **build/YakNatum.apk** on Android ARM64, or open **project.godot** in Godot 4.8 and press F5. The APK is debug signed. The older Ashen Gate builds predate the campaign.

In **Settings**, switch **Unlimited FPS** on to remove the 60 FPS render cap and request VSync off. Actual frame rates depend on hardware and the operating system. Combat always runs at 60 physics ticks per second. Fullscreen and windowed play adapt automatically to the display proportions.

Select **Story** at the Moonlit Shrine. The prologue leads to 14 best-of-three matches. Each victory saves your checkpoint. Select your unlocked story weapon on the encounter screen. The Armory controls the separate Duel and Training loadout.

Chani grants silver-blue trails, one frame faster startup and one less chip damage taken per block. Starting with encounter two, the cursed option adds crimson trails, 30% more direct damage dealt, two extra chip damage, four extra recovery frames and 20% more direct damage taken. The choice persists through retries. Refuse every offer for Pure Dawn. Any acceptance leads to Eclipse Dawn. After the ending you can replay by selecting New journey.

On touchscreens, drag the left thumbstick sideways to walk, up to jump or down to crouch. Use an upward diagonal to jump forward or back. Hold away to guard, or down and away to guard low. Use the right buttons to attack while moving. Release the stick to center it. The upper pause button opens the match menu. On desktop use the keyboard.

| Action | Keys |
| --- | --- |
| Walk | A / D or left / right arrows |
| Jump | W or Space |
| Crouch | S |
| Light / advancing strike | J / forward + J |
| Heavy / low sweep | K / S + K |
| Kick | L |
| Throw | U or J + K at close range |
| Jump attack | Strike while airborne |
| Guard / low guard | Hold away / hold away + S |
| Pause | Esc |
| Training hitboxes / dummy | F1 / F2 |

Try **J → forward + J → K** at close range with the Kastane. Press each follow-up as the previous strike lands. A standing guard covers high and mid attacks. A low guard covers low and mid attacks. Throws beat guards.

## Seven weapons

All seven are available in the Armory for Duel and Training. The story weapon button cycles through your unlocks.

| Weapon | Story availability | Tactic |
| --- | --- | --- |
| Angampora | Start | Light into Kick, or throw up close |
| Lansa | Watchman | Poke with Light and sweep from outside sword range |
| Twin Kinissa | Kalu Yaka | Four fast lights up close |
| Dual Pandam | Fire Dancer | Light into Sweep into Light. Fire refreshes a nonlethal three-tick burn |
| Kastane | Riri Yaka | Forward Light intercepts jumps |
| Ethunu Kaduwa | Maha Kola Sanniya | Control the far edge. Close blocks add 16 recovery frames |
| Keththa | Last Sentinel | Heavy knocks down even through a guard |

Mahasona also unlocks the family Kastane with a 25% direct damage bonus.

## Development

Run `godot --headless --script tests/story.gd` for campaign progression and `godot --headless --script tests/regression.gd` from the project directory with the Godot executable on PATH. For Windows export, install the matching release templates and use the Windows preset.

The frame controller runs at 60 Hz. Move resources specify attack windows and cancel routes. Hit detection samples the Area3D boxes directly on the current simulation tick. Training advantage is measured from the first active frame. Tied rounds replay without a point. The armory discovers weapon resources under resources/weapons. The rig builds body parts at runtime, so use F5 to see the complete arena.

The arena, fighters, effects and sound are procedural. Typography uses system fonts with fallback. See **build/Duel.png** for a captured frame.