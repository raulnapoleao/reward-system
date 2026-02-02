# DIFERENÇA ENTRE MARKET E DAILY REWARD

## ANÁLISE DO PROBLEMA

### Market (FUNCIONA)
- **Opcode 110**: Servidor → Cliente (servidor ENVIA quando quer abrir)
- **Fluxo**: Servidor detecta ação do player → Envia opcode 110 → Cliente recebe e abre
- **Não há solicitação do cliente**: O servidor abre automaticamente quando necessário

### Daily Reward (NÃO FUNCIONA)
- **Opcode 200**: Cliente → Servidor (cliente SOLICITA) → Servidor → Cliente (servidor RESPONDE)
- **Fluxo**: Cliente clica botão → Envia opcode 200 "requestOpen@" → Servidor deveria responder → Cliente recebe e abre
- **Problema**: Servidor não está respondendo ao ExtendedOpcode 200

---

## DIFERENÇA CRÍTICA

### Market
```lua
-- Market NÃO envia ExtendedOpcode para solicitar abertura
-- O servidor simplesmente ENVIA ExtendedOpcode 110 quando quer abrir
-- O cliente apenas RECEBE e abre

ProtocolGame.registerExtendedOpcode(110, function(protocol, opcode, buffer)
  if type == "market" then
    market:show()  -- Apenas abre quando servidor envia
  end
end)
```

### Daily Reward
```lua
-- Daily Reward ENVIA ExtendedOpcode 200 para SOLICITAR abertura
-- O servidor DEVE RESPONDER com ExtendedOpcode 200

-- Cliente ENVIA:
protocolGame:sendExtendedOpcode(200, "requestOpen".."@")

-- Cliente ESPERA RECEBER:
ProtocolGame.registerExtendedOpcode(200, function(protocol, opcode, buffer)
  if type == "open" then
    show()  -- Abre quando servidor autoriza
  elseif type == "denied" then
    -- Mostra erro quando servidor nega
  end
end)
```

---

## POR QUE O MARKET FUNCIONA E O DAILY REWARD NÃO?

### Market
1. Player faz ação no servidor (usa item, comando, etc.)
2. Servidor detecta ação e verifica PZ
3. Servidor ENVIA ExtendedOpcode 110 com "market@"
4. Cliente recebe e abre janela
5. ✅ Funciona porque servidor está configurado para enviar

### Daily Reward
1. Player clica botão no cliente
2. Cliente ENVIA ExtendedOpcode 200 com "requestOpen@"
3. Servidor DEVERIA receber, verificar PZ e RESPONDER
4. Servidor DEVERIA ENVIAR ExtendedOpcode 200 com "open@" ou "denied@"
5. ❌ NÃO funciona porque servidor não está respondendo

---

## CONCLUSÃO

**NÃO há conflito de opcodes:**
- Market usa opcode 110 (servidor → cliente)
- Daily Reward usa opcode 200 (cliente ↔ servidor)
- Ambos usam opcode 166 para movimento (funciona)

**O problema é:**
- O servidor não está registrando o ExtendedOpcode 200 corretamente
- OU o servidor não está respondendo quando recebe "requestOpen@"
- OU há erro no handler do servidor

---

## SOLUÇÃO

O servidor precisa:
1. Registrar ExtendedOpcode 200 no creaturescripts.xml
2. Implementar handler que RECEBE "requestOpen@" do cliente
3. Verificar Protection Zone
4. RESPONDER com "open@" ou "denied@"

**Código servidor necessário:**
```lua
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 200 then
        local param = buffer:explode("@")
        local type = tostring(param[1])
        
        if type == "requestOpen" then
            -- Verificar PZ
            if getTilePzInfo(getCreaturePosition(cid)) then
                -- RESPONDER ao cliente
                doSendPlayerExtendedOpcode(cid, 200, "open@")
            else
                -- RESPONDER ao cliente
                doSendPlayerExtendedOpcode(cid, 200, "denied@You must be inside protection zone.")
            end
            return true
        end
    end
    return false
end
```

---

## VERIFICAÇÃO

Para confirmar se o problema é no servidor:
1. Verificar logs do servidor quando clicar no botão
2. Se não aparecer nenhum log → ExtendedOpcode 200 não está registrado
3. Se aparecer log mas não enviar resposta → Problema no handler
4. Se enviar resposta mas cliente não receber → Problema na comunicação
