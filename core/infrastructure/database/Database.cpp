#include "Database.h"
#include <QSqlError>
#include <QSqlQuery>
#include <QDebug>
#include <QFile>

bool Database::initialize(const QString& path)
{
    QSqlDatabase db = QSqlDatabase::addDatabase("QSQLITE");
    db.setDatabaseName(path);

    if (!db.open()) {
        qDebug() << "DB error:" << db.lastError().text();
        return false;
    }

    // activar foreign keys
    QSqlQuery pragma("PRAGMA foreign_keys = ON;");

    return true;
}

QSqlDatabase Database::connection()
{
    return QSqlDatabase::database();
}
