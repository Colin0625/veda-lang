.include "constants.s"

.section .text

.global .next_token





# .next_token
# Input:
#   %rdi = start of lexeme
#   %rsi = end of file
# 
# Output:
#   %rax = token
#   %rdx = next token start
#   %rcx = token value
#   %r8 = lexeme address
#   %r9 = lexeme length
#
# Clobbers:
#   Like all of them
#
# Registers:
#   %r12 = start of lexeme
#   %r13 = length of lexeme
#   %r14 = cursor
#   %r15 = end of file
.next_token:
  pushq %r12
  pushq %r13
  pushq %r14
  pushq %r15
  subq $8, %rsp

  movq %rsi, %r15

handle_whitespace:
  call .remove_whitespace
  movq %rax, %r12
  movq %rax, %r14
  testb %dl, %dl
  jz next_lexeme_check_comment
  jmp reached_eof

next_lexeme_check_comment:
  movb (%r12), %r8b
  cmpb delim_forwardslash, %r8b
  jne check_opening_quote
  movb 1(%r12), %r8b
  cmpb delim_forwardslash, %r8b
  jne check_opening_quote
  addq $2, %r12
  movq %r12, %rdi
  movq %r15, %rsi
  call .skip_comment
  movq %rax, %rdi
  movq %r15, %rsi
  jmp handle_whitespace

check_opening_quote:
  movb (%rdi), %r8b
  cmpb delim_quote, %r8b
  jne check_single
  movq %r12, %rdi
  movq %r15, %rsi
  call .lex_string
  movq %rax, %r14
  movq %rdx, %r12
  movq %rcx, %r13
  movq $TOKEN_STRING, %rax
  movq $0, %rcx
  jmp end_next_token

check_single:
  movq %r12, %rdi
  call .check_small_lexeme
  testb %al, %al
  jz next_lexeme_length
  movq %rdx, %rax
  addq %rcx, %r14
  xorq %rcx, %rcx
  jmp end_next_token

next_lexeme_length:
  movq %r12, %rdi
  movq %r15, %rsi
  call .get_lexeme_length
  movq %rax, %r13
  movq %rdx, %r14
  
next_lexeme_token:
  movq %r12, %rdi
  movq %r13, %rsi
  call .lexeme_to_token
  movq %rdx, %rcx
  jmp end_next_token

reached_eof:
  movq $TOKEN_EOF, %rax
  xorq %rcx, %rcx
  
end_next_token:
  movq %r12, %r8
  movq %r13, %r9
  movq %r14, %rdx
  addq $8, %rsp
  popq %r15
  popq %r14
  popq %r13
  popq %r12
  ret



# .skip_comment
# Input:
#   %rdi = start of comment, after comment keyword
#   %rsi = end of file
#
# Output:
#   %rax = new cursor location
#
# Registers:
#   %r12 = cursor
#   %r13 = end of file
.skip_comment:
  pushq %r12
  pushq %r13

  movq %rdi, %r12
  movq %rsi, %r13
  
skip_comment_loop:
  movb (%r12), %r8b
  cmpb %r8b, newline
  je skip_comment_end
  cmpq %r12, %r13
  je skip_comment_end
  incq %r12
  jmp skip_comment_loop

skip_comment_end:
  incq %r12
  movq %r12, %rax
  popq %r13
  popq %r12
  ret



# .lex_string
# Input
#   %rdi = start of lexeme
#   %rsi = end of file
#
# Output:
#   %rax = next token start
#   %rdx = lexeme address
#   %rcx = lexeme length
.lex_string:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  incq %r12
  movq %r12, %r14
  movq %rsi, %r13
  

lex_string_loop:
  cmpq %r14, %r13
  je .syntax_error
  movb (%r14), %r8b

  cmpb delim_backslash, %r8b
  jne lex_string_check_end
  incq %r14
  cmpq %r14, %r13
  je .syntax_error
  incq %r14
  jmp lex_string_loop

lex_string_check_end:
  cmpb delim_quote, %r8b
  je lex_string_end
  incq %r14
  jmp lex_string_loop

lex_string_end:
  movq %r14, %rax
  incq %rax
  movq %r12, %rdx
  movq %r14, %rcx
  subq %r12, %rcx
  popq %r14
  popq %r13
  popq %r12
  ret



# .lexeme_to_token
# Input:
#   %rdi = start of lexeme
#   %rsi = length of lexeme
#
# Output:
#   %rax = token
#   %rdx = token value
#
# Clobbers:
#   None
#
# Registers:
#   %r12 = start of lexeme
#   %r13 = length of lexeme
.lexeme_to_token:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  movq %rsi, %r13

check_is_number:
  call .is_number
  testb %al, %al
  jz check_is_keyword
  movq $TOKEN_INTEGER, %rax
  jmp lexeme_to_token_end

check_is_keyword:
  movq %r12, %rdi
  movq %r13, %rsi
  call .compare_to_keywords
  testb %dl, %dl
  jz check_is_identifier
  movq $0, %rdx
  jmp lexeme_to_token_end

check_is_identifier:
  movq %r12, %rdi
  movq %r13, %rsi
  call .is_identifier
  testb %al, %al
  movq $0, %rdx
  movq $TOKEN_IDENTIFIER, %rax
  jnz lexeme_to_token_end

throw_invalid_syntax:
  movq $invalid_syntax_msg, %rdi
  movq $INVALID_SYNTAX_MSG_LENGTH, %rsi
  call .print_str
  call .print_newline
  call .exit_error

lexeme_to_token_end:
  popq %r14
  popq %r13
  popq %r12
  ret


# .check_small_lexeme
# Input
#   %rdi = pointer to character
#
# Output
#   %rax = T/F output
#   %rdx = token if true
#   %rcx = size of string consumed
#
# Clobbers:
#   None
.check_small_lexeme:
  pushq %r12
  movq %rdi, %r12
  
  movq %r12, %rdi
  movq $comparator_equal, %rsi
  movq $COMPARATOR_EQUAL_LEN, %rdx
  call .compare_strs
  testb %al, %al
  movq $1, %rax
  movq $TOKEN_EQUAL, %rdx
  movq $COMPARATOR_EQUAL_LEN, %rcx
  jnz check_small_lexeme_end

  movq %r12, %rdi
  movq $comparator_not_equal, %rsi
  movq $COMPARATOR_NOT_EQUAL_LEN, %rdx
  call .compare_strs
  testb %al, %al
  movq $1, %rax
  movq $TOKEN_NOT_EQUAL, %rdx
  movq $COMPARATOR_NOT_EQUAL_LEN, %rcx
  jnz check_small_lexeme_end

  movq %r12, %rdi
  movq $comparator_less_equal, %rsi
  movq $COMPARATOR_LESS_EQUAL_LEN, %rdx
  call .compare_strs
  testb %al, %al
  movq $1, %rax
  movq $TOKEN_LESS_EQUAL, %rdx
  movq $COMPARATOR_LESS_EQUAL_LEN, %rcx
  jnz check_small_lexeme_end

  movq %r12, %rdi
  movq $comparator_greater_equal, %rsi
  movq $COMPARATOR_GREATER_EQUAL_LEN, %rdx
  call .compare_strs
  testb %al, %al
  movq $1, %rax
  movq $TOKEN_GREATER_EQUAL, %rdx
  movq $COMPARATOR_GREATER_EQUAL_LEN, %rcx
  jnz check_small_lexeme_end

  movq %r12, %rdi
  movq $comparator_less, %rsi
  movq $COMPARATOR_LESS_LEN, %rdx
  call .compare_strs
  testb %al, %al
  movq $1, %rax
  movq $TOKEN_LESS, %rdx
  movq $COMPARATOR_LESS_LEN, %rcx
  jnz check_small_lexeme_end

  movq %r12, %rdi
  movq $comparator_greater, %rsi
  movq $COMPARATOR_GREATER_LEN, %rdx
  call .compare_strs
  testb %al, %al
  movq $1, %rax
  movq $TOKEN_GREATER, %rdx
  movq $COMPARATOR_GREATER_LEN, %rcx
  jnz check_small_lexeme_end



  movb (%r12), %r8b
  movq $1, %rax
  movq $1, %rcx

  movq $TOKEN_SEMICOLON, %rdx
  cmpb %r8b, delim_semicolon
  je check_small_lexeme_end

  movq $TOKEN_OPEN_PAREN, %rdx
  cmpb %r8b, delim_open_paren
  je check_small_lexeme_end

  movq $TOKEN_CLOSE_PAREN, %rdx
  cmpb %r8b, delim_close_paren
  je check_small_lexeme_end

  movq $TOKEN_OPEN_CURLY, %rdx
  cmpb %r8b, delim_open_curly
  je check_small_lexeme_end

  movq $TOKEN_CLOSE_CURLY, %rdx
  cmpb %r8b, delim_close_curly
  je check_small_lexeme_end

  movq $TOKEN_ADD_OP, %rdx
  cmpb %r8b, add_op
  je check_small_lexeme_end

  movq $TOKEN_SUB_OP, %rdx
  cmpb %r8b, sub_op
  je check_small_lexeme_end

  movq $TOKEN_MLT_OP, %rdx
  cmpb %r8b, mlt_op
  je check_small_lexeme_end

  movq $TOKEN_DIV_OP, %rdx
  cmpb %r8b, div_op
  je check_small_lexeme_end

  movq $TOKEN_ASSIGN, %rdx
  cmpb %r8b, assign
  je check_small_lexeme_end

  movq $TOKEN_COMMA, %rdx
  cmpb %r8b, delim_comma
  je check_small_lexeme_end
  
  movq $0, %rax

check_small_lexeme_end:
  popq %r12
  ret


# .compare_to_keywords
# Input
#   %rdi = start of lexeme
#   %rsi = length of lexeme
#
# Output
#   %rax = token value
#   %rdx = T/F valid token
#
# Clobbers:
#   None
# 
# Registers:
#   %r12 = start of lexeme
#   %r13 = length of lexeme
.compare_to_keywords:
  pushq %r12
  pushq %r13
  subq $8, %rsp

  movq %rdi, %r12
  movq %rsi, %r13

  # compare to return
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_return, %rdx
  movq $KEYWORD_RETURN_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_RETURN, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compare to if
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_if, %rdx
  movq $KEYWORD_IF_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_IF, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compare to else
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_else, %rdx
  movq $KEYWORD_ELSE_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_ELSE, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compare to while
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_while, %rdx
  movq $KEYWORD_WHILE_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_WHILE, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compare to fundef
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_function_declaration, %rdx
  movq $KEYWORD_FUNCTION_DECLARATION_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_FUNCTION_DECLARATION, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to let
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_let, %rdx
  movq $KEYWORD_LET_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_LET, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to addr
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_addr, %rdx
  movq $KEYWORD_ADDR_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_ADDR, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to load64
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_load_64, %rdx
  movq $KEYWORD_LOAD_64_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_LOAD_64, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to store64
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_store_64, %rdx
  movq $KEYWORD_STORE_64_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_STORE_64, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to load8
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_load_8, %rdx
  movq $KEYWORD_LOAD_8_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_LOAD_8, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to store8
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_store_8, %rdx
  movq $KEYWORD_STORE_8_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_STORE_8, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # compared to syscall
  movq %r12, %rdi
  movq %r13, %rsi
  movq $keyword_syscall, %rdx
  movq $KEYWORD_SYSCALL_LEN, %rcx
  call .lexeme_is_keyword
  testb %al, %al
  movq $TOKEN_SYSCALL, %rax
  movq $1, %rdx
  jnz compare_to_keywords_end

  # no valid token
  movq $0, %rdx

compare_to_keywords_end:
  addq $8, %rsp
  popq %r13
  popq %r12
  ret



# .lexeme_is_keyword
# Input
#   %rdi = start of lexeme
#   %rsi = length of lexeme
#   %rdx = keyword address
#   %rcx = length of keyword
#
# Output
#   %rax = T/F output
#
# Clobbers:
#   None
#
# Registers:
#   %r12 = start of lexeme
#   %r13 = length of lexeme
#   %r14 = keyword address
#   %r15 = length of keyword
.lexeme_is_keyword:
  pushq %r12
  pushq %r13
  pushq %r14
  pushq %r15
  subq $8, %rsp

  movq %rdi, %r12
  movq %rsi, %r13
  movq %rdx, %r14
  movq %rcx, %r15

  cmpq %r15, %r13
  jne lexeme_is_keyword_false
  movq %r12, %rdi
  movq %r14, %rsi
  movq %r13, %rdx
  call .compare_strs
  testb %al, %al
  jz lexeme_is_keyword_false
  movq $1, %rax
  jmp lexeme_is_keyword_end

lexeme_is_keyword_false:
  movq $0, %rax

lexeme_is_keyword_end:
  addq $8, %rsp
  popq %r15
  popq %r14
  popq %r13
  popq %r12
  ret


# .get_lexeme_length
# Input:
#   %rdi = start of token
#   %rsi = end of file
#
# Output:
#   %rax = length of token
#   %rdx = next cursor location
#
# Clobbers:
#   %rdi, %rsi, %rax, %rdx
#
# Registers:
#   %r12 = start of lexeme
#   %r13 = cursor
#   %r14 = end of file
.get_lexeme_length:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  movq %rdi, %r13
  movq %rsi, %r14

get_lexeme_length_loop:
  cmpq %r14, %r13
  jae get_lexeme_length_end

  movq %r13, %rdi
  call .is_delim
  testb %al, %al
  jnz get_lexeme_length_end

  incq %r13
  jmp get_lexeme_length_loop

get_lexeme_length_end:
  movq %r13, %rax
  subq %r12, %rax
  movq %r13, %rdx

  popq %r14
  popq %r13
  popq %r12
  ret






# .remove_whitespace
# Input:
#   %rdi = start of token
#   %rsi = end of file
# 
# Output:
#   %rax = token start
#   %rdx = eof reached T/F
#
# Clobbers:
#   %rdi, %rsi, %rax, %rdx
.remove_whitespace:
  pushq %r12
  pushq %r13
  subq $8, %rsp

  movq %rdi, %r12
  movq %rsi, %r13
remove_whitespace_loop:
  cmpq %r13, %r12
  jae remove_whitespace_eof

  movq %r12, %rdi
  call .is_whitespace
  testb %al, %al
  jz remove_whitespace_end

  incq %r12
  jmp remove_whitespace_loop

remove_whitespace_end:
  movq $0, %rdx
  movq %r12, %rax
  addq $8, %rsp
  popq %r13
  popq %r12
  ret

remove_whitespace_eof:
  movq %r12, %rax
  movq $1, %rdx
  addq $8, %rsp
  popq %r13
  popq %r12
  ret



