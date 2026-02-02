# DIAGNÓSTICO - SERVIDOR NÃO RESPONDE

## Problema Identificado

O cliente está enviando `ExtendedOpcode 200` com `"requestOpen@"` corretamente, mas o servidor **NÃO está respondendo**.

Mensagem exibida: "Server did not respond. Please try again."

---

## Verificações Necessárias no Servidor

### 1. Verificar se o ExtendedOpcode está registrado

**Arquivo:** `data/creaturescripts/creaturescripts.xml`

Verificar se existe:
```xml
<event type="extendedopcode" name="DailyReward" script="daily_reward.lua" />
```

E se está registrado no player:
```xml
<event type="extendedopcode" name="DailyReward" />
```

---

### 2. Verificar o Handler do Servidor

**Arquivo:** `data/creaturescripts/scripts/daily_reward.lua`

O código deve estar assim:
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

### 3. Verificar Função do Servidor

**IMPORTANTE:** A função correta é `doSendPlayerExtendedOpcode` (não `doPlayerSendExtendedOpcode`)

Verificar se a função existe no servidor:
```lua
-- Teste rápido no servidor
doSendPlayerExtendedOpcode(cid, 200, "test@")
```

Se não funcionar, pode ser que o nome da função seja diferente. Verificar documentação do servidor.

---

### 4. Verificar Logs do Servidor

Quando o player clicar no botão Daily Reward, o servidor deve mostrar nos logs:
```
DEBUG: Received opcode 200 from player [NOME]
DEBUG: Buffer: requestOpen@
DEBUG: Type: requestOpen
DEBUG: Player in PZ: true/false
DEBUG: Sending 'open@' to player (ou 'denied@')
```

**Se não aparecer nenhum log**, significa que:
- O ExtendedOpcode não está registrado
- O evento não está sendo chamado
- Há erro no creaturescripts.xml

---

### 5. Verificar se Outros ExtendedOpcodes Funcionam

Testar se o ExtendedOpcode 166 (usado pelo Market) funciona:
- Abrir Market Player
- Verificar se movimento bloqueia/desbloqueia

Se o ExtendedOpcode 166 funciona mas o 200 não, pode ser:
- Opcode 200 não está registrado
- Handler não está sendo chamado
- Há conflito com outro sistema

---

## Possíveis Problemas e Soluções

### Problema 1: ExtendedOpcode não registrado

**Sintoma:** Nenhum log aparece no servidor

**Solução:**
1. Verificar `creaturescripts.xml`
2. Recarregar creaturescripts: `/reload creaturescripts`
3. Verificar se o player tem o evento registrado

---

### Problema 2: Função doSendPlayerExtendedOpcode não existe

**Sintoma:** Erro no servidor ao tentar enviar

**Solução:**
Verificar nome correto da função no servidor. Pode ser:
- `doSendPlayerExtendedOpcode`
- `doPlayerSendExtendedOpcode`
- `sendExtendedOpcode`
- Outro nome específico do servidor

---

### Problema 3: Buffer não está sendo parseado corretamente

**Sintoma:** Logs aparecem mas tipo não é "requestOpen"

**Solução:**
Verificar se `buffer:explode("@")` está funcionando. Pode ser que precise usar:
- `buffer:split("@")`
- `string.explode(buffer, "@")`
- Outro método de split

---

### Problema 4: Opcode 200 já está em uso

**Sintoma:** Conflito ou erro ao registrar

**Solução:**
Usar outro opcode (ex: 202, 203, etc.) e atualizar no cliente também.

---

## Teste Rápido no Servidor

Adicionar este código temporário no servidor para testar:

```lua
function onExtendedOpcode(cid, opcode, buffer)
    -- Log TODOS os ExtendedOpcodes recebidos
    print("=== EXTENDED OPCODE DEBUG ===")
    print("Player: " .. getPlayerName(cid))
    print("Opcode: " .. opcode)
    print("Buffer: " .. buffer)
    print("=============================")
    
    if opcode == 200 then
        local param = buffer:explode("@")
        local type = tostring(param[1])
        
        if type == "requestOpen" then
            local pos = getCreaturePosition(cid)
            local isPz = getTilePzInfo(pos)
            
            if isPz then
                doSendPlayerExtendedOpcode(cid, 200, "open@")
                print("Sent: open@")
            else
                doSendPlayerExtendedOpcode(cid, 200, "denied@You must be inside protection zone.")
                print("Sent: denied@")
            end
            return true
        end
    end
    
    return false
end
```

---

## Próximos Passos

1. Verificar logs do servidor quando clicar no botão
2. Se não aparecer nenhum log → problema no registro do ExtendedOpcode
3. Se aparecer log mas não enviar resposta → problema na função doSendPlayerExtendedOpcode
4. Se enviar resposta mas cliente não receber → problema na comunicação

---

## Contato

Se o problema persistir, fornecer:
- Logs completos do servidor
- Código completo do `daily_reward.lua`
- Conteúdo do `creaturescripts.xml`
- Versão do servidor
