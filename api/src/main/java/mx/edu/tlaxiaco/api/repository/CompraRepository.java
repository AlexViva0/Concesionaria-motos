package mx.edu.tlaxiaco.api.repository;

import java.util.List;

import mx.edu.tlaxiaco.api.model.Compra;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CompraRepository extends JpaRepository<Compra, Integer> {

    List<Compra> findByUsuarioIdOrderByFechaDesc(Integer usuarioId);

    boolean existsByMotoId(Integer motoId);
}
