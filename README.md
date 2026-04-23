# Agenda Medica

## Descripcion General
Aplicacion movil desarrollada en Flutter para registrar y consultar citas medicas de manera eficiente y centralizada. Cuenta con un diseno limpio y minimalista enfocado en la usabilidad.

## Como Funciona la Aplicacion
La aplicacion esta dividida en las siguientes funcionalidades principales:
1. Panel Principal (Dashboard): Ofrece acceso rapido a las secciones criticas del sistema mediante botones de facil alcance (Pacientes, Ver Citas, Calendario).
2. Modulo de Pacientes: Permite el alta y resguardo de la informacion del paciente. Todos los datos se guardan de forma local en el dispositivo garantizando disponibilidad inmediata.
3. Modulo de Citas y Calendario: Facilita la programacion de citas vinculandolas a pacientes registrados previamente, previniendo choques de horarios y mostrando la agenda estructurada por dia.
4. Base de Datos Local: Utiliza SQLite empotrado para la persistencia transaccional sin requerir conexion a internet, soportando carga inicial de datos simulada y operaciones seguras.

## Instrucciones de Instalacion

### Pre-requisitos
- Tener instalado el SDK de Flutter (Version compatible con Null Safety).
- Tener configurado un dispositivo Android/iOS (emulador o telefono fisico conectado con depuracion USB).

### Pasos
1. Clonar este repositorio en su maquina local.
2. Abrir la terminal o linea de comandos en la carpeta raiz del proyecto y ejecutar el comando para descargar las dependencias:
   flutter pub get
3. Conectar un dispositivo o iniciar un emulador.
4. Para ejecutar la aplicacion en modo desarrollador (Hot Reload activo), corra:
   flutter run
5. Para compilar e instalar un archivo final ejecutable (APK de diagnostico) para Android, utilice:
   flutter build apk

## Tecnologias y Herramientas Utilizadas
- Framework: Flutter
- Lenguaje: Dart (con Null Safety)
- Arquitectura: Capas (Desacoplamiento de Vista, Modelo y Servicios)
- Manejador de Estado: Provider (ChangeNotifier)
- Base de Datos: SQLite (sqflite)
