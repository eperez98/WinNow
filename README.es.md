<div align="center">

[English](README.md) · **Español**

<img src="docs/readme-hero-176b-es.png" alt="WinNow 1.7.6B con Actualizar apps en Glassware Linux" width="100%" />

<br />

[![Ejecutar WinNow](https://img.shields.io/badge/Ejecutar%20WinNow-1.7.6B%20Linux%20%26%20App%20Updates-0F766E?style=for-the-badge&logo=windows&logoColor=white)](#ejecútalo)

![Windows 10 | 11](https://img.shields.io/badge/Windows-10%20%7C%2011-123A5C)
![PowerShell 5.1 | 7](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-123A5C)
![Sin instalar nada](https://img.shields.io/badge/sin-instalar%20nada-123A5C)
![Español | English](https://img.shields.io/badge/Espa%C3%B1ol%20%7C%20English-123A5C)
![GPL-3.0](https://img.shields.io/badge/licencia-GPL--3.0-123A5C)

**Fuera la telemetría, la publicidad y lo que sobra; se queda lo que usas. Desde la terminal o desde una ventana.**<br />
Los ajustes de Windows se pueden simular y deshacer.

```powershell
irm eperez98.github.io/WinNow | iex
```

[Funciones](#funciones) · [Capturas](#capturas) · [Ejecútalo](#ejecútalo) · [Seguridad](#seguridad) · [Changelog](CHANGELOG.md)

</div>

---

## Por qué WinNow

<table>
<tr>
<td width="33%" valign="top">

### ↩️ Todo se deshace
Cada tweak declara el valor que pone **y** el que restaura. Antes de cada cambio se guarda un backup JSON, se ofrece un punto de restauración, y el **modo simulación** muestra cada paso sin ejecutarlo.

</td>
<td width="33%" valign="top">

### 🧭 Suave por defecto
**18 tweaks Recomendados**, seguros para cualquier PC (no se quita nada, servicios y red intactos), y **33 Avanzados** que piden cuidado. Presets Mínimo, Estándar y Completo.

</td>
<td width="33%" valign="top">

### 🔒 Nada que instalar
Una línea en PowerShell lo ejecuta desde GitHub. Registros y backups viven en una carpeta solo para administradores, y cada actualización se verifica archivo por archivo antes de instalarse.

</td>
</tr>
</table>

## Novedades de 1.7.6B

- **Actualizaciones por compilación.** WinNow verifica los datos firmados y ofrece una actualización cuando cambian los archivos de la app, incluso si la versión visible sigue siendo 1.7.6B.
- **Actualizar apps** aparece al lado de **Desinstalar programas**. Compara las versiones instaladas con las disponibles en la fuente comunitaria de WinGet. Instala la selección o actualiza toda la lista.
- **WSL** tiene una entrada propia en el menú lateral. Consulta el estado y la versión, administra las distros instaladas o agrega otras desde el catálogo de Microsoft. Las entradas se agrupan por familia con logos y datos de versión cuando están disponibles. El panel muestra el avance de la instalación y abre la terminal de la distro al terminar. Las acciones habituales de WSL omiten los puntos de restauración de Windows.
- **Eliminar WSL o una distro.** Usa **Estado de WSL** para instalar la plataforma y su distribución predeterminada con `wsl --install`, o para desinstalarla. La instalación abre una consola de Windows para las indicaciones. El panel muestra el progreso, el resultado y si hace falta reiniciar. En **Distros**, abre **Más opciones → Borrar distribución** para eliminar definitivamente sus archivos, configuración y programas. La eliminación de cada distro se confirma por separado.

- **Glassware Linux** incorpora una paleta verde e iconos de navegación nuevos. La edición PowerShell tiene un diálogo animado de Glassware para el acceso directo.
- El **instalador de Windows** usa un lanzador Rust y NSIS, crea accesos directos y busca instaladores firmados en GitHub. La **edición PowerShell** usa su propio ZIP firmado.

![Actualizar apps en Glassware Linux](screenshots/es/glassware-176b-updates.png)

| Estado de WSL y progreso | Distribuciones instaladas |
| --- | --- |
| ![Controles de WSL y progreso de desinstalación](screenshots/es/glassware-176b-wsl-status.png) | ![Ubuntu y Debian en Distros](screenshots/es/glassware-176b-distros.png) |

| Catálogo oficial | Diálogo del acceso directo |
| --- | --- |
| ![Catálogo oficial agrupado por familia](screenshots/es/glassware-176b-wsl.png) | ![Diálogo de salida con Glassware Claro](screenshots/es/glassware-176b-exit.png) |

La sección **Novedades** de la app incluye diapositivas ilustradas sobre las actualizaciones, WSL y el diálogo del acceso directo.

<sub>Las capturas de esta versión usan datos de ejemplo.</sub>

## Capturas

**Revisión de ajustes** muestra la lista de ajustes pendientes, los que ya se aplicaron y los que se excluyen por conflicto. La simulación usa el mismo plan y el registro muestra el resultado de cada ajuste.

El indicador de selección se desliza por el menú lateral y las pestañas. Las páginas entran en horizontal y los interruptores se comprimen brevemente al cambiar de estado. Las animaciones siguen la configuración de Windows.

La app abre en **Inicio**. Abre **Ajustes** para revisar los cambios. La barra izquierda queda visible y puede contraerse. La tabla muestra categoría y riesgo. El panel derecho reúne la selección y ofrece **Simular cambios**. **Revisar cambios** muestra los efectos y permite elegir un punto de restauración cuando está disponible.

![Ajustes de Glassware](screenshots/en/glassware-176a-adjustments.png)

[Diálogo de revisión](screenshots/en/glassware-176a-review.png)


<div align="center">
<img src="screenshots/es/home.png" alt="Inicio de WinNow" width="100%" />
<sub><b>Inicio</b>: tarjetas de vidrio sobre color suave, una portada con tarjetas de inicio y el menú compacto a la izquierda.</sub>
</div>

<br />

| | |
|:---:|:---:|
| <img src="screenshots/es/news.png" alt="Novedades" /><br /><sub><b>Novedades</b>: diapositivas con imágenes, una vez después de actualizar</sub> | <img src="screenshots/es/welcome.png" alt="Bienvenida" /><br /><sub><b>Primer inicio</b>: ventana o terminal, Claro u Oscuro</sub> |
| <img src="screenshots/es/profiles.png" alt="Perfiles y programación" /><br /><sub><b>Perfiles y programación</b>: guarda un PC, aplícalo en otro, mantenimiento programado</sub> | <img src="screenshots/es/group-optimize.png" alt="Grupo Optimizar" /><br /><sub><b>Grupos</b>: cada botón del menú abre sus herramientas como tarjetas</sub> |
| <img src="screenshots/es/tweaks.png" alt="Tweaks" /><br /><sub><b>Tweaks</b>: estado en vivo, aplicar y deshacer de verdad, presets</sub> | <img src="screenshots/es/tweaks-advanced.png" alt="Tweaks avanzados" /><br /><sub><b>Tweaks avanzados</b>: con una advertencia antes de aplicarlos</sub> |
| <img src="screenshots/es/preferences.png" alt="Preferencias" /><br /><sub><b>Preferencias</b>: 18 interruptores ON / OFF</sub> | <img src="screenshots/es/services.png" alt="Servicios" /><br /><sub><b>Servicios</b>: actual, recomendado y el de Windows</sub> |
| <img src="screenshots/es/repair.png" alt="Reparación" /><br /><sub><b>Reparación y mantenimiento</b>: SFC, DISM, limpieza, reinicios</sub> | <img src="screenshots/es/updates.png" alt="Windows Update" /><br /><sub><b>Windows Update</b>: política recomendada, valores de Windows, pausar, reanudar</sub> |
| <img src="screenshots/es/about.png" alt="Acerca de" /><br /><sub><b>Acerca de WinNow</b>: el núcleo, cada versión y lo que viene</sub> | |

<details>
<summary><b>⌨️ Edición terminal</b></summary>
<br />

| | |
|:---:|:---:|
| <img src="screenshots/terminal/main-menu-es.png" alt="Menú principal" /><br /><sub>Menú principal, agrupado como la barra lateral de la ventana</sub> | <img src="screenshots/terminal/tweaks-es.png" alt="Tweaks en la terminal" /><br /><sub>Tweaks con estado en vivo y selección múltiple</sub> |
| <img src="screenshots/terminal/mode-en.png" alt="Elegir modo" /><br /><sub>En cada inicio: terminal o ventana (en inglés)</sub> | <img src="screenshots/terminal/exit-en.png" alt="Pregunta al salir" /><br /><sub>Al salir: acceso directo, o quitar los archivos de WinNow (en inglés)</sub> |

</details>

<sub>Las capturas se toman en modo simulación. Se omiten las páginas que mostrarían tus programas, tu archivo hosts o tu hardware.</sub>

## Funciones

<details open>
<summary><b>Optimizar</b></summary>

- **Tweaks**: 51 tweaks en 6 categorías con estado en vivo (`APLICADO`, `PARCIAL`, `-`), aplicar y deshacer de verdad, presets **Mínimo / Estándar / Completo**, y un escaneo de "Deshacer tweaks aplicados".
- **Niveles**: **Recomendado** (18): telemetría apagada, historial de actividad, anuncios del menú Inicio, resultados de la Tienda en la búsqueda, Finalizar tarea en la barra, limpieza de Edge y Brave, archivos temporales y liberador de espacio. **Avanzado** (33): recortar servicios, quitar bloatware / Xbox / OneDrive / Edge, apagar Copilot y la IA de Windows, bloqueos en hosts, IPv6 / Teredo, planes de energía, menú contextual clásico.
- **Preferencias**: 18 interruptores ON / OFF: modo oscuro, extensiones de archivo, archivos ocultos, barra de tareas, búsqueda de Bing, aceleración del mouse, programación de GPU, NumLock…
- **Servicios**: 18 servicios comunes, actual frente a recomendado y al de Windows.
- **Programas de inicio**: activa o desactiva con las mismas marcas del Administrador de tareas (no se borra nada); los activos primero.
</details>

<details>
<summary><b>Apps</b></summary>

- **Gestor de apps**: un catálogo de 376 apps más **todo winget**: escribe un nombre, como Steam, y WinNow lo busca en todo winget. Instalar, desinstalar, etiquetas de instaladas, Chocolatey como respaldo.
- **Desinstalar programas**: todos los programas de escritorio (la misma lista de Configuración > Aplicaciones) y las apps de la Microsoft Store. Los MSI y los desinstaladores silenciosos corren sin ventanas; el resto abre su propio asistente y WinNow comprueba el resultado.
</details>

<details>
<summary><b>Mantenimiento, red y sistema</b></summary>

- **Reparación y mantenimiento**: SFC, DISM, chkdsk, limpieza de temporales y de disco, vaciar DNS, reiniciar la red, Windows Update y la Tienda.
- **Windows Update**: política recomendada (funciones diferidas 120 días, seguridad 7 días, sin drivers), valores de Windows, pausar 1–35 días, reanudar.
- **Backups y restauración**: restaura el backup de cualquier cambio; crea, lista, vuelve a o borra puntos de restauración.
- **DNS**: Cloudflare (estándar, seguridad, familia), Google, Quad9, OpenDNS, AdGuard (estándar, familia) o volver a DHCP.
- **Archivo hosts**: bloqueos de telemetría y Adobe marcados, que se quitan exactamente.
- **Información del sistema y registros**: resumen del hardware, uso de disco, visor de registros con filtro de errores.
</details>

<details>
<summary><b>Ventana y terminal</b></summary>

- **Inicia en la ventana**: después de una animación corta (el monograma Glassware aparece sobre una placa de vidrio con un sonido suave) WinNow abre la interfaz gráfica. **Modo terminal** en el menú cambia a la consola; la última diapositiva de Novedades elige en cuál inicia WinNow.
- **Primer inicio**: una bienvenida pregunta el idioma, ventana o terminal, y Claro u Oscuro, una sola vez.
- **Novedades**: después de actualizar, una tarjeta con diapositivas que se deslizan de lado muestra lo que cambió, con imágenes; en la del diseño puedes probar un tema ahí mismo.
- **Menú**: barra lateral acoplada con accesos a Inicio, Ajustes, Aplicaciones y Reparación. El botón de menú la contrae.
- **Glassware** ofrece los temas **Claro**, **Oscuro** y **Navidad**, con un monograma y un arranque adaptados a cada variante.
- **La terminal**: menús con flechas, `Espacio` para marcar, `/` para buscar, `U` para deshacer, `Esc` para volver.
- **Acceso directo**: se pregunta al salir. **Sí** deja WinNow con un acceso directo; **No** quita los archivos de WinNow como una desinstalación (registros y backups se quedan).
- **Actualizaciones**: cada inicio consulta la última versión en GitHub y muestra su changelog: actualizar ahora, seguir con esta versión u omitirla.
</details>

<details>
<summary><b>Perfiles y mantenimiento programado</b></summary>

- **Perfiles**: guarda este PC (tweaks y preferencias aplicados, apps del catálogo instaladas) como un perfil, expórtalo a un `.json`, impórtalo en otro PC y aplícalo en un paso, con el backup y el punto de restauración de siempre.
- **Mantenimiento programado**: una tarea programada de Windows, cada semana o cada cuatro semanas, limpia archivos temporales y actualiza todas las apps con winget. Corre desde una copia permanente, nunca desde la descarga en `%TEMP%`.
- `-Maintain Temp,Upgrade` hace el mismo mantenimiento sin preguntas.
</details>

## Ejecútalo

Abre **PowerShell** o Windows Terminal y ejecuta:

```powershell
irm eperez98.github.io/WinNow | iex
```

1. El lanzador descarga la última versión y su firma, verifica el ZIP y lo extrae en una carpeta única bajo `%TEMP%`. Solicita permisos de administrador cuando corresponde.
2. La primera vez, elige **EN** o **ES**, la ventana o la terminal, y un tema de Glassware. Después WinNow abre directo en lo que elegiste.
3. Para mirar primero, activa el **modo simulación** (`M` en la terminal, la casilla en la ventana).

**Instalador de Windows (x64).** Ejecuta [WinNow-1.7.6.4-x64-setup.exe](https://github.com/eperez98/WinNow/releases/download/v1.7.6.4/WinNow-1.7.6.4-x64-setup.exe) de esta versión. El instalador crea el acceso directo. La app busca nuevos instaladores firmados en GitHub.

**ZIP de PowerShell:** descarga `Winnow.zip` desde [Releases](https://github.com/eperez98/WinNow/releases/latest), extráelo y ejecuta `Launch.bat` como administrador.

**Requisitos:** Windows 10 (19041+) u 11, Windows PowerShell 5.1 o PowerShell 7, permisos de administrador para cambios reales. winget para el Gestor de apps. Internet solo para actualizaciones e instalar apps.

<details>
<summary><b>Línea de comandos</b></summary>

```powershell
.\Winnow.ps1 -DryRun                                  # simulación: no cambia nada
.\Winnow.ps1 -Lang es -GUI                            # en español, directo a la ventana
.\Winnow.ps1 -Terminal                                # directo a los menús de la terminal
.\Winnow.ps1 -List                                    # claves de tweaks y presets
.\Winnow.ps1 -Status                                  # estado detectado de cada tweak
.\Winnow.ps1 -Preset Standard -Yes                    # preset sin preguntas
.\Winnow.ps1 -Apply Telemetry,ClassicContextMenu -DryRun
.\Winnow.ps1 -Undo ClassicContextMenu
.\Winnow.ps1 -Install firefox,7zip,vscode -Yes
.\Winnow.ps1 -Maintain Temp,Upgrade                  # mantenimiento como la tarea programada, sin preguntas
.\Winnow.ps1 -NoUpdateCheck -NoRestorePoint
```

El código de salida es `1` si algún paso falló.
</details>

## Seguridad

WinNow corre como administrador, así que no confía en lo que vuelve a leer hasta saber quién lo escribió.

| Área | Qué hace WinNow |
|---|---|
| **Descargas** | El lanzador y el actualizador requieren una firma RSA-SHA256 válida antes de extraer el ZIP. Para publicar, firma el ZIP final con la clave de publicación existente de WinNow y sube ambos archivos, Winnow.zip y Winnow.zip.sig. |
| **Cambios** | Modo simulación, un backup JSON antes de cada cambio, punto de restauración opcional, y deshacer que solo toca lo que WinNow aplicó. Lo de riesgo alto se marca antes de confirmar. |
| **Carpeta de datos** | `%ProgramData%\Winnow` (registros y backups) pertenece a Administradores; los Usuarios solo pueden leer. Si otra cuenta la creó primero, se recupera, y se quitan los enlaces plantados. |
| **Backups** | Solo se restauran si los escribió un administrador, SYSTEM o tú. |
| **Actualizaciones** | Solo desde las releases de este repositorio, por HTTPS. Cada archivo recibe un SHA256 al descargarse, se vuelve a comprobar justo antes del cambio, y el cambio es todo o nada. |
| **Quitar WinNow** | Responder **No** al salir borra solo las copias de WinNow, nunca una carpeta que extrajiste tú. |

## Por dentro

| Capa | Tecnología |
|---|---|
| Motor | PowerShell 5.1 / 7, sin módulos extra; registro, servicios, appx y winget |
| Catálogo | JSON declarativo: `config/tweaks.json`, `apps.json`, `services.json`, `presets.json`, `dns.json` |
| Ventana | WPF (incluido en Windows), XAML leído al iniciar, un trabajador en segundo plano para que no se congele |
| Terminal | Menús propios con flechas, listas con búsqueda, confirmaciones |
| Idiomas | `config/i18n.json` y `config/catalog.es.json`, inglés y español |
| Actualizaciones | Releases de GitHub, descarga preparada con comprobación SHA256 |

La estructura del proyecto y cómo agregar un tweak están en el [README en inglés](README.md#under-the-hood).

## Apoya el desarrollo

Si WinNow te sirve, puedes apoyarlo con una donación por [PayPal](https://www.paypal.com/donate/?business=erapc%40outlook.com&currency_code=USD). También está en la app: Acerca de > Apoyar el desarrollo.

## Más del autor

**[Monto](https://github.com/eperez98/monto)** — finanzas personales y familiares para Panamá: ingresos, quincenas, gastos, presupuestos,
ahorros y deudas, en balboas y dólares, para ti o para todo tu hogar. App de escritorio para Windows (Tauri + React)
que funciona sin conexión, en español e inglés. Sin nube ni cuenta: tus datos se quedan en tu computadora.

## Licencia

**GPL-3.0** © ErickP ([eperez98](https://github.com/eperez98)).

<div align="center"><br /><sub>WinNow · Proudly made in Panama PTY507 🇵🇦</sub></div>
