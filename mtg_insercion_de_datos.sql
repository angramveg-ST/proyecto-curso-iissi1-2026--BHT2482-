-- ============================================================================
-- 1. DATOS BASE: USUARIOS, FORMATOS Y EXPANSIONES
-- ============================================================================

INSERT INTO Usuarios (nombreUsuario, correoElectronico, contrasenaCifrada, fechaRegistro)
VALUES
    ('carlos_mtga', 'carlos.mtga@ejemplo.com', '$2b$12$hashSimuladoStandard1234567890', '2026-01-15'),
    ('lucia_edh', 'lucia.edh@ejemplo.com', '$2b$12$hashSimuladoCommander123456789', '2026-02-10');

SET @usuario_standard_id = (SELECT id FROM Usuarios WHERE correoElectronico = 'carlos.mtga@ejemplo.com');
SET @usuario_commander_id = (SELECT id FROM Usuarios WHERE correoElectronico = 'lucia.edh@ejemplo.com');

INSERT INTO Formatos (nombre, tamanoMazo, legalidad)
VALUES
    ('Standard', 60, TRUE),
    ('Commander Mini', 15, TRUE);

SET @formato_standard_id = (SELECT id FROM Formatos WHERE nombre = 'Standard');
SET @formato_commander_mini_id = (SELECT id FROM Formatos WHERE nombre = 'Commander Mini');

INSERT INTO Expansiones (nombre, fechaLanzamiento)
VALUES
    ('Foundations', '2024-11-15'),
    ('Wilds of Eldraine', '2023-09-08'),
    ('Bloomburrow', '2024-08-02'),
    ('Outlaws of Thunder Junction', '2024-04-19'),
    ('Tarkir: Dragonstorm', '2025-04-11'),
    ('Avatar: The Last Airbender', '2025-11-21'),
    ('Edge of Eternities', '2025-08-01'),
    ('Final Fantasy', '2025-06-13'),
    ('Commander Expansion', '1990-01-01');

SET @exp_fdn = (SELECT id FROM Expansiones WHERE nombre = 'Foundations');
SET @exp_woe = (SELECT id FROM Expansiones WHERE nombre = 'Wilds of Eldraine');
SET @exp_blb = (SELECT id FROM Expansiones WHERE nombre = 'Bloomburrow');
SET @exp_otj = (SELECT id FROM Expansiones WHERE nombre = 'Outlaws of Thunder Junction');
SET @exp_tdm = (SELECT id FROM Expansiones WHERE nombre = 'Tarkir: Dragonstorm');
SET @exp_tla = (SELECT id FROM Expansiones WHERE nombre = 'Avatar: The Last Airbender');
SET @exp_eoe = (SELECT id FROM Expansiones WHERE nombre = 'Edge of Eternities');
SET @exp_fin = (SELECT id FROM Expansiones WHERE nombre = 'Final Fantasy');
SET @exp_cmd = (SELECT id FROM Expansiones WHERE nombre = 'Commander Expansion');


-- ============================================================================
-- 2. MAZO 1 (STANDARD - 60 CARTAS): IZZET SPELLS
--    Flujo: Mazos (DEFAULT 'INCOMPLETO') -> Cartas -> Colecciones ->
--           CantidadCartasEnMazos -> MazoColores -> Marcar 'COMPLETO'
-- ============================================================================

INSERT INTO Mazos (nombre, fechaCreacion, usuarioId, formatoId)
VALUES ('Mazo 1 - Izzet Spells Standard', '2026-03-01', @usuario_standard_id, @formato_standard_id);
SET @mazo1_id = LAST_INSERT_ID();

INSERT INTO Cartas (nombre, costeMana, tipo, textoReglas, imagen, precio, expansionId)
VALUES
    ('Burst Lightning', 1, 'Instant', 'Kicker {4}. Deals 2 damage to any target; 4 if kicked.', 'https://img.mtg.local/mazo1/burst-lightning.jpg', 0.35, @exp_fdn),
    ('Flow State', 1, 'Instant', 'Draw two cards, then discard a card.', 'https://img.mtg.local/mazo1/flow-state.jpg', 0.40, @exp_tdm),
    ('Into the Flood Maw', 1, 'Instant', 'Return target nonland permanent you don''t control to its owner''s hand. Gift a tapped Treasure.', 'https://img.mtg.local/mazo1/into-the-flood-maw.jpg', 1.25, @exp_blb),
    ('Island', 0, 'Basic Land - Island', '({T}: Add {U}.)', 'https://img.mtg.local/mazo1/island.jpg', 0.15, @exp_fdn),
    ('Mountain', 0, 'Basic Land - Mountain', '({T}: Add {R}.)', 'https://img.mtg.local/mazo1/mountain.jpg', 0.15, @exp_fdn),
    ('Opt', 1, 'Instant', 'Scry 1. Draw a card.', 'https://img.mtg.local/mazo1/opt.jpg', 0.25, @exp_fdn),
    ('Shock', 1, 'Instant', 'Shock deals 2 damage to any target.', 'https://img.mtg.local/mazo1/shock.jpg', 0.20, @exp_fdn),
    ('Sleight of Hand', 1, 'Sorcery', 'Look at the top two cards of your library; put one in hand and one on bottom.', 'https://img.mtg.local/mazo1/sleight-of-hand.jpg', 0.75, @exp_woe),
    ('Slickshot Show-Off', 2, 'Creature - Bird Lizard', 'Flying, haste. Valiant. Plot {1}{R}.', 'https://img.mtg.local/mazo1/slickshot-show-off.jpg', 4.50, @exp_otj),
    ('Steam Vents', 0, 'Land - Island Mountain', '({T}: Add {U} or {R}.) Enters tapped unless you pay 2 life.', 'https://img.mtg.local/mazo1/steam-vents.jpg', 11.50, @exp_tdm),
    ('Vibrant Outburst', 2, 'Instant', 'Deals 3 damage to target creature or planeswalker. Draw a card if you cast a noncreature spell this turn.', 'https://img.mtg.local/mazo1/vibrant-outburst.jpg', 0.60, @exp_tdm),
    ('Wild Ride', 1, 'Sorcery', 'Target creature gets +2/+0 and gains haste until end of turn.', 'https://img.mtg.local/mazo1/wild-ride.jpg', 0.30, @exp_tdm);

INSERT INTO Tierras (cartaId, esBasica)
SELECT id, TRUE FROM Cartas WHERE nombre IN ('Island', 'Mountain')
UNION ALL
SELECT id, FALSE FROM Cartas WHERE nombre = 'Steam Vents';

INSERT INTO Monstruos (cartaId, fuerza, resistencia)
SELECT id, 1, 2 FROM Cartas WHERE nombre = 'Slickshot Show-Off';

INSERT INTO CartaColores (cartaId, tipoColor)
SELECT id, 'ROJO' FROM Cartas WHERE nombre IN ('Burst Lightning', 'Shock', 'Slickshot Show-Off', 'Vibrant Outburst', 'Wild Ride')
UNION ALL
SELECT id, 'AZUL' FROM Cartas WHERE nombre IN ('Flow State', 'Into the Flood Maw', 'Opt', 'Sleight of Hand');

-- Colecciones antes de asignar Mazo 1
INSERT INTO Colecciones (usuarioId, cartaId, CantidadDisponible)
SELECT @usuario_standard_id, id, 4 FROM Cartas WHERE nombre IN ('Burst Lightning', 'Flow State', 'Into the Flood Maw', 'Opt', 'Shock', 'Sleight of Hand', 'Slickshot Show-Off', 'Steam Vents', 'Vibrant Outburst', 'Wild Ride')
UNION ALL
SELECT @usuario_standard_id, id, 10 FROM Cartas WHERE nombre IN ('Island', 'Mountain');

INSERT INTO Colecciones (usuarioId, cartaId, CantidadDisponible)
SELECT @usuario_commander_id, id, 1
FROM Cartas
WHERE nombre IN ('Burst Lightning', 'Flow State', 'Into the Flood Maw', 'Island', 'Mountain', 'Opt', 'Shock', 'Sleight of Hand', 'Slickshot Show-Off', 'Steam Vents', 'Vibrant Outburst', 'Wild Ride');

-- Cantidades del Mazo 1 agrupadas por cantidad
INSERT INTO CantidadCartasEnMazos (mazoId, cartaId, cantidad)
SELECT @mazo1_id, id, 4
FROM Cartas
WHERE nombre IN (
    'Burst Lightning', 'Flow State', 'Into the Flood Maw', 'Opt',
    'Shock', 'Sleight of Hand', 'Slickshot Show-Off', 'Steam Vents',
    'Vibrant Outburst', 'Wild Ride'
)
UNION ALL
SELECT @mazo1_id, id, 10
FROM Cartas
WHERE nombre IN ('Island', 'Mountain');

INSERT INTO MazoColores (mazoId, tipoColor)
VALUES (@mazo1_id, 'AZUL'), (@mazo1_id, 'ROJO');

UPDATE Mazos SET estado = 'COMPLETO' WHERE id = @mazo1_id;


-- ============================================================================
-- 3. MAZO 2 (STANDARD - 61 CARTAS): MONO GREEN LANDFALL
--    Flujo: Mazos (DEFAULT 'INCOMPLETO') -> Cartas -> Colecciones ->
--           CantidadCartasEnMazos -> MazoColores -> Marcar 'COMPLETO'
-- ============================================================================

INSERT INTO Mazos (nombre, fechaCreacion, usuarioId, formatoId)
VALUES ('Mazo 2 - Mono Green Landfall Standard', '2026-03-10', @usuario_standard_id, @formato_standard_id);
SET @mazo2_id = LAST_INSERT_ID();

INSERT INTO Cartas (nombre, costeMana, tipo, textoReglas, imagen, precio, expansionId)
VALUES
    ('Ba Sing Se', 0, 'Land', 'Enters tapped unless you control two or more basic lands. {T}: Add {G}.', 'https://img.mtg.local/mazo2/ba-sing-se.jpg', 1.80, @exp_tla),
    ('Bristly Bill, Spine Sower', 2, 'Creature - Plant Turtle', 'Landfall — Put a +1/+1 counter on target creature you control.', 'https://img.mtg.local/mazo2/bristly-bill.jpg', 18.00, @exp_otj),
    ('Bushwhack', 1, 'Sorcery', 'Search for a basic land or have your creature fight a creature you don''t control.', 'https://img.mtg.local/mazo2/bushwhack.jpg', 0.45, @exp_fdn),
    ('Earthbender Ascension', 3, 'Enchantment', 'Landfall — Put a quest counter; becomes a 4/4 Elemental with trample at 3+.', 'https://img.mtg.local/mazo2/earthbender-ascension.jpg', 2.20, @exp_tla),
    ('Forest', 0, 'Basic Land - Forest', '({T}: Add {G}.)', 'https://img.mtg.local/mazo2/forest.jpg', 0.15, @exp_fdn),
    ('Icetill Explorer', 4, 'Creature - Insect Explorer', 'Play an additional land each turn. Landfall — Mill a card.', 'https://img.mtg.local/mazo2/icetill-explorer.jpg', 1.50, @exp_eoe),
    ('Llanowar Elves', 1, 'Creature - Elf Druid', '{T}: Add {G}.', 'https://img.mtg.local/mazo2/llanowar-elves.jpg', 0.50, @exp_fdn),
    ('Mossborn Hydra', 3, 'Creature - Hydra', 'Trample. Landfall — Put a +1/+1 counter and double +1/+1 counters on it.', 'https://img.mtg.local/mazo2/mossborn-hydra.jpg', 3.75, @exp_fdn),
    ('Sapling Nursery', 3, 'Enchantment', 'Landfall — Create a 1/1 green Sapling creature token.', 'https://img.mtg.local/mazo2/sapling-nursery.jpg', 0.90, @exp_tla),
    ('Sazh''s Chocobo', 1, 'Creature - Bird', 'Landfall — Put a +1/+1 counter on Sazh''s Chocobo.', 'https://img.mtg.local/mazo2/sazhs-chocobo.jpg', 2.10, @exp_fin),
    ('Surrak, Elusive Hunter', 3, 'Creature - Human Warrior', 'Reach, trample. Draw a card when a creature with power 4+ attacks.', 'https://img.mtg.local/mazo2/surrak-elusive-hunter.jpg', 1.40, @exp_tdm),
    ('Terramorphic Expanse', 0, 'Land', '{T}, Sacrifice: Search for a basic land onto the battlefield tapped.', 'https://img.mtg.local/mazo2/terramorphic-expanse.jpg', 0.20, @exp_fdn);

INSERT INTO Tierras (cartaId, esBasica)
SELECT id, TRUE FROM Cartas WHERE nombre = 'Forest'
UNION ALL
SELECT id, FALSE FROM Cartas WHERE nombre IN ('Ba Sing Se', 'Terramorphic Expanse');

INSERT INTO Monstruos (cartaId, fuerza, resistencia)
SELECT id, 2, 2 FROM Cartas WHERE nombre = 'Bristly Bill, Spine Sower'
UNION ALL SELECT id, 2, 3 FROM Cartas WHERE nombre = 'Icetill Explorer'
UNION ALL SELECT id, 1, 1 FROM Cartas WHERE nombre = 'Llanowar Elves'
UNION ALL SELECT id, 0, 0 FROM Cartas WHERE nombre = 'Mossborn Hydra'
UNION ALL SELECT id, 0, 1 FROM Cartas WHERE nombre = 'Sazh''s Chocobo'
UNION ALL SELECT id, 3, 4 FROM Cartas WHERE nombre = 'Surrak, Elusive Hunter';

INSERT INTO CartaColores (cartaId, tipoColor)
SELECT id, 'VERDE' FROM Cartas WHERE nombre IN (
    'Bristly Bill, Spine Sower', 'Bushwhack', 'Earthbender Ascension',
    'Icetill Explorer', 'Llanowar Elves', 'Mossborn Hydra',
    'Sapling Nursery', 'Sazh''s Chocobo', 'Surrak, Elusive Hunter'
);

-- Colecciones antes de asignar Mazo 2
INSERT INTO Colecciones (usuarioId, cartaId, CantidadDisponible)
SELECT @usuario_standard_id, id, 4 FROM Cartas WHERE nombre IN ('Ba Sing Se', 'Bristly Bill, Spine Sower', 'Bushwhack', 'Icetill Explorer', 'Llanowar Elves', 'Mossborn Hydra', 'Sapling Nursery', 'Sazh''s Chocobo', 'Surrak, Elusive Hunter', 'Terramorphic Expanse')
UNION ALL SELECT @usuario_standard_id, id, 1 FROM Cartas WHERE nombre = 'Earthbender Ascension'
UNION ALL SELECT @usuario_standard_id, id, 16 FROM Cartas WHERE nombre = 'Forest'
ON DUPLICATE KEY UPDATE CantidadDisponible = CantidadDisponible + VALUES(CantidadDisponible);

INSERT INTO Colecciones (usuarioId, cartaId, CantidadDisponible)
SELECT @usuario_commander_id, id, 1
FROM Cartas
WHERE nombre IN ('Ba Sing Se', 'Bristly Bill, Spine Sower', 'Bushwhack', 'Earthbender Ascension', 'Forest', 'Icetill Explorer', 'Llanowar Elves', 'Mossborn Hydra', 'Sapling Nursery', 'Sazh''s Chocobo', 'Surrak, Elusive Hunter', 'Terramorphic Expanse');

-- Cantidades del Mazo 2 agrupadas por cantidad
INSERT INTO CantidadCartasEnMazos (mazoId, cartaId, cantidad)
SELECT @mazo2_id, id, 4
FROM Cartas
WHERE nombre IN (
    'Ba Sing Se', 'Bristly Bill, Spine Sower', 'Bushwhack', 'Icetill Explorer',
    'Llanowar Elves', 'Mossborn Hydra', 'Sapling Nursery', 'Sazh''s Chocobo',
    'Surrak, Elusive Hunter', 'Terramorphic Expanse'
)
UNION ALL
SELECT @mazo2_id, id, 1
FROM Cartas
WHERE nombre = 'Earthbender Ascension'
UNION ALL
SELECT @mazo2_id, id, 16
FROM Cartas
WHERE nombre = 'Forest';

INSERT INTO MazoColores (mazoId, tipoColor)
VALUES (@mazo2_id, 'VERDE');

UPDATE Mazos SET estado = 'COMPLETO' WHERE id = @mazo2_id;


-- ============================================================================
-- 4. MAZO 3 (COMMANDER MINI - 15 CARTAS): GHALTA MONO GREEN STOMPY
--    Flujo: Mazos (DEFAULT 'INCOMPLETO') -> Cartas -> Colecciones ->
--           CantidadCartasEnMazos -> MazoColores -> Marcar 'COMPLETO'
-- ============================================================================

INSERT INTO Mazos (nombre, fechaCreacion, usuarioId, formatoId)
VALUES ('Mazo 3 - Ghalta Commander Mini', '2026-04-05', @usuario_commander_id, @formato_commander_mini_id);
SET @mazo3_id = LAST_INSERT_ID();

INSERT INTO Cartas (nombre, costeMana, tipo, textoReglas, imagen, precio, expansionId)
VALUES
    ('Ghalta, Primal Hunger', 12, 'Creature - Elder Dinosaur', 'Comandante. Costs {X} less, where X is total power of creatures you control. Trample.', 'https://img.mtg.local/mazo3/ghalta.jpg', 3.90, @exp_fdn),
    ('Hulking Raptor', 5, 'Creature - Dinosaur', 'Ward {2}. Attacks: untap a land and put a +1/+1 counter on Hulking Raptor.', 'https://img.mtg.local/mazo3/hulking-raptor.jpg', 2.85, @exp_fdn),
    ('Scavenging Ooze', 2, 'Creature - Ooze', '{G}: Exile a card from a graveyard; +1/+1 counter and 1 life if creature.', 'https://img.mtg.local/mazo3/scavenging-ooze.jpg', 0.95, @exp_fdn),
    ('Surrak and Goreclaw', 4, 'Legendary Creature - Human Bear', 'Creatures you control have trample and haste.', 'https://img.mtg.local/mazo3/surrak-goreclaw.jpg', 2.90, @exp_fdn),
    ('Birds of Paradise', 1, 'Creature - Bird', 'Flying. {T}: Add one mana of any color.', 'https://img.mtg.local/mazo3/birds-of-paradise.jpg', 7.80, @exp_cmd),
    ('Carnage Tyrant', 6, 'Creature - Dinosaur', 'Can''t be countered. Trample, hexproof.', 'https://img.mtg.local/mazo3/carnage-tyrant.jpg', 3.10, @exp_cmd),
    ('Elder Gargaroth', 5, 'Creature - Beast', 'Vigilance, reach, trample. Enters or attacks: Beast token, draw, or 3 life.', 'https://img.mtg.local/mazo3/elder-gargaroth.jpg', 4.25, @exp_cmd),
    ('Bite Down', 1, 'Instant', 'Target creature you control deals damage equal to its power to target creature or planeswalker you don''t control.', 'https://img.mtg.local/mazo3/bite-down.jpg', 0.20, @exp_fdn),
    ('Garruk''s Uprising', 3, 'Enchantment', 'Creatures you control have trample. Draw when a power 4+ creature enters.', 'https://img.mtg.local/mazo3/garruks-uprising.jpg', 1.75, @exp_fdn),
    ('Rogue''s Passage', 0, 'Land', '{T}: Add {C}. {4}, {T}: Target creature can''t be blocked this turn.', 'https://img.mtg.local/mazo3/rogues-passage.jpg', 0.45, @exp_fdn),
    ('Sol Ring', 1, 'Artifact', '{T}: Add {C}{C}.', 'https://img.mtg.local/mazo3/sol-ring.jpg', 1.20, @exp_cmd),
    ('Beast Within', 3, 'Instant', 'Destroy target permanent; its controller creates a 3/3 green Beast token.', 'https://img.mtg.local/mazo3/beast-within.jpg', 1.35, @exp_cmd),
    ('Overwhelming Stampede', 5, 'Sorcery', 'Creatures you control get +X/+X and trample, where X is greatest power.', 'https://img.mtg.local/mazo3/overwhelming-stampede.jpg', 2.50, @exp_cmd);

INSERT INTO Tierras (cartaId, esBasica)
SELECT id, FALSE FROM Cartas WHERE nombre = 'Rogue''s Passage';

INSERT INTO Monstruos (cartaId, fuerza, resistencia)
SELECT id, 12, 12 FROM Cartas WHERE nombre = 'Ghalta, Primal Hunger'
UNION ALL SELECT id, 5, 4 FROM Cartas WHERE nombre = 'Hulking Raptor'
UNION ALL SELECT id, 2, 2 FROM Cartas WHERE nombre = 'Scavenging Ooze'
UNION ALL SELECT id, 5, 4 FROM Cartas WHERE nombre = 'Surrak and Goreclaw'
UNION ALL SELECT id, 0, 1 FROM Cartas WHERE nombre = 'Birds of Paradise'
UNION ALL SELECT id, 6, 6 FROM Cartas WHERE nombre = 'Carnage Tyrant'
UNION ALL SELECT id, 6, 6 FROM Cartas WHERE nombre = 'Elder Gargaroth';

INSERT INTO CartaColores (cartaId, tipoColor)
SELECT id, 'VERDE' FROM Cartas WHERE nombre IN (
    'Ghalta, Primal Hunger', 'Hulking Raptor', 'Scavenging Ooze', 'Surrak and Goreclaw',
    'Birds of Paradise', 'Carnage Tyrant', 'Elder Gargaroth',
    'Bite Down', 'Garruk''s Uprising', 'Beast Within', 'Overwhelming Stampede'
);

-- Colección del usuario Commander antes de asignar las 15 cartas del Mazo 3
INSERT INTO Colecciones (usuarioId, cartaId, CantidadDisponible)
SELECT @usuario_commander_id, id, 1
FROM Cartas
WHERE nombre IN (
    'Ghalta, Primal Hunger', 'Hulking Raptor', 'Scavenging Ooze', 'Surrak and Goreclaw',
    'Birds of Paradise', 'Carnage Tyrant', 'Elder Gargaroth',
    'Bite Down', 'Garruk''s Uprising', 'Rogue''s Passage',
    'Sol Ring', 'Beast Within', 'Overwhelming Stampede'
);

-- Cantidades del Mazo 3 (todas a 1 copia en un único conjunto)
INSERT INTO CantidadCartasEnMazos (mazoId, cartaId, cantidad)
SELECT @mazo3_id, id, 1
FROM Cartas
WHERE nombre IN (
    'Ghalta, Primal Hunger', 'Hulking Raptor', 'Scavenging Ooze', 'Surrak and Goreclaw',
    'Birds of Paradise', 'Carnage Tyrant', 'Elder Gargaroth', 'Llanowar Elves',
    'Bite Down', 'Garruk''s Uprising', 'Rogue''s Passage', 'Sol Ring',
    'Beast Within', 'Overwhelming Stampede', 'Forest'
);

INSERT INTO MazoColores (mazoId, tipoColor)
VALUES (@mazo3_id, 'VERDE');

UPDATE Mazos SET estado = 'COMPLETO' WHERE id = @mazo3_id;