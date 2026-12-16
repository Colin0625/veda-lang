.include "constants.s"

.section .text
.global _start
.global output_fd

_start:
  movq %rsp, %rdi
  call .check_cl_arguments


  movq %rdx, %rdi             # save pointer to first command line argument
  movq $file_buffer, %rsi
  movq $source_file_name, %rdx
  call .load_source
  movq %rax, input_file_length(%rip)
  movq %rax, %r15


  movq $file_buffer, %rdi
  movq %rax, %rsi
  call .print_str
  call .print_newline



  
  leaq file_buffer(%rip), %r14
  addq %r15, %r14

  movq $file_buffer, %rdx


  movq %rdx, %rdi
  movq %r14, %rsi
  call .parse_file


  call .exit


.section .bss

.balign 8
output_fd:
  .skip 8

file_buffer:
  .skip SOURCE_CAPACITY

source_file_name:
  .skip 8

input_file_length:
  .skip 8




