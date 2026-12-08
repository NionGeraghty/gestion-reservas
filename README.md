# Gestión de reservas

Aplicación para gestionar reservas de alojamiento: una API REST en PHP nativo, vistas renderizadas en servidor con Twig e interfaz en JavaScript vanilla.

**Demo:** [https://ross.alwaysdata.net/reservas](https://ross.alwaysdata.net/reservas)

## Funcionalidades

- Listado de reservas con filtros combinables por estado, rango de fechas y nombre del huésped, sin recargar la página.
- Detalle de cada reserva con su historial de eventos.
- Creación de reservas con validación en servidor y errores mostrados junto a cada campo.
- Confirmación y cancelación de reservas, con reglas de transición entre estados.
- API JSON con códigos de estado coherentes (200, 201, 400, 404, 409, 500).

## Tecnologías

- PHP 8.1+ sin framework (PDO, enums, tipos estrictos)
- MySQL 8.0.16+ o MariaDB 10.2+ (necesario para que se apliquen las restricciones `CHECK`). La demo usa MariaDB 11.8
- Twig 3 para las vistas
- JavaScript vanilla, sin librerías
- CSS propio, sin frameworks
- PHPUnit para los tests
- Composer para dependencias y autoload PSR-4

## Instalación

```bash
git clone https://github.com/NionGeraghty/gestion-reservas.git
cd gestion-reservas
composer install
```

Crear la base de datos y un usuario con permisos mínimos:

```sql
CREATE DATABASE gestion_reservas CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'reservas_app'@'localhost' IDENTIFIED BY 'una-contraseña-segura';
GRANT SELECT, INSERT, UPDATE ON gestion_reservas.* TO 'reservas_app'@'localhost';
```

Importar el esquema y los datos de ejemplo (las fechas son relativas al día de la importación, así que siempre hay estancias pasadas, actuales y futuras):

```bash
mysql -u root -p gestion_reservas < database/schema.sql
```

Configurar las credenciales:

```bash
cp .env.example .env
# editar .env con los datos de conexión
```

Arrancar el servidor de desarrollo:

```bash
php -S localhost:8000 -t public
```

La aplicación queda disponible en `http://localhost:8000/reservas`.

> En producción, la raíz del servidor web debe apuntar a la carpeta `public/`. Así, `.env`, `src/`, `vendor/` y el resto del proyecto nunca son accesibles desde el navegador. Con Apache, `public/.htaccess` envía a `index.php` toda petición que no corresponda a un fichero real. En producción conviene instalar sin dependencias de desarrollo: `composer install --no-dev --optimize-autoloader`.

## Tests

```bash
vendor/bin/phpunit tests
```

Los tests cubren las reglas de transición de estados y la validación de datos, que es donde vive la lógica de negocio. No necesitan base de datos y las fechas se generan relativas al día de ejecución, para que los resultados no dependan de cuándo se ejecutan.

## API

| Método | Ruta | Descripción | Éxito |
|---|---|---|---|
| `GET` | `/api/reservas` | Listado. Filtros opcionales: `estado`, `desde` + `hasta`, `nombre_huesped` | 200 |
| `GET` | `/api/reservas/{id}` | Detalle con su historial (`eventos`) | 200 |
| `POST` | `/api/reservas` | Crea una reserva (cuerpo JSON) | 201 |
| `PATCH` | `/api/reservas/{id}/estado` | Cambia el estado. Cuerpo: `{"estado": "confirmada"}` | 200 |

Ejemplo de creación:

```bash
curl -X POST http://localhost:8000/api/reservas \
  -H "Content-Type: application/json" \
  -d '{"nombre_huesped":"Ana López","email_huesped":"ana@example.com","nombre_alojamiento":"Casa Rural El Robledal","fecha_entrada":"2027-03-10","fecha_salida":"2027-03-12","importe":"180.00"}'
```

Todas las respuestas de error tienen la misma forma:

```json
{ "error": "Los datos no son válidos", "campos": { "email_huesped": "El correo electrónico no es válido" } }
```

`campos` solo aparece en los errores de validación (400), con un mensaje por campo.

## Estructura

```
public/            Punto de entrada (index.php), CSS y JS. Única carpeta accesible desde la web
src/
  BaseDatos.php    Conexión PDO
  Http/            Router y controladores (API y vistas)
  Servicio/        Lógica de negocio y transacciones
  Repositorio/     Acceso a datos: todo el SQL está aquí
  Validacion/      Validación de los datos de entrada
  Modelo/          Enum EstadoReserva y sus reglas de transición
  Excepcion/       Excepciones de dominio (404, 400, 409)
templates/         Plantillas Twig
database/          Esquema y datos de ejemplo
tests/             Tests de PHPUnit
```

## Decisiones de diseño

### Base de datos

He elegido MySQL/MariaDB porque los datos son claramente relacionales: cada evento pertenece a una reserva, y esa relación se puede garantizar con una clave foránea. Además, el proyecto necesita transacciones (reserva + evento a la vez) y restricciones en la propia base de datos (`ENUM`, `CHECK`, `NOT NULL`), que son puntos fuertes de una base de datos relacional. Una base de datos documental como MongoDB encajaría peor: el historial y las reglas de integridad tendrían que mantenerse a mano en el código.

### Arquitectura

- **Capas con una responsabilidad clara.** Los controladores traducen HTTP a llamadas al servicio; el servicio aplica las reglas de negocio; los repositorios contienen todo el SQL. Ningún controlador escribe SQL y ningún repositorio decide qué está permitido.
- **Un único servicio para dos presentaciones.** La API (JSON) y las páginas (HTML) usan el mismo `ReservaServicio`, así que las reglas son idénticas en ambos casos.
- **Inyección de dependencias.** Cada clase recibe lo que necesita por el constructor. Todos los objetos se crean en un único lugar (`public/index.php`), lo que facilita sustituirlos en los tests.
- **Front controller y router propio.** Todas las peticiones pasan por `public/index.php`. El router es pequeño (rutas con método y expresión regular) para no depender de un framework.

### Integridad de los datos

- **Transacciones.** Crear una reserva o cambiar su estado implica escribir en dos tablas (la reserva y su evento). Ambas escrituras van en una transacción: o se guardan las dos o ninguna, así que nunca hay reservas sin historial.
- **Reglas de transición en el enum.** `EstadoReserva::puedeCambiar()` define qué cambios están permitidos: pendiente → confirmada o cancelada, confirmada → cancelada. Cancelada es un estado final. Un cambio no permitido devuelve 409.
- **Defensa en profundidad.** Las reglas se comprueban en varias capas: el validador de PHP devuelve errores claros (400), y la base de datos lo impone igualmente con `ENUM`, `NOT NULL`, `CHECK` (salida posterior a la entrada, importe no negativo) y una clave foránea entre eventos y reservas.
- **Importes con `DECIMAL(10,2)`**, nunca `FLOAT`, para no perder precisión.

### Seguridad

- **Consultas preparadas reales** en todas las consultas (`PDO::ATTR_EMULATE_PREPARES => false`): los datos del usuario viajan separados del SQL. El filtro dinámico del listado solo añade marcadores, nunca valores.
- **Usuario de MySQL con privilegios mínimos:** la aplicación solo tiene `SELECT`, `INSERT` y `UPDATE`.
- **Credenciales fuera del código**, en `.env` (ignorado por Git). `.env.example` sirve de plantilla.
- **Escapado de la salida:** Twig escapa automáticamente y no se usa `|raw` en ninguna plantilla; en JavaScript los datos se insertan siempre con `textContent`, nunca con `innerHTML`.
- **El cliente no decide lo que corresponde al servidor:** una reserva nueva siempre empieza como `pendiente`, aunque la petición incluya otro estado.
- **Errores internos sin detalles:** las excepciones inesperadas se registran en el log y el cliente solo recibe un mensaje genérico.

### Validación

- **En servidor, campo por campo**, devolviendo todos los errores a la vez para mostrarlos junto a cada campo del formulario.
- **Tipos comprobados antes de usarlos:** un array donde se esperaba texto devuelve un 400, no un error interno.
- **Fechas estrictas:** formato `YYYY-MM-DD` y fecha real del calendario (`2026-02-30` se rechaza). La entrada no puede estar en el pasado y la salida debe ser posterior a la entrada.
- **Longitudes medidas en caracteres** (`mb_strlen`), coherentes con los `VARCHAR` del esquema.
- **Importe:** número no negativo con un máximo de dos decimales. En esta aplicación lo introduce el personal; en un sistema real se calcularía en el servidor a partir de las tarifas.

### Filtro por fechas

El filtro por fechas devuelve las reservas **que se solapan** con el rango indicado, es decir, los huéspedes que están alojados en algún momento de ese periodo, no solo los que llegan dentro de él:

```sql
fecha_entrada <= :hasta AND fecha_salida >= :desde
```

### Errores

Un único manejador en `public/index.php` convierte cada excepción en la respuesta adecuada: JSON para las rutas `/api` y una página HTML para el resto, con el mismo código de estado.

### Frontend

- **Mejora progresiva:** el formulario de filtros funciona sin JavaScript (recarga la página con los filtros en la URL). Con JavaScript, consulta la API y actualiza la tabla sin recargar, y actualiza la URL para que se pueda recargar o compartir.
- **Validación en cliente y en servidor:** el formulario de creación comprueba los errores evidentes antes de enviar (campos obligatorios, formato del email y del importe, orden de las fechas) y los muestra en los mismos sitios que los errores del servidor. Es solo una ayuda para el usuario: el servidor vuelve a validarlo todo, porque la API puede llamarse sin pasar por el formulario.
- **Avisos de estado:** "Cargando…" mientras se filtra, botones desactivados durante cada petición para evitar envíos dobles, y un mensaje de éxito tras crear o cambiar de estado una reserva.
- **Formato para el usuario:** las fechas (`08/12/2026`) y los importes (`1.250,00 €`) se formatean en las plantillas con los filtros `date` y `number_format` de Twig, y con el mismo formato en las filas que pinta JavaScript. La API devuelve los valores sin formato (`2026-12-08`, `"1250.00"`), para que cualquier cliente pueda usarlos.
- **Una sola definición del HTML de cada fila:** las filas que pinta JavaScript se clonan de un `<template>` en la propia plantilla de Twig.
- **Accesibilidad básica:** etiquetas en todos los campos, `role="alert"` en los mensajes de error, foco visible y `<dialog>` nativo para el formulario de creación.

## Escalabilidad: 1000 reservas por hora

1000 reservas por hora son unas 0,3 escrituras por segundo, una carga que el diseño actual soporta sin cambios: cada creación es una transacción corta de dos `INSERT`, y los filtros principales usan índices (`estado` y el par `fecha_entrada`, `fecha_salida`). Lo que cambiaría para que siga funcionando a medida que crecen los datos y el tráfico:

- **Paginación del listado.** Con el tiempo la tabla acumulará cientos de miles de filas; el listado debe devolver páginas (`LIMIT` con paginación por cursor, por ejemplo por `id` o `fecha_entrada`) en lugar de todas las reservas.
- **Cambios de estado concurrentes.** Si dos peticiones intentan cambiar la misma reserva a la vez, ambas podrían leer el estado anterior. Lo evitaría bloqueando la fila dentro de la transacción (`SELECT ... FOR UPDATE`) o con un `UPDATE ... WHERE id = ? AND estado = ?` que solo tenga éxito si el estado no ha cambiado.
- **Búsqueda por nombre.** `LIKE '%texto%'` recorre toda la tabla; lo sustituiría por un índice `FULLTEXT` o un motor de búsqueda si el volumen lo justifica.
- **Índices revisados con datos reales**, usando `EXPLAIN` sobre las consultas más frecuentes (por ejemplo, un índice compuesto `estado` + `fecha_entrada` si es la combinación de filtros más usada).
- **Servidor de producción:** PHP-FPM con OPcache y conexiones persistentes a la base de datos.
- **Separar lecturas y escrituras:** réplicas de lectura para el listado y la consulta, y caché de corta duración para listados repetidos.
- **Protección de la API:** límite de peticiones por cliente, autenticación y registros/monitorización de errores y tiempos de respuesta.
- **Si el historial creciera mucho,** archivar los eventos antiguos o mover a una cola el trabajo que no tenga que hacerse en la misma petición (notificaciones, informes).

## Qué haría con más tiempo

- Autenticación y protección CSRF (ahora mismo la aplicación no tiene usuarios).
- Tests de integración de los repositorios contra una base de datos de pruebas, y tests del servicio con repositorios simulados.
- Paginación del listado (ahora hay un orden fijo y sin límite).
- Búsqueda por nombre más eficiente: `LIKE '%texto%'` no puede usar un índice normal; con muchos datos usaría un índice `FULLTEXT`.
- Una versión del formulario de creación que funcione sin JavaScript.
- Tablas de alojamientos y tarifas, para calcular el importe en el servidor.