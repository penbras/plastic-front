local UnitData = {}

UnitData.BUDGET = 200
UnitData.STUDS_PER_INCH = 2 -- 1 inch = 2 studs

UnitData.Units = {
	Rifleman = {
		Cost = 5,
		Move = 9,
		Shoot = 4,
		Save = 5,
		Range = 12,
		Special = "None"
	},
	Support = {
		Cost = 10,
		Move = 9,
		Shoot = 5,
		Save = 5,
		Range = 12,
		Special = "MedicOrRadio" -- Medic revives on 4+, Radio boosts command range (12" vs 6")
	},
	HeavyWeapon = {
		Cost = 15,
		Move = 6,
		Shoot = 3,
		Save = 6,
		Range = 24,
		ArmorPiercing = true,
		Blast = true
	},
	VehicleCommander = {
		Cost = 25,
		Move = 12,
		Shoot = 3,
		Save = 4,
		Range = 24,
		LeaderAura = 6, -- Re-roll failed Shoot rolls within 6" (or 12" with friendly Radio)
		Blast = true,
		HasFacing = true -- Rear armor drops Save to 5+
	}
}

UnitData.MeleeUpgrades = {
	Bayonet = { Cost = 2, SavePenalty = -1 },      -- Piercing
	Shovel = { Cost = 2, CritDoubleWound = true }, -- Brutal (Natural 6 = 2 wounds)
	RifleButt = { Cost = 2, Concussive = true }    -- Survivors hit on 6+ next turn
}

UnitData.Factions = {
	Green = {
		Name = "The Green Republic",
		Passive = "DugIn", -- Light Cover counts as Heavy Cover (+2 Save)
		Strategy = "HoldTheLine" -- 1/game: Re-roll Save rolls of 1 within command range of Commander
	},
	Tan = {
		Name = "The Tan Empire",
		Passive = "DesertVipers", -- Ignore Rough Country movement penalty
		Strategy = "RunAndGun" -- 1/game: +2" Move and full accuracy within command range of Commander
	}
}

UnitData.FactionUpgrades = {
	Juggernaut = {
		Faction = "Green",
		AllowedUnits = { HeavyWeapon = true },
		Cost = 4,
		Description = "4+ Save, Move reduced to 5\""
	},
	Saboteur = {
		Faction = "Tan",
		AllowedUnits = { Rifleman = true },
		Cost = 3,
		Description = "Infiltrates from board edge on Round 2"
	}
}

return UnitData
