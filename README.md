<h1 align="center">In the Wake of Rain</h1>

<p align="center"><em>The rain hides your footsteps. A drawn sword catches the moonlight.</em></p>

<p align="center">
  <img src="art/canal.png" alt="The Moonlit Canal stretches from a lantern-lit glasshouse to a watermill beneath a golden clock tower." width="100%">
</p>

<p align="center">
  <strong>✦ &nbsp; A 2D metroidvania in development &nbsp; ✦</strong>
</p>

You’re the courier in the red scarf. Across the Moonlit Canal, the mill windows are still lit. Seven gaps break up the stone path to the mill, and two guards walk the terraces. Leap over a guard as he winds up for a thrust, or draw your sword and strike before your boots touch stone.

<!-- Temporary navigation for visitors. -->
<a name="menu"></a>
<p align="center">
  <a href="#play-locally"><strong>▶ Play locally</strong></a> &nbsp; · &nbsp;
  <a href="#controls">Controls</a> &nbsp; · &nbsp;
  <a href="#gallery">Gallery</a> &nbsp; · &nbsp;
  <a href="#updates">Updates</a> &nbsp; · &nbsp;
  <a href="#workshop">Workshop</a>
</p>

---

## Play locally

**Playable prototype · 0.1.4** &nbsp; / &nbsp; Starting area — **The rainy street**

1. [Download the project ZIP](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/archive/refs/heads/main.zip) and extract it, or clone this repository.
2. In the Godot Project Manager, choose **Import** and select [`project.godot`](project.godot). The game was tested on Godot `4.8.stable.steam` (`6b1d9928d`).
3. Open the project and press <kbd>F5</kbd>. Neil starts at the house. Head right, jump up the steps and cross the gap. Practice on the wooden dummy, then walk into the glowing arch to enter the Moonlit Canal.

## Controls

| Action | Input |
| --- | --- |
| Walk | <kbd>A</kbd> / <kbd>D</kbd> or <kbd>←</kbd> / <kbd>→</kbd> |
| Run | Hold <kbd>Shift</kbd> while moving on the ground. A running jump keeps its speed. Pressing Shift in the air cannot start a sprint. |
| Jump | <kbd>Space</kbd>. Release early for a short jump. |
| Sword strike | Left-click on the ground or in midair. Click again during the swing or within 0.22 seconds afterward for a heavy follow-up. |
| Parry | Face the attacker and right-click. Neil can deflect one sword blow between 0.05 and 0.24 seconds after the click. A successful parry staggers any guard for 2.5 seconds. Each hit deals double damage during that time. |
| Roll | <kbd>C</kbd> on the ground. Each press that starts a roll randomly selects a fast, heavy or shoulder roll. All three evade attacks until the roll ends. |
| Crouch | Hold <kbd>Ctrl</kbd>. Move while crouched to take slow, quiet steps. |
| Dash | <kbd>V</kbd> |
| Dash attack | <kbd>V</kbd> + left click, or left-click during a dash |
| Climb a ladder | <kbd>W</kbd> / <kbd>S</kbd> or <kbd>↑</kbd> / <kbd>↓</kbd> |
| Catch a ledge | Hold toward the wall while falling. Press <kbd>Space</kbd> to climb or <kbd>Ctrl</kbd> to drop. Hold away and press <kbd>Space</kbd> to jump off. Release direction beside a wall to slide down. |
| Pause or resume | <kbd>P</kbd> |
| Return to the start of the current area | <kbd>R</kbd> keeps current HP and patrols. After death, press it after 0.8 seconds to respawn early. |

Neil starts with **5 HP**. Regular guards have **3 HP**. They can cross gaps and turn during a swing. Break line of sight to lose a patrol.

Look for **three gold shields** near the mill and bridge. These guards have **15 HP** and super armor. Ordinary hits cannot interrupt their attacks. A timed parry can. If the third strike connects, it knocks Neil back and shakes the camera for 0.3 seconds.

Falling into the water costs **1 HP**, even during a roll. You return to your last platform unless you lose your final hit point. When Neil loses his last HP, a message explains his death. Defeated guards return only when Neil respawns.

## Gallery

<p align="center">
  <a href="docs/first-patrol.png"><img src="docs/first-patrol.png" width="49%" alt="The courier faces the first patrol beneath the glasshouse lanterns."></a>
  <a href="docs/sword-strike.png"><img src="docs/sword-strike.png" width="49%" alt="The courier lands a sword strike as the guard flashes white."></a>
</p>

<p align="center"><em>Moonlit Canal · The first patrol and the moment of impact. Select a frame to see it at full size.</em></p>

## Updates

<!-- Add one English paragraph per game version here, newest first. -->

### 0.1.4 · Cloth in motion

Neil’s coat and scarf now fold close to his body when his back meets the stones. Both pieces trail behind him as he regains his footing. All three rolls retain their original speed and reach.

### 0.1.3 · From the doorstep to the canal

Neil now steps out onto a rain-soaked street in a long teal coat and an ivory scarf. Jump the stone steps, clear the gap and test your sword on the wooden dummy. Walk through the blue portal to reach the Moonlit Canal with your remaining HP. Each of the three rolls now has 20 poses, with a gradual chin tuck and separate arm and leg movements. The dodge still lasts a third of a second.

### 0.1.2bba Fix 0.1 · Three ways to roll

Neil now chooses one of three rolls at random each time you dodge. The fast roll has a quick exit, the heavy roll brings him back up on one knee, and the shoulder roll carries him diagonally across his back. Each animation has eight poses. In the fourth, Neil tucks his chin to his chest as he rolls onto his shoulder. All three cover the same distance in a third of a second and keep the original dodge timing.

### 0.1.2bba · Above the ridge

Stand still by the canal and watch two banks of clouds drift across the moon. Its turquoise halo fades into the sky above the peaks, and the reflection disappears behind the trees and rooftops that hide the moon. The distant hills now meet the river. Neil tucks his head and rolls over his shoulder in 12 new frames, with the same speed, distance and time to dodge.

### 0.1.2aab · Fix 1 · A moment to strike

Parry a guard and watch the blade fly up. Even an armored guard steps back and drops to one knee, leaving 2.5 seconds for double damage. Guards now match their stride to the ground and climb ladders 25% slower than Neil. Neil rolls over his shoulders, brakes after a sprint and catches the new stone lips with both hands. Start a sprint before jumping to carry your speed. In the darker valley, trees and rooftops hide the moon and its reflection fades with it. Press P to pause or resume.

### 0.1.2aab · Steel in the rain

Left-click to swing Neil’s sword with both hands, then click again for a heavy follow-up. Allow a moment to recover, or face an incoming blow and right-click to parry. Listen for the softer steps when you crouch along the uneven stones. The falls, island, glasshouse and old town shift slightly against the mountains as you move, and the water ripples on its own. Defeated guards stay gone until your next life. When you lose your last hit point, a red message on a brushstroke tells you how you died.

### 0.1.2aaa · The white scarf

Neil returns in the original hand-drawn style, now wearing a white scarf. Practice each swing on the target by the waterfall, then put two right clicks together for a combo. Guards move 30% slower and jump lower. Three armored guards at the mill and bridge can fight through your hits. Watch for the raised blade and roll through the third strike.

### 0.1.1aac · From the falls to the gate

The waterfall, orangery, mill, bridge and gate now form one continuous route. Sprint across long terraces, catch ledges and climb ladders with the newly animated pixel-art courier. Guards chase you beyond their posts, jump gaps and turn to follow you through two different sword combos. Slide to dodge, then counter with a dash attack. The hidden underwater ledge is gone, and falling into the canal now costs one health segment.

### [0.1.0ab](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/commit/d1b2d8169a3a1b36a968b43177d1581c791d0e8a) · The first patrol

Two guards now patrol the canal, chase the courier and return to their posts if you get away. You can strike on the ground or in midair. Each hit briefly freezes the action, knocks the target back and sends sparks flying. A flash and a small camera shake mark the impact. The HUD tracks your health, and the waterline stays level as the camera follows your jumps.

### [0.1.0aa](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/commit/39b7cc6cc1e85b6f1e866c884726a849496779fe) · Moonlit Canal

The first playable build opened a route across eight stone terraces. A smooth camera followed the courier from the glasshouse to the mill. A short grace period let you jump just after leaving a ledge, and the game remembered a jump pressed just before landing. Missing a platform brought you back to the last one you reached.

## Workshop

<details>
<summary><strong>Scenes, animation and tuning</strong></summary>

- [Player](player/player.tscn) uses `CharacterBody2D`. Adjust speed, acceleration, braking, gravity, coyote time and jump buffering in the Inspector.
- Open [Neil’s rig](player/rig/neil_rig.tscn) to edit the 19 painted pieces in [art/neil_parts](art/neil_parts). Each joint rotates around its parent. Near and far describe the two sides as seen by the camera. Keep the node names when swapping textures and adjust the sprite offset to place the joint. The sword follows the near hand. [Pose code](player/rig/neil_rig.gd) drives the limbs and [roll curves](player/rig/roll.gd) set the 20 poses at 60 physics ticks per second.
- To review a roll, open the rig scene and press <kbd>F6</kbd>. Choose the clip and playback speed in the Inspector under **Standalone roll preview**. Set the speed to zero to inspect a single frame from 0 to 19. Preview settings only apply when running the rig scene by itself.
- The hidden [original sprite](player/neil.tres) controls action timing and foot contacts. [Footsteps](player/footsteps.gd) play on the frames where a boot meets the ground. [Sword timing](player/player.gd) controls the active frames of each swing. Adjust the time between clicks on the [Combo component](player/combo.gd).
- [The street](world/approach.tscn) has separate house and city layers, five collision surfaces and a one-way portal. The six light masks come from the blue Pixramen Valley portal. Tune scroll speed on the stage and the crossing threshold on the portal. A fall costs one HP and returns Neil to the last safe landing. The canal becomes the current area after the crossing.
- [Guard](combat/guard.tscn) exposes patrol radius, detection range, chase distance, stagger duration and ladder speed ratio in the Inspector.
- [Moonlit Canal](world/canal.tscn) brings together the characters, platforms, camera, scenery, rain and water. The waterline sits at world coordinate `Y = 619`. Tune the moon position, radius, halo, cloud speeds, background blur and each landmark’s horizontal travel on [Panorama](world/panorama.gd) and adjust the rough surface on [Stone](world/stone.gd).
- [Terraces](world/terraces.tscn) contains an editable `TileMapLayer` with collision shapes. **Running [the terrain builder](world/build.gd) overwrites manual edits to this scene.**

The playable character uses the original painted artwork and new movement poses. The earlier pixel-art experiment and its generator are archived for reference. Animation reference by [Clembod](https://clembod.itch.io/). The reference sprite pack is not included.

</details>

<details>
<summary><strong>Run the movement and combat tests</strong></summary>

After importing the project, run these commands from the project root with the Godot executable on your path.

```sh
godot --headless --fixed-fps 60 --script tests/movement.gd
godot --headless --fixed-fps 60 --script tests/combat.gd
godot --headless --fixed-fps 60 --script tests/canal_update.gd
godot --headless --fixed-fps 60 --script tests/fixes.gd
godot --headless --fixed-fps 60 --script tests/approach.gd
```

The street test checks the new poses, jumps, training dummy, checkpoint and HP transfer. The movement test crosses all 23 terrain changes in both directions and checks coyote time, jump buffering, short jumps, ladders, ledge grabs and water damage. The combat test checks pursuit, retreat, click timing, dash attacks, rolls, super armor, the third strike, death and respawning. The canal test checks layer boundaries, footstep timing, parries, recovery, death messages and patrol persistence. The fixes test checks the original timing tracks for all three rolls in both directions, travel distance, invulnerability, the mountain skyline, cloud motion, pause and moon occlusion.

</details>

[↑ Back to the menu](#menu)

## For playtesters

**[Download the Windows x64 playtest · 0.1.4 (ZIP)](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/releases/download/v0.1.4/In-the-Wake-of-Rain-0.1.4-Windows-x64.zip)**

Extract the entire ZIP, then run `InTheWakeOfRain.exe`. You can play without installing Godot or Steam.

Try several rolls in both directions. The same animation can appear twice in a row. Check that all three cover the same distance on flat ground and protect Neil until the roll ends. If something goes wrong, [report it on GitHub](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/issues/new) with your Windows version, the build number and the steps to reproduce it.

<details>
<summary>Verify the ZIP (SHA-256)</summary>

[Download the checksum](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/releases/download/v0.1.4/In-the-Wake-of-Rain-0.1.4-Windows-x64.zip.sha256) and compare it with the SHA-256 hash of the ZIP.

</details>
