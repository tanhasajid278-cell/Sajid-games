# SAJID LIFE: OPEN WORLD - The CEO Edition

Original, offline 3D MVP for Android by SAJID GAME STUDIO.

## Included

- Compact SAJID CITY with roads, districts, buildings, street lights, and pedestrians
- Replaceable SAJID CEO-style primitive character (temporary while reference photo is absent)
- Character movement, running, jumping, camera follow, and mobile joystick
- Enterable and drivable luxury sedan
- First mission reward loop
- Local versioned JSON saves
- Mobile HUD and main menu
- Headless Godot smoke test
- GitHub Actions ARM64 debug APK export

## Reference photo

Place the user's primary photograph at:

`assets/reference/sajid_ceo_reference.jpg`

The repository currently does not contain this file. The in-game temporary
character is not a facial reconstruction and must not be described as one.

## Run in Godot

```bash
./tools/godot --editor --path .
./tools/godot --headless --path . --script res://tests/smoke.gd
```

Desktop controls: W/A/S/D move or drive, Shift run, Space jump, E enter/exit.
Right mouse drag rotates the camera.

## Android build

The repository includes Godot export presets and an Actions workflow. Local
export with an installed Android SDK:

```bash
./tools/godot --headless --path . --install-android-build-template --export-debug "Android" build/SAJID-LIFE-OPEN-WORLD.apk
```

Package ID: `com.sajidgamestudio.sajidlife`

The APK is an unsigned debug build if no release signing key is configured.
