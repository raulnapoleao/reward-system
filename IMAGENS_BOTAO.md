# Imagens Usadas no Botão Daily Reward

## 📋 Lista Completa de Imagens

### 1. Ícone do Botão (Principal)
**Caminho:** `data/images/game/prey/prey_select.png`
- **Uso:** Ícone exibido no botão (tanto no topmenu quanto no botão simples)
- **Localização no código:**
  - `dailyreward.lua` linha 203: Botão do topmenu
  - `dailyreward.lua` linha 283: Botão do topmenu (fallback)
  - `dailyreward.lua` linha 335: Botão simples na interface

### 2. Imagem de Fundo do Botão (Estilo TopToggleButton)
**Caminho:** `data/images/ui/button_top.png`
- **Uso:** Imagem de fundo do estilo `TopToggleButton`
- **Tamanho:** 26x26 pixels (padrão)
- **Estados:**
  - Normal: clip 0,0,26,26
  - Hover: clip 26,0,26,26
  - Pressed: clip 52,0,26,26
- **Localização:** Definido no estilo `TopToggleButton` em `data/styles/20-topmenu.otui`

### 3. Imagem de Botão Ativo (Opcional)
**Caminho:** `data/images/ui/button_top_blink.png`
- **Uso:** Usado quando o botão está ativo (`$on` state)
- **Localização:** Definido no estilo `TopButton` em `data/styles/20-topmenu.otui`
- **Nota:** O `TopToggleButton` não usa esta imagem por padrão, mas pode ser aplicada

---

## 📁 Estrutura de Arquivos

```
data/
├── images/
│   ├── game/
│   │   └── prey/
│   │       └── prey_select.png          ← ÍCONE DO BOTÃO (principal)
│   └── ui/
│       ├── button_top.png               ← Fundo do botão (estilo)
│       └── button_top_blink.png         ← Botão ativo (opcional)
```

---

## 🎨 Detalhes das Imagens

### prey_select.png
- **Tipo:** Ícone do botão
- **Formato:** PNG
- **Uso:** Exibido como ícone dentro do botão `TopToggleButton`
- **Tamanho:** Depende do tamanho da imagem original
- **Localização física:** `C:\Users\raul_\OneDrive\Desktop\Silva Client Original\data\images\game\prey\prey_select.png`

### button_top.png
- **Tipo:** Sprite sheet de botão
- **Formato:** PNG
- **Uso:** Fundo do botão com diferentes estados (normal, hover, pressed)
- **Tamanho:** Sprite sheet com múltiplos frames (26x26 cada)
- **Estados:**
  - Frame 1 (0,0): Estado normal
  - Frame 2 (26,0): Estado hover
  - Frame 3 (52,0): Estado pressed
- **Localização física:** `C:\Users\raul_\OneDrive\Desktop\Silva Client Original\data\images\ui\button_top.png`

### button_top_blink.png
- **Tipo:** Imagem de botão ativo
- **Formato:** PNG
- **Uso:** Usado quando botão está ativo (não usado no TopToggleButton por padrão)
- **Localização física:** `C:\Users\raul_\OneDrive\Desktop\Silva Client Original\data\images\ui\button_top_blink.png`

---

## 🔍 Como são Usadas

### No Código Lua:
```lua
-- Botão do topmenu
dailyRewardButton = modules.client_topmenu.addRightGameToggleButton(
    'dailyRewardButton', 
    tr('Daily Reward'), 
    '/images/game/prey/prey_select',  -- ← ÍCONE AQUI
    toggle
)

-- Botão simples
dailyRewardSimpleButton:setIcon('/images/game/prey/prey_select')  -- ← ÍCONE AQUI
```

### No Estilo OTUI:
```otui
TopToggleButton < UIButton
  size: 26 26
  image-source: /images/ui/button_top  -- ← FUNDO DO BOTÃO AQUI
  image-clip: 0 0 26 26
  icon-color: #ffffffff
```

---

## ✅ Resumo

**Imagens diretamente usadas no botão Daily Reward:**

1. ✅ **`/images/game/prey/prey_select.png`** - Ícone principal (obrigatório)
2. ✅ **`/images/ui/button_top.png`** - Fundo do botão (via estilo TopToggleButton)
3. ⚠️ **`/images/ui/button_top_blink.png`** - Não usado diretamente (apenas no TopButton, não no TopToggleButton)

**Total: 2 imagens principais + 1 opcional**

---

## 📝 Notas

- O botão usa o estilo `TopToggleButton` que já tem a imagem de fundo definida
- Apenas o ícone (`prey_select.png`) precisa ser especificado no código
- A imagem de fundo é aplicada automaticamente pelo estilo
- O tamanho do botão pode ser ajustado, mas o fundo se adapta automaticamente
