package mx.edu.tlaxiaco.api.controller;

import java.time.LocalDateTime;
import java.util.List;

import mx.edu.tlaxiaco.api.dto.CompraRequest;
import mx.edu.tlaxiaco.api.model.Compra;
import mx.edu.tlaxiaco.api.model.Moto;
import mx.edu.tlaxiaco.api.model.Usuario;
import mx.edu.tlaxiaco.api.repository.CompraRepository;
import mx.edu.tlaxiaco.api.repository.MotoRepository;
import mx.edu.tlaxiaco.api.repository.UsuarioRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class CompraController {

    private final CompraRepository repositorio;
    private final UsuarioRepository usuarios;
    private final MotoRepository motos;

    public CompraController(CompraRepository repositorio, UsuarioRepository usuarios, MotoRepository motos) {
        this.repositorio = repositorio;
        this.usuarios = usuarios;
        this.motos = motos;
    }

    // Compra simulada: no se cobra nada, solo se registra la compra y baja el stock.
    @PostMapping("/api/compras")
    @Transactional
    public ResponseEntity<Compra> comprar(@RequestBody CompraRequest datos) {
        if (datos.usuarioId() == null || datos.motoId() == null) {
            return ResponseEntity.badRequest().build();
        }
        Usuario usuario = usuarios.findById(datos.usuarioId()).orElse(null);
        Moto moto = motos.findById(datos.motoId()).orElse(null);
        if (usuario == null || moto == null) {
            return ResponseEntity.notFound().build();
        }
        if (moto.getStock() == null || moto.getStock() <= 0) {
            return ResponseEntity.status(HttpStatus.CONFLICT).build();
        }
        moto.setStock(moto.getStock() - 1);
        motos.save(moto);

        Compra compra = new Compra();
        compra.setUsuario(usuario);
        compra.setMoto(moto);
        compra.setPrecio(moto.getPrecio());
        compra.setMetodoPago(datos.metodoPago() == null ? "Efectivo" : datos.metodoPago());
        compra.setFecha(LocalDateTime.now());
        compra = repositorio.save(compra);
        compra.setFolio(String.format("CM-%05d", compra.getId()));
        return ResponseEntity.status(HttpStatus.CREATED).body(repositorio.save(compra));
    }

    @GetMapping("/api/usuarios/{usuarioId}/compras")
    public List<Compra> listar(@PathVariable Integer usuarioId) {
        return repositorio.findByUsuarioIdOrderByFechaDesc(usuarioId);
    }
}
