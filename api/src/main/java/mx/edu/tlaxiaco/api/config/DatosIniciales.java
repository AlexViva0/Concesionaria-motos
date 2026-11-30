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
        Marca ducati = marca("Ducati", "Italia");
        Marca ktm = marca("KTM", "Austria");
        Marca bmw = marca("BMW Motorrad", "Alemania");

        moto(yamaha, "MT-07", 2024, 689, 73, 179900, 3, "Naked", "yamaha_mt07.png",
                "Naked de motor bicilíndrico CP2, ligera y con mucho torque desde abajo. Ideal para ciudad y carretera.");
        moto(yamaha, "YZF-R3", 2025, 321, 42, 129900, 4, "Deportiva", "yamaha_r3.png",
                "Deportiva de entrada con el estilo de la familia R. Cómoda para aprender y divertida en curvas.");
        moto(yamaha, "XTZ 150", 2025, 149, 12, 59900, 6, "Doble propósito", "yamaha_xtz150.png",
                "Moto de doble propósito, resistente y económica. Va bien en terracería y en la ciudad.");
        moto(italika, "FT150", 2025, 150, 11, 25999, 8, "Trabajo", "italika_ft150.png",
                "La moto de trabajo más popular de México: económica, fácil de mantener y de bajo consumo.");
        moto(italika, "Vort-X 300", 2025, 300, 25, 64999, 5, "Deportiva", "italika_vortx300.png",
                "Deportiva carenada con frenos ABS y faros LED, a un precio accesible.");
        moto(italika, "DM250", 2024, 250, 20, 52999, 4, "Doble propósito", "italika_dm250.png",
                "Doble propósito con suspensión de largo recorrido para caminos de tierra.");
        moto(honda, "CB190R", 2025, 184, 16, 49900, 7, "Naked", "honda_cb190r.png",
                "Naked urbana con inyección electrónica, tablero digital y muy buen rendimiento de gasolina.");
        moto(honda, "CRF300L", 2025, 286, 27, 109900, 3, "Doble propósito", "honda_crf300l.png",
                "Enduro ligera y confiable, lista para el campo y legal para la calle.");
        moto(honda, "Navi", 2025, 110, 8, 32900, 9, "Scooter", "honda_navi.png",
                "Mini moto automática, práctica para moverse en la ciudad y fácil de estacionar.");
        moto(kawasaki, "Ninja 400", 2025, 399, 45, 149900, 3, "Deportiva", "kawasaki_ninja400.png",
                "Deportiva bicilíndrica con el clásico verde Kawasaki. Ligera, rápida y con ABS.");
        moto(kawasaki, "Z900", 2025, 948, 125, 259900, 2, "Naked", "kawasaki_z900.png",
                "Naked de cuatro cilindros con estilo Sugomi, mucha potencia y control de tracción.");
        moto(suzuki, "GSX-8S", 2025, 776, 83, 209900, 2, "Naked", "suzuki_gsx8s.png",
                "Naked moderna con motor bicilíndrico y modos de manejo electrónicos.");
        moto(suzuki, "Gixxer 150", 2025, 155, 14, 39900, 6, "Naked", "suzuki_gixxer150.png",
                "Moto urbana con buen diseño, ligera y de bajo consumo.");
        moto(ducati, "Panigale V2", 2025, 955, 155, 459900, 1, "Deportiva", "ducati_panigalev2.png",
                "Superdeportiva italiana con motor bicilíndrico en V y electrónica de carreras.");
        moto(ktm, "390 Duke", 2025, 399, 45, 119900, 4, "Naked", "ktm_390duke.png",
                "Naked agresiva y ágil, con el color naranja de KTM y tablero TFT a color.");
        moto(bmw, "R 1300 GS", 2025, 1300, 145, 539900, 1, "Aventura", "bmw_r1300gs.png",
                "La moto de aventura más famosa: motor bóxer, cómoda para viajes largos en cualquier camino.");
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
