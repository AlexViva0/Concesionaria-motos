package mx.edu.tlaxiaco.api.model;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "usuarios")
@Getter
@Setter
public class Usuario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    private String nombre;

    @Column(unique = true)
    private String correo;

    // Se recibe en el JSON, pero nunca se envía de regreso.
    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    private String contrasena;

    // CLIENTE o ADMIN
    private String rol;
}
