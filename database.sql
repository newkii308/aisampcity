-- NEWLAB LIVING CITY
-- Import this file into the XAMPP database named newlab_city.

CREATE DATABASE IF NOT EXISTS newlab_city CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE newlab_city;

CREATE TABLE IF NOT EXISTS accounts (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(24) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  password_salt VARCHAR(32) NOT NULL,
  password_algorithm VARCHAR(32) NOT NULL,
  password_updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  recovery_token_hash CHAR(64) NULL,
  recovery_token_expires_at DATETIME NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS login_history (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  account_id BIGINT UNSIGNED NOT NULL,
  ip_address VARBINARY(16) NOT NULL,
  succeeded BOOLEAN NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_login_history_account_created (account_id, created_at),
  FOREIGN KEY (account_id) REFERENCES accounts(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS characters (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  account_id BIGINT UNSIGNED NOT NULL,
  first_name VARCHAR(23) NOT NULL,
  last_name VARCHAR(23) NOT NULL,
  gender TINYINT UNSIGNED NOT NULL,
  birthday DATE NOT NULL,
  skin SMALLINT UNSIGNED NOT NULL,
  cash BIGINT NOT NULL DEFAULT 500,
  bank_balance BIGINT NOT NULL DEFAULT 3000,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_character_name (first_name, last_name),
  INDEX idx_characters_account (account_id),
  FOREIGN KEY (account_id) REFERENCES accounts(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS money_logs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  character_id BIGINT UNSIGNED NOT NULL,
  source VARCHAR(64) NOT NULL,
  cash_before BIGINT NOT NULL,
  cash_after BIGINT NOT NULL,
  bank_before BIGINT NOT NULL,
  bank_after BIGINT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_money_logs_character_created (character_id, created_at),
  FOREIGN KEY (character_id) REFERENCES characters(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
