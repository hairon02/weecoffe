#include <QCoreApplication>
#include <qdebug.h>
#include "../core/infrastructure/database/Database.h"

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);

    if (!Database::initialize("coffe.db")) {
        qFatal("No se pudo abrir la base de datos");
    }

    return app.exec();
}
