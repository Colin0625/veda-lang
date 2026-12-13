.include "constants.s"

.section .text

.global .exit_error
.global .exit
.global .exit_with_code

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
