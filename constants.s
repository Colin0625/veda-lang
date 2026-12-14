.section .rodata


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


keyword_return:
  .ascii "return"
.equ KEYWORD_RETURN_LEN, . - keyword_return

keyword_if:
  .ascii "if"
.equ KEYWORD_IF_LEN, . - keyword_if





.equ TOKEN_RETURN, 0
.equ TOKEN_EOF, 1







invalid_syntax_msg:
  .ascii "invalid syntax"
.equ INVALID_SYNTAX_MSG_LENGTH, . - invalid_syntax_msg








