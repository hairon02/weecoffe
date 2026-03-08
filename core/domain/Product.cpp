#include "Product.h"

Product::Product(
    int id,
    const QString& nombre,
    double precio,
    int categoriaSocioId,
    bool activo,
    const QString& creadoEn
    )
    : m_id(id),
    m_nombre(nombre),
    m_precio(precio),
    m_categoriaSocioId(categoriaSocioId),
    m_activo(activo),
    m_creadoEn(creadoEn)
{
    if (nombre.isEmpty())
        throw std::invalid_argument("El nombre no puede estar vacío");

    if (precio < 0)
        throw std::invalid_argument("El precio no puede ser negativo");
}

Product::Product(const QString& nombre, double precio)
    : m_id(0), m_nombre(nombre), m_precio(precio), m_categoriaSocioId(0), m_activo(true), m_creadoEn("")
{
    if (nombre.isEmpty())
        throw std::invalid_argument("El nombre no puede estar vacío");

    if (precio < 0)
        throw std::invalid_argument("El precio no puede ser negativo");
}

int Product::id() const { return m_id; }
QString Product::nombre() const { return m_nombre; }
double Product::precio() const { return m_precio; }
int Product::categoriaSocioId() const { return m_categoriaSocioId; }
bool Product::activo() const { return m_activo; }
QString Product::creadoEn() const { return m_creadoEn; }
