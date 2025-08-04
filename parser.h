#ifndef PARSER_H
#define PARSER_H

#include <stdbool.h>
#include "ast.h"

void init_parser();
ast_t* parse();

#endif
