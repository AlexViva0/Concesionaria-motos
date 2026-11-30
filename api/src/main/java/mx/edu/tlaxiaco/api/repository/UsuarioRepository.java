package mx.edu.tlaxiaco.api.repository;

import java.util.Optional;

import mx.edu.tlaxiaco.api.model.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;

public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {

    Optional<Usuario> findByCorreo(String correo);

    boolean existsByCorreo(String correo);
}
