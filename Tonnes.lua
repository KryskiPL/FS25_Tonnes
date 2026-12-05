--[[
Author:     KryskiPL (https://github.com/KryskiPL)
Version:    v1.0.0.0
]]--
Tonnes = {
	enabled = true,
	unit = 1,
	scale1t = true,
	enableEquipment = true,
	enableSilos = true,
	enableSeeders = true,
	enableSpreaders = true,
	enableBalesPallets = true,
	enableAnimals = true,
	enableAppRate = true,
	menuInstalled = false,
	menuControls = {},
	cfg = getUserProfileAppPath() .. "modSettings/Tonnes.xml",
	LIQUIDS = {
		WATER = true, DIESEL = true, DEF = true, MILK = true,
		GOATMILK = true, BUFFALOMILK = true, LIQUIDMANURE = true,
		DIGESTATE = true, LIQUIDFERTILIZER = true, HERBICIDE = true,
		LIQUIDSEEDTREATMENT = true
	},
	EXCLUDED = {AIR = true},
	ALIASES = {
		Getreide = "Weizen", Weide = "Gras",
		Grain = "Wheat", Pasture = "Grass"
	}
}

function Tonnes.load()
	local dir = getUserProfileAppPath() .. "modSettings"
	if not fileExists(dir) then createFolder(dir) end
	if fileExists(Tonnes.cfg) then
		local xml = loadXMLFile("TonnesXML", Tonnes.cfg)
		if xml ~= 0 then
			local b = getXMLBool(xml, "tonnes#enabled")
			if b ~= nil then Tonnes.enabled = b end
			local u = getXMLInt(xml, "tonnes#unit")
			if u and u >= 1 and u <= 3 then Tonnes.unit = u end
			b = getXMLBool(xml, "tonnes#scale1t")
			if b ~= nil then Tonnes.scale1t = b end
			b = getXMLBool(xml, "tonnes#enableEquipment")
			if b ~= nil then Tonnes.enableEquipment = b end
			b = getXMLBool(xml, "tonnes#enableSilos")
			if b ~= nil then Tonnes.enableSilos = b end
			b = getXMLBool(xml, "tonnes#enableSeeders")
			if b ~= nil then Tonnes.enableSeeders = b end
			b = getXMLBool(xml, "tonnes#enableSpreaders")
			if b ~= nil then Tonnes.enableSpreaders = b end
			b = getXMLBool(xml, "tonnes#enableBalesPallets")
			if b ~= nil then Tonnes.enableBalesPallets = b end
			b = getXMLBool(xml, "tonnes#enableAnimals")
			if b ~= nil then Tonnes.enableAnimals = b end
			b = getXMLBool(xml, "tonnes#enableAppRate")
			if b ~= nil then Tonnes.enableAppRate = b end
			delete(xml)
		end
	end
end

function Tonnes.save()
	local dir = getUserProfileAppPath() .. "modSettings"
	if not fileExists(dir) then createFolder(dir) end
	local xml = createXMLFile("TonnesXML", Tonnes.cfg, "tonnes")
	if xml ~= 0 then
		setXMLBool(xml, "tonnes#enabled", Tonnes.enabled)
		setXMLInt(xml, "tonnes#unit", Tonnes.unit)
		setXMLBool(xml, "tonnes#scale1t", Tonnes.scale1t)
		setXMLBool(xml, "tonnes#enableEquipment", Tonnes.enableEquipment)
		setXMLBool(xml, "tonnes#enableSilos", Tonnes.enableSilos)
		setXMLBool(xml, "tonnes#enableSeeders", Tonnes.enableSeeders)
		setXMLBool(xml, "tonnes#enableSpreaders", Tonnes.enableSpreaders)
		setXMLBool(xml, "tonnes#enableBalesPallets", Tonnes.enableBalesPallets)
		setXMLBool(xml, "tonnes#enableAnimals", Tonnes.enableAnimals)
		setXMLBool(xml, "tonnes#enableAppRate", Tonnes.enableAppRate)
		saveXMLFile(xml)
		delete(xml)
	end
end

local function assignFocusIds(element)
	if element == nil then return end
	element.focusId = FocusManager:serveAutoFocusId()
	if element.elements ~= nil then
		for _, child in ipairs(element.elements) do
			assignFocusIds(child)
		end
	end
end

local function findChildByClass(element, classType)
	if element:isa(classType) then return element end
	if element.elements ~= nil then
		for _, child in ipairs(element.elements) do
			local found = findChildByClass(child, classType)
			if found ~= nil then return found end
		end
	end
	return nil
end

local function addMenuOption(page, layout, tmpl, id, labelText, texts, cbName)
	local box = tmpl:clone(layout)
	box.id = id .. "Box"
	local option = box.elements[1]
	option.id = id .. "Option"
	option.target = Tonnes
	option:setCallback("onClickCallback", cbName)
	option:setTexts(texts)
	local label = box.elements[2]
	if label ~= nil then
		label:setText(labelText)
	end
	assignFocusIds(box)
	table.insert(page.controlsList, box)
	return option
end

function Tonnes:onStatusChanged(state)
	Tonnes.enabled = (state == 2)
	Tonnes.save()
	Tonnes.refreshMenuStates()
end

function Tonnes:onUnitChanged(state)
	Tonnes.unit = state
	Tonnes.save()
	Tonnes.refreshMenuStates()
end

function Tonnes:onScaleChanged(state)
	Tonnes.scale1t = (state == 2)
	Tonnes.save()
end

function Tonnes:onSilosChanged(state)
	Tonnes.enableSilos = (state == 2)
	Tonnes.save()
end

function Tonnes:onAnimalsChanged(state)
	Tonnes.enableAnimals = (state == 2)
	Tonnes.save()
end

function Tonnes:onEquipmentChanged(state)
	Tonnes.enableEquipment = (state == 2)
	Tonnes.save()
	Tonnes.refreshMenuStates()
end

function Tonnes:onSeedersChanged(state)
	Tonnes.enableSeeders = (state == 2)
	Tonnes.save()
end

function Tonnes:onSpreadersChanged(state)
	Tonnes.enableSpreaders = (state == 2)
	Tonnes.save()
	Tonnes.refreshMenuStates()
end

function Tonnes:onBalesChanged(state)
	Tonnes.enableBalesPallets = (state == 2)
	Tonnes.save()
end

function Tonnes:onAppRateChanged(state)
	Tonnes.enableAppRate = (state == 2)
	Tonnes.save()
end

function Tonnes.refreshMenuStates()
	local mc = Tonnes.menuControls
	local isModActive = Tonnes.enabled
	local isHudActive = isModActive and Tonnes.enableEquipment
	local isScaleActive = isModActive and (Tonnes.unit ~= 3)
	local isAppRateActive = isHudActive and Tonnes.enableSpreaders

	if mc.status ~= nil then
		mc.status:setState(isModActive and 2 or 1, nil, true)
	end
	if mc.unit ~= nil then
		mc.unit:setDisabled(not isModActive)
		mc.unit:setState(Tonnes.unit, nil, true)
	end
	if mc.scale ~= nil then
		mc.scale:setDisabled(not isScaleActive)
		mc.scale:setState(Tonnes.scale1t and 2 or 1, nil, true)
	end
	if mc.silos ~= nil then
		mc.silos:setDisabled(not isModActive)
		mc.silos:setState(Tonnes.enableSilos and 2 or 1, nil, true)
	end
	if mc.animals ~= nil then
		mc.animals:setDisabled(not isModActive)
		mc.animals:setState(Tonnes.enableAnimals and 2 or 1, nil, true)
	end
	if mc.equipment ~= nil then
		mc.equipment:setDisabled(not isModActive)
		mc.equipment:setState(Tonnes.enableEquipment and 2 or 1, nil, true)
	end

	if mc.seeders ~= nil then
		mc.seeders:setDisabled(not isHudActive)
		mc.seeders:setState(Tonnes.enableSeeders and 2 or 1, nil, true)
	end
	if mc.bales ~= nil then
		mc.bales:setDisabled(not isHudActive)
		mc.bales:setState(Tonnes.enableBalesPallets and 2 or 1, nil, true)
	end
	if mc.spreaders ~= nil then
		mc.spreaders:setDisabled(not isHudActive)
		mc.spreaders:setState(Tonnes.enableSpreaders and 2 or 1, nil, true)
	end
	if mc.appRate ~= nil then
		mc.appRate:setDisabled(not isAppRateActive)
		mc.appRate:setState(Tonnes.enableAppRate and 2 or 1, nil, true)
	end
end

function Tonnes.installMenuIfPossible()
	if Tonnes.menuInstalled then return end
	local inGameMenu = g_gui and g_gui.screenControllers
		and g_gui.screenControllers[InGameMenu]
	if inGameMenu == nil or inGameMenu.pageSettings == nil then return end

	local settingsPage = inGameMenu.pageSettings
	local settingsLayout = settingsPage.generalSettingsLayout
	if settingsLayout == nil then return end

	local multiTemplate = settingsPage.multiVolumeVoiceBox
		or settingsPage.soundVolumeEnvironmentBox
	if multiTemplate == nil or multiTemplate.clone == nil then return end

	if settingsPage.controlsList == nil then
		settingsPage.controlsList = {}
	end

	local sectionTitle = nil
	for _, element in ipairs(settingsLayout.elements) do
		if element.name == "sectionHeader" and element.clone ~= nil then
			sectionTitle = element:clone(settingsLayout)
			break
		end
	end
	if sectionTitle ~= nil then
		sectionTitle:setText("Tonnes")
		assignFocusIds(sectionTitle)
		table.insert(settingsPage.controlsList, sectionTitle)
		Tonnes.menuControls.sectionTitle = sectionTitle
	end

	local offOn = {"OFF", "ON"}
	local mc = Tonnes.menuControls

	mc.status = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesStatus", "Mod Status", offOn, "onStatusChanged"
	)
	mc.unit = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesUnit", "Weight Unit",
		{"Tonnes (t)", "US Tons (tn)", "Pounds (lbs)"}, "onUnitChanged"
	)
	mc.scale = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesScale", "Weight Scale",
		{"100 kg", "1 t"}, "onScaleChanged"
	)
	mc.silos = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesSilos", "Silos", offOn, "onSilosChanged"
	)
	mc.animals = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesAnimals", "Animals Menu", offOn, "onAnimalsChanged"
	)
	mc.equipment = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesEquipment", "Equipment & Vehicles (HUD)", offOn, "onEquipmentChanged"
	)
	mc.seeders = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesSeeders", "Seeders", offOn, "onSeedersChanged"
	)
	mc.bales = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesBales", "Bales & Pallets", offOn, "onBalesChanged"
	)
	mc.spreaders = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesSpreaders", "Fertilizer Spreaders", offOn, "onSpreadersChanged"
	)
	mc.appRate = addMenuOption(
		settingsPage, settingsLayout, multiTemplate,
		"tonnesAppRate", "Application Rate (kg/ha)", offOn, "onAppRateChanged"
	)

	settingsLayout:invalidateLayout()
	Tonnes.menuInstalled = true
	Tonnes.refreshMenuStates()
end

function Tonnes.onMissionFinishedLoading()
	Tonnes.load()
	Tonnes.installMenuIfPossible()
end

if FSBaseMission ~= nil and FSBaseMission.onFinishedLoading ~= nil then
	FSBaseMission.onFinishedLoading = Utils.appendedFunction(
		FSBaseMission.onFinishedLoading, Tonnes.onMissionFinishedLoading
	)
end

if InGameMenuSettingsFrame ~= nil and InGameMenuSettingsFrame.onFrameOpen ~= nil
	and InGameMenuSettingsFrame._tonnesInstallHook ~= true then
	InGameMenuSettingsFrame.onFrameOpen = Utils.appendedFunction(
		InGameMenuSettingsFrame.onFrameOpen,
		function()
			Tonnes.installMenuIfPossible()
			Tonnes.refreshMenuStates()
		end
	)
	InGameMenuSettingsFrame._tonnesInstallHook = true
end

function Tonnes.getMass(desc)
	if not desc or Tonnes.LIQUIDS[desc.name] or Tonnes.EXCLUDED[desc.name] then return nil end
	local m = desc.massPerLiter
	return (m and m > 0) and m or nil
end

function Tonnes.formatFixed(val, prec)
	local rounded = MathUtil.round(val, prec)
	if prec > 0 then
		local intPart = math.floor(rounded)
		local fracPart = math.floor(MathUtil.round((rounded - intPart) * (10 ^ prec)))
		if fracPart >= 10 ^ prec then
			intPart = intPart + 1
			fracPart = 0
		end
		return string.format(
			"%d%s%0" .. prec .. "d",
			intPart, g_i18n.decimalSeparator, fracPart
		)
	end
	return string.format("%d", rounded)
end

function Tonnes.formatWeight(t)
	if Tonnes.unit == 2 then
		return string.format("%stn", Tonnes.formatFixed(t * 1.10231131, 2))
	end
	if Tonnes.unit == 3 then
		return string.format("%slbs", Tonnes.formatFixed(t * 2204.62262, 0))
	end
	if Tonnes.scale1t then
		return string.format("%st", Tonnes.formatFixed(t, 2))
	else
		return string.format("%dkg", math.floor(MathUtil.round(t * 1000)))
	end
end

function Tonnes.isSeeder(desc, veh)
	if desc ~= nil and desc.name and desc.name:upper() == "SEEDS" then
		return true
	end
	local vehicles = {}
	if veh ~= nil then
		if veh.getChildVehicles ~= nil then
			vehicles = veh:getChildVehicles()
		else
			table.insert(vehicles, veh)
		end
	elseif g_currentMission ~= nil and g_currentMission.controlledVehicle ~= nil then
		local root = g_currentMission.controlledVehicle
		if root.getChildVehicles ~= nil then
			vehicles = root:getChildVehicles()
		else
			table.insert(vehicles, root)
		end
	end
	for _, v in ipairs(vehicles) do
		if v.spec_sowingMachine ~= nil then
			return true
		end
	end
	return false
end

function Tonnes.isSpreader(desc, veh)
	local isFertOrLime = false
	if desc ~= nil and desc.name then
		local n = desc.name:upper()
		if n == "FERTILIZER" or n == "LIME" then
			isFertOrLime = true
		end
	end
	local vehicles = {}
	if veh ~= nil then
		if veh.getChildVehicles ~= nil then
			vehicles = veh:getChildVehicles()
		else
			table.insert(vehicles, veh)
		end
	elseif g_currentMission ~= nil and g_currentMission.controlledVehicle ~= nil then
		local root = g_currentMission.controlledVehicle
		if root.getChildVehicles ~= nil then
			vehicles = root:getChildVehicles()
		else
			table.insert(vehicles, root)
		end
	end
	for _, v in ipairs(vehicles) do
		if v.spec_sprayer ~= nil and v.spec_sowingMachine == nil then
			if isFertOrLime or desc == nil then
				return true
			end
		end
	end
	return false
end

if FillLevelsDisplay ~= nil and not g_modIsLoaded["FS25_variableCapacity"] then
	FillLevelsDisplay.updateFillLevelData = Utils.overwrittenFunction(
		FillLevelsDisplay.updateFillLevelData,
		function(self, superFunc)
			superFunc(self)
			if not Tonnes.enabled or not Tonnes.enableEquipment then return end
			for _, d in ipairs(self.fillLevelData) do
				if d.isValid and d.fillType and d.fillType ~= FillType.UNKNOWN then
					local desc = g_fillTypeManager:getFillTypeByIndex(d.fillType)
					local skip = false
					if not Tonnes.enableSeeders and Tonnes.isSeeder(desc, self.vehicle) then
						skip = true
					end
					if not Tonnes.enableSpreaders and Tonnes.isSpreader(desc, self.vehicle) then
						skip = true
					end
					if not skip then
						local m = Tonnes.getMass(desc)
						if m then
							local pct = d.capacity > 0
								and math.floor(100 * (d.fillLevel / d.capacity)) or 0
							d.fillLevelText = string.format(
								"%s (%d%%)", Tonnes.formatWeight(d.fillLevel * m), pct
							)
						end
					end
				end
			end
		end
	)
end

if SiloDialog ~= nil then
	SiloDialog.setFillLevels = Utils.overwrittenFunction(
		SiloDialog.setFillLevels,
		function(self, superFunc, fillLevels, infCap)
			if not Tonnes.enabled or not Tonnes.enableSilos then
				return superFunc(self, fillLevels, infCap)
			end
			self.fillLevels, self.fillTypeMapping = fillLevels, {}
			local names, sel, cnt = {}, 1, 1
			for idx, _ in pairs(fillLevels) do
				local ft = g_fillTypeManager:getFillTypeByIndex(idx)
				local lvl = Utils.getNoNil(fillLevels[idx], 0)
				local m = Tonnes.getMass(ft)
				local txt
				if infCap then
					txt = ft.title
				elseif m then
					txt = string.format("%s %s", ft.title, Tonnes.formatWeight(lvl * m))
				else
					txt = string.format("%s %s", ft.title, g_i18n:formatFluid(lvl))
				end
				table.insert(names, txt)
				table.insert(self.fillTypeMapping, idx)
				if idx == self.lastSelectedFillType then sel = cnt end
				cnt = cnt + 1
			end
			self.fillTypesElement:setTexts(names)
			self.fillTypesElement:setState(sel, true)
		end
	)
end

local function parseCleanLiters(str)
	if type(str) ~= "string" then return nil end
	local clean = str:gsub("%s", ""):gsub("\194\160", "")
	local numStr = clean:match("(%d+[%d%.,'’]*)%s*[lL]") or clean:match("(%d+[%d%.,'’]*)")
	if not numStr then return nil end
	local digits = numStr:gsub("%D", "")
	return digits ~= "" and tonumber(digits) or nil
end

local function processBoxValue(value, desc)
	if type(value) ~= "string" then return value end
	local m = Tonnes.getMass(desc)
	if not m then return value end

	if value:find("/") then
		local p1, p2 = value:match("^(.-)%s*/%s*(.+)$")
		if p1 and p2 then
			local l1 = parseCleanLiters(p1)
			local l2 = parseCleanLiters(p2)
			local pct = value:match("%((%d+%%)%)")
			if l1 and l2 then
				if pct then
					return string.format(
						"%s / %s (%s)",
						Tonnes.formatWeight(l1 * m), Tonnes.formatWeight(l2 * m), pct
					)
				else
					return string.format(
						"%s / %s",
						Tonnes.formatWeight(l1 * m), Tonnes.formatWeight(l2 * m)
					)
				end
			end
		end
	else
		local l = parseCleanLiters(value)
		if l then
			local pct = value:match("%((%d+%%)%)")
			if pct then
				return string.format("%s (%s)", Tonnes.formatWeight(l * m), pct)
			else
				return Tonnes.formatWeight(l * m)
			end
		end
	end
	return value
end

local function hookShowInfo(targetClass)
	if targetClass ~= nil and targetClass.showInfo ~= nil then
		targetClass.showInfo = Utils.overwrittenFunction(
			targetClass.showInfo,
			function(self, superFunc, box)
				if not Tonnes.enabled or not Tonnes.enableEquipment
					or not Tonnes.enableBalesPallets then
					return superFunc(self, box)
				end
				local oldAddLine = box.addLine
				box.addLine = function(bSelf, key, value, accentuate)
					local desc = Tonnes.getDescByTitle(key)
					if not desc and self.getFillType ~= nil then
						local ft = self:getFillType()
						if ft and ft ~= FillType.UNKNOWN then
							desc = g_fillTypeManager:getFillTypeByIndex(ft)
						end
					end
					if not desc and self.getFillUnits ~= nil then
						for uIdx, _ in ipairs(self:getFillUnits()) do
							local ft = self:getFillUnitFillType(uIdx)
							if ft and ft ~= FillType.UNKNOWN then
								desc = g_fillTypeManager:getFillTypeByIndex(ft)
								if desc then break end
							end
						end
					end
					if not desc and self.getChildVehicles ~= nil then
						for _, child in ipairs(self:getChildVehicles()) do
							if child.getFillUnits ~= nil then
								for uIdx, _ in ipairs(child:getFillUnits()) do
									local ft = child:getFillUnitFillType(uIdx)
									if ft and ft ~= FillType.UNKNOWN then
										desc = g_fillTypeManager:getFillTypeByIndex(ft)
										if desc then break end
									end
								end
							end
							if desc then break end
						end
					end
					value = processBoxValue(value, desc)
					return oldAddLine(bSelf, key, value, accentuate)
				end
				superFunc(self, box)
				box.addLine = oldAddLine
			end
		)
	end
end

hookShowInfo(Vehicle)
hookShowInfo(Pallet)
hookShowInfo(BigBag)
hookShowInfo(Bale)

function Tonnes.getDescByTitle(title)
	if not title then return nil end
	if not Tonnes.byTitle then
		Tonnes.byTitle = {}
		for _, d in pairs(g_fillTypeManager:getFillTypes()) do
			if d.title then Tonnes.byTitle[d.title] = d end
		end
	end
	local direct = Tonnes.byTitle[title]
		or (Tonnes.ALIASES[title] and Tonnes.byTitle[Tonnes.ALIASES[title]])
	if direct then return direct end
	for k, d in pairs(Tonnes.byTitle) do
		if title:sub(1, #k) == k then return d end
	end
	return nil
end

function Tonnes.handleAnimals(frame, h)
	if not Tonnes.enabled or not Tonnes.enableAnimals or not h then return end
	if h.getFoodInfos and frame.foodValue then
		local infos = h:getFoodInfos()
		local af = g_currentMission and g_currentMission.animalFoodSystem
			and g_currentMission.animalFoodSystem:getAnimalFood(h:getAnimalTypeIndex())
		local grps = af and af.groups or {}
		local tot, allOk = 0, true
		for i = 1, #infos do
			local g = grps[i]
			if g and g.fillTypes and #g.fillTypes > 0 then
				local rowT = 0
				for _, idx in ipairs(g.fillTypes) do
					local m = Tonnes.getMass(g_fillTypeManager:getFillTypeByIndex(idx))
					local fl = (h.spec_husbandryFood and h.spec_husbandryFood.fillLevels)
						and h.spec_husbandryFood.fillLevels[idx] or 0
					if m then rowT = rowT + fl * m else allOk = false end
				end
				if frame.foodValue[i] then
					frame.foodValue[i]:setText(Tonnes.formatWeight(rowT))
				end
				tot = tot + rowT
			end
		end
		if allOk and frame.foodRowTotalValue then
			frame.foodRowTotalValue:setText(Tonnes.formatWeight(tot))
		end
	end
	if h.getConditionInfos and frame.conditionRow and frame.conditionValue then
		local infos = h:getConditionInfos()
		for i, _ in ipairs(frame.conditionRow) do
			local inf = infos[i]
			if inf and not inf.valueText and inf.value then
				local m = Tonnes.getMass(Tonnes.getDescByTitle(inf.title))
				if m and frame.conditionValue[i] then
					frame.conditionValue[i]:setText(Tonnes.formatWeight(inf.value * m))
				end
			end
		end
	end
end

if AnimalScreen then
	AnimalScreen.updateFoodDisplay = Utils.overwrittenFunction(
		AnimalScreen.updateFoodDisplay,
		function(s, superFunc, h)
			superFunc(s, h)
			Tonnes.handleAnimals(s, h)
		end
	)
	AnimalScreen.updateConditionDisplay = Utils.overwrittenFunction(
		AnimalScreen.updateConditionDisplay,
		function(s, superFunc, h)
			superFunc(s, h)
			Tonnes.handleAnimals(s, h)
		end
	)
end
if InGameMenuAnimalsFrame then
	InGameMenuAnimalsFrame.updateHusbandryDisplay = Utils.overwrittenFunction(
		InGameMenuAnimalsFrame.updateHusbandryDisplay,
		function(s, superFunc, h)
			superFunc(s, h)
			Tonnes.handleAnimals(s, h)
		end
	)
end

if PlaceableInfoTrigger then
	PlaceableInfoTrigger.onLoad = Utils.overwrittenFunction(
		PlaceableInfoTrigger.onLoad,
		function(self, superFunc, savegame)
			superFunc(self, savegame)
			local sp = self.spec_infoTrigger
			if not sp or not sp.hudBox or sp.hudBox.tTriggerWrapped then return end
			sp.hudBox.tTriggerWrapped = true

			local isSilo = (self.spec_silo ~= nil)
			local isAnimal = (self.spec_husbandry ~= nil or self.spec_husbandryFood ~= nil)

			local oldAdd = sp.hudBox.addLine
			sp.hudBox.addLine = function(b, k, v, acc)
				local allow = false
				if isSilo and Tonnes.enableSilos then
					allow = true
				elseif isAnimal and Tonnes.enableAnimals then
					allow = true
				elseif not isSilo and not isAnimal and (Tonnes.enableSilos or Tonnes.enableAnimals) then
					allow = true
				end

				if Tonnes.enabled and allow and type(v) == "string" then
					local l = parseCleanLiters(v)
					if l then
						local m = Tonnes.getMass(Tonnes.getDescByTitle(k))
						if m then v = Tonnes.formatWeight(l * m) end
					end
				end
				return oldAdd(b, k, v, acc)
			end
		end
	)
end

if VariableWorkWidthHUDExtension ~= nil then
	VariableWorkWidthHUDExtension.draw = Utils.overwrittenFunction(
		VariableWorkWidthHUDExtension.draw,
		function(self, superFunc, ...)
			if not Tonnes.enabled or not Tonnes.enableEquipment
				or not Tonnes.enableAppRate or not Tonnes.enableSpreaders
				or not self.vehicle or not self.vehicle.getVariableWorkWidthUsage then
				return superFunc(self, ...)
			end
			local u = self.vehicle:getVariableWorkWidthUsage()
			if not u then return superFunc(self, ...) end
			local uid = self.vehicle.getSprayerFillUnitIndex
				and self.vehicle:getSprayerFillUnitIndex()
			local fid = (uid and self.vehicle.getFillUnitFillType)
				and self.vehicle:getFillUnitFillType(uid)
			local desc = fid and g_fillTypeManager:getFillTypeByIndex(fid)
			local m = Tonnes.getMass(desc)
			if not m then return superFunc(self, ...) end
			if not Tonnes.enableSeeders and Tonnes.isSeeder(desc, self.vehicle) then
				return superFunc(self, ...)
			end
			if not Tonnes.enableSpreaders and Tonnes.isSpreader(desc, self.vehicle) then
				return superFunc(self, ...)
			end
			local fmt, r = g_i18n:getText("info_workWidthAndUsage"):gsub("(%%d%s*)l/", "%1kg/")
			if r == 0 then return superFunc(self, ...) end

			local width = self.vehicle:getWorkAreaWidth(
				self.variableWorkWidth.widthReferenceWorkArea
			)
			local line = string.format(fmt, MathUtil.round(u * m * 1000), width)

			local _, posX, posY = ...
			posY = posY - self.background.height
			self.background:setPosition(posX, posY)
			self.background:render()
			setTextBold(true)
			setTextColor(1, 1, 1, 1)
			setTextAlignment(RenderText.ALIGN_LEFT)
			renderText(posX + self.titleOffsetX, posY + self.titleOffsetY, self.textSize, self.title)
			setTextBold(false)
			setTextAlignment(RenderText.ALIGN_RIGHT)
			renderText(posX + self.textOffsetX, posY + self.textOffsetY, self.textSize, line)
			setTextAlignment(RenderText.ALIGN_LEFT)

			local bx = posX + self.barOffsetX
			for i = 1, self.numSections do
				local sec = self.variableWorkWidth.sections[i]
				local col = HUD.COLOR.ACTIVE
				self.bar:setColor(col[1], col[2], col[3], col[4] * (not sec.isActive and 0.25 or 1))
				self.bar:setPosition(bx, posY + self.barOffsetY)
				self.bar:render()
				if sec.isCenter then
					local sy = posY + self.separatorOffsetY
					self.separator:setPosition(bx - self.separatorOffsetX - self.separator.width, sy)
					self.separator:render()
					self.separator:setPosition(bx + self.singleBarWidth + self.separatorOffsetX, sy)
					self.separator:render()
				end
				bx = bx + self.singleBarWidth + self.barSpacingX
			end
			return posY
		end
	)
end