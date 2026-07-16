#if defined _NEWLAB_MYSQL_CONNECTION_INCLUDED
    #endinput
#endif
#define _NEWLAB_MYSQL_CONNECTION_INCLUDED

#include <a_mysql>

new MySQL:g_database = MYSQL_INVALID_HANDLE;

Database_Init()
{
    g_database = mysql_connect("127.0.0.1", "root", "", "newlab_city");
    if (g_database == MYSQL_INVALID_HANDLE || mysql_errno(g_database) != 0)
    {
        print("NEWLAB: MySQL connection failed. Server remains offline for accounts.");
        return 0;
    }
    mysql_tquery(g_database, "SELECT 1", "OnNewlabDatabaseReady");
    return 1;
}

Database_Destroy()
{
    if (g_database != MYSQL_INVALID_HANDLE)
    {
        mysql_close(g_database);
        g_database = MYSQL_INVALID_HANDLE;
    }
    return 1;
}

forward OnNewlabDatabaseReady();
public OnNewlabDatabaseReady()
{
    print("NEWLAB: MySQL connected to XAMPP database newlab_city.");
    return 1;
}
