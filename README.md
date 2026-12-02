# TimeLapse Motion Control

TimeLapse is an experimental time-lapse and stop-motion motion-control project built around Arduino/OpenMoCo hardware. It includes Arduino firmware and sketches, a Perl serial console, an Adobe AIR/Flash desktop GUI, GUI assets, hardware notes and supporting documentation for controlling camera movement, exposure and sequencing over a serial protocol.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security and privacy reasons, some parts of the project may have been edited or removed (for example personal contact data, local IDE metadata, local paths and duplicate/third-party toolchain copies).

## Requirements / How to run

- Windows (legacy) for the AIR GUI and Perl console; Linux/macOS may work with `Device::SerialPort`.
- Arduino IDE 0021, 0022, 0023 or 1.0. The bundled IDE/toolchain copies are not included; install the required version separately.
- Strawberry Perl 5.12.x with `Win32::SerialPort` on Windows, or Perl with `Device::SerialPort` on Linux/macOS.
- Adobe AIR SDK 3.2+/Flash Builder and the FTDI virtual COM port drivers for the AIR GUI.
- MotionTimer/OpenMoCo hardware and a compatible Arduino board.

Typical entry points:

- **Arduino:** open `arduino_sketches/version9placa1v2115200/version9placa1v2115200.pde` or `soft_arduino/OpenMoco_Timelapse_Engine/OpenMoco_Timelapse_Engine.pde`; install the libraries in `soft_arduino/` (`FlexiTimer2`, `MsTimer2`, `SoftModem`) and upload.
- **Perl console:** edit the port in `motiontimer.txt`, then run `perl console.pl` and type `load motiontimer.txt`. Legacy installation notes are in `soft/instrucciones.txt`; the `soft/Software_Motiontimer` modules can be installed with `perl Makefile.PL`, `dmake`, `dmake install`.
- **AIR GUI:** open `dev/TimeLapseConsole.fla` (or `dev/TimeLapseAndroid.fla`), include `dev/ArduinoConnector.ane`, and build with the AIR SDK/Flash Builder using `dev/TimeLapseConsole-app.xml` or `dev/TimeLapseAndroid-app.xml`. Prebuilt binaries are included for reference.

The software is provided without any warranty of any kind. No liability is accepted for errors, damage to hardware, lost data or any other damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

**License and third-party components**: original project content is released under CC-BY-NC-4.0. Bundled third-party code, drivers, libraries and documentation retain their original licenses and notices (for example OpenMoCo/GPL, Arduino, FTDI and tutorial authors). Review those notices before redistributing or reusing those parts.

---

# TimeLapse Motion Control

TimeLapse es un proyecto experimental de control de movimiento para time-lapse y stop-motion basado en hardware Arduino/OpenMoCo. Incluye firmware y sketches de Arduino, una consola serie en Perl, una interfaz de escritorio Adobe AIR/Flash, recursos gráficos, notas de hardware y documentación de apoyo para controlar movimiento de cámara, exposición y secuencias mediante un protocolo serie.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad y privacidad, es posible que algunas partes del proyecto estén editadas o eliminadas (por ejemplo datos de contacto personales, metadatos locales del IDE, rutas locales y copias duplicadas o de toolchains de terceros).

## Requisitos / Cómo ejecutar

- Windows (legacy) para la interfaz AIR y la consola Perl; Linux/macOS puede funcionar con `Device::SerialPort`.
- Arduino IDE 0021, 0022, 0023 o 1.0. Las copias del IDE/toolchain incluidas no se publican; instala la versión correspondiente por separado.
- Strawberry Perl 5.12.x con `Win32::SerialPort` en Windows, o Perl con `Device::SerialPort` en Linux/macOS.
- Adobe AIR SDK 3.2+/Flash Builder y los drivers de puerto COM virtual FTDI para la interfaz AIR.
- Hardware MotionTimer/OpenMoCo y una placa Arduino compatible.

Puntos de entrada habituales:

- **Arduino:** abre `arduino_sketches/version9placa1v2115200/version9placa1v2115200.pde` o `soft_arduino/OpenMoco_Timelapse_Engine/OpenMoco_Timelapse_Engine.pde`; instala las librerías de `soft_arduino/` (`FlexiTimer2`, `MsTimer2`, `SoftModem`) y súbelas.
- **Consola Perl:** edita el puerto en `motiontimer.txt`, ejecuta `perl console.pl` y escribe `load motiontimer.txt`. Las notas de instalación antiguas están en `soft/instrucciones.txt`; los módulos de `soft/Software_Motiontimer` se instalan con `perl Makefile.PL`, `dmake`, `dmake install`.
- **Interfaz AIR:** abre `dev/TimeLapseConsole.fla` (o `dev/TimeLapseAndroid.fla`), incluye `dev/ArduinoConnector.ane` y compila con AIR SDK/Flash Builder usando `dev/TimeLapseConsole-app.xml` o `dev/TimeLapseAndroid-app.xml`. Se incluyen binarios precompilados como referencia.

El software se proporciona sin ningún tipo de garantía. No se acepta responsabilidad por errores, daños al hardware, pérdida de datos ni cualquier otro daño derivado de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).

**Licencia y componentes de terceros**: el contenido original del proyecto se publica bajo CC-BY-NC-4.0. El código, drivers, librerías y documentación de terceros incluidos conservan sus licencias y avisos originales (por ejemplo OpenMoCo/GPL, Arduino, FTDI y autores de tutoriales). Revisa esos avisos antes de redistribuir o reutilizar esas partes.
