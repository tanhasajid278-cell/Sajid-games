# SAJID LIFE: OPEN WORLD - The CEO Edition

Original, offline 3D MVP for Android by SAJID GAME STUDIO.

## Included

- Compact SAJID CITY with roads, districts, buildings, street lights, and pedestrians
- Original, offline SAJID CEO humanoid assembled from optimized procedural 3D meshes
- Hierarchical 20-bone humanoid rig, expressive face details, center-parted hair, short beard, and silver watch
- Procedural idle, walk, run, jump, turn, vehicle-entry, and vehicle-exit motion
- Three switchable CEO outfits, with the black signature suit as the default
- Character movement, running, jumping, camera follow, and mobile joystick
- Enterable and drivable luxury sedan
- First mission reward loop
- Local versioned JSON saves
- Mobile HUD and main menu
- Headless Godot smoke test
- GitHub Actions ARM64 debug APK export

## Character

SAJID is a fully original character generated in-game from low-poly 3D meshes
and local PBR materials. The model has no photograph, internet, or external
asset dependency. Its mesh detail is deliberately limited for mobile rendering;
it is a custom stylized game character, not a photoreal scan or mocap actor.
The signature black suit, formal shirt, silver wristwatch, and gold crown
emblem are the default. Use the HUD's OUTFIT button to cycle through the
signature suit, black luxury casual, and formal business looks.

## Run in Godot

```bash
./tools/godot --editor --path .
./tools/godot --headless --path . --script res://tests/smoke.gd
```

Desktop controls: W/A/S/D move or drive, Shift run, Space jump, E enter/exit,
and the HUD OUTFIT button changes the character's outfit.
Right mouse drag rotates the camera.

## Android build

The repository includes Godot export presets and an Actions workflow. Local
export with an installed Android SDK:

```bash
./tools/godot --headless --path . --install-android-build-template --export-debug "Android" build/SAJID-LIFE-OPEN-WORLD.apk
```

Package ID: `com.sajidgamestudio.sajidlife`

The APK is an unsigned debug build if no release signing key is configured.
