# Gilla Owner Panel — Godot 4

This repository contains a Godot 4 XR starter project with the Gilla player model, a tracked XR rig, a wrist-mounted owner panel, avatar cycling, basic Fly / No Clip modes, and a trusted .pck resource-pack importer.

## Included

- gilla_player_model.glb is loaded as the first avatar.
- Add more .glb files to the project root to make them appear in Previous / Next Model.
- Left and right XR controller nodes and an XR camera are included in the scene.
- Wrist panel is parented to the left controller.
- Menu toggles through the Input Map action named menu.
- Touch a menu button with the right controller while holding the xr_right_trigger action.
- Fly and No Clip are connected to the player rig.
- Trusted .pck files can be copied into the app's user://mods folder and loaded.

## Godot setup

1. Open this repository as a Godot 4 project.
2. Open Project > Project Settings > Input Map.
3. Add menu and bind it to the left controller button you want to use to show/hide the panel. You can also bind a keyboard key for desktop testing.
4. Add xr_right_trigger and bind it to the right controller trigger.
5. Add move_left, move_right, move_forward, and move_back for desktop testing. Add move_up and move_down if you want keyboard vertical movement.
6. Configure OpenXR and the Quest controller action map for the target runtime. OpenXR is disabled in the project by default so the project can be inspected without an XR runtime.
7. Run the project with a working OpenXR runtime and verify controller tracking and button action names.

## Important limitations

- This is a starter implementation and has not been run or tested on a Quest headset. Controller action names and file-picker access vary by runtime and must be verified.
- The default scene uses a simple capsule collision body and a basic stick-movement controller. It is not Gorilla Tag arm-swing locomotion.
- The owner panel's owner_enabled setting is a local development switch, not secure multiplayer authentication. A real multiplayer owner system must validate permissions on the server.
- No Clip disables the player rig's collision shapes while enabled. Fly uses vertical input from the right thumbstick and still collides with the world.
- Godot resource packs are not a safe sandbox. Only import .pck files you trust. A loaded pack cannot be unloaded during the current session; restart the game to apply or remove pack files.
- ZIP files and arbitrary mod scripts are not supported.
- Android / Quest file picker permissions and access to external files may be restricted by the runtime.

## Quest installation

This repository does not bypass Meta parental controls, Developer Mode restrictions, or APK installation requirements. A Godot OpenXR game normally needs a Quest-compatible native build and an installation method permitted for the account and device.
