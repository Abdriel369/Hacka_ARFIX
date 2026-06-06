-- ============================================================
-- ARVoice Maintenance System
-- Procedimiento: Armado y Desarmado de Teclado Mecánico
-- Estrategia: cada PASO = una fila en maintenance_sessions
-- Los pasos se agrupan por procedure_name
-- Modelos 3D: Cube.001_Cube.001.glb → Cube.001_Cube.004.glb
-- ============================================================

-- ── 1. Registrar el teclado en el inventario ─────────────────
INSERT INTO machines (id, nombre, tipo, ubicacion, numero_serie, ciclo_mantenimiento_horas)
VALUES (
    'M005',
    'Teclado Mecánico con Switches',
    'Periférico de entrada',
    'Planta A - Control',
    'KBD-2024-001',
    8760
)
ON CONFLICT (id) DO NOTHING;


-- ============================================================
-- PROCEDIMIENTO: DESARMADO (9 pasos)
-- Cada paso = una sesión con status COMPLETED
-- total_steps = total de pasos del procedimiento completo
-- completed_steps = número de este paso
-- ============================================================

INSERT INTO maintenance_sessions
    (machine_id, machine_name, technician_id, technician_name,
     procedure_name, total_steps, completed_steps, status, observations)
VALUES

-- Paso 1
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 1, 'COMPLETED',
 '=== PASO 1: Preparación del área de trabajo ===
Acción: Coloca el teclado sobre una superficie limpia y antiestática.
Desconecta el cable USB o apaga el teclado si es inalámbrico.
Ten un recipiente pequeño listo para guardar los tornillos.
Modelo 3D de referencia: Cube.001_Cube.001.glb
Herramientas: Tapete antiestático, recipiente para tornillos, iluminación adecuada.
⚠ PRECAUCIÓN: Descarga la electricidad estática tocando una superficie metálica aterrizada antes de tocar la PCB.
Tiempo estimado: 2 minutos.'),

-- Paso 2
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 2, 'COMPLETED',
 '=== PASO 2: Retirar los keycaps (teclas) ===
Acción: Usa el extractor de keycaps posicionándolo alrededor de cada tecla.
Tira suavemente hacia arriba con movimiento recto y uniforme.
Comienza por la fila superior (F1–F12) y avanza hacia abajo fila por fila.
Para teclas grandes (Espacio, Shift, Enter): jala desde el centro hacia arriba lentamente, tienen estabilizadores.
Modelo 3D de referencia: Cube.001_Cube.001.glb
Herramientas: Extractor de keycaps (keycap puller).
⚠ PRECAUCIÓN: No fuerces las teclas. Si hay resistencia, verifica que no haya un estabilizador trabado.
Tiempo estimado: 5 minutos.'),

-- Paso 3
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 3, 'COMPLETED',
 '=== PASO 3: Retirar los estabilizadores ===
Acción: Los estabilizadores sostienen las teclas grandes (Espacio, Enter, Shift, Backspace).
Presiona el clip inferior del estabilizador hacia adentro con un destornillador plano pequeño.
Desliza hacia arriba para liberar el inserto de plástico de la placa.
Retira la barra metálica (wire) que conecta ambos lados.
Modelo 3D de referencia: Cube.001_Cube.002.glb
Herramientas: Destornillador plano pequeño, pinzas de punta fina.
⚠ PRECAUCIÓN: Guarda las barras metálicas y clips juntos para no perderlos.
Tiempo estimado: 4 minutos.'),

-- Paso 4
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 4, 'COMPLETED',
 '=== PASO 4: Retirar los tornillos de la carcasa ===
Acción: Voltea el teclado y localiza todos los tornillos en la parte inferior.
Retíralos con el destornillador Phillips y guárdalos en el recipiente.
Revisa si hay tornillos ocultos bajo pies de goma o etiquetas.
Una vez retirados, desliza la tapa superior hacia adelante o levántala con cuidado.
Modelo 3D de referencia: Cube.001_Cube.002.glb
Herramientas: Destornillador Phillips #0 o #1, recipiente para tornillos.
⚠ PRECAUCIÓN: Aplica fuerza mínima. Si la carcasa no se abre, verifica tornillos ocultos.
Tiempo estimado: 3 minutos.'),

-- Paso 5
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 5, 'COMPLETED',
 '=== PASO 5: Separar la carcasa superior de la inferior ===
Acción: Usa una espátula de plástico (spudger) para hacer palanca suavemente en las esquinas.
Desenganchla los clips de plástico laterales uno a uno.
Verifica si hay un cable de LEDs o USB conectado entre las dos mitades antes de separar completamente.
Modelo 3D de referencia: Cube.001_Cube.002.glb
Herramientas: Espátula de plástico (spudger), linterna.
⚠ PRECAUCIÓN: Si hay cables conectando las dos mitades, NO jales — identifícalos primero.
Tiempo estimado: 3 minutos.'),

-- Paso 6
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 6, 'COMPLETED',
 '=== PASO 6: Desconectar cables internos ===
Acción: Identifica y desconecta todos los conectores internos en este orden:
  1. Conector USB / cable del PCB a la carcasa.
  2. Cables de iluminación RGB (si aplica).
  3. Conector de batería (si es inalámbrico).
Para conectores ZIF (flex): levanta el pestillo café con un spudger ANTES de retirar el cable.
Siempre sujeta el conector, nunca jales del cable directamente.
Modelo 3D de referencia: Cube.001_Cube.003.glb
Herramientas: Spudger, pinzas de punta fina.
⚠ PRECAUCIÓN: Fotografia los conectores antes de desconectarlos para recordar su posición.
Tiempo estimado: 2.5 minutos.'),

-- Paso 7
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 7, 'COMPLETED',
 '=== PASO 7: Retirar la PCB de la placa de montaje ===
Acción: Localiza y retira los tornillos M2 que sujetan la PCB a la placa de aluminio/acero.
Levanta la PCB con cuidado desde una esquina.
Si el teclado es hot-swap: usa el extractor de switches presionando los dos clips metálicos laterales de cada switch para sacarlos sin soldar.
Modelo 3D de referencia: Cube.001_Cube.003.glb
Herramientas: Destornillador Phillips #00, extractor de switches (si aplica).
⚠ PRECAUCIÓN: No dobles la PCB. Apóyala sobre superficie plana al trabajar con ella.
Tiempo estimado: 5 minutos.'),

-- Paso 8
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 8, 'COMPLETED',
 '=== PASO 8: Retirar los switches soldados (si NO es hot-swap) ===
Acción: Calienta la punta del soldador a 350°C.
Aplica flux en las patas del switch a desoldar.
Usa la bomba desoldadora o malla de desoldadura para retirar el estaño de cada pin.
Con el estaño removido, los switches deben salir sin necesidad de forzar.
Repite por cada switch que necesites retirar.
Modelo 3D de referencia: Cube.001_Cube.004.glb
Herramientas: Estación de soldadura, bomba desoldadora o malla, flux, pinzas.
⚠ PRECAUCIÓN: ALTA TEMPERATURA. Evita contacto con la piel. No apliques calor más de 3 segundos por punto de soldadura.
Tiempo estimado: 30 minutos.'),

-- Paso 9
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'DESARMADO_TECLADO_MECANICO', 9, 9, 'COMPLETED',
 '=== PASO 9: Limpieza de componentes ===
Acción: Con todo desarmado, realiza la limpieza de cada pieza:
  • Carcasa: limpia con paño húmedo con alcohol isopropílico al 70%.
  • PCB: limpia suavemente con alcohol isopropílico y brocha antiestática.
  • Estabilizadores: lava con agua tibia y jabón, seca completamente antes de lubricar.
  • Switches (open-back/lavables): enjuaga con agua destilada, seca al aire mínimo 24 horas.
  • Keycaps: remoja en agua tibia con jabón neutro, enjuaga y seca al aire.
Modelo 3D de referencia: Cube.001_Cube.004.glb
Herramientas: Alcohol isopropílico 70%, brocha antiestática, paños de microfibra, agua destilada.
⚠ PRECAUCIÓN: La PCB debe estar 100% seca antes de reconectar cualquier componente.
Tiempo estimado: 20 minutos. DESARMADO COMPLETADO ✅');


-- ============================================================
-- PROCEDIMIENTO: ARMADO (9 pasos)
-- ============================================================

INSERT INTO maintenance_sessions
    (machine_id, machine_name, technician_id, technician_name,
     procedure_name, total_steps, completed_steps, status, observations)
VALUES

-- Paso 1
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 1, 'COMPLETED',
 '=== PASO 1: Lubricación de switches ===
Acción: Antes de montar, lubrica los switches para mejorar sonido y sensación táctil.
  1. Abre cada switch con el abre-switches.
  2. Aplica Krytox 205g0 (para lineales) o Tribosys 3204 (para táctiles) con pincel #0 en:
     - Rieles laterales del alojamiento.
     - Interior del alojamiento (parte inferior).
     - Vástago (stem) en todos los lados excepto las patas táctiles.
  3. Cierra el switch y comprueba que se deslice suavemente.
Modelo 3D de referencia: Cube.001_Cube.004.glb
Herramientas: Lubricante Krytox 205g0 / Tribosys 3204, pincel #0, abre-switches.
⚠ PRECAUCIÓN: NO lubiques las patas táctiles en switches táctiles — perderás la sensación bump.
Tiempo estimado: 40 minutos.'),

-- Paso 2
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 2, 'COMPLETED',
 '=== PASO 2: Lubricación y montaje de estabilizadores ===
Acción: Lubrica los estabilizadores antes de instalarlos:
  • Interior de los tubos de plástico: aplica Krytox 205g0 con generosidad.
  • Barras metálicas: aplica grasa dieléctrica (dielectric grease) en toda la superficie de la barra.
  • Clips de plástico: una capa delgada de Krytox 205g0.
Luego ensambla e instala en la placa:
  1. Conecta la barra metálica a los clips de plástico.
  2. Desliza el gancho frontal del estabilizador en su agujero de la placa.
  3. Presiona el clip trasero hasta escuchar un "click" de encaje.
Modelo 3D de referencia: Cube.001_Cube.002.glb
Herramientas: Krytox 205g0, grasa dieléctrica, pincel, destornillador plano.
⚠ PRECAUCIÓN: Estabilizadores mal lubricados generan ruido metálico (rattle) al escribir.
Tiempo estimado: 10 minutos.'),

-- Paso 3
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 3, 'COMPLETED',
 '=== PASO 3: Instalar switches en la PCB ===
Acción:
Para teclados HOT-SWAP:
  1. Alinea los 2 pines metálicos del switch con los agujeros del socket.
  2. Presiona firmemente y de manera pareja hasta que el switch encaje al ras.
  3. Verifica por debajo que ningún pin esté doblado.
Para teclados SOLDADOS:
  1. Inserta todos los switches en la placa alineando los pines con los agujeros de la PCB.
  2. Verifica que todos estén rectos antes de soldar.
  3. Suelda cada pin a 350°C con estaño 63/37 — toca la unión 1-2 segundos, aplica estaño, retira.
Modelo 3D de referencia: Cube.001_Cube.004.glb
Herramientas: Para hot-swap: ninguna. Para soldado: estación de soldadura, estaño 63/37, flux.
⚠ PRECAUCIÓN: NUNCA fuerces un switch con pines doblados. Enderézalos primero con pinzas.
Tiempo estimado: 30 minutos.'),

-- Paso 4
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 4, 'COMPLETED',
 '=== PASO 4: Unir PCB a la placa de montaje ===
Acción: Coloca la PCB sobre la placa de aluminio alineando los agujeros de tornillos.
Inserta y aprieta los tornillos M2 en orden cruzado (diagonal) para distribución uniforme de presión:
  Ejemplo de orden: esquina superior izquierda → inferior derecha → superior derecha → inferior izquierda → centro.
Aprieta hasta que queden firmes — no sobre-aprietes.
Modelo 3D de referencia: Cube.001_Cube.003.glb
Herramientas: Destornillador Phillips #00.
⚠ PRECAUCIÓN: Apretar en exceso puede dañar la PCB o fracturar los puntos de soldadura.
Tiempo estimado: 3 minutos.'),

-- Paso 5
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 5, 'COMPLETED',
 '=== PASO 5: Reconectar cables internos ===
Acción: Reconecta todos los cables internos en este orden:
  1. Conector de batería (si es inalámbrico) — asegúrate de la polaridad correcta.
  2. Cables de iluminación RGB — regresa a su conector original.
  3. Cable USB / PCB — inserta hasta el fondo.
  4. Conectores ZIF (flex): inserta el cable hasta el fondo y baja el pestillo para fijarlo.
Verifica que cada conector esté completamente asentado antes de cerrar.
Modelo 3D de referencia: Cube.001_Cube.003.glb
Herramientas: Spudger (para pestillos ZIF).
⚠ PRECAUCIÓN: Un conector a medias causará fallas intermitentes difíciles de diagnosticar.
Tiempo estimado: 2.5 minutos.'),

-- Paso 6
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 6, 'COMPLETED',
 '=== PASO 6: Cerrar la carcasa ===
Acción: Coloca la mitad superior sobre la inferior alineando los clips laterales.
Presiona suavemente alrededor de todo el perímetro hasta que todos los clips encajen.
Voltea el teclado y coloca todos los tornillos de la parte inferior.
Aprieta en orden cruzado para asegurar presión uniforme.
Verifica que las dos mitades queden al ras sin espacios.
Modelo 3D de referencia: Cube.001_Cube.002.glb
Herramientas: Destornillador Phillips #0 o #1.
⚠ PRECAUCIÓN: Si la carcasa no cierra fácilmente, NO fuerces — verifica que ningún cable esté atrapado entre las mitades.
Tiempo estimado: 3 minutos.'),

-- Paso 7
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 7, 'COMPLETED',
 '=== PASO 7: Instalar estabilizadores en keycaps grandes ===
Acción: Antes de colocar los keycaps grandes, instala los insertos de estabilizador en ellos:
  • Teclas afectadas: Espacio, Shift izquierdo, Shift derecho, Enter, Backspace, Num+ (si aplica).
  • Inserta el vástago del estabilizador en el agujero central del keycap.
  • Engancha el clip lateral del estabilizador en el keycap.
  • Verifica que quede centrado y que se mueva libremente sin trancarse.
Modelo 3D de referencia: Cube.001_Cube.001.glb
Herramientas: Ninguna.
⚠ PRECAUCIÓN: Un estabilizador mal centrado en el keycap causará tecla torcida o atascada.
Tiempo estimado: 4 minutos.'),

-- Paso 8
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 8, 'COMPLETED',
 '=== PASO 8: Instalar los keycaps ===
Acción: Coloca cada keycap en su switch correspondiente siguiendo el layout.
  • Teclas estándar: presiona hacia abajo de manera uniforme hasta que encaje.
  • Teclas grandes con estabilizador (Espacio, Enter, Shift, Backspace):
      1. Engancha primero los extremos del estabilizador en los switches laterales.
      2. Alinea el centro del keycap con el switch principal.
      3. Presiona el centro hasta que encaje completamente.
  • Usa una fotografía de referencia del layout si tienes dudas de la posición.
Modelo 3D de referencia: Cube.001_Cube.001.glb
Herramientas: Fotografía de referencia del layout del teclado.
⚠ PRECAUCIÓN: No fuerces ningún keycap. Si no encaja, verifica que el switch y el keycap sean compatibles.
Tiempo estimado: 7 minutos.'),

-- Paso 9
('M005', 'Teclado Mecánico con Switches', 'T001', 'Carlos Ramírez',
 'ARMADO_TECLADO_MECANICO', 9, 9, 'COMPLETED',
 '=== PASO 9: Prueba funcional completa ===
Acción: Conecta el teclado a la PC y realiza la prueba funcional:
  1. Prueba cada tecla usando un tester de teclado (keyboardtester.com o el agente ARVoice).
     - Verifica que TODAS las teclas registren correctamente.
     - Ninguna tecla debe quedar sin registrar, pegada o con doble registro.
  2. Prueba los LEDs de iluminación RGB si aplica.
  3. Prueba las teclas grandes con estabilizadores:
     - No deben vibrar ni hacer ruido metálico excesivo (rattle).
     - Deben subir y bajar de manera recta y uniforme.
  4. Prueba el sonido general del teclado al escribir — debe ser consistente en todas las teclas.
Si algo falla: revisa el switch, la soldadura/socket y los conectores antes de cerrar definitivamente.
Modelo 3D de referencia: Cube.001_Cube.001.glb
Herramientas: PC con USB disponible, software tester de teclado.
⚠ PRECAUCIÓN: No entregues el equipo sin completar esta prueba funcional.
Tiempo estimado: 5 minutos. ARMADO COMPLETADO ✅');


-- ── Verificación final ────────────────────────────────────────
DO $$
DECLARE
    v_total_desamado  INT;
    v_total_armado    INT;
BEGIN
    SELECT COUNT(*) INTO v_total_desamado
    FROM maintenance_sessions WHERE procedure_name = 'DESARMADO_TECLADO_MECANICO';

    SELECT COUNT(*) INTO v_total_armado
    FROM maintenance_sessions WHERE procedure_name = 'ARMADO_TECLADO_MECANICO';

    RAISE NOTICE '✅ Listo. Pasos de DESARMADO: % | Pasos de ARMADO: %',
        v_total_desamado, v_total_armado;
    RAISE NOTICE '   Consulta con: SELECT procedure_name, completed_steps, observations FROM maintenance_sessions WHERE machine_id = ''M005'' ORDER BY procedure_name, completed_steps;';
END $$;