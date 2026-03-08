#pragma once
#include <QString>
#include <stdexcept>

class Product
{
public:
    Product(
        int id,
        const QString& nombre,
        double precio,
        int categoriaSocioId,
        bool activo = true,
        const QString& creadoEn = ""
        );

    Product(const QString& nombre, double precio);

    // Getters
    int id() const;
    QString nombre() const;
    double precio() const;
    int categoriaSocioId() const;
    bool activo() const;
    QString creadoEn() const;

private:
    int m_id;
    QString m_nombre;
    double m_precio;
    int m_categoriaSocioId;
    bool m_activo;
    QString m_creadoEn;
};
