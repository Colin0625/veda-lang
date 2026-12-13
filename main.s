.include "constants.s"

.section .text
.global _start

_start:
  movq %rsp, %rdi
  call .check_cl_arguments

  movq %rdx, %rdi             # save pointer to first command line argument
  movq $buffer, %rsi
  movq $source_file_name, %rdx
  call .load_source
  movq %rax, input_file_length(%rip)

  movq $buffer, %rdi
  movq %rax, %rsi
  call .print_str
  call .print_newline

  jmp .exit


.section .bss
buffer:
  .skip SOURCE_CAPACITY

source_file_name:
  .skip 8

output_fd:
  .skip 8

input_file_length:
  .skip 8




