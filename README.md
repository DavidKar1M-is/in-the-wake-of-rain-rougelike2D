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

**Playable prototype · 0.1.0ab** &nbsp; / &nbsp; Starting area — **Moonlit Canal**

1. [Download the project ZIP](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/archive/refs/heads/main.zip) and extract it, or clone this repository.
2. In the Godot Project Manager, choose **Import** and select [`project.godot`](project.godot). The game was tested on Godot `4.8.stable.steam` (`6b1d9928d`).
3. Open the project and press <kbd>F5</kbd>. The courier starts under the glasshouse lanterns.

## Controls

| Action | Input |
| --- | --- |
| Run | <kbd>A</kbd> / <kbd>D</kbd> or <kbd>←</kbd> / <kbd>→</kbd> |
| Jump | <kbd>Space</kbd>, <kbd>W</kbd> or <kbd>↑</kbd>. Release early for a shorter jump. |
| Swing your sword | <kbd>J</kbd> or left click, on the ground or in midair |
| Restart the level | <kbd>R</kbd> |

You have **5 HP** and each guard has **3 HP**. Face the guard before you swing. Only frames four and five deal damage, and each swing can hit a target just once. If you need room, draw the guard away from his post until he turns back.

Fall into the canal and you’ll return to your last platform with your remaining health. Lose your last hit point and the level restarts.

## Gallery

<p align="center">
  <a href="docs/first-patrol.png"><img src="docs/first-patrol.png" width="49%" alt="The courier faces the first patrol beneath the glasshouse lanterns."></a>
  <a href="docs/sword-strike.png"><img src="docs/sword-strike.png" width="49%" alt="The courier lands a sword strike as the guard flashes white."></a>
</p>

<p align="center"><em>Moonlit Canal · The first patrol and the moment of impact. Select a frame to see it at full size.</em></p>

## Updates

<!-- Add one English paragraph per game version here, newest first. -->

### [0.1.0ab](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/commit/d1b2d8169a3a1b36a968b43177d1581c791d0e8a) · The first patrol

Two guards now patrol the canal, chase the courier and return to their posts if you get away. You can strike on the ground or in midair. Each hit briefly freezes the action, knocks the target back and sends sparks flying. A flash and a small camera shake mark the impact. The HUD tracks your health, and the waterline stays level as the camera follows your jumps.

### [0.1.0aa](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/commit/39b7cc6cc1e85b6f1e866c884726a849496779fe) · Moonlit Canal

The first playable build opened a route across eight stone terraces. A smooth camera followed the courier from the glasshouse to the mill. A short grace period let you jump just after leaving a ledge, and the game remembered a jump pressed just before landing. Missing a platform brought you back to the last one you reached.

## Workshop

<details>
<summary><strong>Scenes, animation and tuning</strong></summary>

- [Player](player/player.tscn) uses `CharacterBody2D`. Adjust speed, acceleration, braking, gravity, coyote time and jump buffering in the Inspector.
- [Courier animations](player/courier.tres) cover idle, run, jump and fall. [Sword timing](player/player.gd) controls the active frames of each swing.
- [Guard](combat/guard.tscn) exposes patrol radius, detection range and chase distance in the Inspector.
- [Moonlit Canal](world/canal.tscn) brings together the characters, platforms, camera, scenery, rain and water. The waterline sits at world coordinate `Y = 619`.
- [Terraces](world/terraces.tscn) contains an editable `TileMapLayer` with collision shapes. **Running [the terrain builder](world/build.gd) overwrites manual edits to this scene.**

The default courier is included. To use the optional Pixramen knight, place the original `dark-knight-*.png` sheets for `idle`, `run`, `jump`, `falling` and `normal-combo-a` in `assets/pixramen-valley-asset-pack-v2/dark-knight/spritesheets/1x/`. Then enable **Use Original Knight** on the Player node. The Pixramen pack is distributed separately.

</details>

<details>
<summary><strong>Run the movement and combat tests</strong></summary>

After importing the project, run these commands from the project root with the Godot executable on your path.

```sh
godot --headless --fixed-fps 60 --script tests/movement.gd
godot --headless --fixed-fps 60 --script tests/combat.gd
```

The movement test crosses all seven gaps in both directions and checks coyote time, jump buffering, short jumps and water recovery. The combat test checks pursuit, retreat, attack timing, knockback, death, respawning and the fixed waterline.

</details>

[↑ Back to the menu](#menu)

## For playtesters

**[Download the Windows x64 playtest · 0.1.0ab (ZIP, 42.7 MiB)](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/releases/download/v0.1.0ab/In-the-Wake-of-Rain-0.1.0ab-Windows-x64.zip)**

Extract the entire ZIP, then run `InTheWakeOfRain.exe`. You can play without installing Godot or Steam.

Try crossing the Moonlit Canal in both directions. Check whether the water stays level when you jump, then try hitting a guard on the ground and in midair. If something goes wrong, [report it on GitHub](https://github.com/DavidKar1M-is/in-the-wake-of-rain-rougelike2D/issues/new) with your Windows version, the build number and the steps to reproduce it.

<details>
<summary>Verify the ZIP (SHA-256)</summary>

`dda11b2f51bda9ddc45bc551b0b9dd6f4d8f5bf8b1427b6fae777b649191d952`

</details>
