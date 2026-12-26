# NaveXpress móvil

App Android (Flutter) conectada al POS `pos-minimarket`. Registra entradas y
salidas de stock escaneando con la cámara. Web y móvil comparten los mismos
datos: la app habla con el POS, nunca directo con la base de datos.

## Avance

- [x] Fase 1: base de la app, splash y pantalla de login
- [x] Fase 2: ejecutar en el Huawei P30 lite por Wi-Fi
- [x] Fase 3: login real contra el POS
- [x] Fase 4: escáner, consulta de stock y base local (funciona sin internet)
- [ ] Fase 5: entradas, con cola de envío
- [ ] Fase 6: salidas (traslados)

## Abrir en Android Studio

1. **File → Open** y elige esta carpeta (`navexpress-mobile`), no la subcarpeta `android`.
2. Si aparece "Trust project", acepta.
3. Arriba, junto a ▶, debe decir **NaveXpress (local)**.

Si faltan dependencias: `flutter pub get`.

## Estructura

```
lib/
  main.dart
  app/        tema, rutas y arranque
  core/       piezas compartidas (configuración, red, sesión, widgets)
  features/   un módulo por carpeta: splash, auth, scanner, stock,
              receptions (entradas), transfers (salidas)
config/       dirección del POS (nada secreto)
scripts/      ayudas de desarrollo
test/         pruebas
```

La base local (SQLite con Drift) está en `lib/core/database/`. Después de
cambiar sus tablas hay que regenerar el código:

```
dart run build_runner build
```

Cada módulo se separa en `domain` (reglas), `data` (API) y `presentation`
(pantallas). Las carpetas se crean en la fase que las necesita.

## Seguridad

Todo lo que va dentro de un APK se puede leer. Aquí no se guarda ninguna
llave: ni en el código, ni en `config/`, ni en `assets/`. Viven en el
`.env.local` del POS. Para comprobarlo después de compilar:

```
node scripts/verificar-llaves.mjs
```

## Conectar el celular por Wi-Fi

Con la PC y el celular en la misma red (cambia la IP por la del celular):

```
powershell -ExecutionPolicy Bypass -File scripts/conectar-celular.ps1 -Ip 192.168.1.50
```

En Android 10 o anterior (el P30 lite tiene Android 9), después de reiniciar el celular hay que conectar el cable una
vez y agregar `-Preparar`. En Android 11 o superior, el puerto cambia: se
agrega `-Puerto` con el que muestra "Depuración inalámbrica".

## Comprobar

```
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=config/dev.json
```
