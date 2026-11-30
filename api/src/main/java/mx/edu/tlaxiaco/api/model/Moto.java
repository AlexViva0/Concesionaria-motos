package mx.edu.tlaxiaco.api.model;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "motos")
@Getter
@Setter
public class Moto {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    private String modelo;

    private Integer anio;

    private Integer cilindrada;

    private Double precio;

    private Integer stock;

    private String tipo;

    private Integer potencia;

    @Column(length = 1000)
    private String descripcion;

    private String imagen;

    @ManyToOne
    @JoinColumn(name = "marca_id")
    private Marca marca;
}
