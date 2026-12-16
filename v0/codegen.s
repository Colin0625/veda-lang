.include "constants.s"

.section .text
.global .emit
.global .emit_header
.global .emit_integer
.global .emit_exit
.global .emit_function_header
.global .emit_ret



# .emit
# Input:
#   %rdi = string address
#   %rsi = string length
#
# Output:
#   %rax = bytes written or negative error code
.emit:
  movq %rsi, %rdx
  movq %rdi, %rsi
  movq output_fd(%rip), %rdi
  movq $1, %rax
  syscall
  cmpq $0, %rax
  jl .syntax_error
  ret


.emit_header:
  leaq asm_header(%rip), %rdi
  movq $ASM_HEADER_LEN, %rsi
  jmp .emit

.emit_exit:
  leaq asm_exit(%rip), %rdi
  movq $ASM_EXIT_LEN, %rsi
  jmp .emit

.emit_ret:
  leaq asm_ret(%rip), %rdi
  movq $ASM_RET_LEN, %rsi
  jmp .emit


# .emit_integer
# Input:
#   %rdi = integer value
#
# Generates:
#   movq $<integer>, %rax
.emit_integer:
  pushq %r12

  movq %rdi, %r12

  # Emit instruction prefix
  leaq asm_integer_prefix(%rip), %rdi
  movq $ASM_INTEGER_PREFIX_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  # Emit instruction suffix
  leaq asm_integer_suffix(%rip), %rdi
  movq $ASM_INTEGER_SUFFIX_LEN, %rsi
  call .emit

  popq %r12
  ret


# .emit_function_header
# Input:
#   %rdi = function name address
#   %rsi = function name length
#   
# Output:
#   None:
.emit_function_header:
  subq $8, %rsp

  leaq asm_function_suffix(%rip), %rdi
  movq $ASM_FUNCTION_SUFFIX_LEN, %rsi
  call .emit

  addq $8, %rsp
  ret






.section .rodata
asm_header:
  .ascii ".section .text\n"
  .ascii ".global _start\n"
  .ascii "_start:\n"
  .ascii "  subq $8, %rsp\n"
  .ascii "  call main\n"
  .ascii "  movq %rax, %rdi\n"
  .ascii "  movq $60, %rax\n"
  .ascii "  syscall\n"
.equ ASM_HEADER_LEN, . - asm_header

asm_integer_prefix:
  .ascii "  movq $"
.equ ASM_INTEGER_PREFIX_LEN, . - asm_integer_prefix

asm_integer_suffix:
  .ascii ", %rax\n"
.equ ASM_INTEGER_SUFFIX_LEN, . - asm_integer_suffix

asm_exit:
  .ascii "  movq %rax, %rdi\n"
  .ascii "  movq $60, %rax\n"
  .ascii "  syscall\n"
.equ ASM_EXIT_LEN, . - asm_exit

asm_ret:
  .ascii "  ret\n"
.equ ASM_RET_LEN, . - asm_ret

asm_function_suffix:
  .ascii ":\n"
.equ ASM_FUNCTION_SUFFIX_LEN, . - asm_function_suffix

.section .data
integer_buffer:
  .skip 1024
