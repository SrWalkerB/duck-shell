#pragma once
#include <QtGlobal>
#include <atomic>
#include <string>

// Copia arquivos e pastas guardando a data e as permissões, com andamento e com como parar no meio.
struct Copy {
    std::atomic<qint64> total = 0, done = 0; // em bytes
    std::atomic<bool> stop = false;
    bool far = false; // outro disco: grava aos poucos, para o andamento não correr na frente do pendrive
    static qint64 weigh(const std::string &path);
    int tree(const std::string &from, const std::string &to); // 0 ou o número do erro; ECANCELED se pararam. "to" não pode existir
private:
    int file(const std::string &from, const std::string &to, const struct stat &s);
};
