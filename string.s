.include "constants.s"

.section .text

.global .print_str
.global .print_newline
.global .str_len
.global .compare_strs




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

  
# .str_len
# Input:
#   %rdi = pointer to string
#
# Output:
#   %rax = length of string
#
# Clobbers:
#   None
.str_len:
  xorq %rax, %rax     # set %rax to 0
str_len_loop:
  cmpb $0, (%rdi, %rax, 1)
  je end_str_len_loop
  incq %rax
  jmp str_len_loop
end_str_len_loop:
  ret




# .compare_strs
# Input:
#   %rdi = pointer to first string
#   %rsi = pointer to second string
#   %rdx = length to compare
#
# Output:
#   %al = T/F output
#
# Clobbers:
#   %rax, %rdi, %rsi, %rdx, %r8
.compare_strs:
  xorq %r8, %r8

compare_str_loop:
  cmpq %r8, %rdx
  je end_compare_str_loop_true
  movb (%rdi, %r8, 1), %r10b
  cmpb %r10b, (%rsi, %r8, 1)
  jne end_compare_str_loop_false
  incq %r8
  jmp compare_str_loop

end_compare_str_loop_false:
  movq $0, %rax
  ret

end_compare_str_loop_true:
  movq $1, %rax
  ret
















.section .rodata
newline:
  .ascii "\n"





