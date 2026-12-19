.section .rodata

# constants
.equ SYS_READ,  0
.equ SYS_WRITE, 1
.equ SYS_OPEN,  2
.equ SYS_CLOSE, 3
.equ SYS_EXIT,  60

.equ STDIN,  0
.equ STDOUT, 1
.equ STDERR, 2

.equ O_RDONLY, 0

.equ EXIT_SUCCESS, 0
.equ EXIT_FAILURE, 1

.equ SOURCE_CAPACITY, 4096
















# keywords
keyword_return:
  .ascii "return"
.equ KEYWORD_RETURN_LEN, . - keyword_return

keyword_if:
  .ascii "if"
.equ KEYWORD_IF_LEN, . - keyword_if

keyword_function_declaration:
  .ascii "fn"
.equ KEYWORD_FUNCTION_DECLARATION_LEN, . - keyword_function_declaration

keyword_let:
  .ascii "let"
.equ KEYWORD_LET_LEN, . - keyword_let

comparator_equal:
  .ascii "=="
.equ COMPARATOR_EQUAL, . - comparator_equal



# tokens
.equ TOKEN_RETURN, 0
.equ TOKEN_IF, 1
.equ TOKEN_EOF, 2
.equ TOKEN_SEMICOLON, 3
.equ TOKEN_INTEGER, 4
.equ TOKEN_FUNCTION_DECLARATION, 5
.equ TOKEN_IDENTIFIER, 6
.equ TOKEN_OPEN_PAREN, 7
.equ TOKEN_CLOSE_PAREN, 8
.equ TOKEN_OPEN_CURLY, 9
.equ TOKEN_CLOSE_CURLY, 10
.equ TOKEN_ADD_OP, 11
.equ TOKEN_SUB_OP, 12
.equ TOKEN_MLT_OP, 13
.equ TOKEN_DIV_OP, 14
.equ TOKEN_LET, 15
.equ TOKEN_ASSIGN, 16



# delimiters
delim_space:
  .ascii " "
delim_semicolon:
  .ascii ";"
delim_newline:
  .ascii "\n"
delim_tab:
  .ascii "  "
newline:
  .ascii "\n"
delim_open_paren:
  .ascii "("
delim_close_paren:
  .ascii ")"
delim_open_curly:
  .ascii "{"
delim_close_curly:
  .ascii "}"
add_op:
  .ascii "+"
sub_op:
  .ascii "-"
mlt_op:
  .ascii "*"
div_op:
  .ascii "/"
assign:
  .ascii "="


# strings

invalid_syntax_msg:
  .ascii "invalid syntax"
.equ INVALID_SYNTAX_MSG_LENGTH, . - invalid_syntax_msg








