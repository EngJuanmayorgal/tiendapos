# TiendaPOS — Sistema de Punto de Venta e Inventario

## Descripción
**TiendaPOS** es un sistema de punto de venta (POS) y gestión de inventario construido con **Spring Boot**, **JdbcTemplate** y **PostgreSQL**, acompañado de una interfaz web conectada mediante API REST. El sistema resuelve el control operativo de ventas diarias en comercios minoristas, la actualización automática de existencias, la gestión de clientes miembros fidelizados, la auditoría de anulaciones con reversión de stock y la generación de reportes analíticos mediante vistas y subconsultas SQL. Está dirigido a cajeros de punto de venta y administradores o supervisores de tienda.

## Integrantes
* **Juan Mayorga**
* **Brayan Castro**

## Requisitos Previos
* **Java:** JDK 17 o superior (probado con JDK 21)
* **Motor de Base de Datos:** PostgreSQL 14 o superior (y pgAdmin 4)
* **Framework Backend:** Spring Boot 3.x + Spring JDBC (`JdbcTemplate`)
* **Gestor de Dependencias:** Maven 3.8+ (o Maven Wrapper `./mvnw` incluido)
* **Control de Versiones:** Git
* **Navegador Web:** Chrome, Edge o Firefox

## Estructura del Repositorio
```text
tiendapos-api/
├── docs/
│   └── diagrama_er.png              # Diagrama Entidad-Relación del sistema
├── sql/
│   ├── 01_schema.sql                # Creación de las 8 tablas, PK, FK y restricciones
│   ├── 02_views.sql                 # Creación de las 3 vistas SQL comentadas
│   └── 03_datos_prueba.sql          # Datos iniciales para pruebas funcionales
├── src/
│   └── main/
│       ├── java/com/tiendapos/api/  # Controladores, repositorios (JdbcTemplate) y modelos
│       └── resources/
│           ├── application.properties
│           └── static/              # Interfaz web (index.html, style.css, app.js)
├── .gitignore
├── pom.xml
└── README.md
```

## Instalación y Ejecución
1. **Clonar el repositorio:**
   ```bash
   git clone <URL_DE_TU_REPOSITORIO>
   cd tiendapos-api
   ```

2. **Crear la base de datos y ejecutar los scripts SQL:**
   En pgAdmin o desde consola con `psql`, crea una base de datos vacía llamada `tiendapos` y ejecuta en orden los scripts de la carpeta `/sql/`:
   ```bash
   psql -U postgres -d tiendapos -f sql/01_schema.sql
   psql -U postgres -d tiendapos -f sql/02_views.sql
   psql -U postgres -d tiendapos -f sql/03_datos_prueba.sql
   ```

3. **Configurar la conexión a PostgreSQL:**
   Edita `src/main/resources/application.properties` con tus credenciales locales:
   ```properties
   server.port=8081
   spring.datasource.url=jdbc:postgresql://localhost:5432/tiendapos
   spring.datasource.username=postgres
   spring.datasource.password=tu_password
   ```

4. **Ejecutar la aplicación:**
   ```bash
   ./mvnw spring-boot:run
   ```

5. **Abrir la interfaz web:**
   Ingresa desde el navegador a `http://localhost:8081/index.html`.

## Diagrama Entidad-Relación (ER)
![Diagrama Entidad-Relación TiendaPOS](docs/diagrama_er.png)

> *(Asegúrate de exportar el diagrama desde pgAdmin ERD Tool o dbdiagram.io y guardarlo en `docs/diagrama_er.png`).*

### Resumen de Relaciones del Modelo (8 Tablas)
* `categoria (1) ──< (N) producto` (`producto.id_categoria` -> `categoria.id_categoria`)
* `empleado (1) ──< (N) venta` (`venta.id_empleado` y `venta.id_empleado_anulacion` -> `empleado.id_empleado`)
* `miembro (1) ──< (N) venta` (`venta.id_miembro` -> `miembro.id_miembro`)
* `promocion (1) ──< (N) venta` (`venta.id_promocion` -> `promocion.id_promocion`)
* `venta (1) ──< (N) detalle_venta >── (1) producto` (tabla intermedia que resuelve la relación N:M)
* `venta (1) ──< (N) pago` (`pago.id_venta` -> `venta.id_venta`)

## Endpoints de la API REST

### Autenticación y Operación de Ventas
| Método | URL | Descripción | Códigos HTTP |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/auth/login` | Valida usuario/nombre y contraseña del cajero en turno. | `200`, `401` |
| `GET` | `/api/ventas` | Lista todas las ventas registradas con fecha, total y estado. | `200` |
| `POST` | `/api/ventas` | Registra una venta con sus ítems y descuenta stock transaccionalmente. | `201`, `400` |
| `PUT` | `/api/ventas/{id}/anular` | Anula una venta completada exigiendo `motivoAnulacion` y devuelve stock. | `200`, `400`, `404` |

### Entidades con CRUD Completo (Requerimiento R2)
| Método | URL | Descripción | Códigos HTTP |
| :--- | :--- | :--- | :--- |
| `GET` / `GET /{id}` / `POST` / `PUT /{id}` / `DELETE /{id}` | `/api/categorias` | Gestión completa de categorías de productos. | `200`, `201`, `204`, `404` |
| `GET` / `GET /{id}` / `POST` / `PUT /{id}` / `DELETE /{id}` | `/api/productos` | Gestión completa del catálogo de productos, precios y existencias. | `200`, `201`, `204`, `404` |
| `GET` / `GET /{id}` / `POST` / `PUT /{id}` / `DELETE /{id}` | `/api/miembros` | Gestión completa de clientes miembros fidelizados. | `200`, `201`, `204`, `404` |
| `GET` / `GET /{id}` / `POST` / `PUT /{id}` / `DELETE /{id}` | `/api/empleados` | Gestión completa de empleados, cajeros y administradores. | `200`, `201`, `204`, `404` |
| `GET` / `GET /{id}` / `POST` / `PUT /{id}` / `DELETE /{id}` | `/api/promociones` | Gestión completa de promociones y descuentos vigentes. | `200`, `201`, `204`, `404` |

### Vistas (R4) y Subconsultas (R3)
| Método | URL | Descripción | Códigos HTTP |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/consultas/vistas/inventario-productos` | Consulta la vista SQL con productos, categoría, precio y stock disponible. | `200` |
| `GET` | `/api/consultas/vistas/resumen-ventas` | Consulta la vista SQL con el consolidado de ventas, cajero, ítems y estado. | `200` |
| `GET` | `/api/consultas/vistas/ranking-productos` | Consulta la vista SQL con el ranking de productos más vendidos. | `200` |
| `GET` | `/api/consultas/subconsultas/productos-sobre-promedio-categoria` | Subconsulta SQL: productos cuyo precio supera el promedio de su categoría. | `200` |
| `GET` | `/api/consultas/subconsultas/productos-sin-ventas` | Subconsulta SQL: productos registrados que aún no tienen ventas asociadas. | `200` |
| `GET` | `/api/consultas/subconsultas/miembros-sobre-promedio-compras` | Subconsulta SQL: miembros con gasto acumulado superior al promedio general. | `200` |

## Requerimientos Funcionales (R5)

| # | Funcionalidad | Endpoint | Tablas Consultadas / Modificadas | Descripción de la Regla de Negocio |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **Autenticación y control de turno de cajero** | `POST /api/auth/login` | **Consulta:** `empleado` | Verifica credenciales antes de habilitar la caja y vincula el `idEmpleado` del cajero en turno a toda venta o anulación. |
| **2** | **Registro transaccional de venta y descuento de stock** | `POST /api/ventas` | **Consulta:** `producto`, `promocion`<br>**Inserta:** `venta`, `detalle_venta`, `pago`<br>**Actualiza:** `producto` | Crea la cabecera y líneas de detalle, valida disponibilidad de inventario, aplica promociones vigentes si existen y descuenta stock de forma atómica (`@Transactional`). Si falta stock, realiza rollback sin dejar registros a medias. |
| **3** | **Anulación de venta con reversión de inventario** | `PUT /api/ventas/{id}/anular` | **Consulta:** `venta`, `detalle_venta`<br>**Actualiza:** `venta`, `producto` | Valida que la venta esté en estado `completada`, exige `motivoAnulacion` e `idEmpleadoAnulacion`, cambia el estado a `anulada` y reintegra las cantidades vendidas al stock de `producto`. |
| **4** | **Catálogo dinámico por categoría y fidelización de miembros** | `GET /api/categorias`<br>`GET /api/productos`<br>`GET /api/miembros` | **Consulta:** `categoria`, `producto`, `miembro` | Sincroniza en tiempo real las categorías, productos activos filtrables y el padrón de miembros fidelizados desde PostgreSQL en la interfaz web. |
| **5** | **Analítica operativa mediante Vistas y Subconsultas** | `GET /api/consultas/vistas/*`<br>`GET /api/consultas/subconsultas/*` | **Consulta:** `vista_inventario_productos`, `vista_resumen_ventas`, `vista_ranking_productos` y tablas base | Expone indicadores de inventario, resumen de ventas por cajero, ranking de rotación y análisis comparativos contra promedios sin alterar los datos transaccionales. |

## Vistas y Subconsultas SQL Documentadas

### Vistas (`VIEW`)
```sql
-- VISTA: vista_inventario_productos
-- Combina las tablas producto y categoria mediante INNER JOIN.
-- Muestra el catálogo con su categoría, precio de venta, stock disponible y estado.
-- Usada en el endpoint GET /api/consultas/vistas/inventario-productos.
CREATE OR REPLACE VIEW vista_inventario_productos AS
SELECT p.id_producto, p.nombre AS producto, c.nombre AS categoria,
       p.precio_venta, p.cantidad_disponible, p.estado
FROM producto p
JOIN categoria c ON p.id_categoria = c.id_categoria;

-- VISTA: vista_resumen_ventas
-- Combina las tablas venta, empleado y detalle_venta.
-- Consolida cada venta con el nombre del cajero, ítems distintos, unidades totales, total y motivo de anulación.
-- Usada en el endpoint GET /api/consultas/vistas/resumen-ventas.
CREATE OR REPLACE VIEW vista_resumen_ventas AS
SELECT v.id_venta, v.fecha_hora, v.estado, e.nombre AS empleado,
       COUNT(DISTINCT dv.id_producto) AS items_distintos,
       COALESCE(SUM(dv.cantidad), 0) AS unidades_totales,
       v.total, v.motivo_anulacion
FROM venta v
JOIN empleado e ON v.id_empleado = e.id_empleado
LEFT JOIN detalle_venta dv ON v.id_venta = dv.id_venta
GROUP BY v.id_venta, v.fecha_hora, v.estado, e.nombre, v.total, v.motivo_anulacion;

-- VISTA: vista_ranking_productos
-- Combina detalle_venta, producto y venta (filtrando ventas completadas).
-- Ordena los productos según el total de unidades vendidas y los ingresos generados.
-- Usada en el endpoint GET /api/consultas/vistas/ranking-productos.
CREATE OR REPLACE VIEW vista_ranking_productos AS
SELECT p.id_producto, p.nombre AS producto,
       SUM(dv.cantidad) AS total_unidades_vendidas,
       SUM(dv.subtotal) AS ingresos_generados
FROM detalle_venta dv
JOIN producto p ON dv.id_producto = p.id_producto
JOIN venta v ON dv.id_venta = v.id_venta
WHERE v.estado = 'completada'
GROUP BY p.id_producto, p.nombre
ORDER BY total_unidades_vendidas DESC;
```

### Subconsultas
```sql
-- SUBCONSULTA 1: Productos con precio superior al promedio de su categoría
-- Usa una subconsulta correlacionada en el WHERE para comparar cada precio contra el promedio de su misma categoría.
-- Usada en GET /api/consultas/subconsultas/productos-sobre-promedio-categoria.
SELECT p.id_producto, p.nombre, c.nombre AS categoria, p.precio_venta
FROM producto p
JOIN categoria c ON p.id_categoria = c.id_categoria
WHERE p.precio_venta > (
    SELECT AVG(p2.precio_venta)
    FROM producto p2
    WHERE p2.id_categoria = p.id_categoria
);

-- SUBCONSULTA 2: Productos sin ventas registradas
-- Usa una subconsulta con NOT IN sobre detalle_venta para detectar productos sin rotación.
-- Usada en GET /api/consultas/subconsultas/productos-sin-ventas.
SELECT p.id_producto, p.nombre, p.precio_venta, p.cantidad_disponible
FROM producto p
WHERE p.id_producto NOT IN (
    SELECT DISTINCT dv.id_producto
    FROM detalle_venta dv
);

-- SUBCONSULTA 3: Miembros con compras totales superiores al promedio general
-- Usa una subconsulta anidada en el HAVING para identificar los miembros con mayor gasto acumulado.
-- Usada en GET /api/consultas/subconsultas/miembros-sobre-promedio-compras.
SELECT m.id_miembro, m.documento, m.nombre, SUM(v.total) AS total_comprado
FROM miembro m
JOIN venta v ON m.id_miembro = v.id_miembro
WHERE v.estado = 'completada'
GROUP BY m.id_miembro, m.documento, m.nombre
HAVING SUM(v.total) > (
    SELECT AVG(total_por_miembro)
    FROM (
        SELECT SUM(total) AS total_por_miembro
        FROM venta
        WHERE id_miembro IS NOT NULL AND estado = 'completada'
        GROUP BY id_miembro
    ) sub
);
