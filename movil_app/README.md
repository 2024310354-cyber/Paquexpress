# Sistema de Logística y Trazabilidad - Paquexpress

Bienvenido al repositorio oficial del sistema integral de logística desarrollado para **Paquexpress S.A. de C.V.** Este proyecto implementa una solución móvil y web para la gestión, asignación y rastreo en tiempo real de entregas de paquetería.

## Descripción del Proyecto

El objetivo principal de este sistema es modernizar el proceso de entrega de última milla. Permite a los administradores asignar paquetes visualmente y monitorear a sus agentes en un mapa en vivo, mientras que los repartidores cuentan con una app móvil que les facilita la navegación y la captura de evidencia (foto y GPS) al momento de la entrega.

### Características Clave

* **Roles de Usuario:** Sistema de login seguro con perfiles diferenciados para **Administrador** y **Agente**.
* **Panel de Administrador:**
    * Asignación visual de paquetes seleccionando el destino directamente en un mapa interactivo.
    * **Monitoreo en Tiempo Real:** Visualización simultánea de la ubicación del agente y el destino del paquete.
    * Historial detallado con evidencia fotográfica y coordenadas de entrega.
* **App Móvil para Agentes:**
    * Listado inteligente de entregas pendientes y completadas.
    * **Ruta Dinámica:** Trazado de ruta (línea azul) desde la ubicación actual hasta el destino usando OpenStreetMap.
    * **Validación de Entrega:** Bloqueo de cierre de orden hasta obtener una foto y una ubicación GPS válida.
    * **Rastreo en Segundo Plano:** Envío automático de la ubicación cada 30 segundos.

## Stack Tecnológico

* **Frontend Móvil:** [Flutter](https://flutter.dev/) (Dart)
    * `flutter_map`: Mapas interactivos OpenSource.
    * `geolocator`: Acceso a sensores GPS.
    * `image_picker`: Captura de evidencia.
* **Backend API:** [Python](https://www.python.org/) + [FastAPI](https://fastapi.tiangolo.com/)
* **Base de Datos:** MySQL
* **ORM:** SQLAlchemy

## Guía de Instalación

Sigue estos pasos para desplegar el proyecto en tu entorno local:

### 1. Configuración de Base de Datos
1.  Asegúrate de tener **XAMPP** (o cualquier servidor MySQL) en ejecución.
2.  Importa el script `sql/db.sql` incluido en la carpeta `sql`.
    * Esto creará la base de datos `paquexpress_db` y las tablas necesarias.

### 2. Despliegue del Backend (API)
1.  Navega a la carpeta `api`.
2.  Instala las dependencias necesarias:
    ```bash
    pip install fastapi uvicorn sqlalchemy pymysql python-multipart requests
    ```
3.  Inicia el servidor (asegurando el acceso en red):
    ```bash
    uvicorn api:app --reload --host 0.0.0.0
    ```

### 3. Ejecución de la App Móvil
1.  Abre el proyecto `movil_app` en tu editor favorito.
2.  Edita el archivo `lib/main.dart` y actualiza la variable `baseUrl` con la IP de tu computadora:
    ```dart
    const String baseUrl = "http://TU_IP_LOCAL:8000";
    ```
3.  Instala las librerías de Flutter:
    ```bash
    flutter pub get
    ```
4.  Ejecuta la app en un dispositivo físico o emulador:
    ```bash
    flutter run
    ```

## Credenciales de Acceso (Demo)

| Rol | Usuario | Contraseña |
| :--- | :--- | :--- |
| **Administrador** | `admin` | `123` |
| **Agente** | `brayan` | `123` |

---
**Proyecto académico desarrollado para la asignatura de Desarrollo de Aplicaciones Móviles - Unidad 3.**