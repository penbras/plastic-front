local UnitData = {}

UnitData.BUDGET = 200
UnitData.STUDS_PER_INCH = 2 -- 1 inch = 2 studs

UnitData.Units = {
	Rifleman = {
		Cost = 5,
		Move = 6,
		Shoot = 4,
		Save = 5,
		Range = 12,
		Special = "None"
	},
	Support = {
		Cost = 10,
		Move = 6,
		Shoot = 5,
		Save = 5,
		Range = 12,
		Special = "MedicOrRadio" -- Medic revives on 4+, Radio boosts command range
	},
	HeavyWeapon = {
		Cost = 15,
		Move = 4,
		Shoot = 3,
		Save = 6,
		Range = 24,
		ArmorPiercing = true,
		Blast = true
	},
	VehicleCommander = {
		Cost = 25,
		Move = 8,
		Shoot = 3,
		Save = 4,
		Range = 24,
		LeaderAura = 6, -- Re-roll failed Shoot rolls within 6"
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
		Strategy = "HoldTheLine" -- 1/game: Re-roll Save rolls of 1 within 6" of Commander
	},
	Tan = {
		Name = "The Tan Empire",
		Passive = "DesertVipers", -- Ignore Rough Country movement penalty
		Strategy = "RunAndGun" -- 1/game: +2" Move and full accuracy within 6" of Commander
	}
}

return UnitData
