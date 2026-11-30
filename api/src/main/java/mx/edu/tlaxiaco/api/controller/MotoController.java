package mx.edu.tlaxiaco.api.controller;

import java.util.List;
import java.util.Optional;

import mx.edu.tlaxiaco.api.model.Marca;
import mx.edu.tlaxiaco.api.model.Moto;
import mx.edu.tlaxiaco.api.repository.MarcaRepository;
import mx.edu.tlaxiaco.api.repository.MotoRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/motos")
public class MotoController {

    private final MotoRepository repositorio;
    private final MarcaRepository marcas;

    public MotoController(MotoRepository repositorio, MarcaRepository marcas) {
        this.repositorio = repositorio;
        this.marcas = marcas;
    }

    @GetMapping
    public List<Moto> listar() {
        return repositorio.findAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Moto> buscar(@PathVariable Integer id) {
        return repositorio.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping
    public ResponseEntity<Moto> crear(@RequestBody Moto moto) {
        if (!asignarMarca(moto)) {
            return ResponseEntity.badRequest().build();
        }
        moto.setId(null);
        return ResponseEntity.status(HttpStatus.CREATED).body(repositorio.save(moto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<Moto> actualizar(@PathVariable Integer id, @RequestBody Moto moto) {
        if (!repositorio.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        if (!asignarMarca(moto)) {
            return ResponseEntity.badRequest().build();
        }
        moto.setId(id);
        return ResponseEntity.ok(repositorio.save(moto));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> eliminar(@PathVariable Integer id) {
        if (!repositorio.existsById(id)) {
            return ResponseEntity.notFound().build();
        }
        repositorio.deleteById(id);
        return ResponseEntity.noContent().build();
    }

    private boolean asignarMarca(Moto moto) {
        if (moto.getMarca() == null || moto.getMarca().getId() == null) {
            return false;
        }
        Optional<Marca> marca = marcas.findById(moto.getMarca().getId());
        if (marca.isEmpty()) {
            return false;
        }
        moto.setMarca(marca.get());
        return true;
    }
}
