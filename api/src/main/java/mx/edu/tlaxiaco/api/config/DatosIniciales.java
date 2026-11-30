package mx.edu.tlaxiaco.api.config;

import mx.edu.tlaxiaco.api.model.Marca;
import mx.edu.tlaxiaco.api.model.Moto;
import mx.edu.tlaxiaco.api.model.Usuario;
import mx.edu.tlaxiaco.api.repository.MarcaRepository;
import mx.edu.tlaxiaco.api.repository.MotoRepository;
import mx.edu.tlaxiaco.api.repository.UsuarioRepository;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

/**
 * Llena la base con usuarios, marcas y motos de ejemplo al arrancar la API.
 * Solo agrega lo que falta: si la marca o la moto ya existen, no las duplica.
 */
@Component
public class DatosIniciales implements CommandLineRunner {

    private final MarcaRepository marcas;
    private final MotoRepository motos;
    private final UsuarioRepository usuarios;

    public DatosIniciales(MarcaRepository marcas, MotoRepository motos, UsuarioRepository usuarios) {
        this.marcas = marcas;
        this.motos = motos;
        this.usuarios = usuarios;
    }

    @Override
    public void run(String... args) {
        usuario("Administrador", "admin@motos.com", "admin123", "ADMIN");
        usuario("Cliente de prueba", "cliente@motos.com", "cliente123", "CLIENTE");

        Marca yamaha = marca("Yamaha", "Japón");
        Marca italika = marca("Italika", "México");
        Marca honda = marca("Honda", "Japón");
        Marca kawasaki = marca("Kawasaki", "Japón");
        Marca suzuki = marca("Suzuki", "Japón");
        Marca ktm = marca("KTM", "Austria");
        Marca bmw = marca("BMW Motorrad", "Alemania");

        // El último dato es el nombre del archivo de la portada, en app/assets/motos/.
        moto(yamaha, "MT-07", 2024, 689, 73, 179900, 3, "Naked", "yamaha_mt07.png",
                "Naked de motor bicilíndrico CP2, ligera y con mucho torque desde abajo. Ideal para ciudad y carretera.");
        moto(italika, "FT150", 2025, 150, 11, 25999, 8, "Trabajo", "italika_ft150.png",
                "La moto de trabajo más popular de México: económica, fácil de mantener y de bajo consumo.");
        moto(honda, "CB190R", 2025, 184, 16, 49900, 7, "Naked", "honda_cb190r.png",
                "Naked urbana con inyección electrónica, tablero digital y muy buen rendimiento de gasolina.");
        moto(kawasaki, "Ninja 400", 2025, 399, 45, 149900, 3, "Deportiva", "kawasaki_ninja400.png",
                "Deportiva bicilíndrica con el clásico verde Kawasaki. Ligera, rápida y con frenos ABS.");
        moto(suzuki, "Gixxer 250", 2025, 249, 26, 69900, 5, "Naked", "suzuki_gixxer250.png",
                "Naked de 250 cc con motor enfriado por aceite, cómoda para la ciudad y para salir a carretera.");
        moto(bmw, "G 310 R", 2025, 313, 34, 109900, 2, "Naked", "bmw_g310r.png",
                "La BMW más accesible: naked ligera, con frenos ABS y la calidad de la marca alemana.");
        moto(ktm, "Duke 390", 2025, 399, 45, 119900, 4, "Naked", "ktm_duke390.png",
                "Naked agresiva y ágil, con el color naranja de KTM y tablero TFT a color.");
        moto(italika, "DM250", 2024, 250, 20, 52999, 4, "Doble propósito", "italika_dm250.png",
                "Doble propósito con suspensión de largo recorrido para caminos de tierra y ciudad.");
    }

    private void usuario(String nombre, String correo, String contrasena, String rol) {
        if (usuarios.existsByCorreo(correo)) {
            return;
        }
        Usuario usuario = new Usuario();
        usuario.setNombre(nombre);
        usuario.setCorreo(correo);
        usuario.setContrasena(Cifrado.sha256(contrasena));
        usuario.setRol(rol);
        usuarios.save(usuario);
    }

    private Marca marca(String nombre, String pais) {
        return marcas.findByNombre(nombre).orElseGet(() -> {
            Marca marca = new Marca();
            marca.setNombre(nombre);
            marca.setPais(pais);
            return marcas.save(marca);
        });
    }

    private void moto(Marca marca, String modelo, int anio, int cilindrada, int potencia, double precio,
            int stock, String tipo, String imagen, String descripcion) {
        Moto moto = motos.findByModelo(modelo).orElse(null);
        if (moto == null) {
            moto = new Moto();
            moto.setModelo(modelo);
            moto.setAnio(anio);
            moto.setCilindrada(cilindrada);
            moto.setPrecio(precio);
            moto.setStock(stock);
            moto.setMarca(marca);
        } else if (moto.getImagen() != null) {
            return;
        }
        // Si la moto ya existía (por ejemplo, creada desde Postman), solo se completan los datos nuevos.
        moto.setTipo(tipo);
        moto.setPotencia(potencia);
        moto.setDescripcion(descripcion);
        moto.setImagen(imagen);
        motos.save(moto);
    }
}
