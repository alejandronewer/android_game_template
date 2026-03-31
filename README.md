# Android Game Template - Godot

Plantilla base para desarrollo de juegos en **Godot 4** con enfoque en **Android**, pensada para reutilizarse en múltiples proyectos.

El objetivo de esta base es evitar arrancar desde cero cada vez, definiendo desde el inicio una arquitectura clara para:

- Arranque del juego
- Flujo de carga
- Splash
- Menús
- Configuración de plataforma
- Persistencia
- Progresión
- Organización de escenas, scripts y assets

---

## Objetivo del proyecto

Esta plantilla busca servir como **núcleo base** para futuros juegos, priorizando:

- Estructura ordenada
- Separación de responsabilidades
- Facilidad de mantenimiento
- Escalabilidad
- Compatibilidad con Android
- Reutilización entre proyectos

No pretende contener la lógica completa de un juego específico desde el inicio, sino una **base técnica estable** sobre la cual construir distintos géneros o prototipos.

---

## Filosofía de arquitectura

La arquitectura está pensada para separar el proyecto en capas funcionales.

### Principios

- **Scenas**: definen presentación, composición visual y flujo de UI/gameplay.
- **Scripts (*.gd)**: implementan lógica, control y comportamiento.
- **Foundation**: contiene piezas base del sistema, independientes del juego concreto.
- **Game**: contiene reglas y sistemas específicos del juego que se esté construyendo.
- **Platform**: agrupa adaptaciones o configuraciones orientadas al entorno objetivo, especialmente Android.
- **Save**: centraliza persistencia de datos y configuraciones.
- **Assets**: concentra recursos visuales, sonoros y de marca.

La meta es que el proyecto pueda crecer sin mezclar desde temprano lógica de arranque, UI, gameplay, persistencia y configuración de plataforma.

---

## Estructura general del proyecto

> La estructura exacta puede seguir evolucionando, pero la base actual está organizada alrededor de estas carpetas:

```text
res://
├── android/
├── assets/
├── foundation/
│   ├── boot/
│   └── core/
├── game/
│   └── progression/
├── platform/
├── save/
├── scenes/
│   ├── menus/
│   └── splash/
├── systems/
├── project.godot