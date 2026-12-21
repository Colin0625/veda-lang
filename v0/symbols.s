.include "constants.s"

.section .text

.global .symbol_lookup
.global .symbol_add_variable
.global .symbol_count
.global .symbol_truncate
.global .symbol_initialize_argument
.global .symbol_finalize_arguments



# .symbol_lookup
# Input:
#   %rdi = symbol starting address
#   %rsi = length of symbol
#
# Output:
#   %rax = %rbp stack offset
#   %rdx = T/F exists in table
#
# Registers:
#   %r12 = size of table
#   %r13 = current entry index in table
#   %r14 = current byte location in table
#   %r15 = temporary symbol size storage
#   %r8 = length of symbol
.symbol_lookup:
  pushq %r12
  pushq %r13
  pushq %r14
  pushq %r15
  
  movq %rsi, %r8
  xorq %rax, %rax
  xorq %rdx, %rdx

  movq symbol_table_size(%rip), %r12
  testq %r12, %r12
  jz symbol_lookup_end

  xorq %r13, %r13
  jmp symbol_lookup_loop

symbol_lookup_inc:
  incq %r13
symbol_lookup_loop:
  xorq %rax, %rax
  xorq %rdx, %rdx
  cmpq %r13, %r12
  jbe symbol_lookup_end

  movq %r13, %r14
  imulq $SYMBOL_TABLE_ENTRY_SIZE, %r14
  addq $symbol_table, %r14
  movq 8(%r14), %r15
  cmpq %r15, %r8
  jne symbol_lookup_inc

  pushq %r8
  movq (%r14), %rsi
  movq %r15, %rdx
  call .compare_strs
  popq %r8
  testq %rax, %rax
  jz symbol_lookup_inc

  movq 16(%r14), %rax
  movq $1, %rdx


symbol_lookup_end:
  popq %r15
  popq %r14
  popq %r13
  popq %r12
  ret





# .symbol_add_variable
# Input:
#   %rdi = location of symbol in buffer
#   %rsi = length of symbol
#
# Output:
#   None
#
# Registers:
#   %r12 = current size of table
#   %r13 = byte location to insert
#   %r14 = %rbx byte offset storage
.symbol_add_variable:
  pushq %r12
  pushq %r13
  pushq %r14

  movq symbol_table_size(%rip), %r12
  cmpq $SYMBOL_TABLE_MAX_ENTRIES, %r12
  jb symbol_add_variable_check_dup
  jmp .syntax_error

symbol_add_variable_check_dup:
  pushq %rdi
  pushq %rsi
  call .symbol_lookup
  testq %rdx, %rdx
  jnz .syntax_error
  popq %rsi
  popq %rdi

  movq %r12, %r13
  imulq $SYMBOL_TABLE_ENTRY_SIZE, %r13
  addq $symbol_table, %r13
  movq %rdi, (%r13)
  movq %rsi, 8(%r13)

  testq %r12, %r12
  jz symbol_add_variable_8
  cmpq $0, -8(%r13)
  jg symbol_add_variable_8

  movq -8(%r13), %rax
  subq $8, %rax
  movq %rax, 16(%r13)
  jmp symbol_add_variable_end

symbol_add_variable_8:
  movq $-8, 16(%r13)

symbol_add_variable_end:
  incq symbol_table_size(%rip)
  popq %r14
  popq %r13
  popq %r12
  ret




# .symbol_initialize_argument
# Input:
#   %rdi = start of argument name
#   %rsi = length of argument name
#
# Output:
#   %rax = index of insertion in symbol table
.symbol_initialize_argument:
  pushq %r12 
  pushq %r13
  pushq %r14

  movq symbol_table_size(%rip), %r12
  cmpq $SYMBOL_TABLE_MAX_ENTRIES, %r12
  jb symbol_initialize_argument_check_dup
  call .syntax_error

symbol_initialize_argument_check_dup:
  movq %rdi, %r12
  movq %rsi, %r13
  call .symbol_lookup
  testq %rdx, %rdx
  jnz .syntax_error


  movq symbol_table_size(%rip), %r14
  imulq $24, %r14
  addq $symbol_table, %r14

  movq %r12, (%r14)
  movq %r13, 8(%r14)
  movq $0, 16(%r14)
  movq symbol_table_size(%rip), %rax
  incq symbol_table_size(%rip)

  popq %r14
  popq %r13
  popq %r12
  ret
  



# .symbol_finalize_arguments
# Input:
#   %rdi = index of last argument in the table
#   %rsi = number of arguments
#
# Registers:
#   %r12 = index of last argument/memory location
#   %r13 = number of arguments
#   %r14 = iterator over arguments
.symbol_finalize_arguments:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  movq %rsi, %r13

  cmpq symbol_table_size(%rip), %r12
  jb symbol_finalize_arguments_check_table_size
  testq %r12, %r12
  jnz .syntax_error

symbol_finalize_arguments_check_table_size:
  cmpq symbol_table_size(%rip), %r13
  ja .syntax_error

  imulq $24, %r12
  addq $symbol_table, %r12

  xorq %r14, %r14

symbol_finalize_arguments_loop:
  cmpq %r13, %r14
  je symbol_finalize_arguments_end
  cmpq $0, 16(%r12)
  jne .syntax_error

  incq %r14
  movq %r14, %r8
  imulq $8, %r8
  addq $8, %r8
  movq %r8, 16(%r12)
  subq $24, %r12
  jmp symbol_finalize_arguments_loop

symbol_finalize_arguments_end:
  popq %r14
  popq %r13
  popq %r12
  ret



  


# .symbol_count:
.symbol_count:
  movq symbol_table_size(%rip), %rax
  ret



# .symbol_truncate:
# Input:
#   %rdi = size to restore to
.symbol_truncate:
  movq %rdi, symbol_table_size(%rip)
  ret









.section .bss

.balign 8
.equ SYMBOL_TABLE_MAX_ENTRIES, 128
.equ SYMBOL_TABLE_ENTRY_SIZE, 24

symbol_table_size:
  .skip 8

symbol_table:
  .skip SYMBOL_TABLE_ENTRY_SIZE*SYMBOL_TABLE_MAX_ENTRIES



