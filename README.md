# Concesionaria de motos

Proyecto final de **Desarrollo de aplicaciones móviles** (TecNM, Campus Tlaxiaco).

App móvil en Flutter de una concesionaria de motos (**MotoTlaxiaco**). Los clientes inician sesión, ven el catálogo con fotos, filtran por marca, buscan, guardan favoritos y hacen una compra simulada con recibo. El administrador además maneja el inventario (crear, editar y eliminar motos). La app consume una **API REST propia** hecha con Spring Boot, que guarda los datos en una base de datos **MySQL** que corre en Docker.

## Funciones de la app

- Inicio de sesión y registro de usuarios (la sesión se queda guardada en el teléfono).
- Catálogo con portada de cada moto, búsqueda y filtro por marca.
- Detalle de la moto: imagen, precio, stock, ficha técnica y descripción.
- Favoritos (se guardan en la base de datos).
- Compra simulada con método de pago y recibo con folio; historial de compras.
- Perfil con modo claro y oscuro.
- Inventario (solo administrador): crear, editar y eliminar motos.

```
App Flutter  ──HTTP/JSON──▶  API Spring Boot (puerto 8080)  ──JPA──▶  MySQL en Docker (puerto 3307)
```

## Tecnologías

| Parte | Tecnología |
| --- | --- |
| Base de datos | MySQL 8.4 en Docker |
| API REST | Java 21, Spring Boot 4.2, Spring Data JPA, Lombok |
| Pruebas de la API | Postman |
| App móvil | Flutter 3.47, paquetes `http`, `google_fonts` (tipografía Poppins), `shared_preferences` (sesión, favoritos y tema guardados) e `intl` (precios y fechas) |

## Base de datos

| Tabla | Columnas |
| --- | --- |
| `marcas` | `id`, `nombre`, `pais` |
| `motos` | `id`, `modelo`, `anio`, `cilindrada`, `potencia`, `tipo`, `precio`, `stock`, `descripcion`, `imagen`, `marca_id` (llave foránea a `marcas`) |
| `usuarios` | `id`, `nombre`, `correo` (único), `contrasena` (hash SHA-256), `rol` (`CLIENTE` o `ADMIN`) |
| `favoritos` | `id`, `usuario_id`, `moto_id` (un usuario no puede repetir la misma moto) |
| `compras` | `id`, `folio`, `usuario_id`, `moto_id`, `precio`, `metodo_pago`, `fecha` |

Las tablas las crea Hibernate al arrancar la API (`spring.jpa.hibernate.ddl-auto=update`). La clase `DatosIniciales` agrega al arrancar las 8 motos del catálogo y dos usuarios de prueba, solo si todavía no existen:

| Usuario | Correo | Contraseña |
| --- | --- | --- |
| Cliente | `cliente@motos.com` | `cliente123` |
| Administrador | `admin@motos.com` | `admin123` |

## Endpoints

| Método | Ruta | Qué hace |
| --- | --- | --- |
| GET | `/api/marcas` | Lista las marcas |
| GET | `/api/marcas/{id}` | Devuelve una marca (404 si no existe) |
| POST | `/api/marcas` | Crea una marca (201) |
| PUT | `/api/marcas/{id}` | Actualiza una marca |
| DELETE | `/api/marcas/{id}` | Elimina una marca (204) |
| GET | `/api/motos` | Lista las motos con su marca |
| GET | `/api/motos/{id}` | Devuelve una moto (404 si no existe) |
| POST | `/api/motos` | Crea una moto (201; 400 si la marca no existe) |
| PUT | `/api/motos/{id}` | Actualiza una moto |
| DELETE | `/api/motos/{id}` | Elimina una moto (204; 409 si ya se vendió) |
| POST | `/api/usuarios/registro` | Crea una cuenta de cliente (201; 409 si el correo ya existe) |
| POST | `/api/usuarios/login` | Inicia sesión (200 con el usuario; 401 si los datos son incorrectos) |
| GET | `/api/usuarios/{id}/favoritos` | Lista las motos favoritas del usuario |
| POST | `/api/usuarios/{id}/favoritos/{motoId}` | Agrega una moto a favoritos (201) |
| DELETE | `/api/usuarios/{id}/favoritos/{motoId}` | Quita una moto de favoritos (204) |
| POST | `/api/compras` | Compra simulada: registra la compra y baja el stock (201; 409 si está agotada) |
| GET | `/api/usuarios/{id}/compras` | Historial de compras del usuario |

Ejemplo de JSON para crear una moto:

```json
{
  "modelo": "MT-07",
  "anio": 2024,
  "cilindrada": 689,
  "precio": 179900,
  "stock": 3,
  "marca": { "id": 1 }
}
```

## Estructura

```
Concesionaria-motos/
├── api/                         API REST (Spring Boot)
│   ├── postman/                 Colección de Postman
│   └── src/main/java/mx/edu/tlaxiaco/api/
│       ├── model/               Marca, Moto, Usuario, Favorito y Compra (entidades JPA)
│       ├── repository/          Un repositorio por entidad
│       ├── controller/          Marca, Moto, Usuario, Favorito y Compra
│       ├── dto/                 LoginRequest y CompraRequest
│       └── config/              DatosIniciales y Cifrado (SHA-256)
└── app/                         App móvil (Flutter)
    ├── assets/motos/            Portadas de las motos (PNG 16:9)
    └── lib/
        ├── modelos/             Marca, Moto, Usuario y Compra
        ├── servicios/           ApiServicio y Sesion (estado compartido)
        ├── tema/                Tema claro y oscuro
        ├── utilidades/          Formato de precios y fechas
        ├── widgets/             13 widgets propios
        └── pantallas/           Login, registro, catálogo, detalle, compra,
                                 recibo, favoritos, compras, perfil e inventario
```

## Cómo ejecutarlo

1. **Base de datos** (solo la primera vez):
   ```bash
   docker run -d --name mysql-concesionaria \
     -e MYSQL_ROOT_PASSWORD=1234 -e MYSQL_DATABASE=concesionaria \
     -e MYSQL_USER=viva -e MYSQL_PASSWORD=1234 \
     -p 3307:3306 -v concesionaria_datos:/var/lib/mysql mysql:8.4
   ```
   Las siguientes veces: `docker start mysql-concesionaria`.
2. **API** (requiere Java 21):
   ```bash
   cd api
   ./mvnw spring-boot:run
   ```
   Queda en http://localhost:8080.
3. **Datos de prueba:** se cargan solos al arrancar la API. La colección `api/postman/Concesionaria.postman_collection.json` sirve para probar todos los endpoints en Postman.
4. **App:**
   ```bash
   cd app
   flutter pub get
   flutter run
   ```
   En el emulador de Android la app se conecta a `10.0.2.2:8080`, que es la computadora; en escritorio usa `localhost:8080`.

## Autor

Alex Antonio Victoria Vázquez
