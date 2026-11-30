package mx.edu.tlaxiaco.api.controller;

import mx.edu.tlaxiaco.api.config.Cifrado;
import mx.edu.tlaxiaco.api.dto.LoginRequest;
import mx.edu.tlaxiaco.api.model.Usuario;
import mx.edu.tlaxiaco.api.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/usuarios")
public class UsuarioController {

    private final UsuarioRepository repositorio;

    public UsuarioController(UsuarioRepository repositorio) {
        this.repositorio = repositorio;
    }

    @PostMapping("/registro")
    public ResponseEntity<Usuario> registrar(@RequestBody Usuario usuario) {
        if (vacio(usuario.getNombre()) || vacio(usuario.getCorreo()) || vacio(usuario.getContrasena())) {
            return ResponseEntity.badRequest().build();
        }
        String correo = usuario.getCorreo().trim().toLowerCase();
        if (repositorio.existsByCorreo(correo)) {
            return ResponseEntity.status(HttpStatus.CONFLICT).build();
        }
        usuario.setId(null);
        usuario.setNombre(usuario.getNombre().trim());
        usuario.setCorreo(correo);
        usuario.setContrasena(Cifrado.sha256(usuario.getContrasena()));
        usuario.setRol("CLIENTE");
        return ResponseEntity.status(HttpStatus.CREATED).body(repositorio.save(usuario));
    }

    @PostMapping("/login")
    public ResponseEntity<Usuario> iniciarSesion(@RequestBody LoginRequest datos) {
        if (vacio(datos.correo()) || vacio(datos.contrasena())) {
            return ResponseEntity.badRequest().build();
        }
        return repositorio.findByCorreo(datos.correo().trim().toLowerCase())
                .filter(usuario -> usuario.getContrasena().equals(Cifrado.sha256(datos.contrasena())))
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.status(HttpStatus.UNAUTHORIZED).build());
    }

    @GetMapping("/{id}")
    public ResponseEntity<Usuario> buscar(@PathVariable Integer id) {
        return repositorio.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    private boolean vacio(String texto) {
        return texto == null || texto.isBlank();
    }
}
