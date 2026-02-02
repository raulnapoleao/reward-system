# Imagem Padrão dos Botões da Janela Daily Reward

## 📋 Localização da Imagem

A imagem que aparece em todos os botões da janela do Daily Reward quando não há item definido é:

**Caminho:** `data/images/ui/item.png`

**Localização física:** 
```
C:\Users\raul_\OneDrive\Desktop\Silva Client Original\data\images\ui\item.png
```

---

## 🔍 Como é Usada

### 1. Definição no Estilo
A imagem é definida como padrão no estilo `Item` em `data/styles/10-items.otui`:

```otui
Item < UIItem
  size: 34 34
  padding: 1
  image-source: /images/ui/item  ← IMAGEM PADRÃO AQUI
  font: verdana-11px-rounded
  border-color: white
  color: white
```

### 2. Uso na Janela Daily Reward
Na janela do Daily Reward (`dailyreward.otui`), cada dia tem um widget `Item`:

```otui
DailyRewardDayWidget < Panel
  ...
  Item
    id: rewardItem
    anchors.top: dayNumberLabel.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    margin-top: 3
    size: 40 40
    virtual: true
```

### 3. Quando a Imagem Aparece
A imagem padrão (`item.png`) aparece quando:
- O widget `Item` não tem um `itemId` definido
- O servidor ainda não enviou os dados dos itens
- O item não foi carregado corretamente

### 4. Código Lua que Define o Item
No arquivo `dailyreward.lua`, o item é definido assim:

```lua
if rewardItem and reward.itemId then
  rewardItem:setItemId(reward.itemId)  -- Define o item real
  rewardItem:setItemCount(reward.count or 1)
end
```

**Se `reward.itemId` não existir ou for `nil`, o widget mostra a imagem padrão `item.png`.**

---

## 📁 Estrutura de Arquivos

```
data/
├── images/
│   └── ui/
│       └── item.png          ← IMAGEM PADRÃO DOS BOTÕES
└── styles/
    └── 10-items.otui         ← Estilo que define a imagem padrão
```

---

## 🎨 Detalhes da Imagem

- **Tipo:** Imagem padrão de item vazio
- **Formato:** PNG
- **Uso:** Exibida quando um widget `Item` não tem um `itemId` definido
- **Tamanho:** Depende do tamanho da imagem original
- **Aparência:** Baseado na descrição fornecida, parece ser um ícone de escudo/elmo com cruz dourada

---

## ✅ Resumo

**Imagem padrão dos botões da janela Daily Reward:**

- ✅ **`/images/ui/item.png`** - Imagem padrão exibida quando o widget `Item` não tem um item definido
- **Definida em:** `data/styles/10-items.otui` (linha 4)
- **Usada em:** Todos os 7 widgets `DailyRewardDayWidget` na janela do Daily Reward
- **Substituída por:** A imagem do item real quando `setItemId()` é chamado com um `itemId` válido

---

## 📝 Notas Importantes

1. **Quando o servidor envia os dados dos itens**, cada widget `rewardItem` recebe um `itemId` e a imagem padrão é substituída pela imagem do item real do jogo.

2. **A imagem padrão é temporária** - ela só aparece até que o servidor envie os dados dos itens via `ExtendedOpcode 203` (rewards list).

3. **Se você quiser mudar essa imagem padrão**, você pode:
   - Substituir o arquivo `data/images/ui/item.png`
   - Ou criar um estilo customizado para o `DailyRewardDayWidget` que use uma imagem diferente

4. **A imagem também aparece em outros lugares** do cliente onde widgets `Item` são usados sem um `itemId` definido (inventário, containers, etc.).
