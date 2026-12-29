--!strict

export type PaidProductSpec = {
	id: string,
	name: string,
	branch: string,
	robux: number,
	product: string,
	keep: { robux: number, product: string }?,
	mods: { { [string]: any } },
}

export type CatalogMeta = {
	CANVAS: { w: number, h: number, x: number, y: number },
	RING: { one: number, step: number, lane: number },
	CORE_CLICKS: number,
	PAID_PRODUCTS: { PaidProductSpec },
	validateRankPrestige: (id: string, minRank: number?, minPrestige: number?) -> (boolean, string?),
}

local CatalogMeta = table.freeze({
	CANVAS = table.freeze({
		w = 5150,
		h = 6310,
		x = 2108,
		y = 3132,
	}),
	RING = table.freeze({
		one = 475,
		step = 292,
		lane = 281,
	}),
	CORE_CLICKS = 142,
	PAID_PRODUCTS = table.freeze({
		table.freeze({
			id = "silentaim",
			name = "Silent Aim",
			branch = "PAID CLIENT",
			robux = 149,
			product = "CheatSilentAim",
			keep = table.freeze({ robux = 99, product = "KeepSilentAim" }),
			mods = table.freeze({
				table.freeze({ silentAim = 18, spread = 0, fireRate = 1.25 }),
			}),
		}),
		table.freeze({
			id = "killaura",
			name = "Kill Aura",
			branch = "PAID CLIENT",
			robux = 199,
			product = "CheatKillAura",
			keep = nil,
			mods = table.freeze({}),
		}),
	}),
	validateRankPrestige = function(id: string, minRank: number?, minPrestige: number?): (boolean, string?)
		if minRank ~= nil and (minRank % 1 ~= 0 or minRank < 2) then
			return false, ("%s : minRank is a rank index"):format(id)
		end
		if minPrestige ~= nil and (minPrestige % 1 ~= 0 or minPrestige < 1) then
			return false, ("%s : minPrestige is a Prestige count"):format(id)
		end
		return true, nil
	end,
})

return CatalogMeta
