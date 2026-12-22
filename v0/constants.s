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

.equ SOURCE_CAPACITY, 1048576
















# keywords
keyword_return:
  .ascii "return"
.equ KEYWORD_RETURN_LEN, . - keyword_return

keyword_if:
  .ascii "if"
.equ KEYWORD_IF_LEN, . - keyword_if

keyword_else:
  .ascii "else"
.equ KEYWORD_ELSE_LEN, . - keyword_else

keyword_while:
  .ascii "while"
.equ KEYWORD_WHILE_LEN, . - keyword_while

keyword_function_declaration:
  .ascii "fn"
.equ KEYWORD_FUNCTION_DECLARATION_LEN, . - keyword_function_declaration

keyword_let:
  .ascii "let"
.equ KEYWORD_LET_LEN, . - keyword_let

keyword_addr:
  .ascii "addr"
.equ KEYWORD_ADDR_LEN, . - keyword_addr

keyword_load_64:
  .ascii "load64"
.equ KEYWORD_LOAD_64_LEN, . - keyword_load_64

keyword_store_64:
  .ascii "store64"
.equ KEYWORD_STORE_64_LEN, . - keyword_store_64

keyword_load_8:
  .ascii "load8"
.equ KEYWORD_LOAD_8_LEN, . - keyword_load_8

keyword_store_8:
  .ascii "store8"
.equ KEYWORD_STORE_8_LEN, . - keyword_store_8

keyword_syscall:
  .ascii "syscall"
.equ KEYWORD_SYSCALL_LEN, . - keyword_syscall

keyword_comment:
  .ascii "//"
.equ KEYWORD_COMMENT_LEN, . - keyword_comment

comparator_equal:
  .ascii "=="
.equ COMPARATOR_EQUAL_LEN, . - comparator_equal

comparator_not_equal:
  .ascii "!="
.equ COMPARATOR_NOT_EQUAL_LEN, . - comparator_not_equal

comparator_less_equal:
  .ascii "<="
.equ COMPARATOR_LESS_EQUAL_LEN, . - comparator_less_equal

comparator_greater_equal:
  .ascii ">="
.equ COMPARATOR_GREATER_EQUAL_LEN, . - comparator_greater_equal

comparator_less:
  .ascii "<"
.equ COMPARATOR_LESS_LEN, . - comparator_less

comparator_greater:
  .ascii ">"
.equ COMPARATOR_GREATER_LEN, . - comparator_greater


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
.equ TOKEN_EQUAL, 17
.equ TOKEN_NOT_EQUAL, 18
.equ TOKEN_LESS_EQUAL, 19
.equ TOKEN_GREATER_EQUAL, 20
.equ TOKEN_LESS, 21
.equ TOKEN_GREATER, 22
.equ TOKEN_NOT, 23
.equ TOKEN_ELSE, 24
.equ TOKEN_WHILE, 25
.equ TOKEN_COMMA, 26
.equ TOKEN_ADDR, 27
.equ TOKEN_LOAD_64, 28
.equ TOKEN_STORE_64, 29
.equ TOKEN_LOAD_8, 30
.equ TOKEN_STORE_8, 31
.equ TOKEN_SYSCALL, 32
.equ TOKEN_STRING, 33



# delimiters
delim_space:
  .ascii " "
delim_semicolon:
  .ascii ";"
delim_newline:
  .ascii "\n"
delim_tab:
  .ascii "\t"
delim_comma:
  .ascii ","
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
delim_quote:
  .ascii "\""
delim_backslash:
  .ascii "\\"
delim_forwardslash:
  .ascii "/"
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
less_than:
  .ascii "<"
greater_than:
  .ascii ">"
not_operator:
  .ascii "!"


# strings

invalid_syntax_msg:
  .ascii "invalid syntax"
.equ INVALID_SYNTAX_MSG_LENGTH, . - invalid_syntax_msg








