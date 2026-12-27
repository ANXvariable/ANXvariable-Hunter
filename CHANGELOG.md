### v0.5.1
* Added a beam limit configuration text box to the mod options menu.
  * This completely eliminates any dependence on the ImGui settings menu, so the settings have been removed from there.

### v0.5.0
* Completely reworked special skill.
  * New special: Morph Ball - Curl into a ball and enable bomb deployment. !! You cannot climb ropes or jump naturally while morphed !!
    * Hi-Jump allows you to jump while morphed.
  * Using Morph Ball now changes your other skills while you are morphed, most notably the primary becomes Morph Bomb.
* New Experimental Settings: Missile Drops and Energy Drops.
  * Missile Drops: Missiles no longer auto-restock. Killing enemies drops missile collectibles.
    * This also changes the mechanics of the missile skill: the player starts with 30 missiles instead of 5, and missile tanks grant 2 max missiles instead of 1. Using the teleporter to enter a new stage also no longer restocks missiles.
  * Energy Drops: The hunter can no longer regenerate naturally (without items). Killing enemies drops energy orbs, which restore health.
* Added a new sprite for Hi-Jump and Missile Tanks, and they are no longer hidden items.
* Other survivors may now make use of any missile tanks they happen to acquire.
* Slightly reduced the levelup damage scaling of the Hunter. (3.3125 -> 3)
* Grapple beam now always incurs a cooldown if it lands, regardless of what it lands on. The cooldown is still skipped if it misses.
* Fixed a bug where the "logbook chinytozo" would spawn in incorrect positions.
* Fixed a bug where clients could not see host's grapple beams correctly.
* Fixed a bug where clients could not use grapple beam correctly.
* Fixed a bug where the game lied about how much damage bombs dealt.
* Fixed some instances of flying enemies having incorrect freeze collision.
* Fixed Swifts becoming permanently disabled after being frozen a single time.
* Fixed contact damage enemies continuing to deal contact damage while frozen.

### v0.4.1
* Grapple beam can now be used to collect items
* Fixed error in missile tank text

### v0.4.0
* New Experimental Setting (requires restart after enabling)
  * New skill: Grapple Beam
  * Functions similar to Loader's Hydraulic Gauntlet
   * Fire a long-range tether that latches onto a target and pulls you toward it.
   * Can be aimed forwards, upwards, and...?
   * Watch out for overloading enemies!
* ChinyTozo are now free
* An additional ChinyTozo will spawn near where the stage's environment log would be generated.

### v0.3.1
* Nerfed Spazer (3 * 1 -> 1 + 2 * 0.5)
* Allowed turning while charging primary
* Added options to the Settings (Settings -> MODS -> HUNTER)
* ReturnsAPI adjustment (min 0.1.46 required)

### v0.3.0
* New Experimental Settings (Toggle from ImGui window)
  * Unlink missile - level relation
  * Interactable: ChinyTozo
  * When playing as hunter, a couple will spawn every stage (minus Contact Light)
  * Interacting with ChinyTozo summons a wave of enemies. Defeating the enemies will reward the player with 1-3 missile tanks.
  * Minor SSR interaction
* Fixed bug where VarSuit was giving GravSuit's effects
* Fixed unused sound asset having the same identifier as another sound
* Minor changes to charge looping sound
* Freeze no longer makes enemies fully solid
  * Configurable ImGui option to revert to old behavior

### v0.2.5
* ReturnsAPI adjustment (RecalculateStats)

### v0.2.4
* ReturnsAPI
* Fixed an issue where online charge shots were not displayed.

### v0.2.3
* Ice beam now has a custom debuff instead of using a combination of vanilla debuffs; it now stops enemies in their tracks and allows the player to stand on them.
* Fixed an issue with charge flare that caused it to deal triple the intended damage.

### v0.2.2
* Fixed an issue in the Power Bomb state that could cause a crash when exiting the state.
* "Destroy offscreen beams" will stop rendering other player's beams online after a moment for lag purposes.

### v0.2.1
* Updated beam sprites
* Make wave beam's depth `-301` so it appears in front of most objects
* Disable Beam Limit setting by default
* Added new "Destroy Offsceen Beams" setting which is enabled by default
* Slight code modification to the fire beam function and beam finder (for beam limit)

### v0.2.0
* Initial release

### v0.1.0
* Pre-release
