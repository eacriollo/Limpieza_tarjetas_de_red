# ServiLink - Limpieza y Preparación de Red

Herramienta interna para técnicos de **ServiLink**, diseñada para dejar una computadora lista para pruebas de instalación, reparación y diagnóstico de red.

Este paquete permite ejecutar una limpieza de red de forma simple.

## Archivos incluidos

- `servilink_ejecutar_limpieza_red.bat`
- `servilink_limpieza_red_v3.ps1`

## ¿Qué hace la herramienta?

La herramienta automatiza tareas comunes antes de iniciar pruebas con un ONT, router o red nueva:

- elimina perfiles WiFi guardados
- limpia perfiles de red numerados de Windows
- limpia caché DNS
- limpia tabla ARP
- reinicia Winsock
- reinicia configuración IP
- reinicia adaptadores físicos
- opcionalmente ejecuta limpieza profunda con `netcfg -d`
- genera un reporte técnico de ejecución

## Requisitos

- Windows 10 u 11
- permisos de administrador
- PowerShell habilitado
- ambos archivos deben estar en la misma carpeta

## Descarga

Clona este repositorio o descarga los archivos.

### Opción 1: clonar repositorio

```bash
git clone https://github.com/TU-USUARIO/TU-REPOSITORIO.git
```

Luego entra a la carpeta:

```bash
cd TU-REPOSITORIO
```

### Opción 2: descargar ZIP

1. Ingresa al repositorio en GitHub
2. Haz clic en **Code**
3. Selecciona **Download ZIP**
4. Extrae el contenido en una carpeta local

## Estructura recomendada

```text
TU-REPOSITORIO/
│
├── servilink_ejecutar_limpieza_red.bat
├── servilink_limpieza_red_v3.ps1
└── README.md
```

## Ejecución

### Método recomendado

1. Ubica ambos archivos en la misma carpeta
2. Haz clic derecho sobre `servilink_ejecutar_limpieza_red.bat`
3. Selecciona **Ejecutar como administrador**
4. Acepta el permiso de Windows
5. Elige una opción del menú

## Opciones disponibles

### 1. Limpieza básica

Ejecuta:

- limpieza de perfiles WiFi
- limpieza de perfiles de red de Windows
- limpieza DNS, ARP y NetBIOS
- reset de Winsock
- reset IP
- reinicio de adaptadores físicos

Recomendada para:

- pruebas normales
- cambio entre diferentes ONT
- instalaciones nuevas
- reparaciones simples

### 2. Limpieza profunda

Además de todo lo anterior, ejecuta:

- `netcfg -d`

Esto reinstala adaptadores de red y limpia configuraciones más agresivamente.

Recomendada para:

- errores persistentes
- equipos con muchas redes guardadas
- conflictos de red difíciles
- pruebas cuando Windows sigue detectando perfiles antiguos

**Importante:** esta opción puede eliminar adaptadores virtuales, VPN o configuraciones adicionales.

## Reportes

El script genera un reporte `.txt` con fecha y hora, útil como evidencia técnica o respaldo interno.

Ruta por defecto:

```text
C:\Users\USUARIO\Desktop\ServiLink_Reportes
```

## Recomendaciones de uso técnico

Se recomienda usar esta herramienta en los siguientes casos:

- antes de conectar una PC a un ONT nuevo
- cuando Windows empieza a mostrar perfiles como `Red 15`, `Red 48`, `Red 198`, etc.
- antes de pruebas de velocidad
- antes de pruebas de navegación
- antes de diagnóstico de fallas de instalación
- cuando se sospecha conflicto por caché, perfiles o configuraciones previas

## Flujo sugerido para técnicos

1. Ejecutar limpieza básica
2. Reiniciar el equipo si es necesario
3. Conectar al ONT o router
4. Validar enlace con:
   - `Get-NetAdapter | select Name, Status, LinkSpeed`
   - `ipconfig /all`
   - `ping 192.168.100.1 -n 20`
5. Realizar pruebas de instalación o reparación

## Solución de problemas

### El BAT se abre y se cierra

Ejecuta el archivo como administrador y verifica que el `.ps1` esté en la misma carpeta.

### Aparece error de permisos

Asegúrate de aceptar la elevación de administrador al iniciar el `.bat`.

### No encuentra el archivo `.ps1`

Verifica que ambos archivos estén juntos:

- `servilink_ejecutar_limpieza_red.bat`
- `servilink_limpieza_red_v3.ps1`


## Advertencias

- esta herramienta modifica configuración de red del equipo
- se recomienda usarla solo en equipos de pruebas o soporte técnico
- la opción profunda puede quitar configuraciones de VPN o adaptadores virtuales
- en algunos casos será necesario reiniciar el equipo para completar la limpieza

## Uso interno

Esta herramienta fue pensada para apoyar procesos técnicos de:

- instalaciones
- soporte en campo
- pruebas con ONT
- diagnóstico de problemas de conectividad
- limpieza rápida antes de cambiar entre clientes o equipos

## Licencia

Uso interno de ServiLink.
