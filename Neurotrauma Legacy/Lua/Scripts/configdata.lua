NTConfig = { Entries = {}, Expansions = {} } -- contains all config options, their default, type, valid ranges, difficulty influence

local configDirectoryPath = Game.SaveFolder .. "/ModConfigs"
local configFilePath = configDirectoryPath .. "/Neurotrauma.json"

-- reads the saved config file, returns an empty table if it doesn't exist or can't be parsed
local function ReadConfigFile()
	if not File.Exists(configFilePath) then return {} end

	local ok, readConfig = pcall(json.parse, File.Read(configFilePath))
	if not ok or type(readConfig) ~= "table" then return {} end
	return readConfig
end

-- This is the function that gets used in other mods to add their own settings to the config
function NTConfig.AddConfigOptions(expansion)
	table.insert(NTConfig.Expansions, expansion)

	for key, entry in pairs(expansion.ConfigData) do
		NTConfig.Entries[key] = entry
		NTConfig.Entries[key].value = entry.default
		-- Inject the Expansion of origin into config entries
		entry.expansion = expansion.Name
	end
end

function NTConfig.SaveConfig()
	--prevent both owner client and server saving config at the same time and potentially erroring from file access
	if Game.IsMultiplayer and CLIENT and Game.Client.MyClient.IsOwner then return end

	-- keep values of options we don't know about (the config file is shared with the main Neurotrauma mod)
	local tableToSave = ReadConfigFile()
	for key, entry in pairs(NTConfig.Entries) do
		tableToSave[key] = entry.value
	end

	File.CreateDirectory(configDirectoryPath)
	File.Write(configFilePath, json.serialize(tableToSave))
end

function NTConfig.ResetConfig()
	for key, entry in pairs(NTConfig.Entries) do
		NTConfig.Entries[key] = entry
		NTConfig.Entries[key].value = entry.default
	end
end

function NTConfig.LoadConfig()
	local readConfig = ReadConfigFile()

	for key, value in pairs(readConfig) do
		if NTConfig.Entries[key] then NTConfig.Entries[key].value = value end
	end
end

function NTConfig.Get(key, default)
	if NTConfig.Entries[key] then return NTConfig.Entries[key].value end
	return default
end

function NTConfig.Set(key, value)
	if NTConfig.Entries[key] then NTConfig.Entries[key].value = value end
end

function NTConfig.SendConfig(receiverClient)
	local tableToSend = {}
	for key, entry in pairs(NTConfig.Entries) do
		tableToSend[key] = entry.value
	end

	local msg = Networking.Start("NT.ConfigUpdate")
	msg.WriteString(json.serialize(tableToSend))
	if SERVER then
		Networking.Send(msg, receiverClient and receiverClient.Connection or nil)
	else
		Networking.Send(msg)
	end
end

function NTConfig.ReceiveConfig(msg)
	local receivedTable = json.parse(msg.ReadString())
	for key, value in pairs(receivedTable) do
		NTConfig.Set(key, value)
	end
end

-- Only options that Legacy code actually reads are listed here.
-- Options of the main Neurotrauma mod that Legacy lacks the features for (scanner colors, item prices,
-- item availability, consent, creature fall damage list, sepsis rate) are left out on purpose;
-- their saved values are still preserved in the shared config file by NTConfig.SaveConfig.
NT.ConfigData = {
	NT_header1 = {
		name = "Neurotrauma",
		type = "category",
	},

	NT_dislocationChance = {
		name = "Dislocation chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { max = 5 },
		group = true,
		resettable = true,
	},

	NT_fractureChance = {
		name = "Fracture chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 2, max = 5 },
		group = true,
		resettable = true,
	},

	NT_pneumothoraxChance = {
		name = "Pneumothorax chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { max = 5 },
		group = true,
		resettable = true,
	},

	NT_tamponadeChance = {
		name = "Tamponade chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { max = 3 },
		group = true,
		resettable = true,
	},

	NT_heartattackChance = {
		name = "Heart attack chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 0.5, max = 1 },
		group = true,
		resettable = true,
	},

	NT_strokeChance = {
		name = "Stroke chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 0.5, max = 1 },
		group = true,
		resettable = true,
	},

	NT_infectionRate = {
		name = "Infection rate multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 1.5, max = 5 },
		group = true,
		resettable = true,
	},

	NT_CPRFractureChance = {
		name = "CPR fracture chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 0.5, max = 1 },
		group = true,
		resettable = true,
	},

	NT_traumaticAmputationChance = {
		name = "Traumatic amputation chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { max = 3 },
		group = true,
		resettable = true,
	},

	NT_neurotraumaGain = {
		name = "Neurotrauma gain rate",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 3, max = 10 },
		group = true,
		resettable = true,
	},

	NT_organDamageGain = {
		name = "Organ damage gain rate",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 2, max = 8 },
		group = true,
		resettable = true,
	},

	NT_fibrillationSpeed = {
		name = "Fibrillation gain rate",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 1.5, max = 8 },
		group = true,
		resettable = true,
	},

	NT_gangrenespeed = {
		name = "Gangrene gain rate",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 0.5, max = 5 },
		group = true,
		resettable = true,
	},

	NT_falldamage = {
		name = "Falldamage multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 0.5, max = 5 },
		group = true,
		resettable = true,
	},

	NT_falldamageSeriousInjuryChance = {
		name = "Falldamage serious injury chance multiplier",
		default = 1,
		range = { 0, 100 },
		type = "float",
		difficultyCharacteristics = { multiplier = 0.5, max = 5 },
		group = true,
		resettable = true,
	},

	NT_Calculations = {
		name = "Character calculations",
		default = true,
		type = "bool",
		description = "Runs calculations that are necessary for the functionality of the mod. Shouldn't be disabled unless there is borderline unplayable desynchronisation and lag, in which case it might help with a bit.",
	},

	NT_vanillaSkillCheck = {
		name = "Vanilla skill check formula",
		default = false,
		type = "bool",
		description = "Changes the chance to succeed a lua skillcheck from skill/requiredskill to 100-(requiredskill-skill))/100 .",
	},

	NT_disableBotAlgorithms = {
		name = "Disable bot treatment algorithms",
		default = true,
		type = "bool",
		description = "Prevents bots from attempting to treat afflictions.\nThis is desireable, because bots suck at treating things for the current moment.",
	},

	NT_screams = {
		name = "Screams",
		default = true,
		type = "bool",
		description = "Characters scream when in pain.",
	},

	NT_ignoreModConflicts = {
		name = "Ignore mod conflicts",
		default = false,
		type = "bool",
		description = "Prevent the mod conflict affliction from showing up.",
	},

	NT_organRejection = {
		name = "Organ rejection",
		default = false,
		type = "bool",
		difficultyCharacteristics = { multiplier = 0.5 },
		description = "When transplanting an organ, there is a chance that the organ gets rejected.\nThe higher the patients immunity at the time of the transplant, the higher the chance.",
	},

	NT_fracturesRemoveCasts = {
		name = "Fractures remove casts",
		default = true,
		type = "bool",
		difficultyCharacteristics = { multiplier = 0.5 },
		description = "When receiving damage that would cause a fracture, remove plaster casts on the limb",
	},
}

NTConfig.AddConfigOptions(NT)

-- wait a bit before loading the config so all options have had time to be added
-- do note that this unintentionally causes a couple ticks time on load during which the config is always the default
-- remember to put default values in your NTConfig.Get calls!
Timer.Wait(function()
	NTConfig.LoadConfig()

	Timer.Wait(function()
		NTConfig.SaveConfig()
	end, 1000)
end, 50)
