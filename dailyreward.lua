dailyRewardWindow = nil
dailyRewardButton = nil
dailyRewardSimpleButton = nil
dailyRewardOverlay = nil

-- Variáveis locais
local rewards = {}
local currentDay = 1
local streakDays = 0
local collectedToday = false
local canCollect = false

-- Variáveis para animação do botão
local buttonAnimationEvent = nil
local buttonAnimationPhase = 0 -- 0 a 1 (ciclo completo)

ProtocolGame.registerExtendedOpcode(200, function(protocol, opcode, buffer)
  g_logger.info("Daily Reward: Received opcode " .. opcode .. ", buffer: " .. tostring(buffer))
  
  local param = buffer:split("@")
  local type = tostring(param[1])
  
  g_logger.info("Daily Reward: Parsed type: " .. type)
  
  if type == "open" then
    g_logger.info("Daily Reward: Opening window (server authorized)")
    show()
  elseif type == "denied" then
    local reason = param[2] or tr('You must be inside protection zone.')
    g_logger.info("Daily Reward: Access denied - " .. reason)
    modules.game_textmessage.displayFailureMessage(reason)
  elseif type == "close" then
    g_logger.info("Daily Reward: Server requested close")
    hide()
  else
    g_logger.warning("Daily Reward: Unknown type received: " .. type)
  end
end)

ProtocolGame.registerExtendedOpcode(202, function(protocol, opcode, buffer)
  g_logger.info("Daily Reward: Received initial data opcode " .. opcode .. ", buffer: " .. tostring(buffer))
  
  local param = buffer:split("@")
  if param[1] == "data" then
    currentDay = tonumber(param[2]) or 1
    streakDays = tonumber(param[3]) or 0
    collectedToday = (tonumber(param[4]) == 1)
    canCollect = not collectedToday
    
    local collectionState = tonumber(param[5]) or 0
    for i = 1, 7 do
      if rewards[i] then
        local bitValue = bit32.rshift(collectionState, i - 1)
        rewards[i].collected = (bit32.band(bitValue, 1) == 1)
      end
    end
    
    g_logger.info("Daily Reward: Initial data - Day: " .. currentDay .. ", Streak: " .. streakDays .. ", CollectedToday: " .. tostring(collectedToday))
    updateWindow()
    updateButtonAnimation() -- Atualiza animação baseado no estado
  end
end)

ProtocolGame.registerExtendedOpcode(203, function(protocol, opcode, buffer)
  g_logger.info("Daily Reward: Received rewards list opcode " .. opcode .. ", buffer: " .. tostring(buffer))
  
  local param = buffer:split("@")
  if param[1] == "rewards" then
    rewards = {}
    for i = 2, #param do
      local rewardData = param[i]:split(":")
      if #rewardData >= 4 then
        local day = tonumber(rewardData[1])
        local itemId = tonumber(rewardData[2])
        local count = tonumber(rewardData[3])
        local name = rewardData[4]
        
        if day and day >= 1 and day <= 7 then
          rewards[day] = {
            day = day,
            itemId = itemId,
            name = name,
            count = count,
            collected = false -- Será atualizado pelo collectionState
          }
        end
      end
    end
    
    g_logger.info("Daily Reward: Received " .. #rewards .. " rewards")
    updateWindow()
    updateButtonAnimation() -- Atualiza animação baseado no estado
  end
end)

ProtocolGame.registerExtendedOpcode(201, function(protocol, opcode, buffer)
  g_logger.info("Daily Reward: Received collect confirmation opcode " .. opcode .. ", buffer: " .. tostring(buffer))
  
  local param = buffer:split("@")
  local type = tostring(param[1])
  
  if type == "success" then
    -- Coleta bem-sucedida
    local dayCollected = tonumber(param[2]) or currentDay
    local newStreak = tonumber(param[3]) or streakDays
    local resetCycle = (param[4] == "true" or param[4] == "1")
    
    g_logger.info("Daily Reward: Collection successful - Day: " .. dayCollected .. ", Streak: " .. newStreak .. ", Reset: " .. tostring(resetCycle))
    
    -- Atualiza estado local
    collectedToday = true
    streakDays = newStreak
    
    -- Marca o dia como coletado
    if rewards[dayCollected] then
      rewards[dayCollected].collected = true
    end
    
    -- Se resetou o ciclo (coletou todos os 7 dias)
    if resetCycle then
      -- Reseta todos os dias para não coletados
      for i = 1, 7 do
        if rewards[i] then
          rewards[i].collected = false
        end
      end
      -- Reseta para dia 1
      currentDay = 1
      streakDays = 0
      collectedToday = false
      canCollect = true
      modules.game_textmessage.displayGameMessage(tr('Congratulations! You completed the 7-day cycle!'))
    else
      -- Avança para o próximo dia
      if dayCollected < 7 then
        currentDay = dayCollected + 1
      else
        currentDay = 1
      end
      canCollect = false -- Precisa esperar até amanhã
    end
    
    -- Atualiza a interface
    updateWindow()
    updateButtonAnimation() -- Para animação após coletar
    
    -- Mostra mensagem de sucesso
    modules.game_textmessage.displayGameMessage(tr('Daily reward collected successfully!'))
    
  elseif type == "error" then
    -- Erro na coleta
    local errorMsg = param[2] or tr('Failed to collect reward.')
    g_logger.warning("Daily Reward: Collection error - " .. errorMsg)
    modules.game_textmessage.displayFailureMessage(errorMsg)
    
  elseif type == "invalid" then
    -- Sequência inválida (tentou pular dias)
    local errorMsg = param[2] or tr('You must collect rewards in sequence!')
    g_logger.warning("Daily Reward: Invalid sequence - " .. errorMsg)
    modules.game_textmessage.displayFailureMessage(errorMsg)
    
  else
    g_logger.warning("Daily Reward: Unknown collect type received: " .. type)
  end
end)

function init()
  connect(LocalPlayer, {
    onStatesChange = onPlayerStatesChange
  })
  
  connect(g_game, {
    onGameStart = online,
    onGameEnd = offline
  })
  
  dailyRewardWindow = g_ui.loadUI('dailyreward', g_ui.getRootWidget())
  if dailyRewardWindow then
    dailyRewardWindow:hide()
    dailyRewardWindow:setDraggable(false)
  end
  
  dailyRewardButton = modules.client_topmenu.addRightGameToggleButton('dailyRewardButton', tr('Daily Reward'), '/images/game/prey/prey_select', toggle)
  dailyRewardButton:setOn(dailyRewardWindow and dailyRewardWindow:isVisible() or false)
  
  g_keyboard.bindKeyDown('Ctrl+D', toggle)
  
  initializeRewards()
end

function terminate()
  disconnect(g_game, {
    onGameStart = online,
    onGameEnd = offline
  })
  
  disconnect(LocalPlayer, {
    onStatesChange = onPlayerStatesChange
  })
  
  stopButtonAnimation()
  
  if ProtocolGame.unregisterExtendedOpcode then
    ProtocolGame.unregisterExtendedOpcode(200)
    ProtocolGame.unregisterExtendedOpcode(201)
    ProtocolGame.unregisterExtendedOpcode(202)
    ProtocolGame.unregisterExtendedOpcode(203)
  end

  g_keyboard.unbindKeyDown('Ctrl+D')
  
  -- Remove overlay PRIMEIRO para garantir que não interfira
  if dailyRewardOverlay then
    dailyRewardOverlay:destroy()
    dailyRewardOverlay = nil
  end
  
  -- Limpeza de segurança: remove qualquer resquício do overlay
  local rootWidget = g_ui.getRootWidget()
  if rootWidget then
    local remainingOverlay = rootWidget:recursiveGetChildById('dailyRewardOverlay')
    if remainingOverlay then
      remainingOverlay:destroy()
    end
    -- Remove qualquer resquício do botão simples se existir
    local oldButton = rootWidget:recursiveGetChildById('dailyRewardSimpleButton')
    if oldButton then
      oldButton:destroy()
    end
    local oldLabel = rootWidget:recursiveGetChildById('dailyRewardSimpleLabel')
    if oldLabel then
      oldLabel:destroy()
    end
  end
  
  if dailyRewardWindow then
    dailyRewardWindow:destroy()
  end
  if dailyRewardButton then
    dailyRewardButton:destroy()
  end
end

function onPlayerStatesChange(localPlayer, changedStates)
  -- Se necessário, o servidor pode enviar ExtendedOpcode 200 com "close@" para fechar a janela
  -- quando o jogador sair da Protection Zone
  -- Por enquanto, deixamos o servidor gerenciar isso
end

function online()
  -- Função chamada quando entra no jogo (igual ao exph)
  -- Não cria mais o botão simples dinâmico, usa o botão do inventário
  -- createSimpleButton() -- Desabilitado - usando botão do inventário agora
  
  -- Obtém referência ao botão de texto no painel do inventário
  if modules.game_inventory then
    local inventoryRewardButton = modules.game_inventory.getRewardz()
    if inventoryRewardButton then
      g_logger.info("Daily Reward: Inventory text button found")
    else
      g_logger.warning("Daily Reward: Inventory text button not found")
    end
  end
  
  -- Garante que o botão do topmenu seja criado se ainda não foi criado
  if not dailyRewardButton then
    if modules.client_topmenu then
      dailyRewardButton = modules.client_topmenu.addRightGameToggleButton('dailyRewardButton', tr('Daily Reward'), '/images/game/prey/prey_select', toggle)
      if dailyRewardButton then
        dailyRewardButton:setOn(dailyRewardWindow and dailyRewardWindow:isVisible() or false)
      end
    end
  end
  
  if dailyRewardButton and dailyRewardButton:isOn() then
    if dailyRewardWindow then
      dailyRewardWindow:show()
    end
  end
  
  -- Atualiza animação quando entra no jogo (se necessário)
  -- updateButtonAnimation() -- Pode ser removido se não usar mais animação
end

function createSimpleButton()
  if not g_game.isOnline() then return end
  
  local rootPanel = modules.game_interface.getRootPanel()
  if not rootPanel then return end
  
  -- Remove botão antigo se existir
  local oldButton = rootPanel:recursiveGetChildById('dailyRewardSimpleButton')
  if oldButton then
    oldButton:destroy()
  end
  
  -- Remove label antiga se existir
  local oldLabel = rootPanel:recursiveGetChildById('dailyRewardSimpleLabel')
  if oldLabel then
    oldLabel:destroy()
  end
  
  -- Cria container para botão e label
  local buttonContainer = g_ui.createWidget('UIWidget', rootPanel)
  if not buttonContainer then return end
  
  buttonContainer:setId('dailyRewardButtonContainer')
  buttonContainer:setSize({width = 64, height = 80})
  buttonContainer:setPosition({x = 50, y = 40})
  
  -- Cria botão simples (área de clique = área da imagem)
  dailyRewardSimpleButton = g_ui.createWidget('TopToggleButton', buttonContainer)
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:setId('dailyRewardSimpleButton')
    dailyRewardSimpleButton:setIcon('/images/game/prey/prey_select')
    dailyRewardSimpleButton:setTooltip(tr('Daily Reward') .. ' (Ctrl+D)')
    
    -- Ajusta o tamanho do botão para corresponder ao tamanho da imagem
    -- A imagem prey_select provavelmente tem tamanho diferente do padrão 26x26
    -- Vamos usar um tamanho um pouco maior para facilitar clique, mas ainda dentro da imagem
    local buttonSize = 32 -- Tamanho um pouco maior que o padrão para facilitar clique
    dailyRewardSimpleButton:setSize({width = buttonSize, height = buttonSize})
    
    -- Centraliza o botão no container
    -- Container tem 64px de largura, então centraliza: (64-32)/2 = 16
    dailyRewardSimpleButton:setPosition({x = 16, y = 0})
    dailyRewardSimpleButton:setOn(dailyRewardWindow and dailyRewardWindow:isVisible() or false)
    
    -- Garante que toda a área da imagem seja clicável
    dailyRewardSimpleButton.onMouseRelease = function(widget, mousePos, mouseButton)
      if widget:containsPoint(mousePos) and mouseButton ~= MouseMidButton and mouseButton ~= MouseTouch then
        toggle()
        return true
      end
    end
    dailyRewardSimpleButton.onTouchRelease = dailyRewardSimpleButton.onMouseRelease
  end
  
  -- Cria label "Reward" abaixo do botão
  local rewardLabel = g_ui.createWidget('Label', buttonContainer)
  if rewardLabel then
    rewardLabel:setId('dailyRewardSimpleLabel')
    rewardLabel:setText('Reward')
    rewardLabel:setTextAlign(AlignCenter)
    rewardLabel:setFont('verdana-9px')
    rewardLabel:setColor('#AAAAAA')
    rewardLabel:setPosition({x = 0, y = 58})
    rewardLabel:setSize({width = 64, height = 20})
  end
end

function offline()
  stopButtonAnimation()
  
  if dailyRewardWindow then
    dailyRewardWindow:hide()
  end
  if dailyRewardButton then
    dailyRewardButton:setOn(false)
  end
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:destroy()
    dailyRewardSimpleButton = nil
  end
  local rootPanel = modules.game_interface.getRootPanel()
  if rootPanel then
    local container = rootPanel:recursiveGetChildById('dailyRewardButtonContainer')
    if container then
      container:destroy()
    end
  end
end

function hide()
  if dailyRewardOverlay then
    dailyRewardOverlay:destroy()
    dailyRewardOverlay = nil
  end
  if g_game.isOnline() then
    local protocolGame = g_game.getProtocolGame()
    if protocolGame then
      protocolGame:sendExtendedOpcode(166, "andar".."@")
    end
  end
  
  if dailyRewardWindow then
    dailyRewardWindow:hide()
  end
  if dailyRewardButton then
    dailyRewardButton:setOn(false)
  end
  
  -- Garante que overlay foi completamente removido (limpeza dupla para segurança)
  local rootWidget = g_ui.getRootWidget()
  if rootWidget then
    local remainingOverlay = rootWidget:recursiveGetChildById('dailyRewardOverlay')
    if remainingOverlay then
      remainingOverlay:destroy()
      dailyRewardOverlay = nil
    end
  end
end

-- A verificação de Protection Zone é feita pelo servidor
-- O cliente apenas solicita abertura e recebe resposta do servidor via ExtendedOpcode 200

function toggle()
  g_logger.info("Daily Reward: toggle() called")
  
  if not dailyRewardWindow then
    g_logger.error("Daily Reward: Window not initialized!")
    modules.game_textmessage.displayFailureMessage(tr('Daily Reward window not initialized.'))
    return
  end
  
  local isVisible = dailyRewardWindow:isVisible()
  g_logger.info("Daily Reward: Window visible: " .. tostring(isVisible))
  
  if isVisible then
    g_logger.info("Daily Reward: Hiding window")
    hide()
  else
    if not g_game.isOnline() then
      g_logger.warning("Daily Reward: Not online")
      modules.game_textmessage.displayFailureMessage(tr('Cannot open Daily Reward: not online.'))
      return
    end
    
    if not g_game.getFeature(GameExtendedOpcode) then
      g_logger.warning("Daily Reward: ExtendedOpcode feature not available")
      modules.game_textmessage.displayFailureMessage(tr('Cannot open Daily Reward: ExtendedOpcode not available.'))
      return
    end
    
    local protocolGame = g_game.getProtocolGame()
    if not protocolGame then
      g_logger.error("Daily Reward: ProtocolGame not available")
      modules.game_textmessage.displayFailureMessage(tr('Cannot open Daily Reward: protocol not available.'))
      return
    end
    
    g_logger.info("Daily Reward: Sending requestOpen to server")
    
    local success = pcall(function()
      protocolGame:sendExtendedOpcode(200, "requestOpen".."@")
    end)
    
    if not success then
      g_logger.error("Daily Reward: Failed to send ExtendedOpcode 200")
      modules.game_textmessage.displayFailureMessage(tr('Failed to send request to server.'))
      return
    end
    
    g_logger.info("Daily Reward: ExtendedOpcode 200 sent successfully")
    
    scheduleEvent(function()
      if dailyRewardWindow and not dailyRewardWindow:isVisible() then
        g_logger.warning("Daily Reward: Server did not respond after 2 seconds")
        modules.game_textmessage.displayFailureMessage(tr('Server did not respond. Please check server logs and verify ExtendedOpcode 200 is registered.'))
      end
    end, 2000)
  end
end

function show()
  if not dailyRewardWindow then return end
  
  if g_game.isOnline() then
    local protocolGame = g_game.getProtocolGame()
    if protocolGame then
      protocolGame:sendExtendedOpcode(166, "naoandar".."@")
    end
  end
  
  -- Cria overlay invisível para bloquear interações com o jogo
  createOverlay()
  
  dailyRewardWindow:show()
  dailyRewardWindow:raise()
  dailyRewardWindow:focus()
  
  if dailyRewardButton then
    dailyRewardButton:setOn(true)
  end
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:setOn(true)
  end
  
  -- Solicita dados iniciais ao servidor via ExtendedOpcode 200
  -- O servidor pode enviar automaticamente após "open@", mas solicitamos como fallback
  -- O servidor responderá com ExtendedOpcode 202 (dados) e 203 (recompensas)
  if g_game.isOnline() then
    local protocolGame = g_game.getProtocolGame()
    if protocolGame then
      g_logger.info("Daily Reward: Requesting initial data from server (fallback)")
      scheduleEvent(function()
        if protocolGame and dailyRewardWindow and dailyRewardWindow:isVisible() then
          protocolGame:sendExtendedOpcode(200, "requestData".."@")
        end
      end, 200)
    end
  end
  
  updateWindow()
end

function createOverlay()
  if dailyRewardOverlay then
    dailyRewardOverlay:destroy()
    dailyRewardOverlay = nil
  end
  
  if not dailyRewardWindow or not dailyRewardWindow:isVisible() then
    return
  end
  
  local rootWidget = g_ui.getRootWidget()
  if rootWidget then
    dailyRewardOverlay = g_ui.createWidget('UIWidget', rootWidget)
    if dailyRewardOverlay then
      dailyRewardOverlay:setId('dailyRewardOverlay')
      dailyRewardOverlay:fill('parent')
      dailyRewardOverlay:setPhantom(true)
      dailyRewardOverlay:setBackgroundColor('#00000000')
      dailyRewardOverlay:setFocusable(false)
      
      dailyRewardOverlay.onMouseRelease = function(self, mousePos, mouseButton)
        if dailyRewardWindow and dailyRewardWindow:isVisible() then
          local windowPos = dailyRewardWindow:getPosition()
          local windowSize = dailyRewardWindow:getSize()
          if mousePos.x >= windowPos.x and mousePos.x <= windowPos.x + windowSize.width and
             mousePos.y >= windowPos.y and mousePos.y <= windowPos.y + windowSize.height then
            return false
          end
        end
        return true
      end
      
      dailyRewardOverlay.onTouchRelease = dailyRewardOverlay.onMouseRelease
      dailyRewardOverlay.onMousePress = function() return true end
      dailyRewardOverlay.onTouchPress = function() return true end
      
      dailyRewardOverlay.onMouseMove = function(self, mousePos, mouseMoved)
        return false
      end
      
      dailyRewardOverlay.onTouchMove = function(self, mousePos, mouseMoved)
        return false
      end
      
      dailyRewardOverlay:lower()
      if dailyRewardWindow then
        dailyRewardWindow:raise()
      end
    end
  end
end


function collectReward()
  g_logger.info("Daily Reward: collectReward() called")
  g_logger.info("Daily Reward: currentDay=" .. tostring(currentDay) .. ", streakDays=" .. tostring(streakDays) .. ", collectedToday=" .. tostring(collectedToday) .. ", canCollect=" .. tostring(canCollect))
  
  if not g_game.isOnline() then
    g_logger.warning("Daily Reward: Not online")
    modules.game_textmessage.displayFailureMessage(tr('You must be online to collect rewards.'))
    return
  end
  
  if collectedToday then
    g_logger.warning("Daily Reward: Already collected today")
    modules.game_textmessage.displayFailureMessage(tr('You already collected your reward today!'))
    return
  end
  
  if not canCollect then
    g_logger.warning("Daily Reward: Cannot collect yet")
    modules.game_textmessage.displayFailureMessage(tr('You cannot collect the reward yet.'))
    return
  end
  
  -- REMOVIDO: Validação de sequência no cliente
  -- O servidor é responsável por validar a sequência correta
  -- Esta validação estava bloqueando o envio do ExtendedOpcode 201
  -- O servidor já faz essa validação e retorna erro apropriado se necessário
  
  -- Verifica se o dia atual já foi coletado (proteção dupla)
  if rewards[currentDay] and rewards[currentDay].collected then
    g_logger.warning("Daily Reward: Day " .. currentDay .. " already collected")
    modules.game_textmessage.displayFailureMessage(tr('You already collected this reward!'))
    return
  end
  
  -- Envia requisição de coleta ao servidor via ExtendedOpcode 201
  if not g_game.getFeature(GameExtendedOpcode) then
    g_logger.error("Daily Reward: ExtendedOpcode feature not available")
    modules.game_textmessage.displayFailureMessage(tr('ExtendedOpcode feature not available.'))
    return
  end
  
  local protocolGame = g_game.getProtocolGame()
  if not protocolGame then
    g_logger.error("Daily Reward: ProtocolGame not available")
    modules.game_textmessage.displayFailureMessage(tr('Protocol not available.'))
    return
  end
  
  -- Envia requisição: "collect@DIA@STREAK@"
  -- DIA: dia atual (1-7)
  -- STREAK: streak atual (para validação no servidor)
  local collectRequest = "collect@" .. tostring(currentDay) .. "@" .. tostring(streakDays) .. "@"
  
  g_logger.info("Daily Reward: Sending collect request - Day: " .. currentDay .. ", Streak: " .. streakDays .. ", Request: " .. collectRequest)
  
  -- Debug: Verifica estado dos rewards antes de enviar
  for i = 1, 7 do
    if rewards[i] then
      g_logger.info("Daily Reward: Reward Day " .. i .. " - collected: " .. tostring(rewards[i].collected))
    end
  end
  
  local success, err = pcall(function()
    protocolGame:sendExtendedOpcode(201, collectRequest)
  end)
  
  if not success then
    g_logger.error("Daily Reward: Failed to send ExtendedOpcode 201 - Error: " .. tostring(err))
    modules.game_textmessage.displayFailureMessage(tr('Failed to send collect request to server.'))
    return
  end
  
  g_logger.info("Daily Reward: ExtendedOpcode 201 sent successfully!")
  
  -- Mostra mensagem de processamento
  modules.game_textmessage.displayGameMessage(tr('Collecting reward... Please wait.'))
  
  -- Desabilita o botão temporariamente para evitar cliques múltiplos
  local collectButton = dailyRewardWindow and dailyRewardWindow:recursiveGetChildById('collectButton')
  if collectButton then
    collectButton:setEnabled(false)
    collectButton:setText(tr('Processing...'))
    
    -- Reabilita após 3 segundos (caso servidor não responda)
    scheduleEvent(function()
      if collectButton and not collectedToday then
        collectButton:setEnabled(true)
        collectButton:setText(tr('Collect Reward'))
      end
    end, 3000)
  end
end

function initializeRewards()
  -- Inicializa recompensas padrão para os 7 dias (será atualizado pelo servidor)
  rewards = {}
  for i = 1, 7 do
    table.insert(rewards, {
      day = i,
      itemId = 268, -- Gold coin como exemplo
      name = tr('Gold Coin') .. ' x' .. (i * 100),
      count = i * 100,
      collected = false
    })
  end
end

function updateButtonAnimation()
  -- Para animação atual
  stopButtonAnimation()
  
  -- Se pode coletar e não coletou hoje, inicia animação
  if canCollect and not collectedToday then
    startButtonAnimation()
  end
end

function startButtonAnimation()
  -- Para animação anterior se existir
  stopButtonAnimation()
  
  -- Inicia animação pulsante suave
  buttonAnimationPhase = 0
  buttonAnimationEvent = scheduleEvent(animateButton, 50) -- Atualiza a cada 50ms
end

function stopButtonAnimation()
  if buttonAnimationEvent then
    removeEvent(buttonAnimationEvent)
    buttonAnimationEvent = nil
  end
  
  -- Restaura botões ao estado normal
  if dailyRewardButton then
    dailyRewardButton:setOpacity(1.0)
    dailyRewardButton:setImageColor('#ffffffff')
  end
  
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:setOpacity(1.0)
    dailyRewardSimpleButton:setImageColor('#ffffffff')
  end
  
  buttonAnimationPhase = 0
end

function animateButton()
  if not (canCollect and not collectedToday) then
    -- Se não pode mais coletar, para animação
    stopButtonAnimation()
    return
  end
  
  -- Animação suave: opacidade varia de 0.7 a 1.0
  -- Usa função seno para movimento suave
  buttonAnimationPhase = buttonAnimationPhase + 0.05 -- Incremento suave
  if buttonAnimationPhase > 1.0 then
    buttonAnimationPhase = 0 -- Reinicia ciclo
  end
  
  -- Calcula opacidade usando seno (vai de 0.7 a 1.0)
  local opacity = 0.7 + (0.3 * (0.5 + 0.5 * math.sin(buttonAnimationPhase * math.pi * 2)))
  
  -- Calcula brilho suave (cor varia de branco normal a branco brilhante)
  local brightness = math.floor(255 * opacity)
  local colorHex = string.format('#%02x%02x%02xff', brightness, brightness, brightness)
  
  -- Aplica aos botões
  if dailyRewardButton then
    dailyRewardButton:setOpacity(opacity)
    dailyRewardButton:setImageColor(colorHex)
  end
  
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:setOpacity(opacity)
    dailyRewardSimpleButton:setImageColor(colorHex)
  end
  
  -- Agenda próxima atualização
  buttonAnimationEvent = scheduleEvent(animateButton, 50)
end

function updateWindow()
  if not dailyRewardWindow then return end
  
  local dayLabel = dailyRewardWindow:recursiveGetChildById('dayLabel')
  local streakLabel = dailyRewardWindow:recursiveGetChildById('streakLabel')
  local collectButton = dailyRewardWindow:recursiveGetChildById('collectButton')
  local statusLabel = dailyRewardWindow:recursiveGetChildById('statusLabel')
  local rewardsContainer = dailyRewardWindow:recursiveGetChildById('rewardsContainer')
  
  -- Atualiza header
  if dayLabel then
    dayLabel:setText(tr('Day') .. ' ' .. currentDay)
  end
  
  if streakLabel then
    streakLabel:setText(tr('Streak') .. ': ' .. streakDays .. ' ' .. tr('days'))
  end
  
  -- Atualiza botão de coletar
  if collectButton then
    if canCollect and not collectedToday then
      collectButton:setEnabled(true)
      collectButton:setText(tr('Collect Reward'))
    else
      collectButton:setEnabled(false)
      if collectedToday then
        collectButton:setText(tr('Already Collected'))
      else
        collectButton:setText(tr('Not Available'))
      end
    end
  end
  
  -- Atualiza status
  if statusLabel then
    if collectedToday then
      statusLabel:setText(tr('You already collected your reward today!'))
      statusLabel:setColor('#ff0000')
    elseif canCollect then
      statusLabel:setText(tr('Click the button to collect your daily reward!'))
      statusLabel:setColor('#00ff00')
    else
      statusLabel:setText(tr('Daily reward not available yet.'))
      statusLabel:setColor('#ffff00')
    end
  end
  
  -- Atualiza os 7 dias de recompensas
  if rewardsContainer then
    rewardsContainer:destroyChildren()
    
    for i = 1, 7 do
      local reward = rewards[i] or {day = i, itemId = 268, name = tr('Reward'), count = 0, collected = false}
      local dayWidget = createDayWidget(i, reward)
      if dayWidget then
        rewardsContainer:addChild(dayWidget)
      end
    end
  end
  
  -- Atualiza animação do botão baseado no estado
  updateButtonAnimation()
end

function createDayWidget(day, reward)
  local widget = g_ui.createWidget('DailyRewardDayWidget')
  if not widget then return nil end
  
  widget:setId('dayWidget' .. day)
  
  -- Marca como dia atual usando setOn (para estilo $on)
  if day == currentDay then
    widget:setOn(true) -- Ativa estilo com background verde
  end
  
  -- Marca como coletado usando setEnabled (para estilo $disabled)
  if reward.collected or (day < currentDay) then
    widget:setEnabled(false) -- Ativa estilo com opacity reduzida
  end
  
  local dayNumberLabel = widget:getChildById('dayNumberLabel')
  local rewardItem = widget:getChildById('rewardItem')
  local rewardNameLabel = widget:getChildById('rewardNameLabel')
  local collectedLabel = widget:getChildById('collectedLabel')
  
  if dayNumberLabel then
    dayNumberLabel:setText(tr('Day') .. ' ' .. day)
  end
  
  if rewardItem and reward.itemId then
    rewardItem:setItemId(reward.itemId)
    rewardItem:setItemCount(reward.count or 1)
  end
  
  if rewardNameLabel then
    rewardNameLabel:setText(reward.name or tr('Reward'))
  end
  
  if collectedLabel then
    if reward.collected or (day < currentDay) then
      collectedLabel:setVisible(true)
    else
      collectedLabel:setVisible(false)
    end
  end
  
  return widget
end

-- Funções para serem chamadas pelo protocolo quando servidor implementar
function onOpenRewardWall(data)
  if not dailyRewardWindow then return end
  
  -- Atualiza dados recebidos do servidor
  currentDay = data.day or 1
  streakDays = data.streak or 0
  collectedToday = (data.taken == 1)
  canCollect = not collectedToday
  
  -- collectionState: bitmask indicando quais dias foram coletados
  -- Bit 0 = dia 1, Bit 1 = dia 2, etc.
  if data.collectionState then
    local state = data.collectionState
    for i = 1, 7 do
      if rewards[i] then
        -- Verifica se o bit correspondente está setado
        local bitValue = bit32.rshift(state, i - 1)
        rewards[i].collected = (bit32.band(bitValue, 1) == 1)
      end
    end
  end
  
  updateWindow()
  updateButtonAnimation() -- Atualiza animação baseado no estado
end

function onDailyRewardBasic(rewardList, bonusList, status)
  if not dailyRewardWindow then return end
  
  -- Atualiza lista de recompensas dos 7 dias
  if rewardList and #rewardList > 0 then
    -- Garante que temos exatamente 7 dias
    rewards = {}
    for i = 1, 7 do
      -- Cada dia tem 2 recompensas (rewardList tem 14 itens total)
      local rewardIndex = (i - 1) * 2 + 1
      local reward1 = rewardList[rewardIndex]
      local reward2 = rewardList[rewardIndex + 1]
      
      -- Usa a primeira recompensa como principal
      if reward1 then
        rewards[i] = {
          day = i,
          itemId = reward1.itemId or 268,
          name = reward1.name or tr('Reward'),
          count = reward1.count or 1,
          collected = false -- Será atualizado pelo collectionState
        }
      else
        -- Recompensa padrão se não houver dados
        rewards[i] = {
          day = i,
          itemId = 268,
          name = tr('Reward') .. ' ' .. i,
          count = i * 100,
          collected = false
        }
      end
    end
  end
  
  -- Status: 0 = não coletou hoje, 1 = já coletou hoje
  collectedToday = (status == 1)
  canCollect = not collectedToday
  
  updateWindow()
  updateButtonAnimation() -- Atualiza animação baseado no estado
end

function onDailyRewardHistory(historyList)
  -- Implementar quando necessário
end
