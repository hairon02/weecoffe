#pragma once
#include <QSqlDatabase>

class Database
{
public:
    static bool initialize(const QString& path);
    static QSqlDatabase connection();
};
