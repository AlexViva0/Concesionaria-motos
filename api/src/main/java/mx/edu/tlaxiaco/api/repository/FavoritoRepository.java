package mx.edu.tlaxiaco.api.repository;

import java.util.List;
import java.util.Optional;

import mx.edu.tlaxiaco.api.model.Favorito;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FavoritoRepository extends JpaRepository<Favorito, Integer> {

    List<Favorito> findByUsuarioId(Integer usuarioId);

    Optional<Favorito> findByUsuarioIdAndMotoId(Integer usuarioId, Integer motoId);

    List<Favorito> findByMotoId(Integer motoId);
}
