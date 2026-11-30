# Concesionaria de motos

Proyecto final de **Desarrollo de aplicaciones móviles** (TecNM, Campus Tlaxiaco).

App móvil en Flutter para administrar el inventario de una concesionaria de motos. La app consume una **API REST propia** hecha con Spring Boot, que guarda los datos en una base de datos **MySQL** que corre en Docker.

```
App Flutter  ──HTTP/JSON──▶  API Spring Boot (puerto 8080)  ──JPA──▶  MySQL en Docker (puerto 3307)
```

## Tecnologías

| Parte | Tecnología |
| --- | --- |
| Base de datos | MySQL 8.4 en Docker |
| API REST | Java 21, Spring Boot 4.2, Spring Data JPA, Lombok |
| Pruebas de la API | Postman |
| App móvil | Flutter 3.47, paquete `http` |

## Base de datos

Dos tablas relacionadas: cada moto pertenece a una marca.

| Tabla | Columnas |
| --- | --- |
| `marcas` | `id`, `nombre`, `pais` |
| `motos` | `id`, `modelo`, `anio`, `cilindrada`, `precio`, `stock`, `marca_id` (llave foránea a `marcas`) |

Las tablas las crea Hibernate al arrancar la API (`spring.jpa.hibernate.ddl-auto=update`).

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
| DELETE | `/api/motos/{id}` | Elimina una moto (204) |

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
│       ├── model/               Marca y Moto (entidades JPA)
│       ├── repository/          MarcaRepository y MotoRepository
│       └── controller/          MarcaController y MotoController
└── app/                         App móvil (Flutter)
    └── lib/
        ├── modelos/             Marca y Moto (fromJson / toJson)
        ├── servicios/           ApiServicio (GET, POST, PUT, DELETE)
        ├── widgets/             TarjetaMoto, VistaMensaje y CampoTexto
        └── pantallas/           Lista de motos y formulario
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
3. **Datos de prueba:** importar `api/postman/Concesionaria.postman_collection.json` en Postman y ejecutar las peticiones de crear marcas y motos.
4. **App:**
   ```bash
   cd app
   flutter pub get
   flutter run
   ```
   En el emulador de Android la app se conecta a `10.0.2.2:8080`, que es la computadora; en escritorio usa `localhost:8080`.

## Autor

Alex Antonio Victoria Vázquez
