# ApexStreet 3D (Godot 4)

Proyecto base para un videojuego **3D de carreras en mundo abierto con personalización de autos**, optimizado para correr fluido en laptops con **8 GB de RAM** y gráficos integrados (usando el renderizador `Mobile` de Godot 4 y carga de mapa por zonas).

## Herramientas gratuitas (\$0) para descargar
1. **Godot Engine 4.3+ (versión Standard, NO .NET):** [godotengine.org/download](https://godotengine.org/download/) (~150 MB).
2. **Blender (para modelar autos, alerones, rines y edificios):** [blender.org/download](https://www.blender.org/download/).
3. **Assets 3D y texturas gratis (CC0):** [polyhaven.com](https://polyhaven.com/), [kenney.nl](https://kenney.nl/), [ambientcg.com](https://ambientcg.com/).

## Cómo abrir y probar el juego
1. Abre **Godot 4**.
2. Haz clic en **Importar** y selecciona el archivo `project.godot` de esta carpeta.
3. Presiona **F5** (o el botón de Play arriba a la derecha) para jugar.

## Controles
- **W / S** o **Flechas Arriba / Abajo:** Acelerar / Frenar y Reversa
- **A / D** o **Flechas Izquierda / Derecha:** Girar
- **Espacio:** Freno de mano / Derrape
- **Shift:** Nitro
- **G:** Abrir/cerrar **Taller de Tuning** en vivo (pintura, rines, alerón, motor, nitro, llantas de drift)
- **R:** Reiniciar posición del auto si te volteas

## Estructura del proyecto
- `scenes/world/main_world.tscn`: Escena principal con cielo, iluminación y *World Streaming* (carga/descarga de zonas por distancia).
- `scenes/world/zones/`: Distritos del mundo abierto (`zone_downtown.tscn`, `zone_highway.tscn`).
- `scenes/cars/car_base.tscn`: Auto base con `VehicleBody3D`, cámara de seguimiento y piezas modulares.
- `scripts/garage/car_tuning_data.gd`: Sistema de guardado de personalización (`user://car_tuning.tres`).
- `docs/GDD_Mundo_Abierto.md`: Hoja de ruta para escalar el proyecto a un juego grande entre 2 personas.
