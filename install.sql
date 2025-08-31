-- SK8 DEVELOPMENT - Návykový systém SQL
-- Autor: sk8
-- Verze: 1.0.0

CREATE TABLE IF NOT EXISTS `sk8_addiction` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `identifier` varchar(60) NOT NULL,
    `drug_name` varchar(50) NOT NULL,
    `addiction_level` int(3) NOT NULL DEFAULT 0,
    `last_use` timestamp NULL DEFAULT NULL,
    `withdrawal_start` timestamp NULL DEFAULT NULL,
    `total_uses` int(11) NOT NULL DEFAULT 0,
    `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `unique_user_drug` (`identifier`, `drug_name`),
    KEY `identifier` (`identifier`),
    KEY `drug_name` (`drug_name`),
    KEY `addiction_level` (`addiction_level`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `sk8_addiction_log` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `identifier` varchar(60) NOT NULL,
    `drug_name` varchar(50) NOT NULL,
    `action` enum('consume','treatment','withdrawal','reset') NOT NULL,
    `old_level` int(3) NOT NULL DEFAULT 0,
    `new_level` int(3) NOT NULL DEFAULT 0,
    `details` text DEFAULT NULL,
    `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`),
    KEY `drug_name` (`drug_name`),
    KEY `action` (`action`),
    KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `sk8_addiction_effects` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `identifier` varchar(60) NOT NULL,
    `drug_name` varchar(50) NOT NULL,
    `effect_type` enum('high','withdrawal') NOT NULL,
    `started_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `expires_at` timestamp NULL DEFAULT NULL,
    `intensity` int(3) NOT NULL DEFAULT 100,
    `active` tinyint(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (`id`),
    KEY `identifier` (`identifier`),
    KEY `drug_name` (`drug_name`),
    KEY `effect_type` (`effect_type`),
    KEY `active_expires` (`active`, `expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;