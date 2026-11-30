# TiendaPOS — Sistema de ventas, inventario y promociones para una tienda de barrio

## Descripción
TiendaPOS es una API REST (Spring Boot + JdbcTemplate) conectada a PostgreSQL, con una interfaz web de caja que la consume. Permite al cajero registrar y anular ventas con descuento y reintegro automático de inventario, consultar existencias con alertas de stock bajo y ver reportes mediante vistas y subconsultas SQL. Lo usa el cajero de la tienda; el propietario consulta los reportes.

## Integrantes
- Brayan Felipe Castro Narvaez — 20232020147
- Juan David Mayorga Lopez — 20232020116

Universidad Distrital Francisco José de Caldas — Bases de Datos, Grupo 11. Docente: René Alejandro Lobo Quintero.

## Requisitos previos
- Java 21
- Maven 3.9+ (o el Maven integrado del IDE)
- PostgreSQL 14+ (probado en 16 y 18) y pgAdmin 4 o `psql`
- Spring Boot 4.0.0 (lo descarga Maven)
- Git y un navegador web moderno

## Estructura del repositorio
```text
├── docs/
│   ├── erd.png                              # Diagrama entidad-relación
│   └── TiendaPOS_Documentacion_Final.docx   # Documentación (Parte 1)
├── sql/
│   ├── 01_tablas.sql                        # 13 tablas, PK, FK, CHECK, UNIQUE, DEFAULT, índices
│   ├── 02_triggers.sql                      # Reglas de negocio con triggers
│   ├── 03_vistas.sql                        # 3 vistas comentadas
│   ├── 04_datos_prueba.sql                  # Datos de prueba
│   ├── 05_pruebas_integridad.sql            # Intentos de violar restricciones (deben fallar)
├── src/main/
│   ├── java/com/tiendapos/api/              # config, controller, model, repository, service
│   └── resources/
│       ├── application.properties
│       └── static/                          # Interfaz web: index.html, app.js, style.css
├── .gitignore
├── pom.xml
└── README.md
```

## Instalación
1. **Clonar el repositorio**
   ```bash
   git clone <URL_DEL_REPOSITORIO>
   cd <carpeta_del_repositorio>
   ```
2. **Crear la base de datos** (vacía) en pgAdmin o con `psql`:
   ```sql
   CREATE DATABASE "TiendaPos";
   ```
3. **Ejecutar los scripts de `/sql/` en orden** sobre `TiendaPos` (cada uno corre sin errores sobre una base vacía):
   ```bash
   psql -U postgres -d TiendaPos -f sql/01_tablas.sql
   psql -U postgres -d TiendaPos -f sql/02_triggers.sql
   psql -U postgres -d TiendaPos -f sql/03_vistas.sql
   psql -U postgres -d TiendaPos -f sql/04_datos_prueba.sql
   ```
   Opcional: `sql/05_pruebas_integridad.sql` (cada sentencia debe fallar a propósito).
4. **Configurar la conexión** en `src/main/resources/application.properties`:
   ```properties
   spring.application.name=api-tiendapos
   server.port=8081
   spring.datasource.url=jdbc:postgresql://localhost:5432/TiendaPos
   spring.datasource.username=postgres
   spring.datasource.password=postgres
   ```
   Cambia usuario y contraseña si los tuyos son distintos.
5. **Ejecutar la aplicación**
   ```bash
   mvn spring-boot:run
   ```
   Al iniciar se abre `http://localhost:8081/index.html` (si no, ábrela manualmente).
6. **Iniciar sesión** con `cajero1` y contraseña `1` (también `cajero2`/`2`, `cajero3`/`3`, `relevo1`/`4`, `relevo2`/`5`).

## Diagrama ER
![Diagrama ER de TiendaPOS](docs/erd.png)

La base de datos tiene **13 tablas**: `categoria`, `producto`, `empleado`, `entrada_mercancia`, `cambio_precio`, `venta`, `detalle_venta`, `pago`, `cierre_diario`, `promocion`, `producto_promocion`, `miembro` y `mensaje_promocion`.

| Relación | Cardinalidad | Llave foránea |
| --- | --- | --- |
| categoria – producto | 1:N | `producto.id_categoria` |
| producto – entrada_mercancia | 1:N | `entrada_mercancia.id_producto` |
| empleado – entrada_mercancia | 1:N | `entrada_mercancia.id_empleado` |
| producto – cambio_precio | 1:N | `cambio_precio.id_producto` |
| empleado – cambio_precio | 1:N | `cambio_precio.id_empleado` |
| empleado – venta (registra) | 1:N | `venta.id_empleado` |
| empleado – venta (anula) | 1:N opcional | `venta.id_empleado_anulacion` |
| venta – detalle_venta | 1:N | `detalle_venta.id_venta` |
| producto – detalle_venta | 1:N | `detalle_venta.id_producto` |
| venta – pago | 1:0..1 | `pago.id_venta` (UNIQUE) |
| empleado – cierre_diario | 1:N | `cierre_diario.id_empleado` |
| promocion – producto_promocion | 1:N | `producto_promocion.id_promocion` |
| producto – producto_promocion | 1:N | `producto_promocion.id_producto` |
| promocion – mensaje_promocion | 1:N | `mensaje_promocion.id_promocion` |
| miembro – mensaje_promocion | 1:N | `mensaje_promocion.id_miembro` |

Las relaciones N:M se resuelven con `detalle_venta` (venta ↔ producto), `producto_promocion` (promoción ↔ producto) y `mensaje_promocion` (promoción ↔ miembro).

## Endpoints
Base: `http://localhost:8081`. Los errores devuelven `{"error": ..., "detalle": ...}`.

### Autenticación y ventas
| Método | URL | Descripción | Códigos HTTP |
| --- | --- | --- | --- |
| POST | `/api/auth/login` | Inicia sesión del cajero (usuario o nombre + password). | 200, 400, 401 |
| GET | `/api/ventas` | Lista las 20 ventas más recientes (id, fecha, total, estado). | 200 |
| POST | `/api/ventas` | Registra una venta con sus ítems y descuenta el inventario en una transacción. | 201, 400, 404 |
| PUT | `/api/ventas/{id}/anular` | Anula una venta con motivo y reintegra las existencias. | 200, 400, 404 |

### CRUD (R2)
Cada recurso ofrece `GET /api/<recurso>`, `GET /api/<recurso>/{id}`, `POST`, `PUT /{id}` y `DELETE /{id}`.

| Recurso | URL base | Descripción | Códigos HTTP |
| --- | --- | --- | --- |
| Categorías | `/api/categorias` | Categorías de productos. | 200, 201, 204, 400, 404 |
| Productos | `/api/productos` | Catálogo, precios y existencias. | 200, 201, 204, 400, 404 |
| Empleados | `/api/empleados` | Cajeros que operan el sistema. | 200, 201, 204, 400, 404 |
| Miembros | `/api/miembros` | Clientes afiliados a la membresía. | 200, 201, 204, 400, 404 |
| Promociones | `/api/promociones` | Promociones con su vigencia. | 200, 201, 204, 400, 404 |

(404 si el id no existe; 400 si falta un dato obligatorio o la base de datos rechaza la operación, por ejemplo al borrar un registro con dependientes.)

### Vistas (R4) y subconsultas (R3)
| Método | URL | Descripción | Códigos HTTP |
| --- | --- | --- | --- |
| GET | `/api/consultas/vistas/inventario-productos` | Vista `vw_productos_inventario`: inventario con alerta de stock bajo. | 200 |
| GET | `/api/consultas/vistas/resumen-ventas` | Vista `vw_resumen_ventas`: ventas con cajero, ítems, unidades y total. | 200 |
| GET | `/api/consultas/vistas/ranking-productos` | Vista `vw_ranking_productos_vendidos`: unidades e ingreso por producto. | 200 |
| GET | `/api/consultas/subconsultas/productos-sobre-promedio-categoria` | Productos con precio mayor al promedio de su categoría. | 200 |
| GET | `/api/consultas/subconsultas/productos-sin-ventas` | Productos que nunca se han vendido. | 200 |
| GET | `/api/consultas/subconsultas/miembros-sobre-promedio-compras` | Cajeros (tabla `empleado`) cuyo total vendido supera el promedio por cajero. | 200 |

## Requerimientos funcionales (R5)

| # | Funcionalidad | Endpoint | Tablas | Qué hace |
| --- | --- | --- | --- | --- |
| 1 | **Registrar venta con descuento de inventario** | `POST /api/ventas` | Consulta: `empleado`, `producto`. Modifica: `venta`, `detalle_venta`, `producto` | Valida empleado, productos, cantidades y existencias; guarda la venta con el precio vigente de cada producto y su total. El trigger `trg_detalle_venta_descuenta` rechaza productos desactivados (RN-09) o cantidades mayores a las disponibles (RN-11) y descuenta el stock. Todo va en una transacción (`@Transactional`): si una línea falla, se revierte la venta completa y no queda nada a medias. |
| 2 | **Anular venta con reintegro de inventario** | `PUT /api/ventas/{id}/anular` | Consulta: `venta`, `detalle_venta`, `empleado`. Modifica: `venta`, `producto` | Exige motivo y empleado que anula; rechaza ventas inexistentes (404) o ya anuladas (400). Marca la venta como `anulada` con fecha, motivo y empleado, y reintegra las cantidades al stock. Una venta anulada no puede volver a `completada` (RN-20, trigger `trg_venta_anulacion`). |
| 3 | **Inicio de sesión del cajero** | `POST /api/auth/login` | Consulta: `empleado` | Busca al empleado por usuario o nombre y compara la contraseña con `contrasena_hash` (SHA-256). La interfaz asocia el `idEmpleado` a cada venta y anulación. |
| 4 | **Inventario con alerta de stock bajo** | `GET /api/consultas/vistas/inventario-productos` | Consulta: `producto`, `categoria` | Lista el inventario por producto y marca `STOCK_BAJO` cuando la cantidad disponible es igual o menor al stock mínimo. |
| 5 | **Ranking de productos vendidos** | `GET /api/consultas/vistas/ranking-productos` | Consulta: `producto`, `categoria`, `detalle_venta` | Muestra unidades vendidas e ingreso generado por producto; los que nunca se han vendido aparecen en 0, útil para detectar productos sin rotación. |
| 6 | **Resumen e historial de ventas** | `GET /api/consultas/vistas/resumen-ventas`, `GET /api/ventas` | Consulta: `venta`, `empleado`, `detalle_venta` | Consolida cada venta con su cajero, ítems distintos, unidades, total, estado y motivo de anulación. |

### Reglas de negocio en la base de datos
Los `CHECK`, `UNIQUE` y llaves foráneas implementan las reglas RN-01 a RN-30. Los triggers de `sql/02_triggers.sql` implementan las que un `CHECK` no puede expresar: producto desactivado, existencias suficientes, anulación, monto del pago igual al total, mensajes solo a miembros activos y autorizados, precio promocional menor al de venta y vigencias sin superposición.

### Alcance
`pago`, `cierre_diario`, `entrada_mercancia`, `cambio_precio`, `mensaje_promocion` y `producto_promocion` están modelados con sus restricciones y triggers en la base de datos, pero esta versión de la API y la interfaz no expone endpoints para ellos.

## Vistas SQL
```sql
-- VISTA: vw_productos_inventario
-- Combina las tablas producto y categoria.
-- Muestra el inventario por producto con su categoría y una alerta
-- 'STOCK_BAJO' cuando cantidad_disponible <= stock_minimo (RF-07).
-- Usada en el endpoint GET /api/consultas/vistas/inventario-productos.
CREATE OR REPLACE VIEW vw_productos_inventario AS
SELECT p.id_producto, p.codigo, p.nombre AS producto, c.nombre AS categoria,
       p.unidad_medida, p.precio_venta, p.cantidad_disponible, p.stock_minimo,
       CASE WHEN p.cantidad_disponible <= p.stock_minimo
            THEN 'STOCK_BAJO' ELSE 'NORMAL' END AS alerta_stock,
       p.estado
  FROM producto p
  JOIN categoria c ON c.id_categoria = p.id_categoria;

-- VISTA: vw_ranking_productos_vendidos
-- Combina las tablas producto, categoria y detalle_venta (LEFT JOIN).
-- Muestra las unidades vendidas y el ingreso generado por cada producto;
-- los productos que nunca se han vendido aparecen con 0.
-- Usada en el endpoint GET /api/consultas/vistas/ranking-productos.
CREATE OR REPLACE VIEW vw_ranking_productos_vendidos AS
SELECT p.id_producto, p.codigo, p.nombre AS producto, c.nombre AS categoria,
       COALESCE(SUM(dv.cantidad), 0) AS unidades_vendidas,
       COALESCE(SUM(dv.subtotal), 0) AS ingreso_generado
  FROM producto p
  JOIN categoria c ON c.id_categoria = p.id_categoria
  LEFT JOIN detalle_venta dv ON dv.id_producto = p.id_producto
 GROUP BY p.id_producto, p.codigo, p.nombre, c.nombre;

-- VISTA: vw_resumen_ventas
-- Combina las tablas venta, empleado y detalle_venta (LEFT JOIN).
-- Muestra por venta: cajero, ítems distintos, unidades totales, total,
-- estado y motivo de anulación (RF-15, RF-22).
-- Usada en el endpoint GET /api/consultas/vistas/resumen-ventas.
CREATE OR REPLACE VIEW vw_resumen_ventas AS
SELECT v.id_venta, v.fecha_hora, v.estado, e.nombre AS empleado,
       COUNT(dv.id_producto) AS items_distintos,
       COALESCE(SUM(dv.cantidad), 0) AS unidades_totales,
       v.total, v.motivo_anulacion
  FROM venta v
  JOIN empleado e ON e.id_empleado = v.id_empleado
  LEFT JOIN detalle_venta dv ON dv.id_venta = v.id_venta
 GROUP BY v.id_venta, v.fecha_hora, v.estado, e.nombre, v.total, v.motivo_anulacion;
```

## Subconsultas SQL
```sql
-- SUBCONSULTA 1: productos con precio superior al promedio de su categoría.
-- Subconsulta correlacionada en el WHERE: cada producto se compara con el
-- promedio de los productos de su misma categoría.
-- Usada en GET /api/consultas/subconsultas/productos-sobre-promedio-categoria.
SELECT p.id_producto, p.codigo, p.nombre, c.nombre AS categoria,
       p.precio_venta, p.cantidad_disponible
FROM producto p
INNER JOIN categoria c ON c.id_categoria = p.id_categoria
WHERE p.precio_venta > (SELECT AVG(p2.precio_venta)
                        FROM producto p2
                        WHERE p2.id_categoria = p.id_categoria)
ORDER BY c.nombre, p.precio_venta DESC;

-- SUBCONSULTA 2: productos sin ventas registradas.
-- NOT EXISTS sobre detalle_venta para detectar productos que no rotan.
-- Usada en GET /api/consultas/subconsultas/productos-sin-ventas.
SELECT p.id_producto, p.codigo, p.nombre, p.precio_venta,
       p.cantidad_disponible, p.estado
FROM producto p
WHERE NOT EXISTS (SELECT 1 FROM detalle_venta dv
                  WHERE dv.id_producto = p.id_producto)
ORDER BY p.nombre;

-- SUBCONSULTA 3: cajeros con ventas totales superiores al promedio por cajero.
-- La subconsulta en el HAVING (con otra subconsulta en el FROM) calcula el
-- promedio de lo vendido por cada cajero, solo con ventas completadas.
-- Usada en GET /api/consultas/subconsultas/miembros-sobre-promedio-compras.
SELECT e.id_empleado, e.usuario, e.nombre,
       COUNT(v.id_venta) AS total_ventas,
       COALESCE(SUM(v.total), 0) AS monto_total
FROM empleado e
INNER JOIN venta v ON v.id_empleado = e.id_empleado
WHERE v.estado = 'completada'
GROUP BY e.id_empleado, e.usuario, e.nombre
HAVING SUM(v.total) > (SELECT AVG(sub.total_empleado)
                       FROM (SELECT SUM(v2.total) AS total_empleado
                             FROM venta v2
                             WHERE v2.estado = 'completada'
                             GROUP BY v2.id_empleado) sub)
ORDER BY monto_total DESC;
```
