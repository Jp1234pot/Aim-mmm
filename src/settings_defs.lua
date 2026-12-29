--!strict

export type ChoiceEntry = {
	label: string,
	value: number,
}

export type SettingSpec = {
	default: number,
	min: number,
	max: number,
	step: number,
	label: string,
	unit: string,
	hint: string?,
	choices: { ChoiceEntry }?,
}

local ACCENTS = table.freeze({
	"ff4d6d",
	"ffb020",
	"7cff5a",
	"3fd0ff",
	"a070ff",
	"ffffff",
})

local BOT_CHAT = table.freeze({
	OFF = 0,
	QUIET = 0.5,
	NORMAL = 1,
	CHAOTIC = 1.5,
})

local BOT_CHAT_CHOICES = table.freeze({
	table.freeze({ label = "Off", value = BOT_CHAT.OFF }),
	table.freeze({ label = "Quiet", value = BOT_CHAT.QUIET }),
	table.freeze({ label = "Normal", value = BOT_CHAT.NORMAL }),
	table.freeze({ label = "Chaotic", value = BOT_CHAT.CHAOTIC }),
})

local SettingsDefs = table.freeze({
	ACCENTS = ACCENTS,
	BOT_CHAT = BOT_CHAT,
	BOT_CHAT_CHOICES = BOT_CHAT_CHOICES,
	specs = table.freeze({
		botChat = table.freeze({
			default = BOT_CHAT.NORMAL,
			min = BOT_CHAT.OFF,
			max = BOT_CHAT.CHAOTIC,
			step = 0.5,
			label = "Enemy chat frequency",
			unit = "choice",
			hint = "Off hides enemy chat, fake reports and votes.",
			choices = BOT_CHAT_CHOICES,
		}),
		friendBots = table.freeze({
			default = 0,
			min = 0,
			max = 1,
			step = 1,
			label = "Friends as enemies",
			unit = "on",
		}),
	}),
})

return SettingsDefs
