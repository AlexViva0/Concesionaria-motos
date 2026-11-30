package mx.edu.tlaxiaco.api.controller;

import java.util.List;

import mx.edu.tlaxiaco.api.model.Favorito;
import mx.edu.tlaxiaco.api.model.Moto;
import mx.edu.tlaxiaco.api.model.Usuario;
import mx.edu.tlaxiaco.api.repository.FavoritoRepository;
import mx.edu.tlaxiaco.api.repository.MotoRepository;
import mx.edu.tlaxiaco.api.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/usuarios/{usuarioId}/favoritos")
public class FavoritoController {

    private final FavoritoRepository repositorio;
    private final UsuarioRepository usuarios;
    private final MotoRepository motos;

    public FavoritoController(FavoritoRepository repositorio, UsuarioRepository usuarios, MotoRepository motos) {
        this.repositorio = repositorio;
        this.usuarios = usuarios;
        this.motos = motos;
    }

    // Devuelve las motos favoritas del usuario.
    @GetMapping
    public List<Moto> listar(@PathVariable Integer usuarioId) {
        return repositorio.findByUsuarioId(usuarioId).stream()
                .map(Favorito::getMoto)
                .toList();
    }

    @PostMapping("/{motoId}")
    public ResponseEntity<Void> agregar(@PathVariable Integer usuarioId, @PathVariable Integer motoId) {
        Usuario usuario = usuarios.findById(usuarioId).orElse(null);
        Moto moto = motos.findById(motoId).orElse(null);
        if (usuario == null || moto == null) {
            return ResponseEntity.notFound().build();
        }
        if (repositorio.findByUsuarioIdAndMotoId(usuarioId, motoId).isEmpty()) {
            Favorito favorito = new Favorito();
            favorito.setUsuario(usuario);
            favorito.setMoto(moto);
            repositorio.save(favorito);
        }
        return ResponseEntity.status(HttpStatus.CREATED).build();
    }

    @DeleteMapping("/{motoId}")
    public ResponseEntity<Void> quitar(@PathVariable Integer usuarioId, @PathVariable Integer motoId) {
        repositorio.findByUsuarioIdAndMotoId(usuarioId, motoId).ifPresent(repositorio::delete);
        return ResponseEntity.noContent().build();
    }
}
