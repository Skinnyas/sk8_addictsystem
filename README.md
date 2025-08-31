# 💊 SK8 Addiction System

> 🧠 **Autor:** sk8  
> 🧩 **Platforma:** FiveM (ESX Legacy)  
> 💾 **Databáze:** oxmysql  
> 📦 **Dependencies:** ox_lib, ox_inventory, oxmysql  
> 🖌️ **UI/UX:** SK8 Development Design System  
> 🔄 **Verze:** 1.0.0

---

## 📋 Popis

Komplexní návykový systém pro FiveM servery s pokročilými efekty drog, závislostmi a abstinenčními příznaky. Každá droga má unikátní efekty, riziko závislosti a možnosti léčby.

### ✨ Hlavní funkce

- 🎯 **7 druhů drog** s různými efekty a riziky závislosti
- 💉 **Realistický návykový systém** s postupným zvyšováním závislosti
- 🤢 **Abstinenční příznaky** pro dlouhodobě závislé hráče
- 🏥 **Možnosti léčby** (EMS, rehabilitační léky, detox kity)
- 📊 **Pokročilé NUI** v SK8 designovém systému
- 💾 **Databázové logování** všech akcí a změn
- 🔧 **Plně konfigurovatelné** (efekty, šance závislosti, léčba)

---

## 🎮 Seznam drog a efektů

### ❄️ Kokain (Stimulant)
- **Efekty:** +25 HP, +15 armor, 35% rychlejší pohyb, +20% damage
- **Závislost:** 15% šance, +8% při užití
- **Abstinence:** Poškození HP, pomalý pohyb, třes

### 🌿 Marihuana (Depresant) 
- **Efekty:** Regenerace HP, -50% stress, +hunger, -20% rychlost
- **Závislost:** 8% šance, +5% při užití
- **Abstinence:** +stress, ztráta chuti k jídlu

### 💉 Heroin (Opioid)
- **Efekty:** Imunita k bolesti, euforie, +50 HP, -40% rychlost
- **Závislost:** 35% šance, +12% při užití
- **Abstinence:** Silný třes, zvracení, halucinace

### 💊 Metamfetamin (Stimulant)
- **Efekty:** +50% rychlost, +40% damage, vysoká energie
- **Závislost:** 25% šance, +10% při užití  
- **Abstinence:** Extrémní únava, deprese, paranoia

### 🍺 Alkohol (Depresant)
- **Efekty:** Ztráta koordinace, -40% přesnost, opilost
- **Závislost:** 6% šance, +3% při užití
- **Abstinence:** Třesoucí ruce, úzkost, pocení

### 🌈 LSD (Psychedelikum)
- **Efekty:** Halucinace, zkreslení času, barevné efekty
- **Závislost:** 5% šance, +2% při užití
- **Abstinence:** Flashbacky, zmatek v realitě

### 💊 Extáze (Stimulant)
- **Efekty:** Euforie, vysoká energie, dehydratace
- **Závislost:** 12% šance, +6% při užití
- **Abstinence:** Deprese, únava, problémy s pamětí

---

## 🏥 Možnosti léčby

### 🚑 EMS Léčba
- **Účinnost:** 95%
- **Snížení závislosti:** 40%
- **Cena:** $2,500

### 💊 Rehabilitační lék
- **Účinnost:** 85%
- **Snížení závislosti:** 25%
- **Získání:** Item v ox_inventory

### 🧪 Detox kit
- **Účinnost:** 70%
- **Snížení závislosti:** 15%
- **Získání:** Item v ox_inventory

---

## 📦 Instalace

### 1. Požadavky
```
✅ ESX Legacy
✅ ox_lib
✅ ox_inventory  
✅ oxmysql
✅ ox_target (doporučeno)
```

### 2. Databáze
```sql
-- Spustit sk8_addiction.sql v databázi
source sk8_addiction.sql
```

### 3. ox_inventory integrace
```lua
-- Zkopírovat obsah items.lua do ox_inventory/data/items.lua
-- Nebo importovat items podle dokumentace ox_inventory
```

### 4. Spuštění
```
start sk8_addictsystem
```

---

## ⚙️ Konfigurace

### 🎯 Základní nastavení
```lua
Config.Framework = 'ESX'  -- Framework
Config.Debug = false      -- Debug mód
Config.Locale = 'cs'      -- Jazyk (cs/en)
```

### 💊 Konfigurace drog
```lua
Config.Drugs['cocaine'] = {
    name = 'Kokain',
    emoji = '❄️',
    type = 'stimulant',
    addiction = {
        chance = 15,        -- Šance závislosti při užití
        increase = 8,       -- O kolik % se zvýší závislost
        max_level = 100     -- Maximální úroveň závislosti
    },
    effects = {
        duration = 300000,  -- Délka efektu (ms)
        health_boost = 25,  -- Bonus zdraví
        speed_multiplier = 1.35,
        screen_effect = 'HeistCelebPass'
    },
    withdrawal = {
        start_level = 30,   -- Od jakého % začíná abstinence
        effects = {
            health_drain = 2,
            speed_reduction = 0.7,
            screen_shake = true
        }
    }
}
```

### 🏥 Nastavení léčby
```lua
Config.Treatment = {
    ems_treatment = {
        enabled = true,
        reduction = 40,
        cost = 2500,
        success_rate = 95
    },
    rehab_centers = {
        {
            coords = vector3(338.85, -1394.56, 32.51),
            blip = true,
            name = 'Rehabilitační centrum'
        }
    }
}
```

---

## 📋 Příkazy

### 👤 Hráčské příkazy
```
/addiction - Zkontrolovat svou závislost
```

### 👑 Admin příkazy
```
/resetaddiction [ID] - Resetovat závislosti hráče
/setaddiction [ID] [droga] [level] - Nastavit úroveň závislosti
```

---

## 🔧 Export funkce

### Server-side
```lua
-- Získat úroveň závislosti
local level = exports.sk8_addictsystem:getPlayerAddictionLevel(playerId, 'cocaine')

-- Nastavit úroveň závislosti  
exports.sk8_addictsystem:setPlayerAddictionLevel(playerId, 'cocaine', 50)

-- Resetovat všechny závislosti
exports.sk8_addictsystem:resetPlayerAddictions(playerId)
```

### Client-side
```lua
-- Zjistit, zda je hráč pod vlivem
local isHigh = exports.sk8_addictsystem:isUnderInfluence('cocaine')

-- Zkontrolovat abstinenční příznaky
local hasWithdrawal = exports.sk8_addictsystem:hasWithdrawalSymptoms('cocaine')

-- Získat všechny aktivní efekty
local effects = exports.sk8_addictsystem:getActiveEffects()
```

---

## 🎨 NUI rozhraní

### 🖌️ SK8 Design System
- **Fialovo-bílý gradient** podle SK8 Development
- **Moderní animace** (shimmer, slide-in, glow efekty)
- **Responzivní design** pro všechna zařízení
- **Tmavý theme** s vysokým kontrastem

### 📱 Funkce NUI
- 📊 **Přehled závislostí** s detailními informacemi
- 🏥 **Možnosti léčby** s cenou a účinností
- ⚠️ **Abstinenční příznaky** s vizuálním zobrazením
- 💡 **Informace o drogách** s tipy pro hráče

---

## 📊 Databázové tabulky

### 🗄️ sk8_addiction
```sql
-- Hlavní tabulka závislostí
id, identifier, drug_name, addiction_level, 
last_use, withdrawal_start, total_uses
```

### 📝 sk8_addiction_log
```sql
-- Log všech akcí
id, identifier, drug_name, action, 
old_level, new_level, details, created_at
```

### ⚡ sk8_addiction_effects
```sql
-- Aktivní efekty
id, identifier, drug_name, effect_type,
started_at, expires_at, intensity, active
```

---

## 🚨 Troubleshooting

### ❌ Časté problémy

**Script se nenačítá:**
```
✅ Zkontrolovat dependencies v server.cfg
✅ Spustit SQL před startem scriptu
✅ Restart serveru po instalaci
```

**NUI nefunguje:**
```
✅ Zkontrolovat browser konzoli (F12)
✅ Ověřit ox_lib instalaci
✅ Restartovat resource
```

**Itemy nefungují:**
```
✅ Importovat items.lua do ox_inventory
✅ Restart ox_inventory
✅ Zkontrolovat export funkce
```

**Efekty se neaplikují:**
```
✅ Zkontrolovat client console
✅ Ověřit konfiguraci efektů
✅ Debug mód = true pro více informací
```

---

## 📞 Podpora

### 🔗 Kontakt
- **Discord:** sk8  
- **GitHub:** SK8 Development  
- **Tebex:** [sk8-development.tebex.io](https://sk8-development.tebex.io)

### 🐛 Bug report
Nahlaste chyby s:
- Server verze FiveM
- Chybová zpráva
- Kroky k reprodukci
- Server a client console logy

---

## 📄 Licence

**© 2024 SK8 DEVELOPMENT** - Všechna práva vyhrazena.

Tento script je chráněn autorským právem. Použití, distribuce nebo modifikace bez povolení autora je zakázáno.

---

**🎉 Děkujeme za použití SK8 Addiction System!**

> 💡 **Tip:** Pro nejlepší RP zážitek doporučujeme kombinovat s dalšími SK8 Development scripty.