# DOCUMENTAÇÃO COMPLETA - DAILY REWARD SYSTEM
## Implementação Servidor - ExtendedOpcodes

---

## RESUMO GERAL

O sistema Daily Reward funciona igual ao sistema Market Player existente. O cliente solicita permissão ao servidor antes de abrir a janela, e o servidor verifica Protection Zone antes de autorizar.

---

## EXTENDED OPCODES UTILIZADOS

### 1. ExtendedOpcode 200 - Comunicação Daily Reward
**Registrado no cliente:** `ProtocolGame.registerExtendedOpcode(200, onDailyRewardOpcode)`

#### 1.1. Cliente → Servidor: Solicitar Abertura
**Quando:** Player clica no botão Daily Reward
**Formato:** `"requestOpen@"`

**Código Cliente:**
```lua
-- Linha 223 do dailyreward.lua
protocolGame:sendExtendedOpcode(200, "requestOpen".."@")
```

**Implementação Servidor (Lua):**
```lua
-- Registrar ExtendedOpcode 200 no servidor
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 200 then
        local param = buffer:split("@")
        local type = tostring(param[1])
        
        if type == "requestOpen" then
            -- Verificar Protection Zone
            if getTilePzInfo(getCreaturePosition(cid)) then
                -- Player está em Protection Zone - Autorizar abertura
                doPlayerSendExtendedOpcode(cid, 200, "open@")
            else
                -- Player NÃO está em Protection Zone - Negar abertura
                doPlayerSendExtendedOpcode(cid, 200, "denied@You must be inside protection zone.")
            end
        elseif type == "collect" then
            -- Processar coleta de recompensa (implementar lógica)
            -- ...
        end
    end
end
```

#### 1.2. Servidor → Cliente: Autorizar Abertura
**Quando:** Player está em Protection Zone
**Formato:** `"open@"`

**Código Cliente (Handler):**
```lua
-- Linhas 54-56 do dailyreward.lua
if type == "open" then
    -- Servidor confirmou que pode abrir (está em Protection Zone)
    show()
end
```

#### 1.3. Servidor → Cliente: Negar Abertura
**Quando:** Player NÃO está em Protection Zone
**Formato:** `"denied@mensagem"` (mensagem opcional após o @)

**Código Cliente (Handler):**
```lua
-- Linhas 57-61 do dailyreward.lua
elseif type == "denied" then
    -- Servidor negou (não está em Protection Zone)
    -- Mensagem igual à do market: "You must be inside protection zone."
    local reason = param[2] or tr('You must be inside protection zone.')
    modules.game_textmessage.displayFailureMessage(reason)
end
```

#### 1.4. Servidor → Cliente: Fechar Janela
**Quando:** Servidor quer forçar fechamento (ex: player saiu de PZ)
**Formato:** `"close@"`

**Código Cliente (Handler):**
```lua
-- Linhas 62-65 do dailyreward.lua
elseif type == "close" then
    -- Servidor pediu para fechar
    hide()
end
```

---

### 2. ExtendedOpcode 166 - Bloqueio de Movimento
**Já existe no servidor** (usado pelo Market Player)

#### 2.1. Cliente → Servidor: Bloquear Movimento
**Quando:** Janela Daily Reward é aberta
**Formato:** `"naoandar@"`

**Código Cliente:**
```lua
-- Linha 241 do dailyreward.lua
protocolGame:sendExtendedOpcode(166, "naoandar".."@")
```

**Implementação Servidor:**
```lua
-- Já deve existir no servidor (igual ao market)
-- Bloquear movimento do player quando receber "naoandar@"
```

#### 2.2. Cliente → Servidor: Desbloquear Movimento
**Quando:** Janela Daily Reward é fechada
**Formato:** `"andar@"`

**Código Cliente:**
```lua
-- Linha 182 do dailyreward.lua
protocolGame:sendExtendedOpcode(166, "andar".."@")
```

**Implementação Servidor:**
```lua
-- Já deve existir no servidor (igual ao market)
-- Desbloquear movimento do player quando receber "andar@"
```

---

### 3. ExtendedOpcode 201 - Coletar Recompensa (FUTURO)
**Quando:** Player clica no botão "Collect Reward"
**Formato:** `"collect@"`

**Código Cliente (Preparado):**
```lua
-- Linha 321 do dailyreward.lua
-- TODO: Implementar quando servidor estiver pronto
-- protocolGame:sendExtendedOpcode(201, "collect".."@")
```

**Implementação Servidor (FUTURO):**
```lua
-- Registrar ExtendedOpcode 201
-- Processar coleta de recompensa diária
-- Verificar se já coletou hoje
-- Dar recompensa do dia atual
-- Atualizar streak
-- Enviar resposta ao cliente
```

---

## FLUXO COMPLETO DE COMUNICAÇÃO

### Fluxo 1: Abrir Janela Daily Reward

```
1. Player clica no botão Daily Reward
   ↓
2. Cliente envia: ExtendedOpcode 200 com "requestOpen@"
   ↓
3. Servidor recebe e verifica:
   - getTilePzInfo(getCreaturePosition(cid))
   ↓
4a. SE está em PZ:
    Servidor envia: ExtendedOpcode 200 com "open@"
    ↓
    Cliente recebe "open@" e abre a janela
    ↓
    Cliente envia: ExtendedOpcode 166 com "naoandar@" (bloqueia movimento)
    
4b. SE NÃO está em PZ:
    Servidor envia: ExtendedOpcode 200 com "denied@You must be inside protection zone."
    ↓
    Cliente recebe "denied@" e mostra mensagem de erro
```

### Fluxo 2: Fechar Janela Daily Reward

```
1. Player fecha a janela (botão Close ou ESC)
   ↓
2. Cliente envia: ExtendedOpcode 166 com "andar@" (desbloqueia movimento)
   ↓
3. Janela fecha
```

---

## CÓDIGO COMPLETO DO CLIENTE

### Handler do ExtendedOpcode 200
```lua
-- Arquivo: modules/game_dailyreward/dailyreward.lua
-- Linhas 50-66

function onDailyRewardOpcode(protocol, opcode, buffer)
  local param = buffer:split("@")
  local type = tostring(param[1])
  
  if type == "open" then
    -- Servidor confirmou que pode abrir (está em Protection Zone)
    show()
  elseif type == "denied" then
    -- Servidor negou (não está em Protection Zone)
    -- Mensagem igual à do market: "You must be inside protection zone."
    local reason = param[2] or tr('You must be inside protection zone.')
    modules.game_textmessage.displayFailureMessage(reason)
  elseif type == "close" then
    -- Servidor pediu para fechar
    hide()
  end
end
```

### Função toggle() - Solicitar Abertura
```lua
-- Arquivo: modules/game_dailyreward/dailyreward.lua
-- Linhas 206-232

function toggle()
  if not dailyRewardWindow then
    return
  end
  
  local isVisible = dailyRewardWindow:isVisible()
  
  if isVisible then
    hide()
  else
    -- Solicita permissão ao servidor para abrir (igual ao market)
    -- O servidor verificará Protection Zone e enviará resposta via ExtendedOpcode 200
    if g_game.isOnline() and g_game.getFeature(GameExtendedOpcode) then
      local protocolGame = g_game.getProtocolGame()
      if protocolGame then
        -- Envia requisição ao servidor para verificar Protection Zone e abrir
        -- O servidor deve responder com ExtendedOpcode 200: "open@" ou "denied@mensagem"
        protocolGame:sendExtendedOpcode(200, "requestOpen".."@")
      else
        modules.game_textmessage.displayFailureMessage(tr('Cannot open Daily Reward: protocol not available.'))
      end
    else
      -- Se não estiver online ou ExtendedOpcode não disponível, mostra erro
      modules.game_textmessage.displayFailureMessage(tr('Cannot open Daily Reward: not online or ExtendedOpcode not available.'))
    end
  end
end
```

### Função show() - Abrir Janela
```lua
-- Arquivo: modules/game_dailyreward/dailyreward.lua
-- Linhas 234-261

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

### Função hide() - Fechar Janela
```lua
-- Arquivo: modules/game_dailyreward/dailyreward.lua
-- Linhas 177-201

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

## EXEMPLO DE IMPLEMENTAÇÃO SERVIDOR (LUA)

```lua
-- ============================================
-- DAILY REWARD SYSTEM - SERVER SIDE
-- ============================================

-- Registrar ExtendedOpcode 200
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 200 then
        local param = buffer:split("@")
        local type = tostring(param[1])
        
        if type == "requestOpen" then
            -- Verificar Protection Zone usando função existente do servidor
            if getTilePzInfo(getCreaturePosition(cid)) then
                -- Player está em Protection Zone - Autorizar abertura
                doPlayerSendExtendedOpcode(cid, 200, "open@")
            else
                -- Player NÃO está em Protection Zone - Negar abertura
                -- Mensagem igual à do market
                doPlayerSendExtendedOpcode(cid, 200, "denied@You must be inside protection zone.")
            end
        elseif type == "collect" then
            -- TODO: Implementar lógica de coleta de recompensa
            -- Verificar se já coletou hoje
            -- Dar recompensa do dia atual
            -- Atualizar streak
            -- Enviar resposta ao cliente
        end
    elseif opcode == 166 then
        -- ExtendedOpcode 166 já deve existir (usado pelo market)
        -- Bloquear/desbloquear movimento do player
        local param = buffer:split("@")
        local type = tostring(param[1])
        
        if type == "naoandar" then
            -- Bloquear movimento do player
            -- Implementar bloqueio de movimento
        elseif type == "andar" then
            -- Desbloquear movimento do player
            -- Implementar desbloqueio de movimento
        end
    end
end

-- Exemplo de verificação Protection Zone (já existe no servidor)
-- function getTilePzInfo(pos)
--     local tileInfo = getTileInfo(pos)
--     if tileInfo and tileInfo.protection then
--         return true
--     end
--     return false
-- end
```

---

## RESUMO DAS MENSAGENS

### Cliente → Servidor

| ExtendedOpcode | Mensagem | Quando | Descrição |
|---------------|----------|--------|-----------|
| 200 | `"requestOpen@"` | Player clica no botão | Solicita permissão para abrir janela |
| 166 | `"naoandar@"` | Janela abre | Bloqueia movimento do player |
| 166 | `"andar@"` | Janela fecha | Desbloqueia movimento do player |
| 201 | `"collect@"` | Player coleta recompensa | Solicita coleta de recompensa (FUTURO) |

### Servidor → Cliente

| ExtendedOpcode | Mensagem | Quando | Descrição |
|---------------|----------|--------|-----------|
| 200 | `"open@"` | Player está em PZ | Autoriza abertura da janela |
| 200 | `"denied@mensagem"` | Player NÃO está em PZ | Nega abertura e mostra mensagem |
| 200 | `"close@"` | Servidor quer fechar | Força fechamento da janela |

---

## FUNÇÃO DE VERIFICAÇÃO PROTECTION ZONE

**Função existente no servidor:**
```lua
getTilePzInfo(pos)
```

**Como usar:**
```lua
-- Verificar se o player está em protection zone
if getTilePzInfo(getCreaturePosition(cid)) then
    -- Player está em protection zone
    -- Autorizar abertura
else
    -- Player NÃO está em protection zone
    -- Negar abertura
end
```

**Exemplo do Market (referência):**
```lua
function onUse(cid, item, fromPosition, itemEx, toPosition)
    if(getTilePzInfo(getCreaturePosition(cid))) then
        onOpenMarketWindow(cid)
    else
        doPlayerSendCancel(cid, "You must be inside protection zone.")
        return true
    end
end
```

---

## CHECKLIST PARA IMPLEMENTAÇÃO SERVIDOR

- [ ] Registrar ExtendedOpcode 200 no servidor
- [ ] Implementar handler para `"requestOpen@"`
- [ ] Verificar Protection Zone usando `getTilePzInfo(getCreaturePosition(cid))`
- [ ] Enviar `"open@"` se estiver em PZ
- [ ] Enviar `"denied@You must be inside protection zone."` se NÃO estiver em PZ
- [ ] Verificar se ExtendedOpcode 166 já existe (usado pelo market)
- [ ] Se não existir, implementar bloqueio/desbloqueio de movimento
- [ ] (FUTURO) Implementar ExtendedOpcode 201 para coleta de recompensa
- [ ] (FUTURO) Implementar lógica de recompensas diárias, streak, etc.

---

## OBSERVAÇÕES IMPORTANTES

1. **ExtendedOpcode 166 já deve existir** no servidor, pois é usado pelo Market Player. Verifique antes de implementar.

2. **Mensagem de erro deve ser exatamente:** `"You must be inside protection zone."` (igual ao market)

3. **Formato das mensagens:** Sempre termina com `"@"` como separador

4. **Verificação PZ:** Use `getTilePzInfo(getCreaturePosition(cid))` que já existe no servidor

5. **Bloqueio de movimento:** Quando a janela abre, o player não deve conseguir se mover até fechar

6. **Referência:** O sistema funciona igual ao Market Player - use como base de implementação

---

## CONTATO E SUPORTE

Para dúvidas sobre a implementação cliente, consulte:
- Arquivo: `modules/game_dailyreward/dailyreward.lua`
- Handler: `onDailyRewardOpcode()` (linha 50)
- Função toggle: `toggle()` (linha 206)
- Função show: `show()` (linha 234)
- Função hide: `hide()` (linha 177)

Para referência de implementação servidor similar:
- Arquivo: `modules/game_marketplayer/marketplayer.lua`
- ExtendedOpcode 110: Market window (linha 182)
- ExtendedOpcode 166: Movement lock (linhas 153, 159, 176, 191)
