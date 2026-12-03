-- CREAMOS LA BASE DE DATOS DECKSMITHDB

CREATE DATABASE IF NOT EXISTS decksmithDB;

USE decksmithDB;

DROP TABLE IF EXISTS CartasBaneadasFormato;
DROP TABLE IF EXISTS CartaColores;
DROP TABLE IF EXISTS MazoColores;
DROP TABLE IF EXISTS CantidadCartasEnMazos;
DROP TABLE IF EXISTS Colecciones;
DROP TABLE IF EXISTS Mazos;
DROP TABLE IF EXISTS Monstruos;
DROP TABLE IF EXISTS Tierras;
DROP TABLE IF EXISTS Cartas;
DROP TABLE IF EXISTS Formatos;
DROP TABLE IF EXISTS Expansiones;
DROP TABLE IF EXISTS Usuarios;


CREATE TABLE Usuarios(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombreUsuario VARCHAR(255) NOT NULL,
	correoElectronico VARCHAR(255) NOT NULL UNIQUE,
	contrasenaCifrada VARCHAR(255) NOT NULL,
	fechaRegistro DATE DEFAULT (CURRENT_DATE)
);

CREATE TABLE Formatos(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) NOT NULL UNIQUE,
	tamanoMazo INT NOT NULL CHECK (tamanoMazo > 0),
	legalidad BOOLEAN NOT NULL
);

CREATE TABLE Expansiones(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) NOT NULL UNIQUE,
	fechaLanzamiento DATE NOT NULL
);

CREATE TABLE Cartas(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nombre VARCHAR(255) NOT NULL,
	costeMana INT NOT NULL CHECK(costeMana>=0),
	tipo VARCHAR(255) NOT NULL,
	textoReglas TEXT NOT NULL,
	imagen VARCHAR(500),
	precio DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
	expansionId INT NOT NULL,
   UNIQUE (nombre, expansionId),
	FOREIGN KEY (expansionId) REFERENCES Expansiones(id)
		ON DELETE RESTRICT
		ON UPDATE CASCADE 
	
	
);

-- Requiere que existan antes las tablas: Cartas, Usuarios y Formatos

CREATE TABLE Tierras (
    cartaId INT PRIMARY KEY,
    esBasica BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (cartaId) REFERENCES Cartas(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Monstruos (
    cartaId INT PRIMARY KEY,
    fuerza INT NOT NULL,
    resistencia INT NOT NULL,
    FOREIGN KEY (cartaId) REFERENCES Cartas(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE Mazos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(255) NOT NULL,
    fechaCreacion DATE NOT NULL,
    usuarioId INT NOT NULL,
    formatoId INT NOT NULL,
    estado ENUM('INCOMPLETO', 'COMPLETO') DEFAULT 'INCOMPLETO' NOT NULL,
	UNIQUE (usuarioId, nombre),
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (formatoId) REFERENCES Formatos(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE CantidadCartasEnMazos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    mazoId INT NOT NULL,
    cartaId INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
	UNIQUE (mazoId, cartaId),
    FOREIGN KEY (mazoId) REFERENCES Mazos(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (cartaId) REFERENCES Cartas(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE Colecciones (
    usuarioId INT NOT NULL,
    cartaId INT NOT NULL,
    CantidadDisponible INT NOT NULL,
    PRIMARY KEY (usuarioId, cartaId),
    FOREIGN KEY (usuarioId) REFERENCES Usuarios(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    FOREIGN KEY (cartaId) REFERENCES Cartas(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

CREATE TABLE MazoColores (
    mazoId INT NOT NULL,
    tipoColor ENUM('ROJO', 'VERDE', 'BLANCO', 'AZUL', 'NEGRO') NOT NULL,
    PRIMARY KEY (mazoId, tipoColor),
    FOREIGN KEY (mazoId) REFERENCES Mazos(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE CartaColores (
    cartaId INT NOT NULL,
    tipoColor ENUM('ROJO', 'VERDE', 'BLANCO', 'AZUL', 'NEGRO') NOT NULL,
    PRIMARY KEY (cartaId, tipoColor),
    FOREIGN KEY (cartaId) REFERENCES Cartas(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE CartasBaneadasFormato (
    formatoId INT NOT NULL,
    cartaId INT NOT NULL,
    PRIMARY KEY (formatoId, cartaId),
    FOREIGN KEY (formatoId) REFERENCES Formatos(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (cartaId) REFERENCES Cartas(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);
