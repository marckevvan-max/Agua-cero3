-- Agua-cero · MIGRACIÓN para quien YA tenía la base "simcra" instalada.
-- Importar desde phpMyAdmin > Importar (a nivel de servidor). No borra datos.
-- Requiere MariaDB (el que trae XAMPP). No hace falta si importas el simcra.sql nuevo en una base vacía.
USE simcra;

ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS estado TINYINT(1) NOT NULL DEFAULT 1 AFTER clave_hash;
ALTER TABLE usuarios ADD COLUMN IF NOT EXISTS foto VARCHAR(60) NULL AFTER estado;
ALTER TABLE usuarios MODIFY rol VARCHAR(20) NOT NULL DEFAULT 'usr';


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

INSERT IGNORE INTO config (clave, valor) VALUES ('alumnos', '1200');
