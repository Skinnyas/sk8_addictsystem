class AddictionSystem {
    constructor() {
        this.currentAddictions = {};
        this.treatmentOptions = {};
        this.drugsConfig = {};
        this.isVisible = false;
        
        this.bindEvents();
        this.setupMessageListener();
    }
    
    bindEvents() {
        const closeBtn = document.getElementById('closeBtn');
        const addictionMenu = document.getElementById('addictionMenu');
        
        closeBtn?.addEventListener('click', () => {
            this.closeMenu();
        });
        
        addictionMenu?.addEventListener('click', (e) => {
            if (e.target === addictionMenu) {
                this.closeMenu();
            }
        });
        
        document.addEventListener('keydown', (e) => {
            if (e.key === 'Escape' && this.isVisible) {
                this.closeMenu();
            }
        });
        
        document.addEventListener('click', (e) => {
            if (e.target.classList.contains('treatment-btn')) {
                const treatmentType = e.target.dataset.type;
                const drugSelect = document.getElementById('drugSelect');
                const selectedDrug = drugSelect?.value;
                
                if (selectedDrug) {
                    this.requestTreatment(treatmentType, selectedDrug);
                } else {
                    this.showNotification('error', 'Vyberte drogu pro léčbu');
                }
            }
        });
    }
    
    setupMessageListener() {
        window.addEventListener('message', (event) => {
            const data = event.data;
            
            switch (data.action) {
                case 'openAddictionMenu':
                    this.openMenu(data.addictions, data.treatments, data.drugs);
                    break;
                case 'showNotification':
                    this.showNotification(data.type, data.message, data.duration);
                    break;
            }
        });
    }
    
    openMenu(addictions, treatments, drugs) {
        this.currentAddictions = addictions || {};
        this.treatmentOptions = treatments || {};
        this.drugsConfig = drugs || {};
        
        this.updateAddictionsList();
        this.updateTreatmentsList();
        
        const menu = document.getElementById('addictionMenu');
        menu.style.display = 'flex';
        this.isVisible = true;
        
        document.body.style.cursor = 'default';
    }
    
    closeMenu() {
        const menu = document.getElementById('addictionMenu');
        menu.style.display = 'none';
        this.isVisible = false;
        
        this.sendToLua('closeMenu');
    }
    
    updateAddictionsList() {
        const container = document.getElementById('addictionsList');
        const noAddictions = document.getElementById('noAddictions');
        
        const hasAddictions = Object.keys(this.currentAddictions).some(
            drugName => this.currentAddictions[drugName].level > 0
        );
        
        if (!hasAddictions) {
            noAddictions.style.display = 'block';
            return;
        }
        
        noAddictions.style.display = 'none';
        
        let html = '';
        for (const [drugName, addiction] of Object.entries(this.currentAddictions)) {
            if (addiction.level > 0) {
                const drugConfig = this.drugsConfig[drugName];
                if (!drugConfig) continue;
                
                const levelClass = addiction.level < 30 ? 'low' : 
                                  addiction.level < 70 ? 'medium' : 'high';
                
                const hasWithdrawal = addiction.withdrawalStart;
                const lastUse = addiction.lastUse ? 
                    new Date(addiction.lastUse).toLocaleDateString('cs-CZ') : 
                    'Nikdy';
                
                html += `
                    <div class="addiction-item" data-drug="${drugName}">
                        <div class="addiction-header">
                            <div class="drug-name">
                                <span class="drug-emoji">${drugConfig.emoji}</span>
                                <span>${drugConfig.name}</span>
                            </div>
                            <div class="addiction-level ${levelClass}">${addiction.level}%</div>
                        </div>
                        
                        <div class="addiction-details">
                            <div class="detail-item">
                                <div>Poslední užití:</div>
                                <div class="detail-value">${lastUse}</div>
                            </div>
                            <div class="detail-item">
                                <div>Celkem užití:</div>
                                <div class="detail-value">${addiction.totalUses}x</div>
                            </div>
                            <div class="detail-item">
                                <div>Typ drogy:</div>
                                <div class="detail-value">${this.translateDrugType(drugConfig.type)}</div>
                            </div>
                            <div class="detail-item">
                                <div>Riziko závislosti:</div>
                                <div class="detail-value">${drugConfig.addiction.chance}%</div>
                            </div>
                        </div>
                        
                        ${hasWithdrawal ? this.generateWithdrawalStatus(drugName, drugConfig) : ''}
                    </div>
                `;
            }
        }
        
        container.innerHTML = html;
    }
    
    generateWithdrawalStatus(drugName, drugConfig) {
        const effects = Object.keys(drugConfig.withdrawal.effects);
        const translatedEffects = effects.map(effect => this.translateWithdrawalEffect(effect));
        
        return `
            <div class="withdrawal-status">
                <h4>⚠️ Abstinenční příznaky</h4>
                <div class="withdrawal-effects">
                    ${translatedEffects.map(effect => 
                        `<span class="effect-tag">${effect}</span>`
                    ).join('')}
                </div>
            </div>
        `;
    }
    
    updateTreatmentsList() {
        const container = document.getElementById('treatmentsList');
        const hasAddictions = Object.keys(this.currentAddictions).some(
            drugName => this.currentAddictions[drugName].level > 0
        );
        
        if (!hasAddictions) {
            container.innerHTML = `
                <div class="no-treatment-needed">
                    <p style="color: var(--text-secondary); text-align: center; padding: 20px;">
                        🎉 Žádná léčba není potřeba - nejste závislý/á na žádné substanci!
                    </p>
                </div>
            `;
            return;
        }
        
        const drugSelect = this.generateDrugSelect();
        
        let html = `
            <div style="margin-bottom: 20px;">
                <label style="color: var(--text-secondary); display: block; margin-bottom: 8px;">
                    Vyberte drogu k léčbě:
                </label>
                ${drugSelect}
            </div>
        `;
        
        if (this.treatmentOptions.ems && this.treatmentOptions.ems.available) {
            const ems = this.treatmentOptions.ems;
            html += `
                <div class="treatment-item">
                    <div class="treatment-info">
                        <div class="treatment-icon">🚑</div>
                        <div class="treatment-details">
                            <h3>EMS Léčba</h3>
                            <p>Profesionální lékařská péče</p>
                            <div class="treatment-stats">
                                <span class="stat">Účinnost: ${ems.success_rate}%</span>
                                <span class="stat">Snížení: ${ems.reduction}%</span>
                                <span class="stat cost">Cena: $${ems.cost.toLocaleString()}</span>
                            </div>
                        </div>
                    </div>
                    <button class="btn btn-success treatment-btn" data-type="ems">
                        Požádat o léčbu
                    </button>
                </div>
            `;
        }
        
        for (const [itemName, item] of Object.entries(this.treatmentOptions)) {
            if (itemName !== 'ems' && item.available) {
                const icon = itemName === 'rehab_medication' ? '💊' : '🧪';
                html += `
                    <div class="treatment-item">
                        <div class="treatment-info">
                            <div class="treatment-icon">${icon}</div>
                            <div class="treatment-details">
                                <h3>${item.name}</h3>
                                <p>Dostupné: ${item.count}x</p>
                                <div class="treatment-stats">
                                    <span class="stat">Účinnost: ${item.success_rate}%</span>
                                    <span class="stat">Snížení: ${item.reduction}%</span>
                                </div>
                            </div>
                        </div>
                        <button class="btn btn-primary treatment-btn" data-type="${itemName}">
                            Použít item
                        </button>
                    </div>
                `;
            }
        }
        
        container.innerHTML = html;
    }
    
    generateDrugSelect() {
        const addictedDrugs = Object.entries(this.currentAddictions)
            .filter(([_, addiction]) => addiction.level > 0)
            .map(([drugName, _]) => {
                const drugConfig = this.drugsConfig[drugName];
                return drugConfig ? { name: drugName, config: drugConfig } : null;
            })
            .filter(Boolean);
        
        if (addictedDrugs.length === 0) {
            return '<p>Žádné závislosti k léčbě</p>';
        }
        
        const options = addictedDrugs.map(({name, config}) => 
            `<option value="${name}">${config.emoji} ${config.name} (${this.currentAddictions[name].level}%)</option>`
        ).join('');
        
        return `
            <select id="drugSelect" style="
                width: 100%;
                padding: 12px;
                border: 1px solid var(--border-color);
                border-radius: 8px;
                background: var(--bg-input);
                color: var(--text-primary);
                font-size: 0.9rem;
            ">
                <option value="">-- Vyberte drogu --</option>
                ${options}
            </select>
        `;
    }
    
    translateDrugType(type) {
        const types = {
            'stimulant': 'Stimulant',
            'depressant': 'Depresant',
            'opioid': 'Opioid',
            'psychedelic': 'Psychedelikum'
        };
        return types[type] || type;
    }
    
    translateWithdrawalEffect(effect) {
        const effects = {
            'health_drain': 'Úbytek zdraví',
            'speed_reduction': 'Zpomalení',
            'screen_shake': 'Třes',
            'blurred_vision': 'Rozmazané vidění',
            'severe_shaking': 'Silný třes',
            'vomiting': 'Zvracení',
            'hallucinations': 'Halucinace',
            'shaking_hands': 'Třesoucí ruce',
            'anxiety': 'Úzkost',
            'sweating': 'Pocení',
            'nausea': 'Nevolnost',
            'extreme_fatigue': 'Extrémní únava',
            'depression': 'Deprese',
            'paranoia': 'Paranoia',
            'flashbacks': 'Flashbacky',
            'reality_confusion': 'Zmatek v realitě',
            'memory_issues': 'Problémy s pamětí',
            'mood_swings': 'Změny nálady',
            'stress_increase': 'Zvýšený stres',
            'appetite_loss': 'Ztráta chuti k jídlu'
        };
        return effects[effect] || effect;
    }
    
    requestTreatment(treatmentType, drugName) {
        if (!drugName) {
            this.showNotification('error', 'Musíte vybrat drogu k léčbě');
            return;
        }
        
        this.sendToLua('requestTreatment', {
            treatmentType: treatmentType,
            drugName: drugName
        });
    }
    
    showNotification(type, message, duration = 5000) {
        const container = document.getElementById('notificationsContainer');
        
        const notification = document.createElement('div');
        notification.className = `notification ${type}`;
        
        const icons = {
            success: '✅',
            error: '❌',
            warning: '⚠️',
            info: 'ℹ️'
        };
        
        notification.innerHTML = `
            <div class="notification-content">
                <div class="notification-icon">${icons[type] || 'ℹ️'}</div>
                <div class="notification-message">${message}</div>
            </div>
        `;
        
        container.appendChild(notification);
        
        setTimeout(() => {
            notification.style.animation = 'slideOutRight 0.3s ease forwards';
            setTimeout(() => {
                if (notification.parentNode) {
                    notification.parentNode.removeChild(notification);
                }
            }, 300);
        }, duration);
    }
    
    sendToLua(action, data = {}) {
        fetch(`https://${GetParentResourceName()}/${action}`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ action, ...data })
        }).catch(error => {
            if (window.location.protocol === 'file:') return;
            console.error('Error sending to Lua:', error);
        });
    }
}

function GetParentResourceName() {
    return window.location.hostname === 'localhost' || window.location.hostname === '' 
        ? 'sk8_addictsystem' 
        : GetParentResourceName();
}

const addictionSystem = new AddictionSystem();

window.addEventListener('beforeunload', () => {
    if (addictionSystem.isVisible) {
        addictionSystem.sendToLua('closeMenu');
    }
});

@keyframes slideOutRight {
    from {
        opacity: 1;
        transform: translateX(0);
    }
    to {
        opacity: 0;
        transform: translateX(100px);
    }
}