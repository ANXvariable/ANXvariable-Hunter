return {
   skill = {
       hunterZ = {
           name = "Power Beam",
           description = "Fire an energy blast for <y>120% damage</c>. <#fffb33>Range increases with level.</c>\nCan be charged for <y>600% damage</c>, which creates a <y>360% damage</c> <#fffb33>flare</c> at your muzzle. <b>Agile.</c>\n<b>Agile: You can shoot while moving.</c>"
        },
       hunterX = {
           name = "Missile Launcher",
           description = "Fire a <y>powerful missile</c> that explodes on impact, dealing <y>400% damage</c>.\n<b>Agile.</c>"
        },
       hunterC = {
           name = "Flash Shift",
           description = "Blink <y>forward a short distance.</c>\nYou <b>cannot be hit</c> while blinking."
        },
       hunterC2 = {
           name = "Grapple Beam",
           description = "Fire an <b>electric tether</c> that <y>pulls you forward</c> and latches onto enemies for <y>200% damage</c>.\nTake care not to <r>overload</c> the beam."
        },
       hunterV = {
           name = "Morph Ball",
           description = "Curl into a ball and <y>enable bomb deployment</c>.\n<r>You cannot climb ropes or jump naturally while morphed.</c>"
        },
       hunterVBoosted = {
           name = "Spider Ball",
           description = "Curl into a ball and <y>access new abilities</c>.\nPress down to <y>stick to walls</c>. Jump to free yourself."
        },
       hunterVZ = {
           name = "Morph Bomb",
           description = "Lay down a <y>small, timed bomb</c> that explodes for <y>150% damage</c>."
        },
       hunterVX = {
           name = "Advanced Bomb Data",
           description = "Hold to arm a <y>new bomb type</c>."
        },
       hunterVX_CB = {
           name = "Cross Bomb",
           description = "Lay down a <y>small, timed bomb</c> that creates an <y>array of explosions</c> for <y>150% damage</c> per explosion."
        },
       hunterVX_PB = {
           name = "Power Bomb",
           description = "Lay down a <y>small, timed bomb</c> that explodes for <y>3000% damage</c>."
        },
       hunterVC = {
           name = "Boost Ball",
           description = "Charge energy and release to <b>propel yourself forward</c>, dashing through enemies for <y>100% damage</c>."
        },
        hunterLockedSkill = {
            name = "???",
            description = "Your suit is not equipped to process this data."
        }
    },

	survivor = {
		hunter = {
           endQuote = "...and so she left, with another metroid to remake.",
           description = "The <y>Hunter</c> is a galactic warrior who collects relics <r>(not yet implemented)</c> from an <y>ancient race</c> to <y>expand her abilities</c>. Use <y>Missiles</c> to blast huddled groups of enemies and <y>Morph Bombs</c> to lay a trap while making a clean getaway. Remember that you can <y>walljump</c> or propel yourself up with <y>Bombs</c> to scale heights!",
           name =  "Hunter",
           nameUpper = "HUNTER",
           story = "<ul>Passenger Details:\n<g>[Unexpected Benefactor]\n\n<ul>Luggage & Equipment: Passenger boarded at the time of invasion, equipped with an advanced exoskeleton modified for human use, which has been enhanced with multiple upgrades. The passenger's right arm possesses an adaptable cannon with an extensive arsenal. Individual was unable to be checked fully due to hostile circumstances.\n\n<b>[SECURITY RECALL]</c>\n<ul>[Event OM]</c> Individual intercepted UES Contact Light at the time of invasion. Further records lost.",
           id = "Travel ID: 0806198638809272007",
           departure = "<y>Departure:</c>\nCeres Space Colony,\nZebes",
           arrival = "<y>Destination:</c>\nB.S.L. Research Station,\nSR388"
		}
	},

    interactable = {
        ChinyTozo = {
            text = "chinytozo...",
            name = "Chiny Tozo"
        }
    },

    item = {
        missileTank = {
            name = "Missile Tank",
            pickup = "More missiles to fire!"
        },
        hiJumpBoots = {
            name = "Hi-Jump Boots",
            pickup = "Jump higher. Can also jump while morphed."
        }
    },

    ui = {
        options = {
            hunter = {
                header = "HUNTER",
                beamLimit = "Enable Beam Limit",
                ["beamLimit.desc"] = "Limits the amount of beams by destroying the oldest beam when a new one is fired.\n<r>Slight risk of crashing in multiplayer when firing too many beams.</c>",
                beamLimitConfig = "Set Beam Limit",
                ["beamLimitConfig.desc"] = "With Beam Limit enabled, beams will be limited to the amount you enter here.",
                ["beamLimitConfig.text"] = "Limit beams to...?",
                ["beamLimitConfig.success"] = "Beam Limit set to %s.",
                ["beamLimitConfig.error"] = "Invalid limit: must be a number.",
                offscreenLimit = "Destroy Offscreen Beams",
                ["offscreenLimit.desc"] = "Beams are removed as soon as they exit your view.",
                solidIce = "Fully Solid Ice Blocks",
                ["solidIce.desc"] = "When enabled, enemies frozen by Ice Beam have block collision like walls, floors, and ceilings, instead of only floor collision (like Trokks and Engineer Turrets).",
                experimentalSettings = "Experimental Settings: Missile Collection",
                ["experimentalSettings.desc"] = "Missiles are no longer acquired via level. A new interactable spawns to give the player a chance to earn the missile tank.",
                experimentalGrapple = "Experimental Settings: Grapple Beam",
                ["experimentalGrapple.desc"] = "Adds the beta utility skill, Grapple Beam.\n<r>RESTART REQUIRED.</c>",
                experimentalMDrops = "Experimental Settings: Missile Drops",
                ["experimentalMDrops.desc"] = "Missiles no longer auto-restock. Killing enemies drops missile collectibles.",
                experimentalEDrops = "Experimental Settings: Energy Drops",
                ["experimentalEDrops.desc"] = "The hunter <r>can no longer regenerate naturally.</c> Killing enemies drops energy orbs, which restore health."
            }
        }
    }
}