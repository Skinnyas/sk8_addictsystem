Config = {}

Config.Debug = false

Config.Framework = 'ESX'

Config.Database = {
    Table = 'sk8_addiction',
    UpdateInterval = 30000
}

Config.Drugs = {
    ['cocaine'] = {
        name = 'Kokain',
        emoji = '❄️',
        type = 'stimulant',
        addiction = {
            chance = 15,
            increase = 8,
            max_level = 100
        },
        effects = {
            duration = 300000,
            health_boost = 25,
            armor_boost = 15,
            speed_multiplier = 1.35,
            damage_multiplier = 1.2,
            screen_effect = 'HeistCelebPass'
        },
        withdrawal = {
            start_level = 30,
            effects = {
                health_drain = 2,
                speed_reduction = 0.7,
                screen_shake = true,
                blurred_vision = true
            }
        }
    },
    
    ['weed'] = {
        name = 'Marihuana',
        emoji = '🌿',
        type = 'depressant',
        addiction = {
            chance = 8,
            increase = 5,
            max_level = 100
        },
        effects = {
            duration = 600000,
            health_regen = true,
            stress_reduction = 50,
            hunger_increase = true,
            speed_multiplier = 0.8,
            screen_effect = 'DrugsMichaelAliensFight'
        },
        withdrawal = {
            start_level = 25,
            effects = {
                stress_increase = 15,
                appetite_loss = true,
                mood_swings = true
            }
        }
    },
    
    ['heroin'] = {
        name = 'Heroin',
        emoji = '💉',
        type = 'opioid',
        addiction = {
            chance = 35,
            increase = 12,
            max_level = 100
        },
        effects = {
            duration = 450000,
            pain_immunity = true,
            euphoria = true,
            speed_multiplier = 0.6,
            health_boost = 50,
            screen_effect = 'DrugsTrevorClownsFight'
        },
        withdrawal = {
            start_level = 40,
            effects = {
                severe_shaking = true,
                health_drain = 5,
                vomiting = true,
                hallucinations = true,
                speed_reduction = 0.5
            }
        }
    },
    
    ['methamphetamine'] = {
        name = 'Metamfetamin',
        emoji = '💊',
        type = 'stimulant',
        addiction = {
            chance = 25,
            increase = 10,
            max_level = 100
        },
        effects = {
            duration = 800000,
            energy_boost = true,
            alertness = true,
            speed_multiplier = 1.5,
            damage_multiplier = 1.4,
            health_regen = false,
            screen_effect = 'DrugsDrivingIn'
        },
        withdrawal = {
            start_level = 35,
            effects = {
                extreme_fatigue = true,
                depression = true,
                paranoia = true,
                health_drain = 3
            }
        }
    },
    
    ['alcohol'] = {
        name = 'Alkohol',
        emoji = '🍺',
        type = 'depressant',
        addiction = {
            chance = 6,
            increase = 3,
            max_level = 100
        },
        effects = {
            duration = 180000,
            confidence_boost = true,
            coordination_loss = true,
            speed_multiplier = 0.85,
            accuracy_reduction = 0.6,
            screen_effect = 'DrunkWalk'
        },
        withdrawal = {
            start_level = 20,
            effects = {
                shaking_hands = true,
                anxiety = true,
                sweating = true,
                nausea = true
            }
        }
    },
    
    ['lsd'] = {
        name = 'LSD',
        emoji = '🌈',
        type = 'psychedelic',
        addiction = {
            chance = 5,
            increase = 2,
            max_level = 100
        },
        effects = {
            duration = 1200000,
            hallucinations = true,
            color_enhancement = true,
            time_distortion = true,
            screen_effect = 'DrugsMichaelAliensFightIn'
        },
        withdrawal = {
            start_level = 15,
            effects = {
                flashbacks = true,
                reality_confusion = true,
                mild_depression = true
            }
        }
    },
    
    ['ecstasy'] = {
        name = 'Extáze',
        emoji = '💊',
        type = 'stimulant',
        addiction = {
            chance = 12,
            increase = 6,
            max_level = 100
        },
        effects = {
            duration = 400000,
            euphoria = true,
            energy_boost = true,
            empathy_increase = true,
            dehydration = true,
            screen_effect = 'HeistCelebPass'
        },
        withdrawal = {
            start_level = 25,
            effects = {
                depression = true,
                fatigue = true,
                memory_issues = true
            }
        }
    }
}

Config.WithdrawalSettings = {
    check_interval = 60000,
    decay_rate = 1,
    notification_interval = 300000
}

Config.Treatment = {
    rehab_items = {
        ['rehab_medication'] = {
            name = 'Rehabilitační lék',
            reduction = 25,
            success_rate = 85
        },
        ['detox_kit'] = {
            name = 'Detox kit',
            reduction = 15,
            success_rate = 70
        }
    },
    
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

Config.Notifications = {
    position = 'top-right',
    duration = 5000,
    style = 'sk8'
}

Config.Commands = {
    check_addiction = 'addiction',
    admin_reset = 'resetaddiction',
    admin_set = 'setaddiction'
}

Config.Locale = 'cs'

Config.Locales = {
    ['cs'] = {
        ['drug_consumed'] = 'Užil/a jste %s',
        ['addiction_increased'] = 'Závislost na %s se zvýšila na %d%%',
        ['withdrawal_symptoms'] = 'Pociťujete abstinenční příznaky',
        ['treatment_success'] = 'Léčba byla úspěšná! Závislost snížena o %d%%',
        ['treatment_failed'] = 'Léčba se nezdařila. Zkuste to znovu.',
        ['not_addicted'] = 'Nejste závislý/á na žádné substanci',
        ['addiction_level'] = 'Závislost na %s: %d%%',
        ['rehab_center'] = 'Rehabilitační centrum',
        ['need_help'] = 'Potřebujete pomoc s závislostí?'
    },
    
    ['en'] = {
        ['drug_consumed'] = 'You consumed %s',
        ['addiction_increased'] = 'Addiction to %s increased to %d%%',
        ['withdrawal_symptoms'] = 'You are experiencing withdrawal symptoms',
        ['treatment_success'] = 'Treatment successful! Addiction reduced by %d%%',
        ['treatment_failed'] = 'Treatment failed. Please try again.',
        ['not_addicted'] = 'You are not addicted to any substance',
        ['addiction_level'] = 'Addiction to %s: %d%%',
        ['rehab_center'] = 'Rehabilitation Center',
        ['need_help'] = 'Need help with addiction?'
    }
}