# loop (ActionScript 3 / Adobe AIR)

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

An ActionScript 3 audio looper for Adobe Flash/AIR: it plays a base loop across four tracks, records the microphone over them, triggers sample pads from the mouse or an Arduino, and saves the result as a WAV file. The repository contains the authoring sources, published SWF/EXE builds, runtime configuration, sound banks, small test projects and third-party Arduino/S60 documentation.

For security reasons, some parts of the project may have been edited or removed. No keygens, cracks, serial numbers, certificates, private keys or obvious passwords were found in this project; nothing had to be removed for those reasons. Emails, URLs, analytics identifiers and Windows paths were left unchanged, and third-party copyright headers were preserved.

## Requirements / How to run

- ActionScript 3 source (`dev/Loop.as`, `dev/Pista.as`, `dev/WAVWriter.as`, etc.) and a Flash authoring tool such as Adobe Flash Professional to publish `dev/loop.swf`.
- Adobe AIR 2.0 runtime/SDK for the desktop build: the application descriptor is `dev/loop-app.xml` and a packaged build is kept in `instalado/loop/` (`loop.exe`, `config.xml`, sound files).
- Flash Player is enough for the browser wrapper `dev/loop.html` plus `loop.swf`.
- Runtime configuration is loaded from `config.xml` next to the SWF/EXE (loop prefix, Arduino pins, audio bank paths, pad assignments).
- Optional hardware input: Arduino with Firmata, Serproxy listening on `127.0.0.1:5331` (`dev/serproxy.cfg`), and the bundled AS3Glue classes under `dev/net/eriksjodin/` and `docs/arduino_flash/`.
- `exportador/audioExporter` (AIR) converts MP3 files to the raw samples used by the looper. Windows EXEs are provided for the packaged apps.
- Third-party documentation and SDK material under `docs/arduino_flash/` and `docs/nokia_loop/` is kept, including its original notices.

## Large assets

The Nokia S60 SDK archive and its large installer cabinet are not stored in this repository because individual files exceed 100 MB. Download `loop-assets.zip` from the **Releases** tab and extract it into the project root, preserving the folder structure:

- `docs/nS60_jme_sdk_3rd_e_FP1.rar`
- `docs/nokia_loop/nS60_jme_sdk_3rd_e_FP1.rar` (identical duplicate, included for fidelity)
- `docs/nokia_loop/nS60_jme_sdk_3rd_e_FP1/data2.cab`

All other individual files are below 100 MB and remain in the repository.

## Disclaimer

The software is provided "as is", without warranty of any kind. No liability is accepted for any errors or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# loop (ActionScript 3 / Adobe AIR)

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Un secuenciador de audio en ActionScript 3 para Adobe Flash/AIR: reproduce un bucle base en cuatro pistas, graba el micrófono sobre ellas, dispara samples con el ratón o un Arduino y guarda el resultado como archivo WAV. El repositorio contiene las fuentes de autoría, las compilaciones SWF/EXE publicadas, la configuración de ejecución, los bancos de sonido, pequeños proyectos de prueba y documentación de terceros sobre Arduino y S60.

Por motivos de seguridad, es posible que algunas partes se encuentren editadas o eliminadas. No se encontraron keygens, cracks, números de serie, certificados, claves privadas ni contraseñas evidentes en este proyecto; no hubo que eliminar nada por esos motivos. Los correos, URL, identificadores de analítica y rutas de Windows se dejaron sin cambios, y se conservaron las cabeceras de copyright de terceros.

## Requisitos / Cómo ejecutar

- Código fuente ActionScript 3 (`dev/Loop.as`, `dev/Pista.as`, `dev/WAVWriter.as`, etc.) y una herramienta de autoría Flash como Adobe Flash Professional para publicar `dev/loop.swf`.
- Runtime/SDK de Adobe AIR 2.0 para la compilación de escritorio: el descriptor es `dev/loop-app.xml` y hay una compilación empaquetada en `instalado/loop/` (`loop.exe`, `config.xml`, archivos de sonido).
- Con Flash Player basta para el envoltorio de navegador `dev/loop.html` junto con `loop.swf`.
- La configuración se carga desde `config.xml`, junto al SWF/EXE (prefijo del bucle, pines de Arduino, rutas de los bancos de audio, asignación de pads).
- Entrada por hardware opcional: Arduino con Firmata, Serproxy escuchando en `127.0.0.1:5331` (`dev/serproxy.cfg`) y las clases AS3Glue incluidas en `dev/net/eriksjodin/` y `docs/arduino_flash/`.
- `exportador/audioExporter` (AIR) convierte archivos MP3 a los samples raw que usa el looper. Se proporcionan ejecutables de Windows para las aplicaciones empaquetadas.
- La documentación y el SDK de terceros en `docs/arduino_flash/` y `docs/nokia_loop/` se conservan con sus avisos originales.

## Archivos grandes

El archivo del SDK Nokia S60 y su paquete de instalación grande no se incluyen en este repositorio porque superan los 100 MB por archivo individual. Descarga `loop-assets.zip` desde la pestaña **Releases** y extráelo en la raíz del proyecto, manteniendo la estructura de carpetas:

- `docs/nS60_jme_sdk_3rd_e_FP1.rar`
- `docs/nokia_loop/nS60_jme_sdk_3rd_e_FP1.rar` (duplicado idéntico, incluido para fidelidad)
- `docs/nokia_loop/nS60_jme_sdk_3rd_e_FP1/data2.cab`

Todos los demás archivos individuales tienen menos de 100 MB y permanecen en el repositorio.

## Aviso

El software se proporciona «tal cual», sin ningún tipo de garantía. No se acepta responsabilidad alguna por los errores o daños que puedan producir como consecuencia de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
