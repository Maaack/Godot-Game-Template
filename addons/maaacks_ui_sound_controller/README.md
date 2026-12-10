![Package Icon](/media/ui_sound_controller-icon-black-transparent-256x256.png)  

# Godot UI Sound Controller
![GitHub commit activity](https://img.shields.io/github/commit-activity/m/Maaack/Godot-UI-Sound-Controller)
![GitHub Release Date](https://img.shields.io/github/release-date/Maaack/Godot-UI-Sound-Controller)
[![Discord members](https://img.shields.io/discord/772191827570720798.svg?label=&logo=discord&logoColor=ffffff)](https://discord.gg/AyZrJh5AMp)  

This script and autoload automatically attaches sounds to buttons, tab bars, sliders, and line edits.

For *Godot 4.8* (4.3+ compatible)

[Example on itch.io](https://maaack.itch.io/godot-game-template) of *[Maaack's Game Template](https://github.com/Maaack/Godot-Game-Template)*, which includes additional features.

This addon was originally made for Godot Wild Jam. To avoid ethical concerns and to be compatible with that jam, this repo has a no AI/LLM-generated output policy. Please open an [issue](https://github.com/Maaack/Godot-UI-Sound-Controller/issues) if there is a violation.  

## Objective

Add SFX to all your project's UI elements from one node in 5 minutes.

### Extras or Components

Users that want additional features can try *[Maaack's Game Template](https://github.com/Maaack/Godot-Game-Template)* or other options from the [plugin suite](/docs/PluginSuite.md).  

## Installation

*Maaack's UI Sound Controller* is available in both the *Godot Asset Library* and the *Godot Asset Store*. It is available as a plugin, meaning it can be added to an existing project.

### Existing Project
While editing a project in *Godot*:

1.  Go to the **Asset Store** tab.
2.  Search for "Maaack's UI Sound Controller".
3.  Click on the result to open the plugin details.
4.  Click to **Download**.
5.  Check that contents are getting installed to `addons/` and there are no conflicts.
6.  Click to **Install**.
7.  Reload the project (you may see errors before you do this).
8.  Enable the plugin from the **Project > Project Settings > Plugins** tab.

## Usage

Attach the `ui_sound_controller.gd` script to a node that is in a UI scene. Select the node, and assign audio streams to the supported UI events.

Alternatively, if using the autoload, open `ui_sound_controller.tscn`, select the root node, and assign audio streams to the supported UI events project-wide.

Refer to [Adding UI SFX](/docs/AddingUISFX.md) for more details.

### More Documentation

[Automatic Updating](/docs/AutomaticUpdating.md)  

## Featured

| Crumbling Castle | Dungeon Bodega Simulator | Lucky Break |  
| :-------:| :-------: | :-------: |
| ![Crumbling Castle](/media/thumbnail-game-crumbling-castle.png) | ![Dungeon Bodega Simulator](/media/thumbnail-game-dungeon-bodega-simulator.png) | ![Lucky Break](/media/thumbnail-game-lucky-break.png) |
| [Play on itch.io](https://maaack.itch.io/crumbling-castle) |  [Play on Steam](https://store.steampowered.com/app/3458180/Dungeon_Bodega_Simulator/)  | [Play on Steam](https://store.steampowered.com/app/4155880/Lucky_Break/)  |

[All Shared Games](/docs/GamesMade.md)  

## Community

Join the [Discord server](https://discord.gg/AyZrJh5AMp) and share your work with others. It's also a space for getting or giving feedback, and asking for help. 

## Links
[Attribution](/addons/maaacks_ui_sound_controller/ATTRIBUTION.md)  
[License](/addons/maaacks_ui_sound_controller/LICENSE.txt)  
[Godot Asset Store](https://store.godotengine.org/asset/maaack/maaacks-ui-sound-controller/)  
[Godot Asset Library](https://godotengine.org/asset-library/asset/2897)  
