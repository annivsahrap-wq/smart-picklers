-- Smart Picklers MySQL Database Schema (MySQL 8.0+)
CREATE DATABASE IF NOT EXISTS smart_picklers_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE smart_picklers_db;

CREATE TABLE users (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(64) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(24) NULL,
  role ENUM('admin','umpire','user') NOT NULL DEFAULT 'user',
  rating INT NOT NULL DEFAULT 1200,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE courts (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  club VARCHAR(120) NOT NULL,
  gps_url VARCHAR(500) NULL
);

CREATE TABLE teams (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  group_name VARCHAR(60) NOT NULL DEFAULT 'Group 1',
  player1_name VARCHAR(100) NOT NULL,
  player1_phone VARCHAR(24) NULL,
  player2_name VARCHAR(100) NULL,
  player2_phone VARCHAR(24) NULL,
  team_phone VARCHAR(24) NOT NULL,
  logo_url LONGTEXT NULL,
  p1_pic_url LONGTEXT NULL,
  p2_pic_url LONGTEXT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE fixtures (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  match_code VARCHAR(32) NOT NULL UNIQUE,
  stage ENUM('Group','Knockout') NOT NULL DEFAULT 'Group',
  group_name VARCHAR(60) NOT NULL DEFAULT 'Group 1',
  match_num INT NOT NULL DEFAULT 1,
  team_a_id BIGINT NULL,
  team_b_id BIGINT NULL,
  score_a INT NOT NULL DEFAULT 0,
  score_b INT NOT NULL DEFAULT 0,
  status ENUM('Pending','Live','Completed','Locked') NOT NULL DEFAULT 'Pending',
  winner_id BIGINT NULL,
  match_date DATE NOT NULL,
  match_time VARCHAR(16) NOT NULL,
  court_id BIGINT NULL,
  format ENUM('Standard','Rally') NOT NULL DEFAULT 'Standard',
  serving_team ENUM('A','B') NOT NULL DEFAULT 'A',
  server_num TINYINT NOT NULL DEFAULT 2,
  serve_side ENUM('right','left') NOT NULL DEFAULT 'right',
  team_a_right ENUM('p1','p2') NOT NULL DEFAULT 'p1',
  team_b_right ENUM('p1','p2') NOT NULL DEFAULT 'p1',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_fx_team_a FOREIGN KEY (team_a_id) REFERENCES teams(id) ON DELETE SET NULL,
  CONSTRAINT fk_fx_team_b FOREIGN KEY (team_b_id) REFERENCES teams(id) ON DELETE SET NULL,
  CONSTRAINT fk_fx_winner FOREIGN KEY (winner_id) REFERENCES teams(id) ON DELETE SET NULL,
  CONSTRAINT fk_fx_court FOREIGN KEY (court_id) REFERENCES courts(id) ON DELETE SET NULL
);

CREATE TABLE match_logs (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  fixture_id BIGINT NOT NULL,
  event_time VARCHAR(24) NOT NULL,
  event_text VARCHAR(500) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_log_fx FOREIGN KEY (fixture_id) REFERENCES fixtures(id) ON DELETE CASCADE
);

CREATE TABLE flyer_locations (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  label VARCHAR(120) NOT NULL,
  maps_url VARCHAR(500) NOT NULL
);

INSERT INTO courts (name, club, gps_url) VALUES
('Vibe Court 1', 'Smart Picklers Arena', 'https://maps.google.com/?q=Urapakkam,Chennai'),
('Vibe Court 2', 'Smart Picklers Arena', 'https://maps.google.com/?q=Urapakkam,Chennai');
