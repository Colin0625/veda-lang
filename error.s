.include "constants.s"

.section .text

.global .exit_error
.global .exit
.global .exit_with_code
.global .syntax_error

.exit_error:
  movq $SYS_EXIT, %rax
  movq $EXIT_FAILURE, %rdi
  syscall

.exit:  
  # exit the program
  movq $SYS_EXIT, %rax      # exit syscall
  movq $EXIT_SUCCESS, %rdi       # set exit code to 0
  syscall


.exit_with_code:
  movq $SYS_EXIT, %rax
  syscall

.syntax_error:
  movq $invalid_syntax_msg, %rdi
  movq $INVALID_SYNTAX_MSG_LENGTH, %rsi
  call .print_str
  call .print_newline
  call .exit_error
