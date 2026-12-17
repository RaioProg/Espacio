
create database if not exists galaxy;
use galaxy;
create table usuario (
    id_usuario             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nick                   VARCHAR(30)  NOT NULL,
    contrasena             VARCHAR(255) NOT NULL,  -- guardar el hash, nunca el texto plano
    mail                   VARCHAR(120) NOT NULL UNIQUE,
    fecha_alta             DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_ultimo_login     DATETIME     NULL,
    fecha_ultima_actividad DATETIME     NULL,
    estado                 ENUM('Activo','Suspendido','Baneado') NOT NULL DEFAULT 'Activo'
);

CREATE TABLE planeta (
    id_planeta           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_usuario           INT UNSIGNED NOT NULL,
    nombre               VARCHAR(50)  NOT NULL,
    galaxia              SMALLINT UNSIGNED NOT NULL,  -- G
    sistema              SMALLINT UNSIGNED NOT NULL,  -- S
    posicion             SMALLINT UNSIGNED NOT NULL,  -- P
    metal                BIGINT UNSIGNED NOT NULL DEFAULT 0,
    cristal              BIGINT UNSIGNED NOT NULL DEFAULT 0,
    deuterio             BIGINT UNSIGNED NOT NULL DEFAULT 0,
    capacidad_metal      BIGINT UNSIGNED NOT NULL DEFAULT 10000,
    capacidad_cristal    BIGINT UNSIGNED NOT NULL DEFAULT 10000,
    capacidad_deuterio   BIGINT UNSIGNED NOT NULL DEFAULT 10000,
    ultima_actualizacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_coordenadas (galaxia, sistema, posicion),
    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

CREATE TABLE edificio (
    id_edificio            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_planeta             INT UNSIGNED NOT NULL,
    tipo                   VARCHAR(40)  NOT NULL,
    nivel                  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    fecha_fin_construccion DATETIME     NULL,      -- NULL = sin obra pendiente
    construccion_metal     INT UNSIGNED NOT NULL DEFAULT 0,
    construccion_cristal   INT UNSIGNED NOT NULL DEFAULT 0,
    construccion_deuterio  INT UNSIGNED NOT NULL DEFAULT 0,
    UNIQUE KEY uq_edificio_planeta (id_planeta, tipo),
    FOREIGN KEY (id_planeta) REFERENCES planeta(id_planeta) ON DELETE CASCADE
);

CREATE TABLE nave (
    id_nave               INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    tipo                  VARCHAR(40)  NOT NULL UNIQUE,
    descripcion           varchar(100)        NULL,
    construccion_metal    INT UNSIGNED NOT NULL DEFAULT 0,
    construccion_cristal  INT UNSIGNED NOT NULL DEFAULT 0,
    construccion_deuterio INT UNSIGNED NOT NULL DEFAULT 0
);

CREATE TABLE escuadron (
    id_escuadron INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_nave      INT UNSIGNED NOT NULL,  -- tipo de nave
    id_planeta   INT UNSIGNED NOT NULL,  -- donde están aparcadas
    cantidad     INT UNSIGNED NOT NULL DEFAULT 0,
    UNIQUE KEY uq_escuadron (id_planeta, id_nave),
    FOREIGN KEY (id_nave)    REFERENCES nave(id_nave),
    FOREIGN KEY (id_planeta) REFERENCES planeta(id_planeta) ON DELETE CASCADE
);

CREATE TABLE mision (
    id_mision     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_origen     INT UNSIGNED NOT NULL,
    id_destino    INT UNSIGNED NOT NULL,
    tipo          ENUM('viaje','ataque') NOT NULL,
    fecha_salida  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_llegada DATETIME NOT NULL,
    FOREIGN KEY (id_origen)  REFERENCES planeta(id_planeta),
    FOREIGN KEY (id_destino) REFERENCES planeta(id_planeta),
    CHECK (id_origen <> id_destino),
    CHECK (fecha_llegada > fecha_salida)
);

-- Composición de la flota (relación N:M entre misión y nave)
CREATE TABLE mision_nave (
    id_mision INT UNSIGNED NOT NULL,
    id_nave   INT UNSIGNED NOT NULL,
    cantidad  INT UNSIGNED NOT NULL,
    PRIMARY KEY (id_mision, id_nave),
    FOREIGN KEY (id_mision) REFERENCES mision(id_mision) ON DELETE CASCADE,
    FOREIGN KEY (id_nave)   REFERENCES nave(id_nave),
    CHECK (cantidad > 0)
);

CREATE TABLE informe (
    id_informe      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_mision       INT UNSIGNED NOT NULL,
    id_destinatario INT UNSIGNED NOT NULL,
    resultado       TEXT     NOT NULL,
    fecha           DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_mision) REFERENCES mision(id_mision),
    FOREIGN KEY (id_destinatario) REFERENCES usuario(id_usuario)
);

delimiter $$

drop procedure if exists Registro$$
create procedure Registro(in _nick varchar(50), in _email varchar(100), in _password_hash varchar(255), out eror int)
begin
  if _nick = '' then set eror = -1;
  elseif exists (select 1 from usuario where nick = _nick) then set eror = -2;
  elseif _password_hash = '' then set eror = -3;
  else
    insert into usuario(nick, mail, contrasena) values (_nick, _email, _password_hash);
    set eror = 0;
  end if;
end$$

delimiter ;	



delimiter $$

drop procedure if exists Login$$
create procedure Login(in _email varchar(50))
begin
    select mail, contrasena
    from usuario
    where mail = _email;
end$$

delimiter ;