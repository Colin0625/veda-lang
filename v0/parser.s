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
  addq $8, %rsp
  ret






# .parse_statement
# Input:
#   None 
.parse_statement:
  cmpq $TOKEN_RETURN, current_token_type(%rip)
  je .parse_return_statement

  cmpq $TOKEN_OPEN_CURLY, current_token_type(%rip)
  je .parse_block

  cmpq $TOKEN_LET, current_token_type(%rip)
  je .declare_variable

  cmpq $TOKEN_IDENTIFIER, current_token_type(%rip)
  je .handle_identifier

  cmpq $TOKEN_IF, current_token_type(%rip)
  je .parse_if_statement

  jmp .syntax_error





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
  call .parse_block
  movq %r12, %rdi
  call .emit_if_end_jump
  movq %r12, %rdi
  call .emit_else_tag

  cmpq $TOKEN_ELSE, current_token_type(%rip)
  jne parse_if_statement_emit_end_tag
  call .advance_token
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
  jmp .assign_variable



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
  call .symbol_add

  addq $8, %rsp
  popq %r13
  popq %r12
  ret







# .parse_block
# Input:
#   None
.parse_block:
  pushq %r12
  pushq %r13
  pushq %r14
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


  movq %r12, %rdi
  call .symbol_truncate

parse_block_end:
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
  jne check_primary_is_identifier
  call .advance_token
  call .parse_expression
  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  jmp parse_primary_end

check_primary_is_identifier:
  cmpq $TOKEN_IDENTIFIER, current_token_type(%rip)
  jne parse_primary_error
  call .load_variable
  call .advance_token
  jmp parse_primary_end

parse_primary_error:
  call .syntax_error

parse_primary_end:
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
  subq $8, %rsp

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

  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token

  call .parse_block

  movq $0, %rdi
  call .emit_integer
  call .emit_function_epilogue
  addq $8, %rsp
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








.section .bss
token_buffer:
  .skip 32
.equ TOKEN_BUFFER_LENGTH, . - token_buffer


.balign 8
if_statement_count:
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

