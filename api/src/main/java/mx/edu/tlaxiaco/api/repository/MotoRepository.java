package mx.edu.tlaxiaco.api.repository;

import mx.edu.tlaxiaco.api.model.Moto;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MotoRepository extends JpaRepository<Moto, Integer> {
}
