# Documentação Completa - Sistema Daily Reward (Recompensa Diária)

## 📋 Índice
1. [Visão Geral](#visão-geral)
2. [O que foi implementado no Cliente](#o-que-foi-implementado-no-cliente)
3. [Comunicação Cliente-Servidor](#comunicação-cliente-servidor)
4. [O que precisa ser implementado no Servidor](#o-que-precisa-ser-implementado-no-servidor)
5. [Estrutura de Dados](#estrutura-de-dados)
6. [Fluxo de Funcionamento](#fluxo-de-funcionamento)
7. [Validações e Segurança](#validações-e-segurança)
8. [Exemplos de Código](#exemplos-de-código)

---

## 🎯 Visão Geral

O sistema Daily Reward permite que jogadores coletem recompensas diárias por 7 dias consecutivos. Cada dia tem uma recompensa específica, e o jogador deve coletar em sequência (dia 1, depois dia 2, etc.). Ao completar os 7 dias, o ciclo reinicia.

### Características Principais:
- ✅ 7 dias de recompensas diferentes
- ✅ Coleta sequencial obrigatória (não pode pular dias)
- ✅ Reset automático após completar os 7 dias
- ✅ Persistência no banco de dados (não zera ao reiniciar servidor)
- ✅ Verificação de Protection Zone obrigatória
- ✅ Bloqueio de movimento durante coleta
- ✅ Validação de sequência no cliente e servidor

---

## ✅ O que foi implementado no Cliente

### 1. Interface Visual
- ✅ Janela central com 7 widgets mostrando cada dia
- ✅ Destaque visual do dia atual (fundo verde)
- ✅ Indicação de dias coletados (marca ✓ e opacidade reduzida)
- ✅ Botão de coleta habilitado/desabilitado conforme status
- ✅ Exibição de streak (sequência de dias coletados)

### 2. Lógica de Coleta
- ✅ Validação de sequência no cliente (não pode pular dias)
- ✅ Verificação se já coletou hoje
- ✅ Envio de requisição ao servidor via ExtendedOpcode 201
- ✅ Processamento de resposta do servidor
- ✅ Atualização automática da interface após coleta
- ✅ Reset visual quando completa os 7 dias

### 3. Comunicação
- ✅ ExtendedOpcode 200: Abertura/fechamento da janela (já funcionando)
- ✅ ExtendedOpcode 201: Coleta de recompensa (implementado, aguardando servidor)
- ✅ ExtendedOpcode 166: Bloqueio de movimento (já funcionando)

### 4. Processamento de Pacotes do Servidor
- ✅ Opcode 0xE2 (OpenRewardWall): Recebe dados iniciais
- ✅ Opcode 0xE4 (DailyRewardBasic): Recebe lista de recompensas
- ✅ Opcode 0xE5 (DailyRewardHistory): Recebe histórico (opcional)

---

## 🔄 Comunicação Cliente-Servidor

### ExtendedOpcode 200 - Abertura/Fechamento (JÁ FUNCIONANDO)

**Cliente → Servidor:**
```
ExtendedOpcode 200: "requestOpen@"
```

**Servidor → Cliente:**
```
ExtendedOpcode 200: "open@"                    // Pode abrir
ExtendedOpcode 200: "denied@mensagem"          // Não pode abrir (não está em PZ)
ExtendedOpcode 200: "close@"                   // Fechar janela
```

### ExtendedOpcode 201 - Coleta de Recompensa (NOVO - PRECISA IMPLEMENTAR)

**Cliente → Servidor:**
```
ExtendedOpcode 201: "collect@DIA@STREAK@"
```
- `DIA`: Dia atual (1-7)
- `STREAK`: Sequência atual de dias coletados (para validação)

**Exemplo:**
```
ExtendedOpcode 201: "collect@3@2@"  // Coletando dia 3, streak atual é 2
```

**Servidor → Cliente:**
```
ExtendedOpcode 201: "success@DIA@STREAK@RESET@"
```
- `DIA`: Dia que foi coletado
- `STREAK`: Nova sequência após coleta
- `RESET`: "true" se completou os 7 dias e resetou, "false" caso contrário

**Exemplos:**
```
ExtendedOpcode 201: "success@3@3@false@"     // Coletou dia 3, streak agora é 3, não resetou
ExtendedOpcode 201: "success@7@0@true@"      // Coletou dia 7, resetou ciclo, streak volta a 0
```

**Erros:**
```
ExtendedOpcode 201: "error@mensagem@"        // Erro genérico
ExtendedOpcode 201: "invalid@mensagem@"      // Sequência inválida (tentou pular dias)
```

---

## 🛠️ O que precisa ser implementado no Servidor

### 1. Handler do ExtendedOpcode 201

Registrar handler para processar requisições de coleta:

```lua
-- No creaturescripts.xml ou onde registra ExtendedOpcodes
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 201 then
        -- Processar coleta de recompensa diária
        handleDailyRewardCollect(cid, buffer)
        return true
    end
    return false
end
```

### 2. Função de Processamento de Coleta

```lua
function handleDailyRewardCollect(cid, buffer)
    -- Parse do buffer: "collect@DIA@STREAK@"
    local params = {}
    for param in string.gmatch(buffer, "([^@]+)") do
        table.insert(params, param)
    end
    
    local action = params[1]  -- "collect"
    local dayRequested = tonumber(params[2]) or 0  -- Dia que quer coletar (1-7)
    local streakClient = tonumber(params[3]) or 0  -- Streak que cliente acha que tem
    
    -- VALIDAÇÕES:
    
    -- 1. Verificar se está em Protection Zone
    if not getTilePzInfo(getCreaturePosition(cid)) then
        doSendPlayerExtendedOpcode(cid, 201, "error@You must be inside protection zone.@")
        return
    end
    
    -- 2. Buscar dados do jogador no banco de dados
    local playerData = getDailyRewardData(cid)
    
    -- 3. Verificar se já coletou hoje
    if playerData.collectedToday then
        doSendPlayerExtendedOpcode(cid, 201, "error@You already collected your reward today!@")
        return
    end
    
    -- 4. Verificar sequência (não pode pular dias)
    if dayRequested ~= playerData.currentDay then
        doSendPlayerExtendedOpcode(cid, 201, "invalid@You must collect rewards in sequence! Current day: " .. playerData.currentDay .. "@")
        return
    end
    
    -- 5. Verificar se coletou o dia anterior (se não é dia 1)
    if dayRequested > 1 then
        if not playerData.collectedDays[dayRequested - 1] then
            doSendPlayerExtendedOpcode(cid, 201, "invalid@You must collect day " .. (dayRequested - 1) .. " first!@")
            return
        end
    end
    
    -- 6. Aplicar recompensa
    local reward = getDailyRewardForDay(dayRequested)
    if not reward then
        doSendPlayerExtendedOpcode(cid, 201, "error@Reward not found for day " .. dayRequested .. "@")
        return
    end
    
    -- Dar item ao jogador
    doPlayerAddItem(cid, reward.itemId, reward.count)
    
    -- 7. Atualizar dados do jogador
    playerData.collectedDays[dayRequested] = true
    playerData.collectedToday = true
    playerData.streakDays = playerData.streakDays + 1
    
    -- 8. Verificar se completou os 7 dias
    local resetCycle = false
    if dayRequested == 7 then
        -- Resetar ciclo
        resetCycle = true
        playerData.currentDay = 1
        playerData.streakDays = 0
        playerData.collectedDays = {}  -- Limpar todos os dias
        playerData.collectedToday = false  -- Pode coletar dia 1 amanhã
    else
        -- Avançar para próximo dia
        playerData.currentDay = dayRequested + 1
    end
    
    -- 9. Salvar no banco de dados
    saveDailyRewardData(cid, playerData)
    
    -- 10. Enviar confirmação ao cliente
    local resetStr = resetCycle and "true" or "false"
    doSendPlayerExtendedOpcode(cid, 201, "success@" .. dayRequested .. "@" .. playerData.streakDays .. "@" .. resetStr .. "@")
    
    -- 11. Mensagem ao jogador
    doPlayerSendTextMessage(cid, MESSAGE_STATUS_DEFAULT, "Daily reward collected! Day " .. dayRequested .. " of 7.")
end
```

### 3. Estrutura de Dados no Banco de Dados

**Tabela sugerida:**
```sql
CREATE TABLE IF NOT EXISTS `daily_rewards` (
  `player_id` INT UNSIGNED NOT NULL,
  `current_day` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `streak_days` INT UNSIGNED NOT NULL DEFAULT 0,
  `collected_today` BOOLEAN NOT NULL DEFAULT FALSE,
  `last_collection_date` DATE NULL,
  `day1_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  `day2_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  `day3_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  `day4_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  `day5_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  `day6_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  `day7_collected` BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (`player_id`),
  FOREIGN KEY (`player_id`) REFERENCES `players`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
```

### 4. Funções de Banco de Dados

```lua
-- Buscar dados do jogador
function getDailyRewardData(cid)
    local guid = getPlayerGUID(cid)
    local result = db.storeQuery("SELECT * FROM `daily_rewards` WHERE `player_id` = " .. guid)
    
    if result then
        local data = {
            currentDay = result.getDataInt(result, "current_day"),
            streakDays = result.getDataInt(result, "streak_days"),
            collectedToday = result.getDataInt(result, "collected_today") == 1,
            lastCollectionDate = result.getDataString(result, "last_collection_date"),
            collectedDays = {
                [1] = result.getDataInt(result, "day1_collected") == 1,
                [2] = result.getDataInt(result, "day2_collected") == 1,
                [3] = result.getDataInt(result, "day3_collected") == 1,
                [4] = result.getDataInt(result, "day4_collected") == 1,
                [5] = result.getDataInt(result, "day5_collected") == 1,
                [6] = result.getDataInt(result, "day6_collected") == 1,
                [7] = result.getDataInt(result, "day7_collected") == 1
            }
        }
        result.free(result)
        
        -- Verificar se precisa resetar (mudou de dia)
        local today = os.date("%Y-%m-%d")
        if data.lastCollectionDate ~= today then
            data.collectedToday = false
            -- Se passou mais de 1 dia, resetar streak
            if data.lastCollectionDate and getDaysDifference(data.lastCollectionDate, today) > 1 then
                data.streakDays = 0
                data.currentDay = 1
                data.collectedDays = {}
            end
        end
        
        return data
    else
        -- Criar registro inicial
        db.executeQuery("INSERT INTO `daily_rewards` (`player_id`, `current_day`, `streak_days`) VALUES (" .. guid .. ", 1, 0)")
        return {
            currentDay = 1,
            streakDays = 0,
            collectedToday = false,
            lastCollectionDate = nil,
            collectedDays = {}
        }
    end
end

-- Salvar dados do jogador
function saveDailyRewardData(cid, data)
    local guid = getPlayerGUID(cid)
    local today = os.date("%Y-%m-%d")
    
    db.executeQuery(string.format([[
        UPDATE `daily_rewards` SET
            `current_day` = %d,
            `streak_days` = %d,
            `collected_today` = %d,
            `last_collection_date` = '%s',
            `day1_collected` = %d,
            `day2_collected` = %d,
            `day3_collected` = %d,
            `day4_collected` = %d,
            `day5_collected` = %d,
            `day6_collected` = %d,
            `day7_collected` = %d
        WHERE `player_id` = %d
    ]],
        data.currentDay,
        data.streakDays,
        data.collectedToday and 1 or 0,
        today,
        data.collectedDays[1] and 1 or 0,
        data.collectedDays[2] and 1 or 0,
        data.collectedDays[3] and 1 or 0,
        data.collectedDays[4] and 1 or 0,
        data.collectedDays[5] and 1 or 0,
        data.collectedDays[6] and 1 or 0,
        data.collectedDays[7] and 1 or 0,
        guid
    ))
end

-- Obter recompensa para um dia específico
function getDailyRewardForDay(day)
    local rewards = {
        [1] = {itemId = 268, count = 100},      -- Gold coin x100
        [2] = {itemId = 268, count = 200},      -- Gold coin x200
        [3] = {itemId = 268, count = 300},      -- Gold coin x300
        [4] = {itemId = 268, count = 500},      -- Gold coin x500
        [5] = {itemId = 268, count = 750},      -- Gold coin x750
        [6] = {itemId = 268, count = 1000},     -- Gold coin x1000
        [7] = {itemId = 268, count = 2000}      -- Gold coin x2000
    }
    return rewards[day]
end

-- Calcular diferença de dias
function getDaysDifference(date1, date2)
    local t1 = os.time({year = tonumber(string.sub(date1, 1, 4)), month = tonumber(string.sub(date1, 6, 7)), day = tonumber(string.sub(date1, 9, 10))})
    local t2 = os.time({year = tonumber(string.sub(date2, 1, 4)), month = tonumber(string.sub(date2, 6, 7)), day = tonumber(string.sub(date2, 9, 10))})
    return math.floor((t2 - t1) / 86400)
end
```

### 5. Envio de Dados Iniciais (Opcode 0xE2)

Quando o jogador abre a janela, o servidor deve enviar:

```lua
-- No handler do ExtendedOpcode 200 "requestOpen"
function onDailyRewardOpen(cid)
    local data = getDailyRewardData(cid)
    
    -- Enviar OpenRewardWall (0xE2)
    local msg = NetworkMessage()
    msg:addByte(0xE2)  -- OpenRewardWall
    msg:addByte(data.currentDay)  -- Dia atual
    msg:addU32(os.time())  -- Timestamp
    msg:addByte(0)  -- Bonus (não usado por enquanto)
    msg:addByte(data.collectedToday and 1 or 0)  -- Já coletou hoje?
    if data.collectedToday then
        msg:addString("Reward")  -- Nome da recompensa coletada
    end
    msg:addU32(data.streakDays)  -- Streak
    msg:addU16(0)  -- Unread (não usado)
    
    -- Collection state (bitmask): cada bit indica se o dia foi coletado
    local collectionState = 0
    for i = 1, 7 do
        if data.collectedDays[i] then
            collectionState = collectionState + bit.lshift(1, i - 1)
        end
    end
    msg:addU16(collectionState)
    
    msg:sendToPlayer(cid)
    msg:delete()
    
    -- Enviar DailyRewardBasic (0xE4) com lista de recompensas
    sendDailyRewardBasic(cid)
end

function sendDailyRewardBasic(cid)
    local msg = NetworkMessage()
    msg:addByte(0xE4)  -- DailyRewardBasic
    msg:addByte(7)  -- Count (7 dias)
    
    -- Enviar 2 recompensas por dia (pode ser item + item ou item + bonus)
    for day = 1, 7 do
        local reward = getDailyRewardForDay(day)
        
        -- Primeira recompensa (item)
        msg:addByte(1)  -- Type: Item
        msg:addU16(reward.itemId)
        msg:addString(getItemNameById(reward.itemId))
        msg:addU32(reward.count)
        
        -- Segunda recompensa (pode ser vazio ou bonus)
        msg:addByte(0)  -- Type: None (ou implementar bonus se quiser)
    end
    
    msg:addByte(0)  -- Max bonus (não usado por enquanto)
    msg:addByte(0)  -- Status: 0 = não coletou hoje, 1 = já coletou
    
    msg:sendToPlayer(cid)
    msg:delete()
end
```

---

## 📊 Estrutura de Dados

### Dados do Jogador (Banco de Dados)
```lua
{
    currentDay = 1-7,           -- Dia atual que pode coletar
    streakDays = 0-7,           -- Sequência de dias coletados
    collectedToday = true/false, -- Já coletou hoje?
    lastCollectionDate = "YYYY-MM-DD", -- Última data de coleta
    collectedDays = {           -- Quais dias foram coletados
        [1] = true/false,
        [2] = true/false,
        ...
        [7] = true/false
    }
}
```

### Recompensas por Dia
```lua
rewards = {
    [1] = {itemId = 268, count = 100},   -- Dia 1
    [2] = {itemId = 268, count = 200},   -- Dia 2
    [3] = {itemId = 268, count = 300},   -- Dia 3
    [4] = {itemId = 268, count = 500},   -- Dia 4
    [5] = {itemId = 268, count = 750},   -- Dia 5
    [6] = {itemId = 268, count = 1000},  -- Dia 6
    [7] = {itemId = 268, count = 2000}   -- Dia 7
}
```

---

## 🔄 Fluxo de Funcionamento

### 1. Abertura da Janela
```
Cliente → Servidor: ExtendedOpcode 200 "requestOpen@"
Servidor verifica Protection Zone
Servidor → Cliente: ExtendedOpcode 200 "open@" ou "denied@mensagem"
Servidor → Cliente: Opcode 0xE2 (OpenRewardWall) com dados
Servidor → Cliente: Opcode 0xE4 (DailyRewardBasic) com recompensas
```

### 2. Coleta de Recompensa
```
Cliente valida sequência localmente
Cliente → Servidor: ExtendedOpcode 201 "collect@DIA@STREAK@"
Servidor valida tudo:
  - Protection Zone
  - Já coletou hoje?
  - Sequência correta?
  - Coletou dia anterior?
Servidor aplica recompensa
Servidor salva no banco
Servidor → Cliente: ExtendedOpcode 201 "success@DIA@STREAK@RESET@"
Cliente atualiza interface
```

### 3. Reset do Ciclo
```
Jogador coleta dia 7
Servidor detecta: dayRequested == 7
Servidor reseta:
  - currentDay = 1
  - streakDays = 0
  - collectedDays = {}
  - collectedToday = false (pode coletar amanhã)
Servidor → Cliente: ExtendedOpcode 201 "success@7@0@true@"
Cliente mostra mensagem de ciclo completo
```

---

## 🔒 Validações e Segurança

### Validações no Servidor (OBRIGATÓRIAS):

1. **Protection Zone**: Só pode coletar em PZ
2. **Já coletou hoje**: Não pode coletar duas vezes no mesmo dia
3. **Sequência**: Deve coletar em ordem (1, 2, 3...)
4. **Dia anterior**: Se não é dia 1, deve ter coletado o dia anterior
5. **Dia atual**: Só pode coletar o dia atual (não pode escolher)
6. **Reset de streak**: Se passar mais de 1 dia sem coletar, reseta streak

### Proteções Implementadas:

- ✅ Validação dupla (cliente + servidor)
- ✅ Verificação de Protection Zone
- ✅ Prevenção de cliques múltiplos
- ✅ Validação de sequência
- ✅ Persistência no banco de dados
- ✅ Reset automático após 7 dias

---

## 📝 Exemplos de Código

### Exemplo Completo de Handler

```lua
-- No creaturescripts.xml
<event type="extendedopcode" name="DailyReward" event="script" value="dailyreward.lua"/>

-- dailyreward.lua
function onExtendedOpcode(cid, opcode, buffer)
    if opcode == 200 then
        -- Abertura da janela (já implementado)
        if buffer == "requestOpen@" then
            if getTilePzInfo(getCreaturePosition(cid)) then
                doSendPlayerExtendedOpcode(cid, 200, "open@")
                sendDailyRewardData(cid)
            else
                doSendPlayerExtendedOpcode(cid, 200, "denied@You must be inside protection zone.@")
            end
            return true
        end
    elseif opcode == 201 then
        -- Coleta de recompensa (IMPLEMENTAR)
        handleDailyRewardCollect(cid, buffer)
        return true
    end
    return false
end
```

---

## ✅ Checklist de Implementação

### No Servidor:

- [ ] Criar tabela `daily_rewards` no banco de dados
- [ ] Implementar função `getDailyRewardData(cid)`
- [ ] Implementar função `saveDailyRewardData(cid, data)`
- [ ] Implementar função `getDailyRewardForDay(day)`
- [ ] Registrar handler do ExtendedOpcode 201
- [ ] Implementar função `handleDailyRewardCollect(cid, buffer)`
- [ ] Implementar validações de segurança
- [ ] Implementar lógica de reset após 7 dias
- [ ] Implementar verificação de mudança de dia (reset streak se necessário)
- [ ] Testar fluxo completo

### Testes Necessários:

- [ ] Coletar dia 1 funciona
- [ ] Tentar coletar dia 2 sem coletar dia 1 → erro
- [ ] Coletar sequencialmente 1-7 funciona
- [ ] Após coletar dia 7, ciclo reseta
- [ ] Não pode coletar duas vezes no mesmo dia
- [ ] Não pode coletar fora de Protection Zone
- [ ] Dados persistem após reiniciar servidor
- [ ] Streak reseta se passar mais de 1 dia sem coletar

---

## 📞 Suporte

Se tiver dúvidas sobre a implementação, consulte:
- `modules/game_dailyreward/dailyreward.lua` - Código do cliente
- `modules/game_protocol/protocol.lua` - Handlers dos opcodes
- Este documento para referência completa

**Importante**: O cliente já está 100% implementado e pronto. Apenas falta implementar o lado do servidor conforme esta documentação.
