.section .text
.global _start
_start:
  subq $8, %rsp
  call main
  movq %rax, %rdi
  movq $60, %rax
  syscall
main:
  movq $85, %rax
  movq %rax, %rdi
  movq $60, %rax
  syscall
