# Tanda Doloreña (`tanda_dolorena`)

Sistema de ahorro rotativo vecinal para Dolores Hidalgo construido 100% con **TDD (Test-Driven Development)** en **Dart puro** para las reglas de negocio y **Flutter** para la interfaz animada.

## Reglas de negocio protegidas con pruebas

- Cada participante aporta como máximo una vez por ronda.
- Solo puede aportar quien realmente pertenece a la tanda.
- La ronda solo puede cerrarse (y entregar el turno) cuando todos los participantes ya aportaron (o tienen una falta registrada para reponer después).
- Al cerrar una ronda, el turno se entrega exactamente según `ordenTurnos[turnoActual]` y el sistema avanza automáticamente al siguiente turno.
- Una vez que todos los participantes recibieron su turno, la tanda termina y no se aceptan más aportaciones ni cierres.
- Extensiones incluidas:
  - **Orden de turnos barajado al azar** (`Tanda.conOrdenAleatorio`) con prueba dedicada que verifica que todos reciben su turno exactamente una vez.
  - **Historial de rondas cerradas** (fecha y beneficiario) consultable desde la interfaz.
  - **Registro de faltas con reposición** en rondas posteriores sin bloquear el cierre.

## Estructura del proyecto

```text
tanda_dolorena/
├── lib/
│   ├── modelos/
│   │   ├── participante.dart
│   │   ├── tanda.dart
│   │   └── cierre_ronda.dart
│   ├── logica/
│   │   ├── resultado_aportacion.dart
│   │   ├── resultado_cierre.dart
│   │   └── servicio_tanda.dart
│   ├── presentation/
│   │   └── tanda_screen.dart
│   └── main.dart
└── test/
    └── servicio_tanda_test.dart
```

## Cómo ejecutar

```powershell
cd tanda_dolorena

# Ejecutar todas las pruebas unitarias y de integración
flutter test

# Verificar análisis estático
flutter analyze

# Ejecutar la aplicación
flutter run
```
