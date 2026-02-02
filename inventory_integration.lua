Icons = {}
Icons[PlayerStates.Poison] = { tooltip = tr('You are poisoned'), path = '/images/game/states/poisoned', id = 'condition_poisoned' }
Icons[PlayerStates.Burn] = { tooltip = tr('You are burning'), path = '/images/game/states/burning', id = 'condition_burning' }
Icons[PlayerStates.Energy] = { tooltip = tr('You are electrified'), path = '/images/game/states/electrified', id = 'condition_electrified' }
Icons[PlayerStates.Drunk] = { tooltip = tr('You are drunk'), path = '/images/game/states/drunk', id = 'condition_drunk' }
Icons[PlayerStates.ManaShield] = { tooltip = tr('You are protected by a magic shield'), path = '/images/game/states/magic_shield', id = 'condition_magic_shield' }
Icons[PlayerStates.Paralyze] = { tooltip = tr('You are paralysed'), path = '/images/game/states/slowed', id = 'condition_slowed' }
Icons[PlayerStates.Haste] = { tooltip = tr('You are hasted'), path = '/images/game/states/haste', id = 'condition_haste' }
Icons[PlayerStates.Swords] = { tooltip = tr('You may not logout during a fight'), path = '/images/game/states/logout_block', id = 'condition_logout_block' }
Icons[PlayerStates.Drowning] = { tooltip = tr('You are drowning'), path = '/images/game/states/drowning', id = 'condition_drowning' }
Icons[PlayerStates.Freezing] = { tooltip = tr('You are freezing'), path = '/images/game/states/freezing', id = 'condition_freezing' }
Icons[PlayerStates.Dazzled] = { tooltip = tr('You are dazzled'), path = '/images/game/states/dazzled', id = 'condition_dazzled' }
Icons[PlayerStates.Cursed] = { tooltip = tr('You are cursed'), path = '/images/game/states/cursed', id = 'condition_cursed' }
Icons[PlayerStates.PartyBuff] = { tooltip = tr('You are strengthened'), path = '/images/game/states/strengthened', id = 'condition_strengthened' }
Icons[PlayerStates.PzBlock] = { tooltip = tr('You may not logout or enter a protection zone'), path = '/images/game/states/protection_zone_block', id = 'condition_protection_zone_block' }
Icons[PlayerStates.Pz] = { tooltip = tr('You are within a protection zone'), path = '/images/game/states/protection_zone', id = 'condition_protection_zone' }
Icons[PlayerStates.Bleeding] = { tooltip = tr('You are bleeding'), path = '/images/game/states/bleeding', id = 'condition_bleeding' }
Icons[PlayerStates.Hungry] = { tooltip = tr('You are hungry'), path = '/images/game/states/hungry', id = 'condition_hungry' }

InventorySlotStyles = {
  [InventorySlotHead] = "HeadSlot",
  [InventorySlotNeck] = "NeckSlot",
  [InventorySlotBack] = "BackSlot",
  [InventorySlotBody] = "BodySlot",
  [InventorySlotRight] = "RightSlot",
  [InventorySlotLeft] = "LeftSlot",
  [InventorySlotLeg] = "LegSlot",
  [InventorySlotFeet] = "FeetSlot",
  [InventorySlotFinger] = "FingerSlot",
  [InventorySlotAmmo] = "AmmoSlot"
}

inventoryWindow = nil
inventoryPanel = nil
inventoryButton = nil
purseButton = nil

combatControlsWindow = nil
fightOffensiveBox = nil
fightBalancedBox = nil
fightDefensiveBox = nil
standModeBox = nil
chaseModeBox = nil
safeFightButton = nil
fightModeRadioGroup = nil
buttonPvp = nil

soulLabel = nil
capLabel = nil
conditionPanel = nil

soulcapLabels = nil
battlePanel = nil
menuPanel = nil

soulcapLabelsDuo = nil
soulLabelMin = nil
capLabelMin = nil
battlePanelHor = nil
menuPanelSmall = nil
minimizeButton = nil
questLogButtonz = nil
dailyRewardButtonz = nil

function init()
  connect(LocalPlayer, {
    onInventoryChange = onInventoryChange,
    onBlessingsChange = onBlessingsChange
  })
  connect(g_game, { onGameStart = refresh })

  g_keyboard.bindKeyDown('Ctrl+I', toggle)


  inventoryWindow = g_ui.loadUI('inventory', modules.game_interface.getRightPanel())
  inventoryWindow:disableResize()
  inventoryPanel = inventoryWindow:getChildById('contentsPanel'):getChildById('inventoryPanel')
  if not inventoryWindow.forceOpen then
    inventoryButton = modules.client_topmenu.addRightGameToggleButton('inventoryButton', tr('Inventory') .. ' (Ctrl+I)', '/images/topbuttons/inventory', toggle)
    inventoryButton:setOn(true)
  end
  
  purseButton = inventoryWindow:recursiveGetChildById('purseButton')
  purseButton.onClick = function()
    local purse = g_game.getLocalPlayer():getInventoryItem(InventorySlotPurse)
    if purse then
      g_game.use(purse)
    end
  end

  soulcapLabels = inventoryWindow:getChildById('contentsPanel'):getChildById('soulcapLabels')
  battlePanel = inventoryWindow:getChildById('contentsPanel'):getChildById('battlePanel')
  menuPanel = inventoryWindow:getChildById('contentsPanel'):getChildById('menuPanel')

  soulcapLabelsDuo = inventoryWindow:getChildById('contentsPanel'):getChildById('soulcapLabelsDuo')
  battlePanelHor = inventoryWindow:getChildById('contentsPanel'):getChildById('battlePanelHor')
  menuPanelSmall = inventoryWindow:getChildById('contentsPanel'):getChildById('menuPanelSmall')
  minimizeButton = inventoryWindow:getChildById('contentsPanel'):getChildById('minimizeButton')

  skillsButtonz = inventoryWindow:recursiveGetChildById('skillsButtonz')
  battleButtonz = inventoryWindow:recursiveGetChildById('battleButtonz')
  vipButtonz = inventoryWindow:recursiveGetChildById('vipButtonz')
  ExphButton = inventoryWindow:recursiveGetChildById('exphButton')
  questLogButtonz = inventoryWindow:recursiveGetChildById('questLogButtonz')
  dailyRewardButtonz = inventoryWindow:recursiveGetChildById('dailyRewardButtonz')

  minimizeButton:setOn(true)
  
  -- controls
  fightOffensiveBox = inventoryWindow:recursiveGetChildById('fightOffensiveBox')
  fightBalancedBox = inventoryWindow:recursiveGetChildById('fightBalancedBox')
  fightDefensiveBox = inventoryWindow:recursiveGetChildById('fightDefensiveBox')

  standModeBox = inventoryWindow:recursiveGetChildById('standModeBox')
  chaseModeBox = inventoryWindow:recursiveGetChildById('chaseModeBox')
  safeFightButton = inventoryWindow:recursiveGetChildById('safeFightBox')
  buttonPvp = inventoryWindow:recursiveGetChildById('buttonPvp')

  whiteDoveBox = inventoryWindow:recursiveGetChildById('whiteDoveBox')
  whiteHandBox = inventoryWindow:recursiveGetChildById('whiteHandBox')
  yellowHandBox = inventoryWindow:recursiveGetChildById('yellowHandBox')
  redFistBox = inventoryWindow:recursiveGetChildById('redFistBox')

  fightModeRadioGroup = UIRadioGroup.create()
  fightModeRadioGroup:addWidget(fightOffensiveBox)
  fightModeRadioGroup:addWidget(fightBalancedBox)
  fightModeRadioGroup:addWidget(fightDefensiveBox)

  chaseModeRadioGroup = UIRadioGroup.create()
  chaseModeRadioGroup:addWidget(standModeBox)
  chaseModeRadioGroup:addWidget(chaseModeBox)

  connect(fightModeRadioGroup, { onSelectionChange = onSetFightMode })
  connect(chaseModeRadioGroup, { onSelectionChange = onSetChaseMode })
  connect(safeFightButton, { onCheckChange = onSetSafeFight })
  if buttonPvp then
    connect(buttonPvp, { onClick = onSetSafeFight2 })  
  end
  connect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
    onFightModeChange = update,
    onChaseModeChange = update,
    onSafeFightChange = update,
    onPVPModeChange   = update,
    onWalk = check,
    onAutoWalk = check
  })

  if g_game.isOnline() then
    online()
  end
-- controls end

-- status
  soulLabel = inventoryWindow:recursiveGetChildById('soulLabel')
  capLabel = inventoryWindow:recursiveGetChildById('capLabel')
  soulLabelMin = inventoryWindow:recursiveGetChildById('soulLabelMin')
  capLabelMin = inventoryWindow:recursiveGetChildById('capLabelMin')
  conditionPanel = inventoryWindow:recursiveGetChildById('conditionPanel')


  connect(LocalPlayer, { onStatesChange = onStatesChange,
                         onSoulChange = onSoulChange,
                         onFreeCapacityChange = onFreeCapacityChange })
-- status end
  
  refresh()
  inventoryWindow:setup()
end

function terminate()
  disconnect(LocalPlayer, {
    onInventoryChange = onInventoryChange,
    onBlessingsChange = onBlessingsChange
  })
  disconnect(g_game, { onGameStart = refresh })

  g_keyboard.unbindKeyDown('Ctrl+I')

  -- controls
  if g_game.isOnline() then
    offline()
  end

  fightModeRadioGroup:destroy()
  
  disconnect(g_game, {
    onGameStart = online,
    onGameEnd = offline,
    onFightModeChange = update,
    onChaseModeChange = update,
    onSafeFightChange = update,
    onPVPModeChange   = update,
    onWalk = check,
    onAutoWalk = check
  })
  -- controls end
  -- status
  disconnect(LocalPlayer, { onStatesChange = onStatesChange,
                         onSoulChange = onSoulChange,
                         onFreeCapacityChange = onFreeCapacityChange })
  -- status end

  inventoryWindow:destroy()
  if inventoryButton then
    inventoryButton:destroy()
  end
end

function toggleAdventurerStyle(hasBlessing)
  for slot = InventorySlotFirst, InventorySlotLast do
    local itemWidget = inventoryPanel:getChildById('slot' .. slot)
    if itemWidget then
      itemWidget:setOn(hasBlessing)
    end
  end
end

function refresh()
  local player = g_game.getLocalPlayer()
  for i = InventorySlotFirst, InventorySlotPurse do
    if g_game.isOnline() then
      onInventoryChange(player, i, player:getInventoryItem(i))
    else
      onInventoryChange(player, i, nil)
    end
    toggleAdventurerStyle(player and Bit.hasBit(player:getBlessings(), Blessings.Adventurer) or false)
  end
  if player then
    onSoulChange(player, player:getSoul())
    onFreeCapacityChange(player, player:getFreeCapacity())
    onStatesChange(player, player:getStates(), 0)
  end

  purseButton:setVisible(g_game.getFeature(GamePurseSlot))
end

function toggle()
  if not inventoryButton then
    return
  end
  if inventoryButton:isOn() then
    inventoryWindow:close()
    inventoryButton:setOn(false)
  else
    inventoryWindow:open()
    inventoryButton:setOn(true)
  end
end

function onMiniWindowClose()
  if not inventoryButton then
    return
  end
  inventoryButton:setOn(false)
end

-- hooked events
function onInventoryChange(player, slot, item, oldItem)
  if slot > InventorySlotPurse then return end

  if slot == InventorySlotPurse then
    if g_game.getFeature(GamePurseSlot) then
      --purseButton:setEnabled(item and true or false)
    end
    return
  end

  local itemWidget = inventoryPanel:getChildById('slot' .. slot)
  if item then
    itemWidget:setStyle('InventoryItem')
    itemWidget:setItem(item)
  else
    itemWidget:setStyle(InventorySlotStyles[slot])
    itemWidget:setItem(nil)
  end
end

function onBlessingsChange(player, blessings, oldBlessings)
  local hasAdventurerBlessing = Bit.hasBit(blessings, Blessings.Adventurer)
  if hasAdventurerBlessing ~= Bit.hasBit(oldBlessings, Blessings.Adventurer) then
    toggleAdventurerStyle(hasAdventurerBlessing)
  end
end


-- controls
function update()
  local fightMode = g_game.getFightMode()
  if fightMode == FightOffensive then
    fightModeRadioGroup:selectWidget(fightOffensiveBox)
  elseif fightMode == FightBalanced then
    fightModeRadioGroup:selectWidget(fightBalancedBox)
  else
    fightModeRadioGroup:selectWidget(fightDefensiveBox)
  end

  local chaseMode = g_game.getChaseMode()
  if chaseMode == 1 then
     chaseModeRadioGroup:selectWidget(chaseModeBox, true)
  else
     chaseModeRadioGroup:selectWidget(standModeBox, true)
  end

  local safeFight = g_game.isSafeFight()
  safeFightButton:setChecked(not safeFight)
  if buttonPvp then
    if safeFight then
      buttonPvp:setOn(false)
    else
      buttonPvp:setOn(true)  
    end
  end
  
  if g_game.getFeature(GamePVPMode) then
    local pvpMode = g_game.getPVPMode()
    local pvpWidget = getPVPBoxByMode(pvpMode)
  end
end

function check()
  if modules.client_options.getOption('autoChaseOverride') then
    if g_game.isAttacking() and g_game.getChaseMode() == ChaseOpponent then
      g_game.setChaseMode(DontChase)
    end
  end
end

function online()
  local player = g_game.getLocalPlayer()
  if player then
    local char = g_game.getCharacterName()

    local lastCombatControls = g_settings.getNode('LastCombatControls')

    if not table.empty(lastCombatControls) then
      if lastCombatControls[char] then
        g_game.setFightMode(lastCombatControls[char].fightMode)
        g_game.setChaseMode(lastCombatControls[char].chaseMode)
        g_game.setSafeFight(lastCombatControls[char].safeFight)
        if lastCombatControls[char].pvpMode then
          g_game.setPVPMode(lastCombatControls[char].pvpMode)
        end
      end
    end
  end

  update()
end

function offline()
  local lastCombatControls = g_settings.getNode('LastCombatControls')
  if not lastCombatControls then
    lastCombatControls = {}
  end

  conditionPanel:destroyChildren()

  local player = g_game.getLocalPlayer()
  if player then
    local char = g_game.getCharacterName()
    lastCombatControls[char] = {
      fightMode = g_game.getFightMode(),
      chaseMode = g_game.getChaseMode(),
      safeFight = g_game.isSafeFight()
    }

    if g_game.getFeature(GamePVPMode) then
      lastCombatControls[char].pvpMode = g_game.getPVPMode()
    end

    -- save last combat control settings
    g_settings.setNode('LastCombatControls', lastCombatControls)
  end
end

function onSetFightMode(self, selectedFightButton)
  if selectedFightButton == nil then return end
  local buttonId = selectedFightButton:getId()
  local fightMode
  if buttonId == 'fightOffensiveBox' then
    fightMode = FightOffensive
  elseif buttonId == 'fightBalancedBox' then
    fightMode = FightBalanced
  else
    fightMode = FightDefensive
  end
  g_game.setFightMode(fightMode)
end

function onSetChaseMode(self, checked)
  local chaseMode
  if checked then
    chaseMode = ChaseOpponent
  else
    chaseMode = DontChase
  end
  g_game.setChaseMode(chaseMode)
end

function onSetChaseMode(self, selectedchaseModeBox)
  if selectedchaseModeBox == nil then return end
    local buttonId = selectedchaseModeBox:getId()
  local chaseMode
  
  if buttonId == 'chaseModeBox' then
    chaseMode = ChaseOpponent
  else --standModeBox
    chaseMode = DontChase
  end
  
  g_game.setChaseMode(chaseMode)
end

function onSetSafeFight(self, checked)
  g_game.setSafeFight(not checked)
  if buttonPvp then
    if not checked then
      buttonPvp:setOn(false)
    else
      buttonPvp:setOn(true)  
    end
  end
end

function onSetSafeFight2(self)
  onSetSafeFight(self, not safeFightButton:isChecked())
end

function onSetPVPMode(self, selectedPVPButton)
  if selectedPVPButton == nil then
    return
  end

  local buttonId = selectedPVPButton:getId()
  local pvpMode = PVPWhiteDove
  if buttonId == 'whiteDoveBox' then
    pvpMode = PVPWhiteDove
  elseif buttonId == 'whiteHandBox' then
    pvpMode = PVPWhiteHand
  elseif buttonId == 'yellowHandBox' then
    pvpMode = PVPYellowHand
  elseif buttonId == 'redFistBox' then
    pvpMode = PVPRedFist
  end

  g_game.setPVPMode(pvpMode)
end

function getPVPBoxByMode(mode)
  local widget = nil
  if mode == PVPWhiteDove then
    widget = whiteDoveBox
  elseif mode == PVPWhiteHand then
    widget = whiteHandBox
  elseif mode == PVPYellowHand then
    widget = yellowHandBox
  elseif mode == PVPRedFist then
    widget = redFistBox
  end
  return widget
end

-- status
function toggleIcon(bitChanged)
  local icon = conditionPanel:getChildById(Icons[bitChanged].id)
  if icon then
    icon:destroy()
  else
    icon = loadIcon(bitChanged)
    icon:setParent(conditionPanel)
  end
end

function loadIcon(bitChanged)
  local icon = g_ui.createWidget('ConditionWidget', conditionPanel)
  icon:setId(Icons[bitChanged].id)
  icon:setImageSource(Icons[bitChanged].path)
  icon:setTooltip(Icons[bitChanged].tooltip)
  icon:setImageSize('9 9')
  return icon
end

function onSoulChange(localPlayer, soul)
  if not soul then return end
  soulLabel:setText(tr('') .. '\n' .. soul)
  soulLabelMin:setText(tr('') .. '\n' .. soul)
end

function onFreeCapacityChange(player, freeCapacity)
  if not freeCapacity then return end
  if freeCapacity > 99 then
    freeCapacity = math.floor(freeCapacity * 10) / 10
  end
  if freeCapacity > 999 then
    freeCapacity = math.floor(freeCapacity)
  end
  if freeCapacity > 99999 then
    freeCapacity = math.min(9999, math.floor(freeCapacity/1000)) .. "k"
  end
  capLabel:setText(tr('') .. '\n' .. freeCapacity * 100)
  capLabelMin:setText(tr('') .. '\n' .. freeCapacity * 100)
end

function onStatesChange(localPlayer, now, old)
  if now == old then return end
  local bitsChanged = bit32.bxor(now, old)
  for i = 1, 32 do
    local pow = math.pow(2, i-1)
    if pow > bitsChanged then break end
    local bitChanged = bit32.band(bitsChanged, pow)
    if bitChanged ~= 0 then
      toggleIcon(bitChanged)
    end
  end
end

function helpSite()
  g_platform.openUrl("https://discord.gg/pJds6Kbd")
end

function invToggle()
  if minimizeButton:isOn() then
    inventoryWindow:setHeight(95)
    inventoryWindow:setOn(false)
    minimizeButton:setOn(false)
    inventoryPanel:setVisible(false)
    soulcapLabels:setVisible(false)
    battlePanel:setVisible(false)
    menuPanel:setVisible(false)
    soulcapLabelsDuo:setVisible(true)
    conditionPanel:setSize('94 13')
    conditionPanel:setMarginLeft(24)
    conditionPanel:setMarginBottom(31)
    fightOffensiveBox:setParent(battlePanelHor)
    fightOffensiveBox:addAnchor(AnchorTop, 'parent', AnchorTop)
    fightOffensiveBox:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    fightBalancedBox:setParent(battlePanelHor)
    fightBalancedBox:addAnchor(AnchorTop, 'parent', AnchorTop)
    fightBalancedBox:addAnchor(AnchorLeft, 'prev', AnchorRight)
    fightBalancedBox:setMarginTop(0)
    fightBalancedBox:setMarginLeft(1)
    fightDefensiveBox:setParent(battlePanelHor)
    fightDefensiveBox:addAnchor(AnchorTop, 'parent', AnchorTop)
    fightDefensiveBox:addAnchor(AnchorLeft, 'prev', AnchorRight)
    fightDefensiveBox:setMarginTop(0)
    fightDefensiveBox:setMarginLeft(1)
    standModeBox:setParent(battlePanelHor)
    standModeBox:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    standModeBox:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    chaseModeBox:setParent(battlePanelHor)
    chaseModeBox:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    chaseModeBox:addAnchor(AnchorLeft, 'prev', AnchorRight)
    chaseModeBox:setMarginTop(0)
    chaseModeBox:setMarginLeft(1)
    safeFightButton:setParent(battlePanelHor)
    safeFightButton:addAnchor(AnchorBottom, 'parent', AnchorBottom)
    safeFightButton:addAnchor(AnchorLeft, 'prev', AnchorRight)
    safeFightButton:setMarginTop(0)
    safeFightButton:setMarginLeft(1)
    battlePanelHor:setVisible(true)
    menuPanelSmall:setVisible(true)
  else
    inventoryWindow:setHeight(201)
    inventoryWindow:setOn(true)
    minimizeButton:setOn(true)
    inventoryPanel:setVisible(true)
    soulcapLabels:setVisible(true)
    battlePanel:setVisible(true)
    menuPanel:setVisible(true)
    soulcapLabelsDuo:setVisible(false)
    conditionPanel:setSize('108 13')
    conditionPanel:setMarginLeft(10)
    conditionPanel:setMarginBottom(34)
    fightOffensiveBox:setParent(battlePanel)
    fightOffensiveBox:addAnchor(AnchorTop, 'parent', AnchorTop)
    fightOffensiveBox:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    fightBalancedBox:setParent(battlePanel)
    fightBalancedBox:addAnchor(AnchorTop, 'prev', AnchorBottom)
    fightBalancedBox:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    fightBalancedBox:setMarginTop(1)
    fightBalancedBox:setMarginLeft(0)
    fightDefensiveBox:setParent(battlePanel)
    fightDefensiveBox:addAnchor(AnchorTop, 'prev', AnchorBottom)
    fightDefensiveBox:addAnchor(AnchorLeft, 'parent', AnchorLeft)
    fightDefensiveBox:setMarginTop(1)
    fightDefensiveBox:setMarginLeft(0)
    standModeBox:setParent(battlePanel)
    standModeBox:addAnchor(AnchorTop, 'parent', AnchorTop)
    standModeBox:addAnchor(AnchorRight, 'parent', AnchorRight)
    chaseModeBox:setParent(battlePanel)
    chaseModeBox:addAnchor(AnchorTop, 'prev', AnchorBottom)
    chaseModeBox:addAnchor(AnchorRight, 'parent', AnchorRight)
    chaseModeBox:setMarginTop(1)
    chaseModeBox:setMarginLeft(0)
    safeFightButton:setParent(battlePanel)
    safeFightButton:addAnchor(AnchorTop, 'prev', AnchorBottom)
    safeFightButton:addAnchor(AnchorRight, 'parent', AnchorRight)
    safeFightButton:setMarginTop(1)
    safeFightButton:setMarginLeft(0)
    battlePanelHor:setVisible(false)
    menuPanelSmall:setVisible(false)
  end
end

function getSkillz() return skillsButtonz end
function getBattlez() return battleButtonz end
function getVipz() return vipButtonz end
function getExph() return ExphButton end
function getQuestLogz() return questLogButtonz end
function getRewardz() return dailyRewardButtonz end