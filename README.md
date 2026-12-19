# Gilla Owner Panel (Godot 4)

A starter Godot 4 project for a left-wrist owner panel with No Clip, Fly, and trusted PCK mod-pack importing.

## Setup

This is a starter integration, not a finished Quest build. Open the project in Godot 4.x and:

1. Open scenes/main.tscn.
2. Add your OpenXR player/XR rig to the scene.
3. Assign the XR left controller node to Left Hand, the right controller node to Right Hand, and your CharacterBody3D player to Player Body in the Inspector.
4. Add Input Map actions named menu and xr_right_trigger. Bind menu to the button you want to open/close the wrist panel and xr_right_trigger to the right controller trigger.
5. Enable OpenXR for your Quest target and configure the OpenXR action map for your controller profile.

The right controller's tracked position must touch a menu button to activate it. The panel follows the assigned left-hand node.

## No Clip and Fly

The panel toggles metadata on the player body and changes its collision layer/mask for No Clip. Your movement script must read the gilla_fly_enabled and gilla_noclip_enabled metadata to implement actual flight movement and disable any additional collision handling. The exact integration depends on your player controller script.

## Importing mods

The importer accepts Godot .pck resource packs and copies them into user://mods. Resource packs are loaded at runtime with ProjectSettings.load_resource_pack.

Only load PCK files you trust. A resource pack can contain executable scripts and other content. This starter does not support arbitrary ZIP mods or a secure sandbox for third-party code. Runtime PCK loading is for native Godot exports; it is not a general browser/Web export mod system.

## Quest limitation

This project does not bypass Meta parental controls, Developer Mode restrictions, or APK installation requirements. A Godot OpenXR game normally needs a Quest-compatible native build and a permitted installation route.
