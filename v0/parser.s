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

  call .parse_statement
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

  cmpq $TOKEN_FUNCTION_DECLARATION, current_token_type(%rip)
  je .parse_function_declaration

  jmp .syntax_error





# .parse_primary
# Input:
#   None
#
# Output:
#   %rax = value of operation
.parse_primary:
  pushq %r12

check_primary_is_integer:
  cmpq $TOKEN_INTEGER, current_token_type(%rip)
  jne check_primary_is_open_paren
  movq current_token_value(%rip), %r12
  call .advance_token
  movq %r12, %rax
  jmp parse_primary_end

check_primary_is_open_paren:
  cmpq $TOKEN_OPEN_PAREN, current_token_type(%rip)
  jne parse_primary_error
  call .advance_token
  call .parse_expression
  movq %rax, %r12

  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token
  movq %r12, %rax
  jmp parse_primary_end
  

parse_primary_error:
  call .syntax_error

parse_primary_end:
  popq %r12
  ret






# .parse_term
# Input:
#   None
#
# Output:
#   %rax = value of term
#
# Registers:
#   %r12 = left side of term
#   %r13 = right side
#   %r14 = temporary operator storage
.parse_term:
  pushq %r12
  pushq %r13
  pushq %r14

  call .parse_primary
  movq %rax, %r12

parse_term_loop:
  cmpq $TOKEN_MLT_OP, current_token_type(%rip)
  je parse_term_process
  cmpq $TOKEN_DIV_OP, current_token_type(%rip)
  je parse_term_process
  jmp parse_term_end
  
parse_term_process:
  movq current_token_type(%rip), %r14
  call .advance_token
  call .parse_primary
  movq %rax, %r13
  
  movq %r12, %rdi
  movq %r13, %rsi
  movq %r14, %rdx
  call .perform_op
  movq %rax, %r12
  jmp parse_term_loop


parse_term_end:
  movq %r12, %rax
  popq %r14
  popq %r13
  popq %r12
  ret






# .parse_function_declaration
# Input:
#
.parse_function_declaration:
  subq $8, %rsp

  call .advance_token
  cmpb $TOKEN_IDENTIFIER, current_token_type(%rip)
  jne .syntax_error

  movq current_token_start(%rip), %rdi
  movq current_token_length(%rip), %rsi
  call .emit
  call .emit_function_header

  call .advance_token

  movq $TOKEN_OPEN_PAREN, %rdi
  call .expect_token

  movq $TOKEN_CLOSE_PAREN, %rdi
  call .expect_token

  movq $TOKEN_OPEN_CURLY, %rdi
  call .expect_token

  addq $8, %rsp
  ret


# .parse_return_token
# Input:
#   
.parse_return_statement:
  subq $8, %rsp

  call .advance_token
  call .parse_expression
  movq %rax, %rdi
  call .emit_integer

  movq $TOKEN_SEMICOLON, %rdi
  call .expect_token

  call .emit_ret

  addq $8, %rsp
  ret




# .parse_expression
#   Input: None
#
# Output:
#   %rax = end value of expression
.parse_expression:
  pushq %r12
  pushq %r13
  pushq %r14

  call .parse_term
  movq %rax, %r12

parse_expression_loop:
  cmpq $TOKEN_ADD_OP, current_token_type(%rip)
  je parse_expression_process
  cmpq $TOKEN_SUB_OP, current_token_type(%rip)
  je parse_expression_process
  jmp parse_expression_end
  
parse_expression_process:
  movq current_token_type(%rip), %r14
  call .advance_token
  call .parse_term
  movq %rax, %r13
  
  movq %r12, %rdi
  movq %r13, %rsi
  movq %r14, %rdx
  call .perform_op
  movq %rax, %r12
  jmp parse_expression_loop


parse_expression_end:
  movq %r12, %rax
  popq %r14
  popq %r13
  popq %r12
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

