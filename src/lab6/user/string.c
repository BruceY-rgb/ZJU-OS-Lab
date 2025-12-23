#include "string.h"
#include "stdint.h"

int64_t strlen(const char *str) {
    int64_t len = 0;
    while (*str++)
        len++;
    return len;
}