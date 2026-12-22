.include "constants.s"

.section .text
.global .emit
.global .emit_header
.global .emit_integer
.global .emit_exit
.global .emit_function_header
.global .emit_function_epilogue
.global .emit_ret
.global .emit_push
.global .emit_pop
.global .emit_pop_rax
.global .emit_pop_rdi
.global .emit_pop_rsi
.global .emit_pop_rdx
.global .emit_pop_r10
.global .emit_pop_r8
.global .emit_pop_r9
.global .emit_add
.global .emit_sub
.global .emit_mlt
.global .emit_div
.global .emit_operator
.global .emit_variable_declaration
.global .emit_add_rsp
.global .emit_load_variable
.global .emit_load_variable_address
.global .emit_store_variable
.global .emit_comparator
.global .emit_if_jump
.global .emit_if_end_jump
.global .emit_else_tag
.global .emit_end_tag
.global .emit_while_loop_start_tag
.global .emit_while_loop_condition_check
.global .emit_while_loop_start_jump
.global .emit_while_loop_end_tag
.global .emit_function_call
.global .emit_load8
.global .emit_store8
.global .emit_load64
.global .emit_store64
.global .emit_mov_to_rdi
.global .emit_mov_to_rsi
.global .emit_mov_to_rdx
.global .emit_mov_to_r8
.global .emit_mov_to_r9
.global .emit_mov_to_r10
.global .emit_syscall
.global .emit_string_pointer
.global .emit_string_storage
.global .emit_rodata_section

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



# .emit_variable_declaration
# Input:
#   %rdi = value of right side
.emit_variable_declaration:
  call .emit_integer
  jmp .emit_push










# .emit_function_header
# Input:
#   %rdi = function name address
#   %rsi = function name length
#   
# Output:
#   None:
.emit_function_header:
  subq $8, %rsp
  call .emit
  leaq asm_function_prologue(%rip), %rdi
  movq $ASM_FUNCTION_PROLOGUE_LEN, %rsi
  addq $8, %rsp
  jmp .emit



# .emit_function_epilogue
# Input:
#   None
.emit_function_epilogue:
  leaq asm_function_epilogue(%rip), %rdi
  movq $ASM_FUNCTION_EPILOGUE_LEN, %rsi
  jmp .emit



# .emit_push
# Input:
#   None
.emit_push:
  leaq asm_push(%rip), %rdi
  movq $ASM_PUSH_LEN, %rsi
  jmp .emit


# .emit_pop
# Input:
#   None
.emit_pop:
  leaq asm_pop(%rip), %rdi
  movq $ASM_POP_LEN, %rsi
  jmp .emit

# .emit_pop_rax 
.emit_pop_rax:
  leaq asm_pop_rax(%rip), %rdi
  movq $ASM_POP_RAX_LEN, %rsi
  jmp .emit

# .emit_pop_rdi
.emit_pop_rdi:
  leaq asm_pop_rdi(%rip), %rdi
  movq $ASM_POP_RDI_LEN, %rsi
  jmp .emit

# .emit_pop_rsi
.emit_pop_rsi:
  leaq asm_pop_rsi(%rip), %rdi
  movq $ASM_POP_RSI_LEN, %rsi
  jmp .emit

# .emit_pop_rdx
.emit_pop_rdx:
  leaq asm_pop_rdx(%rip), %rdi
  movq $ASM_POP_RDX_LEN, %rsi
  jmp .emit

# .emit_pop_r10
.emit_pop_r10:
  leaq asm_pop_r10(%rip), %rdi
  movq $ASM_POP_R10_LEN, %rsi
  jmp .emit

# .emit_pop_r9
.emit_pop_r9:
  leaq asm_pop_r9(%rip), %rdi
  movq $ASM_POP_R9_LEN, %rsi
  jmp .emit

# .emit_pop_r8
.emit_pop_r8:
  leaq asm_pop_r8(%rip), %rdi
  movq $ASM_POP_R8_LEN, %rsi
  jmp .emit


# .emit_add
# Input:
#   None
.emit_add:
  leaq asm_add(%rip), %rdi
  movq $ASM_ADD_LEN, %rsi
  jmp .emit


# .emit_sub
# Input:
#   None
.emit_sub:
  leaq asm_sub(%rip), %rdi
  movq $ASM_SUB_LEN, %rsi
  jmp .emit


# .emit_mlt
# Input:
#   None
.emit_mlt:
  leaq asm_mlt(%rip), %rdi
  movq $ASM_MLT_LEN, %rsi
  jmp .emit



# .emit_div
# Input:
#   None
.emit_div:
  leaq asm_div(%rip), %rdi
  movq $ASM_DIV_LEN, %rsi
  jmp .emit



# .emit_operator
# Input:
#   %rdi = Operator in token form
.emit_operator:
  cmpq $TOKEN_ADD_OP, %rdi
  je .emit_add
  cmpq $TOKEN_SUB_OP, %rdi
  je .emit_sub
  cmpq $TOKEN_MLT_OP, %rdi
  je .emit_mlt
  cmpq $TOKEN_DIV_OP, %rdi
  je .emit_div

  call .syntax_error




# .emit_add_rsp
# Input:
#   %rdi = offset of rsp
.emit_add_rsp:
  pushq %r12
  movq %rdi, %r12
  movq $asm_add_rsp_prologue, %rdi
  movq $ASM_ADD_RSP_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_add_rsp_epilogue, %rdi
  movq $ASM_ADD_RSP_EPILOGUE_LEN, %rsi
  call .emit
  popq %r12
  ret


# .emit_load_variable
# Input:
#   %rdi = %rbp stack offset
.emit_load_variable:
  pushq %r12
  movq %rdi, %r12

  movq $asm_load_variable_prologue, %rdi
  movq $ASM_LOAD_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_load_variable_epilogue, %rdi
  movq $ASM_LOAD_VARIABLE_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret

# .emit_load_variable
# Input:
#   %rdi = %rbp stack offset
.emit_load_variable_address:
  pushq %r12
  movq %rdi, %r12

  movq $asm_load_variable_address_prologue, %rdi
  movq $ASM_LOAD_VARIABLE_ADDRESS_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_load_variable_epilogue, %rdi
  movq $ASM_LOAD_VARIABLE_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret


# .emit_store_variable
# Input:
#   %rdi = %rbp stack offset
.emit_store_variable:
  pushq %r12
  movq %rdi, %r12

  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_store_variable_epilogue, %rdi
  movq $ASM_STORE_VARIABLE_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret



# .emit_comparator
# Input:
#   %rdi = comparator to emit in token form
.emit_comparator:
  pushq %r12
  movq %rdi, %r12

  movq $asm_comparator_prologue, %rdi
  movq $ASM_COMPARATOR_PROLOGUE_LEN, %rsi
  call .emit

emit_comparator_check_equal:
  cmpq $TOKEN_EQUAL, %r12
  jne emit_comparator_check_not_equal
  movq $asm_sete, %rdi
  movq $ASM_SETE_LEN, %rsi
  call .emit
  jmp emit_comparator_end

emit_comparator_check_not_equal:
  cmpq $TOKEN_NOT_EQUAL, %r12
  jne emit_comparator_check_less_equal
  movq $asm_setne, %rdi
  movq $ASM_SETNE_LEN, %rsi
  call .emit
  jmp emit_comparator_end

emit_comparator_check_less_equal:
  cmpq $TOKEN_LESS_EQUAL, %r12
  jne emit_comparator_check_greater_equal
  movq $asm_setle, %rdi
  movq $ASM_SETLE_LEN, %rsi
  call .emit
  jmp emit_comparator_end

emit_comparator_check_greater_equal:
  cmpq $TOKEN_GREATER_EQUAL, %r12
  jne emit_comparator_check_less
  movq $asm_setge, %rdi
  movq $ASM_SETGE_LEN, %rsi
  call .emit
  jmp emit_comparator_end

emit_comparator_check_less:
  cmpq $TOKEN_LESS, %r12
  jne emit_comparator_check_greater
  movq $asm_setl, %rdi
  movq $ASM_SETL_LEN, %rsi
  call .emit
  jmp emit_comparator_end

emit_comparator_check_greater:
  cmpq $TOKEN_GREATER, %r12
  jne .syntax_error
  movq $asm_setg, %rdi
  movq $ASM_SETG_LEN, %rsi
  call .emit
  jmp emit_comparator_end
  
emit_comparator_end:
  movq $asm_comparator_epilogue, %rdi
  movq $ASM_COMPARATOR_EPILOGUE_LEN, %rsi
  call .emit
  popq %r12
  ret



# .emit_if_jump
# Input:
#   %rdi = if statement count
.emit_if_jump:
  pushq %r12
  movq %rdi, %r12

  movq $asm_if_jump_prologue, %rdi
  movq $ASM_IF_JUMP_PROLOGUE_LEN, %rsi
  call .emit


  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $newline, %rdi
  movq $1, %rsi
  call .emit

  popq %r12
  ret
  

# .emit_if_end_jump
# Input:
#   %rdi = if statement count
.emit_if_end_jump:
  pushq %r12
  movq %rdi, %r12

  movq $asm_if_end_jump_prologue, %rdi
  movq $ASM_IF_END_JUMP_PROLOGUE_LEN, %rsi
  call .emit

  
  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $newline, %rdi
  movq $1, %rsi
  call .emit

  popq %r12
  ret


# .emit_else_tag
# Input:
#   %rdi = if statement count
.emit_else_tag:
  pushq %r12
  movq %rdi, %r12

  movq $asm_else_tag_prologue, %rdi
  movq $ASM_ELSE_TAG_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_tag_epilogue, %rdi
  movq $ASM_TAG_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret


# .emit_end_tag
# Input:
#   %rdi = if statement count
.emit_end_tag:
  pushq %r12
  movq %rdi, %r12

  movq $asm_end_tag_prologue, %rdi
  movq $ASM_END_TAG_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_tag_epilogue, %rdi
  movq $ASM_TAG_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret


# .emit_while_loop_start_tag
# Input:
#   %rdi = while loop count
.emit_while_loop_start_tag:
  pushq %r12
  movq %rdi, %r12

  movq $asm_while_loop_start_tag_prologue, %rdi
  movq $ASM_WHILE_LOOP_START_TAG_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_tag_epilogue, %rdi
  movq $ASM_TAG_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret


# .emit_while_loop_end_tag
# Input:
#   %rdi = while loop count
.emit_while_loop_end_tag:
  pushq %r12
  movq %rdi, %r12

  movq $asm_while_loop_end_tag_prologue, %rdi
  movq $ASM_WHILE_LOOP_END_TAG_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_tag_epilogue, %rdi
  movq $ASM_TAG_EPILOGUE_LEN, %rsi
  call .emit

  popq %r12
  ret


# .emit_while_loop_condition_check
# Input:
#   %rdi = while loop count
.emit_while_loop_condition_check:
  pushq %r12
  movq %rdi, %r12
  
  movq $asm_while_loop_condition_check_prologue, %rdi
  movq $ASM_WHILE_LOOP_CONDITION_CHECK_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $newline, %rdi
  movq $1, %rsi
  call .emit

  popq %r12
  ret



# .emit_while_loop_start_jump
# Input:
#   %rdi = while loop count
.emit_while_loop_start_jump:
  pushq %r12
  movq %rdi, %r12
  
  movq $asm_while_loop_start_jump_prologue, %rdi
  movq $ASM_WHILE_LOOP_START_JUMP_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $newline, %rdi
  movq $1, %rsi
  call .emit

  popq %r12
  ret




# .emit_function_call
# Input:
#   %rdi = function name start
#   %rsi = function name length
.emit_function_call:
  pushq %r12
  pushq %r13
  subq $8, %rsp

  movq %rdi, %r12
  movq %rsi, %r13

  movq $asm_function_call_prologue, %rdi
  movq $ASM_FUNCTION_CALL_PROLOGUE_LEN, %rsi
  call .emit

  movq %r12, %rdi
  movq %r13, %rsi
  call .emit

  movq $newline, %rdi
  movq $1, %rsi
  call .emit

  addq $8, %rsp
  popq %r13
  popq %r12
  ret


# .emit_load8
.emit_load8:
  subq $8, %rsp
  movq $asm_load8, %rdi
  movq $ASM_LOAD8_LEN, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_store8
.emit_store8:
  subq $8, %rsp
  movq $asm_store8, %rdi
  movq $ASM_STORE8_LEN, %rsi
  call .emit
  addq $8, %rsp
  ret


# .emit_load64
.emit_load64:
  subq $8, %rsp
  movq $asm_load64, %rdi
  movq $ASM_LOAD64_LEN, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_store64
.emit_store64:
  subq $8, %rsp
  movq $asm_store64, %rdi
  movq $ASM_STORE64_LEN, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_mov_to_rdi
.emit_mov_to_rdi:
  subq $8, %rsp
  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit
  movq $asm_rdi, %rdi
  movq $ASM_RDI_LEN, %rsi
  call .emit
  movq $newline, %rdi
  movq $1, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_mov_to_rsi
.emit_mov_to_rsi:
  subq $8, %rsp
  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit
  movq $asm_rsi, %rdi
  movq $ASM_RSI_LEN, %rsi
  call .emit
  movq $newline, %rdi
  movq $1, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_mov_to_rdx
.emit_mov_to_rdx:
  subq $8, %rsp
  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit
  movq $asm_rdx, %rdi
  movq $ASM_RDX_LEN, %rsi
  call .emit
  movq $newline, %rdi
  movq $1, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_mov_to_r8
.emit_mov_to_r8:
  subq $8, %rsp
  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit
  movq $asm_r8, %rdi
  movq $ASM_R8_LEN, %rsi
  call .emit
  movq $newline, %rdi
  movq $1, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_mov_to_r9
.emit_mov_to_r9:
  subq $8, %rsp
  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit
  movq $asm_r9, %rdi
  movq $ASM_R9_LEN, %rsi
  call .emit
  movq $newline, %rdi
  movq $1, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_mov_to_r10
.emit_mov_to_r10:
  subq $8, %rsp
  movq $asm_store_variable_prologue, %rdi
  movq $ASM_STORE_VARIABLE_PROLOGUE_LEN, %rsi
  call .emit
  movq $asm_r10, %rdi
  movq $ASM_R10_LEN, %rsi
  call .emit
  movq $newline, %rdi
  movq $1, %rsi
  call .emit
  addq $8, %rsp
  ret

# .emit_syscall
.emit_syscall:
  movq $asm_syscall, %rdi
  movq $ASM_SYSCALL_LEN, %rsi
  jmp .emit


# .emit_string_pointer
# Input:
#   %rdi = index of string in string table
.emit_string_pointer:
  pushq %r12
  movq %rdi, %r12
  movq $asm_string_pointer_prologue, %rdi
  movq $ASM_STRING_POINTER_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_integer_suffix, %rdi
  movq $ASM_INTEGER_SUFFIX_LEN, %rsi
  call .emit
  popq %r12
  ret


# .emit_rodata_section
.emit_rodata_section:
  movq $asm_rodata_section, %rdi
  movq $ASM_RODATA_SECTION_LEN, %rsi
  jmp .emit

# .emit_string_storage
# Input:
#   %rdi = index in string table
#   %rsi = string start
#   %rdx = string length
.emit_string_storage:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  movq %rsi, %r13
  movq %rdx, %r14

  movq $asm_string_storage_prologue, %rdi
  movq $ASM_STRING_STORAGE_PROLOGUE_LEN, %rsi
  call .emit

  # Convert integer to string
  movq %r12, %rdi
  leaq integer_buffer(%rip), %rsi
  call .int_to_str

  # Emit integer string
  movq %rax, %rdi
  movq %rdx, %rsi
  call .emit

  movq $asm_string_storage_middle, %rdi
  movq $ASM_STRING_STORAGE_MIDDLE_LEN, %rsi
  call .emit

  movq %r13, %rdi
  movq %r14, %rsi
  call .emit

  movq $asm_string_storage_epilogue, %rdi
  movq $ASM_STRING_STORAGE_EPILOGUE_LEN, %rsi
  call .emit

  popq %r14
  popq %r13
  popq %r12
  ret








.section .rodata
asm_header:
  .ascii ".section .text\n"
  .ascii ".global _start\n"
  .ascii "_start:\n"
  .ascii "  movq (%rsp), %rax\n"
  .ascii "  leaq 8(%rsp), %rcx\n"
  .ascii "  pushq %rax\n"
  .ascii "  pushq %rcx\n"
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

asm_function_prologue:
  .ascii ":\n"
  .ascii "  pushq %rbp\n"
  .ascii "  movq %rsp, %rbp\n"
.equ ASM_FUNCTION_PROLOGUE_LEN, . - asm_function_prologue

asm_function_epilogue:
  .ascii "  leave\n"
  .ascii "  ret\n"
.equ ASM_FUNCTION_EPILOGUE_LEN, . - asm_function_epilogue

asm_push:
  .ascii "  pushq %rax\n"
.equ ASM_PUSH_LEN, . - asm_push

asm_pop:
  .ascii "  popq %rcx\n"
.equ ASM_POP_LEN, . - asm_pop

asm_pop_rax:
  .ascii "  popq %rax\n"
.equ ASM_POP_RAX_LEN, . - asm_pop_rax

asm_pop_rdi:
  .ascii "  popq %rdi\n"
.equ ASM_POP_RDI_LEN, . - asm_pop_rdi

asm_pop_rsi:
  .ascii "  popq %rsi\n"
.equ ASM_POP_RSI_LEN, . - asm_pop_rsi

asm_pop_rdx:
  .ascii "  popq %rdx\n"
.equ ASM_POP_RDX_LEN, . - asm_pop_rdx

asm_pop_r8:
  .ascii "  popq %r8\n"
.equ ASM_POP_R8_LEN, . - asm_pop_r8

asm_pop_r9:
  .ascii "  popq %r9\n"
.equ ASM_POP_R9_LEN, . - asm_pop_r9

asm_pop_r10:
  .ascii "  popq %r10\n"
.equ ASM_POP_R10_LEN, . - asm_pop_r10

asm_add:
  .ascii "  addq %rcx, %rax\n"
.equ ASM_ADD_LEN, . - asm_add

asm_sub:
  .ascii "  subq %rax, %rcx\n"
  .ascii "  movq %rcx, %rax\n"
.equ ASM_SUB_LEN, . - asm_sub

asm_mlt:
  .ascii "  imulq %rcx, %rax\n"
.equ ASM_MLT_LEN, . - asm_mlt

asm_div:
  .ascii "  movq %rax, %rdi\n"
  .ascii "  movq %rcx, %rax\n"
  .ascii "  cqto\n"
  .ascii "  idivq %rdi\n"
.equ ASM_DIV_LEN, . - asm_div

asm_add_rsp_prologue:
  .ascii "  addq $"
.equ ASM_ADD_RSP_PROLOGUE_LEN, . - asm_add_rsp_prologue

asm_add_rsp_epilogue:
  .ascii ", %rsp\n"
.equ ASM_ADD_RSP_EPILOGUE_LEN, . - asm_add_rsp_epilogue

asm_load_variable_address_prologue:
  .ascii "  leaq "
.equ ASM_LOAD_VARIABLE_ADDRESS_PROLOGUE_LEN, . - asm_load_variable_address_prologue

asm_load_variable_prologue:
  .ascii "  movq "
.equ ASM_LOAD_VARIABLE_PROLOGUE_LEN, . - asm_load_variable_prologue

asm_load_variable_epilogue:
  .ascii "(%rbp), %rax\n"
.equ ASM_LOAD_VARIABLE_EPILOGUE_LEN, . - asm_load_variable_epilogue

asm_store_variable_prologue:
  .ascii "  movq %rax, "
.equ ASM_STORE_VARIABLE_PROLOGUE_LEN, . - asm_store_variable_prologue

asm_store_variable_epilogue:
  .ascii "(%rbp)\n"
.equ ASM_STORE_VARIABLE_EPILOGUE_LEN, . - asm_store_variable_epilogue

asm_rdi:
  .ascii "%rdi"
.equ ASM_RDI_LEN, . - asm_rdi

asm_rsi:
  .ascii "%rsi"
.equ ASM_RSI_LEN, . - asm_rsi

asm_rdx:
  .ascii "%rdx"
.equ ASM_RDX_LEN, . - asm_rdx

asm_r8:
  .ascii "%r8"
.equ ASM_R8_LEN, . - asm_r8

asm_r9:
  .ascii "%r9"
.equ ASM_R9_LEN, . - asm_r9

asm_r10:
  .ascii "%r10"
.equ ASM_R10_LEN, . - asm_r10

asm_comparator_prologue:
  .ascii "  cmpq %rax, %rcx\n"
  .ascii "  "
.equ ASM_COMPARATOR_PROLOGUE_LEN, . - asm_comparator_prologue

asm_comparator_epilogue:
  .ascii " %al\n"
  .ascii "  movzbq %al, %rax\n"
.equ ASM_COMPARATOR_EPILOGUE_LEN, . - asm_comparator_epilogue

asm_sete:
  .ascii "sete"
.equ ASM_SETE_LEN, . - asm_sete

asm_setne:
  .ascii "setne"
.equ ASM_SETNE_LEN, . - asm_setne

asm_setl:
  .ascii "setl"
.equ ASM_SETL_LEN, . - asm_setl

asm_setg:
  .ascii "setg"
.equ ASM_SETG_LEN, . - asm_setg

asm_setle:
  .ascii "setle"
.equ ASM_SETLE_LEN, . - asm_setle

asm_setge:
  .ascii "setge"
.equ ASM_SETGE_LEN, . - asm_setge

asm_if_jump_prologue:
  .ascii "  testq %rax, %rax\n"
  .ascii "  jz .else_branch_"
.equ ASM_IF_JUMP_PROLOGUE_LEN, . - asm_if_jump_prologue

asm_if_end_jump_prologue:
  .ascii "  jmp .end_branch_"
.equ ASM_IF_END_JUMP_PROLOGUE_LEN, . - asm_if_end_jump_prologue

asm_else_tag_prologue:
  .ascii ".else_branch_"
.equ ASM_ELSE_TAG_PROLOGUE_LEN, . - asm_else_tag_prologue

asm_tag_epilogue:
  .ascii ":\n"
.equ ASM_TAG_EPILOGUE_LEN, . - asm_tag_epilogue

asm_end_tag_prologue:
  .ascii ".end_branch_"
.equ ASM_END_TAG_PROLOGUE_LEN, . - asm_end_tag_prologue

asm_while_loop_start_tag_prologue:
  .ascii ".while_loop_start_"
.equ ASM_WHILE_LOOP_START_TAG_PROLOGUE_LEN, . - asm_while_loop_start_tag_prologue

asm_while_loop_condition_check_prologue:
  .ascii "  testq %rax, %rax\n"
  .ascii "  jz .while_loop_end_"
.equ ASM_WHILE_LOOP_CONDITION_CHECK_PROLOGUE_LEN, . -  asm_while_loop_condition_check_prologue

asm_while_loop_start_jump_prologue:
  .ascii "  jmp .while_loop_start_"
.equ ASM_WHILE_LOOP_START_JUMP_PROLOGUE_LEN, . - asm_while_loop_start_jump_prologue

asm_while_loop_end_jump_prologue:
  .ascii "  jmp .while_loop_end_"
.equ ASM_WHILE_LOOP_END_JUMP_PROLOGUE_LEN, . - asm_while_loop_end_jump_prologue

asm_while_loop_end_tag_prologue:
  .ascii ".while_loop_end_"
.equ ASM_WHILE_LOOP_END_TAG_PROLOGUE_LEN, . - asm_while_loop_end_tag_prologue

asm_function_call_prologue:
  .ascii "  call "
.equ ASM_FUNCTION_CALL_PROLOGUE_LEN, . - asm_function_call_prologue

asm_load8:
  .ascii "  movzbq (%rax), %rax\n"
.equ ASM_LOAD8_LEN, . - asm_load8

asm_store8:
  .ascii "  popq %rcx\n"
  .ascii "  movb %al, (%rcx)\n"
.equ ASM_STORE8_LEN, . - asm_store8

asm_load64:
  .ascii "  movq (%rax), %rax\n"
.equ ASM_LOAD64_LEN, . - asm_load64

asm_store64:
  .ascii "  popq %rcx\n"
  .ascii "  movq %rax, (%rcx)\n"
.equ ASM_STORE64_LEN, . - asm_store64

asm_syscall:
  .ascii "  syscall\n"
.equ ASM_SYSCALL_LEN, . - asm_syscall

asm_string_pointer_prologue:
  .ascii "  movq $.string_literal_"
.equ ASM_STRING_POINTER_PROLOGUE_LEN, . - asm_string_pointer_prologue

asm_string_storage_prologue:
  .ascii ".string_literal_"
.equ ASM_STRING_STORAGE_PROLOGUE_LEN, . - asm_string_storage_prologue

asm_string_storage_middle:
  .ascii ":\n"
  .ascii "  .asciz \""
.equ ASM_STRING_STORAGE_MIDDLE_LEN, . - asm_string_storage_middle

asm_string_storage_epilogue:
  .ascii "\"\n"
.equ ASM_STRING_STORAGE_EPILOGUE_LEN, . - asm_string_storage_epilogue

asm_rodata_section:
  .ascii ".section .rodata\n"
.equ ASM_RODATA_SECTION_LEN, . - asm_rodata_section

.section .data
integer_buffer:
  .skip 1024
