# CÓDIGO DO BOTÃO DAILY REWARD - CLIENTE

## ARQUIVOS ENVOLVIDOS

1. `modules/game_dailyreward/dailyreward.lua` - Lógica principal
2. `modules/game_dailyreward/dailyreward.otui` - Interface UI
3. `modules/game_dailyreward/dailyreward.otmod` - Definição do módulo
4. `modules/game_interface/interface.otmod` - Registro do módulo (linha 39)

---

## CÓDIGO PRINCIPAL - dailyreward.lua

### 1. REGISTRO DO EXTENDED OPCODE 200 (Linhas 15-42)

```lua
-- Registra ExtendedOpcode para receber resposta do servidor (igual ao market)
-- IMPORTANTE: Registrar no nível do módulo, não dentro de init()
ProtocolGame.registerExtendedOpcode(200, function(protocol, opcode, buffer)
  g_logger.info("Daily Reward: Received opcode " .. opcode .. ", buffer: " .. tostring(buffer))
  
  local param = buffer:split("@")
  local type = tostring(param[1])
  
  g_logger.info("Daily Reward: Parsed type: " .. type)
  
  if type == "open" then
    -- Servidor confirmou que pode abrir (está em Protection Zone)
    g_logger.info("Daily Reward: Opening window (server authorized)")
    show()
  elseif type == "denied" then
    -- Servidor negou (não está em Protection Zone)
    -- Mensagem igual à do market: "You must be inside protection zone."
    local reason = param[2] or tr('You must be inside protection zone.')
    g_logger.info("Daily Reward: Access denied - " .. reason)
    modules.game_textmessage.displayFailureMessage(reason)
  elseif type == "close" then
    -- Servidor pediu para fechar
    g_logger.info("Daily Reward: Server requested close")
    hide()
  else
    g_logger.warning("Daily Reward: Unknown type received: " .. type)
  end
end)
```

---

### 2. FUNÇÃO TOGGLE - CLIQUE NO BOTÃO (Linhas 221-283)

```lua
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
    -- Solicita permissão ao servidor para abrir (igual ao market)
    -- O servidor verificará Protection Zone e enviará resposta via ExtendedOpcode 200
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
    
    -- Envia requisição ao servidor para verificar Protection Zone e abrir
    -- O servidor deve responder com ExtendedOpcode 200: "open@" ou "denied@mensagem"
    g_logger.info("Daily Reward: Sending requestOpen to server")
    
    -- Verifica se conseguiu enviar
    local success = pcall(function()
      protocolGame:sendExtendedOpcode(200, "requestOpen".."@")
    end)
    
    if not success then
      g_logger.error("Daily Reward: Failed to send ExtendedOpcode 200")
      modules.game_textmessage.displayFailureMessage(tr('Failed to send request to server.'))
      return
    end
    
    g_logger.info("Daily Reward: ExtendedOpcode 200 sent successfully")
    
    -- Fallback: se servidor não responder em 2 segundos, mostra mensagem
    scheduleEvent(function()
      if dailyRewardWindow and not dailyRewardWindow:isVisible() then
        g_logger.warning("Daily Reward: Server did not respond after 2 seconds")
        modules.game_textmessage.displayFailureMessage(tr('Server did not respond. Please check server logs and verify ExtendedOpcode 200 is registered.'))
      end
    end, 2000)
  end
end
```

---

### 3. FUNÇÃO SHOW - ABRIR JANELA (Linhas 285-312)

```lua
function show()
  if not dailyRewardWindow then return end
  
  -- Bloqueia movimento no servidor (igual ao market)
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
  
  -- Atualiza a interface quando abre
  updateWindow()
end
```

---

### 4. FUNÇÃO HIDE - FECHAR JANELA (Linhas 192-216)

```lua
function hide()
  -- Desbloqueia movimento no servidor (igual ao market)
  if g_game.isOnline() then
    local protocolGame = g_game.getProtocolGame()
    if protocolGame then
      protocolGame:sendExtendedOpcode(166, "andar".."@")
    end
  end
  
  -- Remove overlay para desbloquear o jogo
  if dailyRewardOverlay then
    dailyRewardOverlay:destroy()
    dailyRewardOverlay = nil
  end
  
  if dailyRewardWindow then
    dailyRewardWindow:hide()
  end
  if dailyRewardButton then
    dailyRewardButton:setOn(false)
  end
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:setOn(false)
  end
end
```

---

### 5. CRIAÇÃO DO BOTÃO NO TOPMENU (Linhas 65-71)

```lua
-- Cria o botão no topmenu
if modules.client_topmenu then
  dailyRewardButton = modules.client_topmenu.addRightGameToggleButton('dailyRewardButton', tr('Daily Reward'), '/images/game/prey/prey_select', toggle)
  if dailyRewardButton then
    dailyRewardButton:setOn(false) -- Começa desligado
  end
end

g_keyboard.bindKeyDown('Ctrl+D', toggle)
```

---

### 6. CRIAÇÃO DO BOTÃO SIMPLES (Linhas 122-172)

```lua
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
  
  -- Cria novo botão simples usando TopToggleButton style
  dailyRewardSimpleButton = g_ui.createWidget('TopToggleButton', rootPanel)
  if dailyRewardSimpleButton then
    dailyRewardSimpleButton:setId('dailyRewardSimpleButton')
    dailyRewardSimpleButton:setIcon('/images/game/prey/prey_select')
    dailyRewardSimpleButton:setTooltip(tr('Daily Reward') .. ' (Ctrl+D)')
    dailyRewardSimpleButton.onMouseRelease = function(widget, mousePos, mouseButton)
      if widget:containsPoint(mousePos) and mouseButton ~= MouseMidButton and mouseButton ~= MouseTouch then
        toggle()
        return true
      end
    end
    dailyRewardSimpleButton.onTouchRelease = dailyRewardSimpleButton.onMouseRelease
    
    -- Posiciona no canto superior esquerdo com espaçamento adequado
    dailyRewardSimpleButton:setPosition({x = 50, y = 20})
    dailyRewardSimpleButton:setOn(dailyRewardWindow and dailyRewardWindow:isVisible() or false)
    
    -- Cria label com texto "Reward" abaixo do botão
    local buttonSize = dailyRewardSimpleButton:getSize()
    local buttonPos = dailyRewardSimpleButton:getPosition()
    local rewardLabel = g_ui.createWidget('Label', rootPanel)
    if rewardLabel then
      rewardLabel:setId('dailyRewardSimpleLabel')
      rewardLabel:setText(tr('Reward'))
      rewardLabel:setTextAlign(AlignCenter)
      rewardLabel:setFont('verdana-9px')
      rewardLabel:setColor('#AAAAAA')
      rewardLabel:setSize({width = buttonSize.width, height = 15})
      rewardLabel:setPosition({x = buttonPos.x, y = buttonPos.y + buttonSize.height + 2})
    end
  end
end
```

---

## RESUMO DAS COMUNICAÇÕES

### Cliente → Servidor

**Linha 264:** Envia requisição para abrir
```lua
protocolGame:sendExtendedOpcode(200, "requestOpen".."@")
```

**Linha 292:** Bloqueia movimento quando abre
```lua
protocolGame:sendExtendedOpcode(166, "naoandar".."@")
```

**Linha 197:** Desbloqueia movimento quando fecha
```lua
protocolGame:sendExtendedOpcode(166, "andar".."@")
```

### Servidor → Cliente

**Linha 25-28:** Recebe autorização para abrir
```lua
if type == "open" then
  show()
end
```

**Linha 29-34:** Recebe negação (não está em PZ)
```lua
elseif type == "denied" then
  local reason = param[2] or tr('You must be inside protection zone.')
  modules.game_textmessage.displayFailureMessage(reason)
end
```

**Linha 35-38:** Recebe comando para fechar
```lua
elseif type == "close" then
  hide()
end
```

---

## PONTOS IMPORTANTES PARA O SERVIDOR

1. **ExtendedOpcode 200** deve estar registrado no servidor
2. Quando receber `"requestOpen@"`, verificar Protection Zone
3. Se em PZ: enviar `"open@"`
4. Se não em PZ: enviar `"denied@You must be inside protection zone."`
5. Função correta: `doSendPlayerExtendedOpcode(cid, 200, "open@")`
6. Buffer usa `@` como separador
7. ExtendedOpcode 166 já existe (usado pelo Market)
