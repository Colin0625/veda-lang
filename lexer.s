.include "constants.s"

.section .text

.global .next_token





# .next_token
# Input:
#   %rdi = start of token
#   %rsi = end of file
# 
# Output:
#   %rax = token
#   %rdx = next token start
#
# Clobbers:
#   None
#
# Registers:
#   %r12 = start of token
#   %r13 = length of string
#   %r14 = cursor
#   %r15 = end of file
.next_token:
  pushq %r12
  pushq %r13
  pushq %r14
  pushq %r15
  subq $8, %rsp

  movq %rsi, %r15
  
  call .remove_whitespace
  movq %rax, %r12
  movq %rax, %r14
  testb %dl, %dl
  jz token_loop
  jmp reached_eof

token_loop:
  call .get_token_length
  movq %rax, %r13
  movq %rdx, %r14

compare_to_tokens:
  movq %r12, %rdi
  movq %r13, %rsi
  call .print_str
  call .print_newline

compare_to_return_len:
  cmpq $KEYWORD_RETURN_LEN, %r13
  jne compare_to_if
  movq %r12, %rdi
  movq $keyword_return, %rsi
  movq %r13, %rdx
  call .compare_strs
  testb %al, %al
  jz compare_to_if
  movq $TOKEN_RETURN, %rax
  jmp end_next_token
  

compare_to_if:
  jmp throw_invalid_syntax


throw_invalid_syntax:
  movq $invalid_syntax_msg, %rdi
  movq $INVALID_SYNTAX_MSG_LENGTH, %rsi
  call .print_str
  call .print_newline
  call .exit_error

reached_eof:
  movq $TOKEN_EOF, %rax
  
end_next_token:
  movq %r14, %rdx
  addq $8, %rsp
  popq %r15
  popq %r14
  popq %r13
  popq %r12
  ret






# .get_token_length
# Input:
#   %rdi = start of token
#   %rsi = end of file
#
# Output:
#   %rax = length of token
#   %rdx = next cursor location
#
# Clobbers:
#   None
#
# Registers:
#   %r12 = cursor
#   %r13 = start of token
#   %r14 = end of file
.get_token_length:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  movq %rdi, %r13
  movq %rsi, %r14

get_token_length_loop:
  cmpq %r14, %r13
  jae get_token_length_end

  movq %r13, %rdi
  call .is_delim
  testb %al, %al
  jnz get_token_length_end

  incq %r13
  jmp get_token_length_loop

get_token_length_end:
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
remove_whitespace_loop:
  cmpq %rsi, %rdi
  jae remove_whitespace_eof

  call .is_whitespace
  testb %al, %al
  jz remove_whitespace_end

  incq %rdi
  jmp remove_whitespace_loop

remove_whitespace_end:
  movq $0, %rdx
  movq %rdi, %rax
  ret

remove_whitespace_eof:
  movq $1, %rdx
  ret








# .is_delim
# Input:
#   %rdi = pointer to character
#
# Output:
#   %rax = T/F output
#
# Clobbers:
#   None
.is_delim:
  movb (%rdi), %r8b
  cmpb %r8b, char_space
  je end_is_delim_true
  cmpb %r8b, char_semicolon
  je end_is_delim_true

  movq $0, %rax
  ret

end_is_delim_true:
  movq $1, %rax
  ret
  

# .is_whitespace
# Input:
#   %rdi = pointer to character
#
# Output:
#   %rax = T/F output
#
# Clobbers:
#   None
.is_whitespace:
  movb (%rdi), %r8b
  cmpb %r8b, char_space
  je end_is_whitespace_true
  movq $0, %rax
  ret
end_is_whitespace_true:
  movq $1, %rax
  ret



.section .rodata
char_space:
  .ascii " "
char_semicolon:
  .ascii ";"
