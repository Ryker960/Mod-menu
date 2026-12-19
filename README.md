# Gilla Owner Panel — Godot 4

A Godot 4 XR starter project containing the Gilla avatar, a tracked XR player rig, a left-wrist owner panel, Fly / No Clip controls, avatar cycling, and a resource-pack mod manager.

## Included

- gilla_player_model.glb loads as the initial avatar.
- Add more .glb files to the project root for Previous / Next Model.
- Left and right XRController3D nodes and an XRCamera3D are in the scene.
- The menu is attached to the left controller and uses right-controller touch plus trigger.
- Fly and No Clip are connected to the supplied player rig.
- Trusted .pck files can be imported, listed, enabled, disabled, and uninstalled.
- Disabled and uninstalled packs are removed from the active pack folders, but Godot cannot unload an already-loaded resource pack during the current session. Restart to fully apply those changes.

## Input Map setup

In Project > Project Settings > Input Map, add:
- menu — bind to the controller button used to show/hide the wrist panel.
- xr_right_trigger — bind to the right controller trigger action.
- For desktop testing: move_left, move_right, move_forward, move_back, move_up, and move_down.

OpenXR is disabled in project.godot so the project can be opened for desktop inspection. Enable and configure OpenXR for the target headset and verify the controller action names in your OpenXR action map.

## Owner access

In single-player, owner_enabled controls whether the local panel is available. In multiplayer, the panel checks Godot node multiplayer authority. The server must assign node authority to the intended owner peer; do not let clients choose their own authority. This UI check is not a complete server-side permission system: every privileged multiplayer action must also be validated on the server.

## Limitations

- This project has not been run or tested on a Quest headset. File picker access and controller action bindings vary by runtime.
- The included movement is basic thumbstick movement, not Gorilla Tag arm-swing locomotion.
- PCK files are not sandboxed. Only load resource packs from sources you trust.
- ZIP mods and arbitrary script execution from downloaded mod files are not supported.
- A loaded PCK cannot be unloaded in the current session. Disable/uninstall changes fully take effect after restarting the game.
- A Godot OpenXR game normally needs a Quest-compatible native build and a permitted installation method. This repository does not bypass Meta parental controls, Developer Mode restrictions, or APK installation requirements.
