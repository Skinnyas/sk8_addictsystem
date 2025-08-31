return {
    ['cocaine'] = {
        label = 'Kokain',
        weight = 10,
        stack = true,
        close = true,
        description = 'Bílý prášek s vysokým rizikem závislosti. Poskytuje energii a zvyšuje rychlost.',
        client = {
            image = 'cocaine.png',
            usetime = 3000,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['weed'] = {
        label = 'Marihuana',
        weight = 5,
        stack = true,
        close = true,
        description = 'Sušená konopná květina. Uklidňuje a regeneruje zdraví.',
        client = {
            image = 'weed.png',
            usetime = 5000,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['heroin'] = {
        label = 'Heroin',
        weight = 8,
        stack = true,
        close = true,
        description = 'Velmi návykový opioid. Extrémně vysoké riziko závislosti.',
        client = {
            image = 'heroin.png',
            usetime = 4000,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['methamphetamine'] = {
        label = 'Metamfetamin',
        weight = 6,
        stack = true,
        close = true,
        description = 'Krystalická droga s dlouhotrvajícím účinkem a vysokým rizikem.',
        client = {
            image = 'meth.png',
            usetime = 3500,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['alcohol'] = {
        label = 'Alkohol',
        weight = 300,
        stack = true,
        close = true,
        description = 'Alkoholický nápoj. Snižuje koordinaci a přesnost.',
        client = {
            image = 'alcohol.png',
            usetime = 2000,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['lsd'] = {
        label = 'LSD',
        weight = 1,
        stack = true,
        close = true,
        description = 'Psychedelická droga způsobující halucinace a změny vnímání.',
        client = {
            image = 'lsd.png',
            usetime = 4000,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['ecstasy'] = {
        label = 'Extáze',
        weight = 2,
        stack = true,
        close = true,
        description = 'Stimulant způsobující euforii a zvýšenou energii.',
        client = {
            image = 'ecstasy.png',
            usetime = 3000,
        },
        server = {
            export = 'sk8_addictsystem.useDrug',
        }
    },
    
    ['rehab_medication'] = {
        label = 'Rehabilitační lék',
        weight = 50,
        stack = true,
        close = true,
        description = 'Lék určený k léčbě závislosti. Vysoká účinnost.',
        client = {
            image = 'rehab_medication.png',
            usetime = 5000,
        },
        server = {
            export = 'sk8_addictsystem.useRehabMedication',
        }
    },
    
    ['detox_kit'] = {
        label = 'Detox kit',
        weight = 100,
        stack = true,
        close = true,
        description = 'Sada pro detoxikaci organismu. Střední účinnost.',
        client = {
            image = 'detox_kit.png',
            usetime = 8000,
        },
        server = {
            export = 'sk8_addictsystem.useDetoxKit',
        }
    }
}