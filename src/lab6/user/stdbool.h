#ifndef __STDBOOL_H__
#define __STDBOOL_H__

#define __bool_true_false_are_defined 1

#ifndef __cplusplus

typedef enum {
    false = 0,
    true = 1
} bool;

#endif

#endif
