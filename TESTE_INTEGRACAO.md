# TESTE DE INTEGRAÇÃO - DAILY REWARD SYSTEM
## Cliente ↔ Servidor

---

## ✅ STATUS DA INTEGRAÇÃO

**Cliente:** ✅ Pronto e configurado
**Servidor:** ✅ Implementado conforme documentação

---

## 🔍 VERIFICAÇÕES REALIZADAS

### Cliente (dailyreward.lua)

✅ **ExtendedOpcode 200 registrado** (linha 28)
```lua
ProtocolGame.registerExtendedOpcode(200, onDailyRewardOpcode)
```

✅ **Handler implementado** (linhas 50-66)
```lua
function onDailyRewardOpcode(protocol, opcode, buffer)
  local param = buffer:split("@")
  local type = tostring(param[1])
  
  if type == "open" then
    show()  -- Abre janela
  elseif type == "denied" then
    -- Mostra mensagem de erro
    local reason = param[2] or tr('You must be inside protection zone.')
    modules.game_textmessage.displayFailureMessage(reason)
  elseif type == "close" then
    hide()  -- Fecha janela
  end
end
```

✅ **Solicitação de abertura** (linha 223)
```lua
protocolGame:sendExtendedOpcode(200, "requestOpen".."@")
```

✅ **Bloqueio de movimento** (linha 241)
```lua
protocolGame:sendExtendedOpcode(166, "naoandar".."@")
```

✅ **Desbloqueio de movimento** (linha 182)
```lua
protocolGame:sendExtendedOpcode(166, "andar".."@")
```

### Servidor (daily_reward.lua)

✅ **Handler implementado**
```lua
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 200 then
        local param = buffer:explode("@")
        local type = tostring(param[1])
        
        if type == "requestOpen" then
            if getTilePzInfo(getCreaturePosition(cid)) then
                doSendPlayerExtendedOpcode(cid, 200, "open@")
            else
                doSendPlayerExtendedOpcode(cid, 200, "denied@You must be inside protection zone.")
            end
            return true
        end
    end
    return false
end
```

---

## 🧪 TESTES A REALIZAR

### Teste 1: Abrir Janela em Protection Zone

**Passos:**
1. Entrar no jogo
2. Ir para uma Protection Zone (templo, cidade, etc.)
3. Clicar no botão Daily Reward (canto superior esquerdo ou Ctrl+D)

**Resultado Esperado:**
- ✅ Janela Daily Reward abre no centro da tela
- ✅ Player não consegue se mover (movimento bloqueado)
- ✅ Overlay invisível bloqueia ações do jogo
- ✅ Botão fica ativado (highlighted)

**Código Cliente Executado:**
```
toggle() → sendExtendedOpcode(200, "requestOpen@")
Servidor responde: ExtendedOpcode 200 com "open@"
onDailyRewardOpcode recebe "open@" → show()
show() → sendExtendedOpcode(166, "naoandar@")
```

---

### Teste 2: Tentar Abrir Fora de Protection Zone

**Passos:**
1. Entrar no jogo
2. Sair da Protection Zone (ir para campo, dungeon, etc.)
3. Clicar no botão Daily Reward

**Resultado Esperado:**
- ❌ Janela NÃO abre
- ✅ Mensagem de erro aparece: "You must be inside protection zone."
- ✅ Player continua podendo se mover normalmente

**Código Cliente Executado:**
```
toggle() → sendExtendedOpcode(200, "requestOpen@")
Servidor responde: ExtendedOpcode 200 com "denied@You must be inside protection zone."
onDailyRewardOpcode recebe "denied@" → displayFailureMessage()
```

---

### Teste 3: Fechar Janela

**Passos:**
1. Abrir janela Daily Reward (em PZ)
2. Clicar no botão "Close" ou pressionar ESC

**Resultado Esperado:**
- ✅ Janela fecha
- ✅ Player volta a conseguir se mover
- ✅ Overlay é removido
- ✅ Botão desativa

**Código Cliente Executado:**
```
hide() → sendExtendedOpcode(166, "andar@")
hide() → dailyRewardWindow:hide()
hide() → destroyOverlay()
```

---

### Teste 4: Verificar Botões

**Passos:**
1. Entrar no jogo
2. Verificar se há dois botões:
   - Botão no topmenu (barra superior direita)
   - Botão simples no canto superior esquerdo com texto "Reward"

**Resultado Esperado:**
- ✅ Ambos os botões aparecem
- ✅ Ambos abrem/fecham a mesma janela
- ✅ Ambos ficam sincronizados (ativados/desativados juntos)

---

## 📋 CHECKLIST DE TESTE

- [ ] Teste 1: Abrir em Protection Zone
- [ ] Teste 2: Tentar abrir fora de Protection Zone
- [ ] Teste 3: Fechar janela
- [ ] Teste 4: Verificar botões
- [ ] Teste 5: Verificar bloqueio de movimento (tentar andar com janela aberta)
- [ ] Teste 6: Verificar overlay (tentar clicar no jogo com janela aberta)
- [ ] Teste 7: Verificar tecla de atalho (Ctrl+D)

---

## 🐛 POSSÍVEIS PROBLEMAS E SOLUÇÕES

### Problema 1: Janela não abre mesmo em PZ

**Possíveis causas:**
- ExtendedOpcode 200 não está registrado no servidor
- Handler não está sendo chamado
- Buffer não está sendo parseado corretamente

**Solução:**
- Verificar se `creaturescripts.xml` está configurado corretamente
- Verificar logs do servidor para erros
- Adicionar debug no servidor:
```lua
print("DEBUG: Received opcode 200, buffer: " .. buffer)
```

---

### Problema 2: Mensagem de erro não aparece

**Possíveis causas:**
- Handler não está recebendo "denied@"
- displayFailureMessage não está funcionando

**Solução:**
- Verificar se servidor está enviando mensagem corretamente
- Verificar console do cliente para erros Lua

---

### Problema 3: Movimento não bloqueia

**Possíveis causas:**
- ExtendedOpcode 166 não está implementado no servidor
- Handler não está processando "naoandar@"

**Solução:**
- Verificar se ExtendedOpcode 166 existe (usado pelo Market)
- Verificar implementação do bloqueio de movimento

---

## 📝 LOGS PARA DEBUG

### Adicionar no Cliente (dailyreward.lua)

```lua
function onDailyRewardOpcode(protocol, opcode, buffer)
  g_logger.info("Daily Reward: Received opcode " .. opcode .. ", buffer: " .. buffer)
  local param = buffer:split("@")
  local type = tostring(param[1])
  g_logger.info("Daily Reward: Type: " .. type)
  
  if type == "open" then
    g_logger.info("Daily Reward: Opening window")
    show()
  elseif type == "denied" then
    local reason = param[2] or tr('You must be inside protection zone.')
    g_logger.info("Daily Reward: Denied - " .. reason)
    modules.game_textmessage.displayFailureMessage(reason)
  elseif type == "close" then
    g_logger.info("Daily Reward: Closing window")
    hide()
  end
end
```

### Adicionar no Servidor (daily_reward.lua)

```lua
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 200 then
        print("DEBUG: Received opcode 200 from player " .. getPlayerName(cid))
        print("DEBUG: Buffer: " .. buffer)
        
        local param = buffer:explode("@")
        local type = tostring(param[1])
        print("DEBUG: Type: " .. type)
        
        if type == "requestOpen" then
            local pos = getCreaturePosition(cid)
            local isPz = getTilePzInfo(pos)
            print("DEBUG: Player in PZ: " .. tostring(isPz))
            
            if isPz then
                print("DEBUG: Sending 'open@' to player")
                doSendPlayerExtendedOpcode(cid, 200, "open@")
            else
                print("DEBUG: Sending 'denied@' to player")
                doSendPlayerExtendedOpcode(cid, 200, "denied@You must be inside protection zone.")
            end
            return true
        end
    end
    
    return false
end
```

---

## ✅ CONCLUSÃO

A integração está **COMPLETA** e **PRONTA PARA TESTE**.

**Cliente:** ✅ Configurado corretamente
**Servidor:** ✅ Implementado conforme especificação

**Próximos passos:**
1. Testar em Protection Zone
2. Testar fora de Protection Zone
3. Verificar bloqueio de movimento
4. Verificar mensagens de erro

Se encontrar algum problema, use os logs de debug acima para identificar a causa.
