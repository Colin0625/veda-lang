.include "constants.s"

.section .data
  filename: .asciz "a.s"

.section .text

.global .parse_file


# .parse_file
# Input:
#   %rdi = start of token
#   %rsi = end of file
# 
# Output:
#   None
#
# Clobbers:
#
# Registers:
#   %r12 = cursor
#   %r13 = end of file
#   %r14 = temp token storage
.parse_file:
  subq $8, %rsp

  movq %rdi, parser_cursor(%rip)
  movq %rsi, source_end(%rip)

  leaq filename(%rip), %rdi
  call .open_new_file
  movq %rax, output_fd(%rip)

  call .emit_header

  call .advance_token

parse_file_loop:
  cmpq $TOKEN_EOF, current_token_type(%rip)
  je parse_file_loop_end

  call .parse_function_declaration
  jmp parse_file_loop

parse_file_loop_end:
  call .store_all_strings
  addq $8, %rsp
  ret






# .parse_statement
# Input:
#   None 
.parse_statement:
  cmpq $TOKEN_RETURN, current_token_type(%rip)
  je .parse_return_statement

  cmpq $TOKEN_OPEN_CURLY, current_token_type(%rip)
  movq $0, %rdi
  je .parse_block

  cmpq $TOKEN_LET, current_token_type(%rip)
  je .declare_variable

  cmpq $TOKEN_IF, current_token_type(%rip)
  je .parse_if_statement

  cmpq $TOKEN_WHILE, current_token_type(%rip)
  je .parse_while_loop

  cmpq $TOKEN_STORE_8, current_token_type(%rip)
  je .parse_store8

  cmpq $TOKEN_STORE_64, current_token_type(%rip)
  je .parse_store64

  cmpq $TOKEN_SYSCALL, current_token_type(%rip)
  je .parse_syscall_statement

  cmpq $TOKEN_IDENTIFIER, current_token_type(%rip)
  je .handle_identifier

  jmp .syntax_error






# .parse_syscall
.parse_syscall:
  subq $8, %rsp
  movq $TOKEN_SYSCALL, %rdi
  call .expect_token
  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push

  call .emit_pop_r9
  call .emit_pop_r8
  call .emit_pop_r10
  call .emit_pop_rdx
  call .emit_pop_rsi
  call .emit_pop_rdi
  call .emit_pop_rax

  call .emit_syscall

  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  addq $8, %rsp
  ret


# .parse_while_loop
.parse_while_loop:
  pushq %r12

  movq $TOKEN_WHILE, %rdi
  call .expect_token

  movq while_loop_count(%rip), %r12
  incq while_loop_count(%rip)

  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token

  movq %r12, %rdi
  call .emit_while_loop_start_tag

  call .parse_expression

  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token

  movq %r12, %rdi
  call .emit_while_loop_condition_check

  movq $0, %rdi
  call .parse_block

  movq %r12, %rdi
  call .emit_while_loop_start_jump

  movq %r12, %rdi
  call .emit_while_loop_end_tag

  popq %r12
  ret




# .parse_if_statement
# Registers:
#   %r12 = if statement count
.parse_if_statement:
  pushq %r12

  movq $TOKEN_IF, %rdi
  call .expect_token

  movq if_statement_count(%rip), %r12
  incq if_statement_count(%rip)

  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token

  call .parse_expression
  
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token

  movq %r12, %rdi
  call .emit_if_jump
  movq $0, %rdi
  call .parse_block
  movq %r12, %rdi
  call .emit_if_end_jump
  movq %r12, %rdi
  call .emit_else_tag

  cmpq $TOKEN_ELSE, current_token_type(%rip)
  jne parse_if_statement_emit_end_tag
  call .advance_token
  movq $0, %rdi
  call .parse_block


parse_if_statement_emit_end_tag:
  movq %r12, %rdi
  call .emit_end_tag

  popq %r12
  ret






# .handle_identifier
# Input:
#   None
.handle_identifier:
  call .token_lookahead
  cmpq $TOKEN_OPEN_PAREN, %rax
  je .parse_function_call_statement
  jmp .assign_variable



# .parse_syscall_statement
.parse_syscall_statement:
  subq $8, %rsp
  call .parse_syscall
  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token
  addq $8, %rsp
  ret


# .parse_function_call_statement
.parse_function_call_statement:
  subq $8, %rsp
  call .parse_function_call
  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token
  addq $8, %rsp
  ret


# .parse_function_call
# Registers:
#   %r12 = function name start
#   %r13 = function name length
.parse_function_call:
  pushq %r12
  pushq %r13
  pushq %r14

  xorq %r14, %r14

  movq current_token_start(%rip), %r12
  movq current_token_length(%rip), %r13
  call .advance_token

  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token

parse_function_call_variable_loop:
  cmpq $TOKEN_CLOSE_PAREN, current_token_type(%rip)
  je parse_function_call_end
  incq %r14
  call .parse_expression
  call .emit_push
  cmpq $TOKEN_COMMA, current_token_type(%rip)
  jne parse_function_call_end
  call .advance_token
  jmp parse_function_call_variable_loop

parse_function_call_end:
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token

  movq %r12, %rdi
  movq %r13, %rsi
  call .emit_function_call

  movq %r14, %rdi
  imulq $8, %rdi
  call .emit_add_rsp

  popq %r14
  popq %r13
  popq %r12
  ret


# .assign_variable
# Input:
#   None
#
# Registers:
#   %r12 = %rbp stack offset
.assign_variable:
  pushq %r12

  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .symbol_lookup
  testq %rdx, %rdx
  jz .syntax_error
  movq %rax, %r12

  call .advance_token

  movq $TOKEN_ASSIGN, %rdi
  call .expect_token

  call .parse_expression
  movq %r12, %rdi
  call .emit_store_variable

  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token

  popq %r12
  ret


# .load_variable
.load_variable:
  subq $8, %rsp
  
  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .symbol_lookup
  testq %rdx, %rdx
  jz .syntax_error
  movq %rax, %rdi
  call .emit_load_variable
  
  addq $8, %rsp
  ret




# .declare_variable
# Input:
#   None
.declare_variable:
  pushq %r12
  pushq %r13
  subq $8, %rsp

  call .advance_token
  movq current_token_start(%rip), %r12
  movq current_token_length(%rip), %r13
  movq $TOKEN_IDENTIFIER, %rdi
  call .expect_token
  movq $TOKEN_ASSIGN, %rdi
  call .expect_token

  call .parse_expression
  call .emit_push

  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token

  movq %r12, %rdi
  movq %r13, %rsi
  call .symbol_add_variable

  addq $8, %rsp
  popq %r13
  popq %r12
  ret







# .parse_block
# Input:
#   %rdi = number of arguments
.parse_block:
  pushq %r12
  pushq %r13
  pushq %r14
  pushq %r15
  subq $8, %rsp

  movq %rdi, %r15

  movq $TOKEN_OPEN_CURLY, %rdi
  call .expect_token

  call .symbol_count
  movq %rax, %r12

parse_block_loop:
  cmpq $TOKEN_CLOSE_CURLY, current_token_type(%rip)
  je parse_block_cleanup
  call .parse_statement
  jmp parse_block_loop

parse_block_cleanup:
  call .advance_token
  call .symbol_count
  movq %rax, %r13
  movq %r12, %r14
  subq %r14, %r13
  imulq $8, %r13
  testq %r13, %r13
  jz parse_block_end
  movq %r13, %rdi
  call .emit_add_rsp

parse_block_end:
  movq %r12, %rdi
  subq %r15, %rdi
  call .symbol_truncate

  addq $8, %rsp
  popq %r15
  popq %r14
  popq %r13
  popq %r12
  ret





# .parse_primary
# Input:
#   None
.parse_primary:
  subq $8, %rsp

check_primary_is_integer:
  cmpq $TOKEN_INTEGER, current_token_type(%rip)
  jne check_primary_is_open_paren
  movq current_token_value(%rip), %rdi
  call .emit_integer
  call .advance_token
  jmp parse_primary_end

check_primary_is_open_paren:
  cmpq $TOKEN_OPEN_PAREN, current_token_type(%rip)
  jne check_primary_is_addr
  call .advance_token
  call .parse_expression
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  jmp parse_primary_end

check_primary_is_addr:
  cmpq $TOKEN_ADDR, current_token_type(%rip)
  jne check_primary_is_load8
  call .parse_addr
  jmp parse_primary_end

check_primary_is_load8:
  cmpq $TOKEN_LOAD_8, current_token_type(%rip)
  jne check_primary_is_load64
  call .parse_load8
  jmp parse_primary_end

check_primary_is_load64:
  cmpq $TOKEN_LOAD_64, current_token_type(%rip)
  jne check_primary_is_syscall
  call .parse_load64
  jmp parse_primary_end

check_primary_is_syscall:
  cmpq $TOKEN_SYSCALL, current_token_type(%rip)
  jne check_primary_is_string
  call .parse_syscall
  jmp parse_primary_end

check_primary_is_string:
  cmpq $TOKEN_STRING, current_token_type(%rip)
  jne check_primary_is_identifier
  call .parse_string
  jmp parse_primary_end

check_primary_is_identifier:
  cmpq $TOKEN_IDENTIFIER, current_token_type(%rip)
  jne .syntax_error
  call .token_lookahead
  cmpq $TOKEN_OPEN_PAREN, %rax
  jne parse_primary_variable
  call .parse_function_call
  jmp parse_primary_end

parse_primary_variable:
  call .load_variable
  call .advance_token
  jmp parse_primary_end

parse_primary_end:
  addq $8, %rsp
  ret




# .parse_string
.parse_string:
  pushq %r12
  cmpq $TOKEN_STRING, current_token_type(%rip)
  jne .syntax_error
  call .string_table_count
  movq %rax, %r12
  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .string_table_add
  movq %r12, %rdi
  call .emit_string_pointer
  call .advance_token
  popq %r12
  ret






# .parse_load8
.parse_load8:
  subq $8, %rsp
  movq $TOKEN_LOAD_8, %rdi
  call .expect_token
  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token
  call .parse_expression
  call .emit_load8
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  addq $8, %rsp
  ret

# .parse_store8
.parse_store8:
  subq $8, %rsp
  movq $TOKEN_STORE_8, %rdi
  call .expect_token
  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token
  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token
  call .parse_expression
  call .emit_store8
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token
  addq $8, %rsp
  ret

# .parse_load64
.parse_load64:
  subq $8, %rsp
  movq $TOKEN_LOAD_64, %rdi
  call .expect_token
  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token
  call .parse_expression
  call .emit_load64
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  addq $8, %rsp
  ret

# .parse_store64
.parse_store64:
  subq $8, %rsp
  movq $TOKEN_STORE_64, %rdi
  call .expect_token
  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token
  call .parse_expression
  call .emit_push
  movq $TOKEN_COMMA, %rdi
  call .expect_token
  call .parse_expression
  call .emit_store64
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token
  addq $8, %rsp
  ret


# .parse_addr
.parse_addr:
  subq $8, %rsp
  movq $TOKEN_ADDR, %rdi
  call .expect_token
  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token
  cmpq $TOKEN_IDENTIFIER, current_token_type(%rip)
  jne .syntax_error

  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .symbol_lookup
  testq %rdx, %rdx
  jz .syntax_error
  movq %rax, %rdi
  call .emit_load_variable_address

  call .advance_token
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  addq $8, %rsp
  ret


# .parse_term
# Input:
#   None
#
# Output:
#   %rax = value of term
#
# Registers:
#   %r14 = temporary operator storage
.parse_term:
  pushq %r14

  call .parse_primary

parse_term_loop:
  cmpq $TOKEN_MLT_OP, current_token_type(%rip)
  je parse_term_process
  cmpq $TOKEN_DIV_OP, current_token_type(%rip)
  je parse_term_process
  jmp parse_term_end
  
parse_term_process:
  movq current_token_type(%rip), %r14
  call .emit_push
  call .advance_token
  call .parse_primary
  call .emit_pop
  movq %r14, %rdi
  call .emit_operator
  jmp parse_term_loop


parse_term_end:
  popq %r14
  ret






# .parse_function_declaration
# Input:
#
.parse_function_declaration:
  pushq %r12

  movq $TOKEN_FUNCTION_DECLARATION, %rdi
  call .expect_token
  
  cmpb $TOKEN_IDENTIFIER, current_token_type(%rip)
  jne .syntax_error

  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .emit_function_header

  call .advance_token

  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token


  # parse arguments and initialize them in the table here
  call .parse_arguments
  movq %rax, %rsi
  movq %rax, %r12
  movq %rdx, %rdi
  call .symbol_finalize_arguments


  

  movq %r12, %rdi
  call .parse_block

  movq $0, %rdi
  call .emit_integer
  call .emit_function_epilogue
  popq %r12
  ret




# .parse_arguments
# Input:
#   None
#
# Output:
#   %rax = number of arguments
#   %rdx = index of last argument in table
.parse_arguments:
  pushq %r12
  pushq %r13
  subq $8, %rsp

  xorq %r12, %r12
  xorq %r13, %r13
parse_arguments_loop:
  cmpq $TOKEN_CLOSE_PAREN, current_token_type(%rip)
  je parse_arguments_end
  
  cmpq $TOKEN_IDENTIFIER, current_token_type(%rip)
  jne .syntax_error

  incq %r12

  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .symbol_initialize_argument
  movq %rax, %r13

  call .advance_token
  cmpq $TOKEN_COMMA, current_token_type(%rip)
  jne parse_arguments_end
  call .advance_token
  jmp parse_arguments_loop

parse_arguments_end:
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token

  movq %r12, %rax
  movq %r13, %rdx
  addq $8, %rsp
  popq %r13
  popq %r12
  ret


# .parse_return_statement
# Input:
#   
.parse_return_statement:
  subq $8, %rsp
  call .advance_token
  call .parse_expression
  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token
  call .emit_function_epilogue
  addq $8, %rsp
  ret



# .parse_expression
# Handles comparison operators
# Input:
#   None
.parse_expression:
  pushq %r14

  call .parse_additive

  movq current_token_type(%rip), %rdi
  call .is_comparator
  testb %al, %al
  jz parse_expression_end
  movq current_token_type(%rip), %r14
  call .emit_push
  call .advance_token
  call .parse_additive
  call .emit_pop
  movq %r14, %rdi
  call .emit_comparator

parse_expression_end:
  popq %r14
  ret



# .is_comparator
# Input:
#   %rdi = token to check
#
# Output:
#   %rax = T/F output
.is_comparator:
  movq $1, %rax
  cmpq $TOKEN_EQUAL, %rdi
  je is_comparator_end
  cmpq $TOKEN_NOT_EQUAL, %rdi
  je is_comparator_end
  cmpq $TOKEN_LESS_EQUAL, %rdi
  je is_comparator_end
  cmpq $TOKEN_GREATER_EQUAL, %rdi
  je is_comparator_end
  cmpq $TOKEN_LESS, %rdi
  je is_comparator_end
  cmpq $TOKEN_GREATER, %rdi
  je is_comparator_end
  movq $0, %rax

is_comparator_end:
  ret



# .parse_additive
# Handles adding and subtracting
# Input: None
.parse_additive:
  pushq %r14

  call .parse_term

parse_additive_loop:
  cmpq $TOKEN_ADD_OP, current_token_type(%rip)
  je parse_additive_process
  cmpq $TOKEN_SUB_OP, current_token_type(%rip)
  je parse_additive_process
  jmp parse_additive_end
  
parse_additive_process:
  movq current_token_type(%rip), %r14
  call .emit_push
  call .advance_token
  call .parse_term
  call .emit_pop
  movq %r14, %rdi
  call .emit_operator
  jmp parse_additive_loop

parse_additive_end:
  popq %r14
  ret



# .perform_op
# Input:
#   %rdi = first number
#   %rsi = second number
#   %rdx = operator in token form
#
# Output:
#   %rax = outcome of operation
.perform_op:
  cmpq $TOKEN_ADD_OP, %rdx
  je perform_add
  cmpq $TOKEN_SUB_OP, %rdx
  je perform_sub
  cmpq $TOKEN_MLT_OP, %rdx
  je perform_mlt
  call .syntax_error
  call .exit_error

perform_add:
  movq %rdi, %rax
  addq %rsi, %rax
  ret

perform_sub:
  movq %rdi, %rax
  subq %rsi, %rax
  ret

perform_mlt:
  movq %rdi, %rax
  imulq %rsi, %rax
  ret



# .expect_token
# Input:
#   %rdi = expected token type
#
# Output:
#   None
#
# Behavior:
#   Throws syntax error if current token does not match.
#   Otherwise, advances to the next token.
.expect_token:
  subq $8, %rsp

  cmpq %rdi, current_token_type(%rip)
  jne expect_token_error

  call .advance_token

  addq $8, %rsp
  ret

expect_token_error:
  call .syntax_error




# .advance_token
# Input:
#   None
#
# Output:
#   None
.advance_token:
  subq $8, %rsp

  movq parser_cursor(%rip), %rdi
  movq source_end(%rip), %rsi
  call .next_token

  movq %rax, current_token_type(%rip)
  movq %rdx, parser_cursor(%rip)
  movq %rcx, current_token_value(%rip)
  movq %r8, current_token_start(%rip)
  movq %r9, current_token_length(%rip)

  addq $8, %rsp
  ret


# .token_lookahead
# Output:
#   %rax = token type
#   %rdx = parser cursor
#   %rcx = token value
#   %r8 = token start
#   %r9 = token length
.token_lookahead:
  subq $8, %rsp

  movq parser_cursor(%rip), %rdi
  movq source_end(%rip), %rsi
  call .next_token

  addq $8, %rsp
  ret





.section .bss
token_buffer:
  .skip 32
.equ TOKEN_BUFFER_LENGTH, . - token_buffer


.balign 8
if_statement_count:
  .skip 8

while_loop_count:
  .skip 8

current_token_type:
  .skip 8

current_token_value:
  .skip 8

current_token_start:
  .skip 8

current_token_length:
  .skip 8

parser_cursor:
  .skip 8

source_end:
  .skip 8

