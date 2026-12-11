-- Agua-cero · Agua-cero · Base de datos para MySQL / MariaDB (phpMyAdmin)
-- Importar desde phpMyAdmin > Importar (a nivel de servidor). Crea la base "simcra".

CREATE DATABASE IF NOT EXISTS simcra CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE simcra;

CREATE TABLE IF NOT EXISTS usuarios (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  usuario    VARCHAR(60)  NOT NULL UNIQUE,
  nombre     VARCHAR(80)  NOT NULL,
  rol        VARCHAR(20)  NOT NULL DEFAULT 'usr',   -- adm = Administrador, dir = Director, tec = Técnico, usr = Alumno
  clave_hash VARCHAR(255) NOT NULL,
  estado     TINYINT(1)   NOT NULL DEFAULT 1,       -- 1 = activo, 0 = desactivado, 2 = pendiente de aprobación
  foto       VARCHAR(60)  NULL,                     -- foto de perfil (archivo en uploads/)
  tema       ENUM('auto','light','dark') NOT NULL DEFAULT 'light',
  creado     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS config (
  clave VARCHAR(50)  PRIMARY KEY,
  valor VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cisternas (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  nombre    VARCHAR(60) NOT NULL,
  capacidad INT NOT NULL,
  nivel     TINYINT UNSIGNED NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS consumos (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  fecha         DATE NOT NULL,
  cisterna_id   INT NOT NULL,
  lectura_ini   INT NOT NULL,
  lectura_fin   INT NOT NULL,
  litros        INT NOT NULL,
  observaciones VARCHAR(200) NOT NULL DEFAULT '',
  usuario_id    INT NULL,
  creado        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_consumos_fecha (fecha),
  FOREIGN KEY (cisterna_id) REFERENCES cisternas(id),
  FOREIGN KEY (usuario_id)  REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fugas (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  ubicacion      VARCHAR(60)  NOT NULL,
  tipo           VARCHAR(80)  NOT NULL,
  descripcion    VARCHAR(300) NOT NULL DEFAULT '',
  prioridad      ENUM('Alta','Media','Baja') NOT NULL,
  estado         ENUM('Pendiente','En atención','Resuelta') NOT NULL DEFAULT 'Pendiente',
  foto           VARCHAR(60) NULL,
  usuario_id     INT NULL,
  fecha_reporte  VARCHAR(20) NOT NULL,
  fecha_atencion VARCHAR(20) NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fugas_historial (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  fuga_id         INT NOT NULL,
  estado_anterior VARCHAR(20) NULL,
  estado_nuevo    VARCHAR(20) NOT NULL,
  usuario_id      INT NULL,
  fecha           VARCHAR(20) NOT NULL,
  INDEX idx_historial_fuga (fuga_id),
  FOREIGN KEY (fuga_id)    REFERENCES fugas(id) ON DELETE CASCADE,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS intentos_login (
  ip              VARCHAR(45) PRIMARY KEY,
  intentos        INT NOT NULL DEFAULT 0,
  bloqueado_hasta INT NOT NULL DEFAULT 0
) ENGINE=InnoDB;

-- ───────── Tablas añadidas según el documento del proyecto ─────────

-- RF-04 · Historial de lecturas de nivel de cada cisterna
CREATE TABLE IF NOT EXISTS lecturas (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  cisterna_id INT NOT NULL,
  nivel       TINYINT UNSIGNED NOT NULL,
  fecha       VARCHAR(20) NOT NULL,
  usuario_id  INT NULL,
  INDEX idx_lecturas_cis (cisterna_id),
  FOREIGN KEY (cisterna_id) REFERENCES cisternas(id),
  FOREIGN KEY (usuario_id)  REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- RF-07 y RF-08 · Abastecimientos (pipas, ayuntamiento) y su costo
CREATE TABLE IF NOT EXISTS abastecimientos (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  fecha       DATE NOT NULL,
  cisterna_id INT NOT NULL,
  origen      ENUM('Pipa','Ayuntamiento','Otro') NOT NULL DEFAULT 'Pipa',
  litros      INT NOT NULL,
  costo       DECIMAL(10,2) NOT NULL DEFAULT 0,
  proveedor   VARCHAR(80) NOT NULL DEFAULT '',
  usuario_id  INT NULL,
  creado      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_abast_fecha (fecha),
  FOREIGN KEY (cisterna_id) REFERENCES cisternas(id),
  FOREIGN KEY (usuario_id)  REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- RF-19 · Acciones de mantenimiento (pueden ligarse a una fuga)
CREATE TABLE IF NOT EXISTS mantenimientos (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  fuga_id       INT NULL,
  fecha         DATE NOT NULL,
  actividad     VARCHAR(120) NOT NULL,
  responsable   VARCHAR(80)  NOT NULL DEFAULT '',
  observaciones VARCHAR(200) NOT NULL DEFAULT '',
  costo         DECIMAL(10,2) NOT NULL DEFAULT 0,
  usuario_id    INT NULL,
  creado        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (fuga_id)    REFERENCES fugas(id) ON DELETE SET NULL,
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- RF-20 · Bitácora de modificaciones importantes (fecha, usuario y acción)
CREATE TABLE IF NOT EXISTS bitacora (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  fecha          VARCHAR(20)  NOT NULL,
  usuario_id     INT NULL,
  usuario_nombre VARCHAR(80)  NOT NULL DEFAULT '',
  accion         VARCHAR(80)  NOT NULL,
  detalle        VARCHAR(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB;

-- Uso de hoy repartido por área (gráfica de pastel). Se puede modificar desde el inicio.
CREATE TABLE IF NOT EXISTS uso_categorias (
  fecha      DATE NOT NULL,
  categoria  VARCHAR(40) NOT NULL,
  litros     INT NOT NULL DEFAULT 0,
  usuario_id INT NULL,
  PRIMARY KEY (fecha, categoria),
  FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

INSERT INTO config (clave, valor) VALUES ('meta', '10'), ('alumnos', '1200');
INSERT INTO cisternas (nombre, capacidad, nivel) VALUES ('Cisterna 1', 30000, 62), ('Cisterna 2', 20000, 22);
INSERT INTO usuarios (usuario, nombre, rol, clave_hash) VALUES
  ('Evann', 'Evann', 'adm', '$6$rounds=100000$JMBGwjSsuxSY7Xl1$QIuH1GVV9MmPeWI89egEbemmDnkHCC73onW/U7hwLJ5MJXAwo7IMt0C1Oq2zmIN33kqSQZUDR8udLKjzXc5BD1'),
  ('Julian', 'Julian', 'adm', '$6$rounds=100000$TzZUoIwWhPB1CcSs$pm9PY1gp.v64nH7LhNj1VD/sKeXH0bDLeigxePefHAU16ze4IhBEuEAS8U/2th.2zJpgnSHoKrihkCyMJQQpa.');
