package mx.edu.tlaxiaco.api.repository;

import java.util.Optional;

import mx.edu.tlaxiaco.api.model.Marca;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MarcaRepository extends JpaRepository<Marca, Integer> {

    Optional<Marca> findByNombre(String nombre);
}
