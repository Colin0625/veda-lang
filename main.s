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
  movq %rax, %r15


  movq $buffer, %rdi
  movq %rax, %rsi
  call .print_str
  call .print_newline



  
  leaq buffer(%rip), %r14
  addq %r15, %r14

  movq $buffer, %rdi
  movq %r14, %rsi
  call .next_token

  leaq buffer(%rip), %rsi
  
  movq %rdx, %rdi
  movq %r14, %rsi
  call .next_token
  

  movq %rax, %rdi
  call .exit_with_code

  call .exit


.section .bss
buffer:
  .skip SOURCE_CAPACITY

source_file_name:
  .skip 8

output_fd:
  .skip 8

input_file_length:
  .skip 8




