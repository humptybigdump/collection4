#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "anchors.h"
#include "follow.h"
#include "lexer.h"
#include "parser.h"
#include "token_multi_set.h"

/**
 * True when there was any parse error.
 */
static bool had_error = false;
/**
 * When this is set, the parser encountered an error and skips consume() calls
 * until a consume() call consumes the current token (which was expected anyway
 * or is part of the anchor set). The produced syntax tree will contain bogus
 * nodes.
 */
static bool in_error_mode = false;

static ast_t* parse_E(void);
static ast_t* parse_E_prime(ast_t *left);
static ast_t* parse_T(void);
static ast_t* parse_T_prime(ast_t *right);
static ast_t* parse_F(void);

static token_multi_set_t first_ETF     = {0}; /* First sets of E, T, F are all the same */
static token_multi_set_t first_E_prime = {0};
static token_multi_set_t first_T_prime = {0};

void init_parser(void)
{
	init_lexer();
	first_ETF     = init_token_multi_set(2, T_LPAREN, T_NUMBER);
	first_E_prime = init_token_multi_set(3, T_PLUS, T_MINUS, T_EOF);
	first_T_prime = init_token_multi_set(3, T_STAR, T_SLASH, T_EOF);
	next_token();
}

static const char *to_msg(token_type_t t) {
	switch (t) {
		case T_PLUS:   return "'+'";
		case T_MINUS:  return "'-'";
		case T_STAR:   return "'*'";
		case T_SLASH:  return "'/'";
		case T_LPAREN: return "'('";
		case T_RPAREN: return "')'";
		case T_NUMBER: return "number";
		case T_EOF:    return "end of input";
	}
	assert(false);
}

static const char* format_expected_msg(const token_multi_set_t *expected)
{
	static char msg_buffer[640*1024] = {0}; /* ought be enough for anybody */
	int n = sizeof(msg_buffer);
	int offs = 0;
	memset(msg_buffer, 0, n);

	offs += snprintf(msg_buffer+offs, n-offs, "expected  ");
	for (token_type_t type = 0; type <= T_EOF; ++type) {
		if (contains_token(expected, type)) {
			offs += snprintf(msg_buffer+offs, n-offs, "%s, ", to_msg(type));
		}
	}
	msg_buffer[offs-2] = '\0'; /* Cut off trailing ', ' */

	return msg_buffer;
}

static void error(const token_multi_set_t *expected)
{
	position_t err_pos = token.position;
	const char *msg = format_expected_msg(expected);
	assert(err_pos.column > 0);
	fprintf(stderr, "%*s^\nparse error: %s\n\n", (int)err_pos.column-1, "", msg);
	had_error = true;
}

static void guard(const token_multi_set_t *expected)
{
	add_many_anchors(expected);
	bool skipped_any = skip_until_anchor();
	remove_many_anchors(expected);
	if (!in_error_mode && (skipped_any || !contains_token(expected, token.type))) {
		in_error_mode = true;
		error(expected);
	}
}

static void consume(token_type_t type) {
	if (token.type == type) {
		in_error_mode = false;
		next_token();
	} else {
		/* When we never consume anything on mismatch and assume that a prior expect
		 * call entered error mode. */
		assert(in_error_mode);
	}
}

static void expect(token_type_t type)
{
	token_multi_set_t tms = init_token_multi_set(1, type);
	guard(&tms);
	consume(type);
}

ast_t* parse(void)
{
	add_anchor(T_EOF);
	add_follow(T_EOF);
	ast_t *ast = parse_E();
	remove_anchor(T_EOF);
	remove_follow(T_EOF);
	expect(T_EOF);
	if (had_error) {
		exit(EXIT_FAILURE);
	}
	return ast;
}

static ast_t* parse_E(void)
{
	add_many_anchors(&first_E_prime);
	add_many_follows(&first_E_prime);
	ast_t *left = parse_T();
	remove_many_anchors(&first_E_prime);
	remove_many_follows(&first_E_prime);
	return parse_E_prime(left);
}

static ast_t* parse_T(void)
{
	add_many_anchors(&first_T_prime);
	add_many_follows(&first_T_prime);
	ast_t *left = parse_F();
	remove_many_anchors(&first_T_prime);
	remove_many_follows(&first_T_prime);
	return parse_T_prime(left);
}

static ast_t* parse_F(void)
{
	guard(&first_ETF);
	switch (token.type) {
		case T_NUMBER: {
			ast_t *ast = new_ast_number(token.number_value);
			expect(T_NUMBER);
			return ast;
		}
		case T_LPAREN: {
			add_many_anchors(&first_ETF);
			add_many_follows(&first_ETF);
			add_anchor(T_RPAREN);
			expect(T_LPAREN);
			remove_many_anchors(&first_ETF);
			remove_many_follows(&first_ETF);
			add_follow(T_RPAREN);
			ast_t *ast = parse_E();
			remove_anchor(T_RPAREN);
			remove_follow(T_RPAREN);
			expect(T_RPAREN);
			return ast;
		}
		default:
			/* Only relevant in case of an error */
			assert(in_error_mode);
			return NULL;
	}
}

static ast_t* parse_E_prime(ast_t *left)
{
	token_multi_set_t expected = get_follow();
	add_token_multi_set(&expected, &first_E_prime);
	remove_token(&expected, T_EOF); /* We need the eof-free first set */
	guard(&expected);
	switch (token.type) {
		case T_PLUS: {
			add_many_anchors(&first_ETF);
			add_many_follows(&first_ETF);
			add_many_anchors(&first_E_prime);
			expect(T_PLUS);
			remove_many_anchors(&first_ETF);
			remove_many_follows(&first_ETF);
			add_many_follows(&first_E_prime);
			ast_t *right = parse_T();
			remove_many_anchors(&first_E_prime);
			remove_many_follows(&first_E_prime);
			ast_t *ast = new_ast_add(left, right);
			return parse_E_prime(ast);
		}
		case T_MINUS: {
			add_many_anchors(&first_ETF);
			add_many_follows(&first_ETF);
			add_many_anchors(&first_E_prime);
			expect(T_MINUS);
			remove_many_anchors(&first_ETF);
			remove_many_follows(&first_ETF);
			add_many_follows(&first_E_prime);
			ast_t *right = parse_T();
			remove_many_anchors(&first_E_prime);
			remove_many_follows(&first_E_prime);
			ast_t *ast = new_ast_sub(left, right);
			return parse_E_prime(ast);
		}
		case T_EOF:
		case T_RPAREN:
			return left;
		default:
			/* Only relevant in case of an error */
			assert(in_error_mode);
			return NULL;
	}
}

static ast_t* parse_T_prime(ast_t *left)
{
	token_multi_set_t expected = get_follow();
	add_token_multi_set(&expected, &first_T_prime);
	remove_token(&expected, T_EOF); /* We need the eof-free first set */
	guard(&expected);
	switch (token.type) {
		case T_STAR: {
			add_many_anchors(&first_ETF);
			add_many_follows(&first_ETF);
			add_many_anchors(&first_T_prime);
			expect(T_STAR);
			remove_many_anchors(&first_ETF);
			remove_many_follows(&first_ETF);
			add_many_follows(&first_T_prime);
			ast_t *right = parse_F();
			remove_many_anchors(&first_T_prime);
			remove_many_follows(&first_T_prime);
			ast_t *ast = new_ast_mul(left, right);
			return parse_T_prime(ast);
		}
		case T_SLASH: {
			add_many_anchors(&first_ETF);
			add_many_follows(&first_ETF);
			add_many_anchors(&first_T_prime);
			expect(T_SLASH);
			remove_many_anchors(&first_ETF);
			remove_many_follows(&first_ETF);
			add_many_follows(&first_T_prime);
			ast_t *right = parse_F();
			remove_many_anchors(&first_T_prime);
			remove_many_follows(&first_T_prime);
			ast_t *ast = new_ast_div(left, right);
			return parse_T_prime(ast);
		}
		case T_EOF:
		case T_RPAREN:
		case T_PLUS:
		case T_MINUS:
			return left;
		default:
			/* Only relevant in case of an error */
			assert(in_error_mode);
			return NULL;
	}
}
