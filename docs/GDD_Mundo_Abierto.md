# Plan Maestro (GDD) — ApexStreet 3D

Objetivo: Construir un juego **grande** de carreras en mundo abierto y tuning en 3D con **\$0 de presupuesto**, diseñado para un equipo de **2 personas**.

---

## 1. Arquitectura de Mundo Abierto (para que no pese en 8 GB de RAM)
En lugar de meter toda la ciudad en una sola escena gigante, el mapa se divide en **zonas independientes** dentro de `scenes/world/zones/`. `WorldManager` carga solo las zonas cercanas al jugador y descarga las lejanas:

1. **Centro Urbano (`zone_downtown.tscn`)** *(Base ya creada)*: Avenidas anchas, edificios con neón, rotondas para drift y taller principal.
2. **Autopista Sur (`zone_highway.tscn`)** *(Base ya creada)*: Rectas largas de alta velocidad, rampas y carriles amplios.
3. **Zona Industrial / Puerto** *(Siguiente zona)*: Contenedores, curvas cerradas de 90 grados y circuitos callejeros nocturnos.
4. **Montaña / Touge** *(Siguiente zona)*: Carretera con curvas en "S" en bajada y subida, ideal para eventos de derrape.

---

## 2. Sistema Modular de Autos y Personalización
Para escalar de 1 auto a 20+ autos sin repetir código:
- **Piezas visuales intercambiables:** En Blender, cada auto se exporta en formato `.glb` separando la carrocería, los rines, los parachoques y los alerones como mallas independientes.
- **Datos de tuning (`CarTuningData`):** Guarda pintura, rines, kit aerodinámico y mejoras mecánicas (Motor, Turbo/Nitro, Suspensión, Neumáticos).

---

## 3. Fases de Desarrollo (De Base Jugable a Juego Grande)

### Fase 1: Base Jugable *(Listo en este proyecto)*
- Conducción 3D con derrape y nitro.
- Taller en vivo con guardado persistente.
- Carga por zonas (Centro + Autopista).

### Fase 2: Carreras y Economía
- Puntos de control (*Checkpoints*) y cronómetro.
- Sistema de dinero/reputación al ganar carreras o hacer puntos de drift.
- Desbloqueo y compra de piezas en el taller.

### Fase 3: Mundo Vivo y Contenido
- Tráfico IA básico siguiendo rutas (`Path3D`).
- Rivales IA en carreras.
- Minimapa en el HUD y eventos repartidos por los 4 distritos.
- 5 a 10 autos modelados en Blender con sus bodykits.

### Fase 4: Audio, Pulido y Multijugador (Opcional)
- Sonido de motor dinámico (cambiando el *pitch* según las RPM) y chirrido de llantas.
- Multijugador P2P con `ENetMultiplayerPeer` de Godot (gratis, sin pagar servidores) para correr con tu amigo en el mismo mapa.

---

## 4. División de Trabajo entre los 2 Amigos (con Git)
Para no pisarse archivos en Godot:
- **Persona A (Sistemas y Código):** Trabaja en `scripts/`, `scenes/ui/` y `scenes/cars/`.
- **Persona B (Mundo, Arte 3D y Carreras):** Trabaja en `assets/`, Blender y `scenes/world/zones/`.
- **Regla de oro en Git:** Nunca editen la misma escena `.tscn` al mismo tiempo. Cada uno trabaja en su propia rama (`git checkout -b feature/mi-parte`) y luego se une a `main`.
