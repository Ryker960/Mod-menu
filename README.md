# Gilla Owner Panel (Godot 4)

A Godot 4 starter project containing the uploaded Gilla player model, a basic XR player rig, and a left-hand owner-panel prototype.

## Included in this version

- Loads `gilla_player_model.glb` from the project root as the initial avatar. The wrist menu has PREVIOUS PLAYER and NEXT PLAYER buttons; add more `.glb` avatar files to the project root (or change `model_folder` in `player_rig.gd`) and they will be included in the cycle.
- Adds an `XROrigin3D`, tracked head camera, and left/right `XRController3D` nodes.
- Adds a basic `CharacterBody3D` movement script. It reads the left controller's `primary` vector2 action when available.
- Adds No Clip and Fly movement modes, plus the wrist-panel prototype.
- Keeps a keyboard movement fallback in the player script, if you add the matching Input Map actions.

## Important setup

This is **not yet a tested Quest build**. Open the project in Godot 4.x:

1. Open `scenes/main.tscn` and check that the imported player model's scale and facing direction look right. The GLB's exact proportions have not been verified in the editor. The model selector currently scans only the configured folder's top level, not subfolders.
2. Enable the OpenXR plugin/runtime for your Quest target and configure the controller action map. The project keeps OpenXR disabled by default so it can still be opened for desktop inspection.
3. Add an Input Map action called `menu` and bind it to the controller button you want to open/close the panel.
4. Add `xr_right_trigger` and bind it to the right controller trigger. The right controller must touch a menu button to activate it.
5. Configure the OpenXR `primary` Vector2 action for the left thumbstick (and the right thumbstick if you want vertical fly input).

The scene script auto-finds the hand controllers and player body; you should not need to drag those references into the Inspector for this supplied scene.

## No Clip and Fly

The player movement script reads `gilla_fly_enabled` and `gilla_noclip_enabled` metadata from the player body. These are basic prototype movement modes, not polished Gorilla Tag arm-swing locomotion. You will still need to tune movement and test collision behavior in the actual level.

## Owner access and mods

The `owner_enabled` setting is only a local prototype switch. It is **not secure owner authentication** and should not be treated as protection in a multiplayer game.

The importer accepts trusted Godot `.pck` resource packs. It does not support arbitrary ZIP mods or sandbox untrusted scripts. Android/Quest file-picker access may also vary by runtime.

## Quest limitation

This repository does not bypass Meta parental controls, Developer Mode restrictions, or APK installation requirements. A Godot OpenXR game normally needs a Quest-compatible native build and a permitted installation route.
