# Atualização do Cliente - Integração com Servidor

## ✅ Mudanças Implementadas no Cliente

O cliente foi atualizado para trabalhar com os novos ExtendedOpcodes implementados pelo servidor.

### ExtendedOpcodes Registrados

1. **ExtendedOpcode 200** - Abertura/Fechamento (já existia)
   - Cliente → Servidor: `"requestOpen@"` - Solicita abertura
   - Cliente → Servidor: `"requestData@"` - Solicita dados iniciais
   - Servidor → Cliente: `"open@"` - Pode abrir
   - Servidor → Cliente: `"denied@mensagem@"` - Não pode abrir
   - Servidor → Cliente: `"close@"` - Fechar janela

2. **ExtendedOpcode 201** - Coleta de Recompensa (já existia)
   - Cliente → Servidor: `"collect@DIA@STREAK@"` - Solicita coleta
   - Servidor → Cliente: `"success@DIA@STREAK@RESET@"` - Coleta bem-sucedida
   - Servidor → Cliente: `"error@mensagem@"` - Erro
   - Servidor → Cliente: `"invalid@mensagem@"` - Sequência inválida

3. **ExtendedOpcode 202** - Dados Iniciais ✅ NOVO
   - Servidor → Cliente: `"data@CURRENTDAY@STREAK@COLLECTEDTODAY@COLLECTIONSTATE@"`
   - Formato: `"data@3@2@0@3@"`
     - `CURRENTDAY`: Dia atual (1-7)
     - `STREAK`: Sequência de dias coletados
     - `COLLECTEDTODAY`: 1 se coletou hoje, 0 se não coletou
     - `COLLECTIONSTATE`: Bitmask indicando quais dias foram coletados

4. **ExtendedOpcode 203** - Lista de Recompensas ✅ NOVO
   - Servidor → Cliente: `"rewards@1:ITEMID:COUNT:NAME@2:ITEMID:COUNT:NAME@..."`
   - Formato: `"rewards@1:268:100:gold coin@2:268:200:gold coin@..."`
     - Cada dia: `DIA:ITEMID:COUNT:NOME`
     - Separado por `@`

---

## 🔄 Fluxo de Comunicação

### 1. Abertura da Janela

```
Cliente → Servidor: ExtendedOpcode 200 "requestOpen@"
Servidor → Cliente: ExtendedOpcode 200 "open@" (se em PZ)
Cliente → Servidor: ExtendedOpcode 200 "requestData@" (solicita dados)
Servidor → Cliente: ExtendedOpcode 202 "data@..." (dados iniciais)
Servidor → Cliente: ExtendedOpcode 203 "rewards@..." (lista de recompensas)
```

### 2. Coleta de Recompensa

```
Cliente valida sequência localmente
Cliente → Servidor: ExtendedOpcode 201 "collect@DIA@STREAK@"
Servidor valida tudo e aplica recompensa
Servidor → Cliente: ExtendedOpcode 201 "success@DIA@STREAK@RESET@"
Cliente atualiza interface automaticamente
```

---

## 📝 Observações Importantes

### 1. Solicitação de Dados

O cliente agora solicita dados de duas formas:
- Quando recebe `"open@"` do servidor (após solicitar abertura)
- Quando a função `show()` é chamada diretamente

**Recomendação**: O servidor pode enviar os dados automaticamente quando receber `"requestOpen@"` e responder com `"open@"`, ou pode esperar o cliente solicitar via `"requestData@"`.

### 2. Formato do ExtendedOpcode 202

O cliente espera o formato:
```
"data@CURRENTDAY@STREAK@COLLECTEDTODAY@COLLECTIONSTATE@"
```

**CollectionState** é um número inteiro (bitmask):
- Bit 0 = dia 1 coletado
- Bit 1 = dia 2 coletado
- Bit 2 = dia 3 coletado
- etc.

**Exemplo**: Se dias 1 e 2 foram coletados:
- CollectionState = 3 (binário: 0000011)

### 3. Formato do ExtendedOpcode 203

O cliente espera o formato:
```
"rewards@1:ITEMID:COUNT:NAME@2:ITEMID:COUNT:NAME@..."
```

**Importante**: 
- Cada dia deve ter exatamente 4 valores separados por `:`
- Os dias devem estar em ordem (1, 2, 3...)
- O nome pode conter espaços, mas não deve conter `:` ou `@`

**Exemplo válido**:
```
"rewards@1:268:100:gold coin@2:268:200:gold coin@3:268:300:gold coin@..."
```

### 4. Processamento de CollectionState

O cliente processa o CollectionState assim:
```lua
for i = 1, 7 do
    local bitValue = bit32.rshift(collectionState, i - 1)
    rewards[i].collected = (bit32.band(bitValue, 1) == 1)
end
```

Isso significa que o bit menos significativo representa o dia 1, o segundo bit representa o dia 2, etc.

---

## ✅ Status da Integração

- ✅ ExtendedOpcode 200 registrado e funcionando
- ✅ ExtendedOpcode 201 registrado e funcionando
- ✅ ExtendedOpcode 202 registrado e processando dados
- ✅ ExtendedOpcode 203 registrado e processando lista de recompensas
- ✅ Solicitação automática de dados ao abrir janela
- ✅ Atualização automática da interface após receber dados
- ✅ Validação de sequência no cliente
- ✅ Processamento de reset após 7 dias

---

## 🧪 Testes Recomendados

1. **Teste de Abertura**:
   - Cliente solicita `"requestOpen@"`
   - Servidor responde `"open@"`
   - Servidor envia ExtendedOpcode 202 e 203
   - Cliente exibe dados corretamente

2. **Teste de Coleta**:
   - Cliente envia `"collect@1@0@"`
   - Servidor valida e responde `"success@1@1@false@"`
   - Cliente atualiza interface

3. **Teste de Sequência**:
   - Tentar coletar dia 2 sem coletar dia 1
   - Cliente deve bloquear localmente
   - Se passar, servidor deve bloquear e responder `"invalid@..."`

4. **Teste de Reset**:
   - Coletar todos os 7 dias sequencialmente
   - Após dia 7, servidor deve responder `"success@7@0@true@"`
   - Cliente deve resetar visualmente

---

## 📞 Suporte

Se houver problemas na integração:

1. Verifique os logs do cliente (procure por "Daily Reward:")
2. Verifique se os ExtendedOpcodes estão sendo registrados corretamente
3. Verifique o formato dos dados enviados pelo servidor
4. Teste cada ExtendedOpcode individualmente

O cliente está pronto e aguardando os dados do servidor!
