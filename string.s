.include "constants.s"

.section .text

.global .print_str
.global .print_newline



# .print_str
# Input:
#   %rdi = pointer to string
#   %rsi = size of string
#
# Output:
#   %rax = characters written?
#
# Clobbers:
#   None
.print_str:
  movq $SYS_WRITE, %rax       # write syscall
  movq %rsi, %rdx
  movq %rdi, %rsi
  movq $STDOUT, %rdi       # stdout
  syscall
  ret

# .print_newline
# Input:
#   None
# 
# Output:
#   None
#
# Clobbers
#   %rdi, %rsi, %rdx
.print_newline:
  movq $SYS_WRITE, %rax
  movq $STDOUT, %rdi
  movq $newline, %rsi
  movq $1, %rdx
  syscall
  ret



.section .rodata
newline:
  .ascii "\n"


  