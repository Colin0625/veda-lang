.include "constants.s"

.section .text

.global .print_str
.global .print_newline
.global .str_len
.global .compare_strs
.global .is_delim
.global .is_whitespace
.global .is_number
.global .int_to_str
.global .is_operator
.global .is_identifier
.global .string_table_add
.global .string_table_count
.global .store_all_strings


# .print_str
# Input:
#   %rdi = pointer to string
#   %rsi = size of string
#
# Output:
#   %rax = characters written?
#
# Clobbers:
#   None
.print_str:
  movq $SYS_WRITE, %rax       # write syscall
  movq %rsi, %rdx
  movq %rdi, %rsi
  movq $STDOUT, %rdi       # stdout
  syscall
  ret

# .print_newline
# Input:
#   None
# 
# Output:
#   None
#
# Clobbers
#   %rdi, %rsi, %rdx
.print_newline:
  movq $SYS_WRITE, %rax
  movq $STDOUT, %rdi
  movq $newline, %rsi
  movq $1, %rdx
  syscall
  ret

  
# .str_len
# Input:
#   %rdi = pointer to string
#
# Output:
#   %rax = length of string
#
# Clobbers:
#   None
.str_len:
  xorq %rax, %rax     # set %rax to 0
str_len_loop:
  cmpb $0, (%rdi, %rax, 1)
  je end_str_len_loop
  incq %rax
  jmp str_len_loop
end_str_len_loop:
  ret




# .compare_strs
# Input:
#   %rdi = pointer to first string
#   %rsi = pointer to second string
#   %rdx = length to compare
#
# Output:
#   %rax = T/F output
#
# Clobbers:
#   %rax, %rdi, %rsi, %rdx, %r8
.compare_strs:
  xorq %r8, %r8

compare_str_loop:
  cmpq %r8, %rdx
  je end_compare_str_loop_true
  movb (%rdi, %r8, 1), %r10b
  cmpb %r10b, (%rsi, %r8, 1)
  jne end_compare_str_loop_false
  incq %r8
  jmp compare_str_loop

end_compare_str_loop_false:
  movq $0, %rax
  ret

end_compare_str_loop_true:
  movq $1, %rax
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
  pushq %r12
  movq %rdi, %r12
  call .is_whitespace
  testb %al, %al
  jnz end_is_delim_true

  movb (%r12), %r8b
  cmpb %r8b, delim_semicolon
  je end_is_delim_true
  cmpb %r8b, delim_open_paren
  je end_is_delim_true
  cmpb %r8b, delim_close_paren
  je end_is_delim_true
  cmpb %r8b, delim_open_curly
  je end_is_delim_true
  cmpb %r8b, delim_close_curly
  je end_is_delim_true
  cmpb %r8b, add_op
  je end_is_delim_true
  cmpb %r8b, sub_op
  je end_is_delim_true
  cmpb %r8b, mlt_op
  je end_is_delim_true
  cmpb %r8b, div_op
  je end_is_delim_true
  cmpb %r8b, assign
  je end_is_delim_true
  cmpb %r8b, less_than
  je end_is_delim_true
  cmpb %r8b, greater_than
  je end_is_delim_true
  cmpb %r8b, not_operator
  je end_is_delim_true
  cmpb %r8b, delim_comma
  je end_is_delim_true
  cmpb %r8b, delim_quote
  je end_is_delim_true

  popq %r12
  movq $0, %rax
  ret
end_is_delim_true:
  popq %r12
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
  cmpb %r8b, delim_space
  je end_is_whitespace_true
  cmpb %r8b, delim_newline
  je end_is_whitespace_true
  cmpb %r8b, delim_tab
  je end_is_whitespace_true

  movq $0, %rax
  ret
end_is_whitespace_true:
  movq $1, %rax
  ret



# .is_number
# Input:
#   %rdi = pointer to first character
#   %rsi = length of string
#
# Output:
#   %rax = T/F output
#   %rdx = number in 64 bit integer form
#
# Clobbers:
#   None
# 
# Registers:
#   %r8 = pointer to first char
#   %r9 = length of string
#   %r10 = cursor to add to %r8
#   %r11 = temporary storage of current char
.is_number:
  movq %rdi, %r8
  movq %rsi, %r9
  xorq %r10, %r10
  movq $0, %rdx
  movq $1, %rax

  testq %r9, %r9
  jz is_number_false
is_number_loop:
  cmpq %r9, %r10
  jae is_number_end

  movzbq (%r8, %r10, 1), %r11
  cmpb $'0', %r11b
  jb is_number_false
  cmpb $'9', %r11b
  ja is_number_false
  subq $'0', %r11
  imulq $10, %rdx
  jo is_number_false
  addq %r11, %rdx
  jo is_number_false
  incq %r10
  jmp is_number_loop

is_number_false:
  movq $0, %rax
  movq $0, %rdx

is_number_end:
  ret



# .is_identifier
# Input:
#   %rdi = pointer to first character
#   %rsi = length of string
#
# Output:
#   %rax = T/F output
# Registers:
#   %r12 = pointer to first character
#   %r13 = length of string
#   %r14 = cursor
.is_identifier:
  pushq %r12
  pushq %r13
  pushq %r14

  movq %rdi, %r12
  movq %rsi, %r13
  xorq %r14, %r14

  testq %rsi, %rsi
  jz is_identifier_false

  movq %r12, %rdi
  call .is_letter
  testb %al, %al
  jnz is_identifier_loop
  cmpb $'_', (%r12)
  je is_identifier_loop
  jmp is_identifier_false

is_identifier_loop:
  incq %r14

  cmpq %r13, %r14
  jae is_identifier_true

  leaq (%r12, %r14, 1), %rdi
  call .is_letter
  testb %al, %al
  jnz is_identifier_loop

  cmpb $'_', (%r12, %r14, 1)
  jz is_identifier_loop

  leaq (%r12, %r14, 1), %rdi
  call .is_digit
  testb %al, %al
  jnz is_identifier_loop

  jmp is_identifier_false

is_identifier_true:
  movq $1, %rax
  jmp is_identifier_end

is_identifier_false:
  movq $0, %rax

is_identifier_end:
  popq %r14
  popq %r13
  popq %r12
  ret



# .is_operator
# Input:
#   %rdi = pointer to character
#
# Output:
#   %rax = T/F output
#
# Clobbers:
#   None
.is_operator:
  movq %rdi, %r8
  cmpq $TOKEN_ADD_OP, %r8 
  je end_is_operator_true
  cmpq $TOKEN_SUB_OP, %r8
  je end_is_operator_true
  cmpq $TOKEN_MLT_OP, %r8
  je end_is_operator_true
  cmpq $TOKEN_DIV_OP, %r8
  je end_is_operator_true

  movq $0, %rax
  ret
end_is_operator_true:
  movq $1, %rax
  ret


# .int_to_str
# Input:
#   %rdi = signed 64-bit integer
#   %rsi = output buffer address (at least 21 bytes)
#
# Output:
#   %rax = pointer to resulting string
#   %rdx = length of resulting string
#
# Registers:
#   %r8  = cursor
#   %r9  = divisor (10)
#   %r10 = length
#   %r11 = negative flag
.int_to_str:
  movq %rdi, %rax
  leaq 20(%rsi), %r8
  movq $10, %r9
  xorq %r10, %r10
  xorq %r11, %r11

  movb $0, (%r8)

  # Handle negative integers
  testq %rax, %rax
  jns int_to_str_loop

  movq $1, %r11
  negq %rax

int_to_str_loop:
  xorq %rdx, %rdx
  divq %r9

  # Convert remainder to ASCII
  addb $'0', %dl

  decq %r8
  movb %dl, (%r8)
  incq %r10

  # Continue until quotient is zero
  testq %rax, %rax
  jnz int_to_str_loop

  # Add negative sign if necessary
  testq %r11, %r11
  jz int_to_str_end

  decq %r8
  movb $'-', (%r8)
  incq %r10

int_to_str_end:
  movq %r8, %rax
  movq %r10, %rdx
  ret






# .is_letter
# Input:
#   %rdi = pointer to character
#
# Output:
#   %rax = T/F output
.is_letter:
  movzbq (%rdi), %r11
  cmpb $'a', %r11b
  jb check_uppercase
  cmpb $'z', %r11b
  ja check_uppercase
  jmp is_letter_true
check_uppercase:
  cmpb $'A', %r11b
  jb is_letter_false
  cmpb $'Z', %r11b
  ja is_letter_false
is_letter_true:
  movq $1, %rax
  jmp is_letter_end
is_letter_false:
  movq $0, %rax
is_letter_end:
  ret




# .is_digiet
# Input:
#   %rdi = pointer to character
#
# Output:
#   %rax = T/F output
.is_digit:
  movzbq (%rdi), %r11
  cmpb $'0', %r11b
  jb is_digit_false
  cmpb $'9', %r11b
  ja is_digit_false
  movq $1, %rax
  ret

is_digit_false:
  movq $0, %rax
  ret





# .string_table_add
# Input:
#   %rdi = string start
#   %rsi = string length
.string_table_add:
  pushq %r12
  movq string_table_size(%rip), %r12
  cmpq $STRING_TABLE_MAX_ENTRIES, %r12
  je .syntax_error
  imulq $STRING_TABLE_ENTRY_SIZE, %r12
  addq $string_table, %r12
  movq %rdi, (%r12)
  movq %rsi, 8(%r12)
  incq string_table_size(%rip)
  popq %r12
  ret

# .string_table_count
.string_table_count:
  movq string_table_size(%rip), %rax
  ret


# .store_all_strings
.store_all_strings:
  pushq %r12
  pushq %r13
  subq $8, %rsp

  xorq %r12, %r12
  movq string_table_size(%rip), %r13

  call .emit_rodata_section

store_all_strings_loop:
  cmpq %r13, %r12
  jge store_all_strings_end
  
  movq %r12, %rdi

  imulq $STRING_TABLE_ENTRY_SIZE, %r12, %rax
  leaq string_table(%rip), %rcx
  movq (%rcx, %rax, 1), %rsi 
  movq 8(%rcx, %rax, 1), %rdx

  call .emit_string_storage
  incq %r12
  jmp store_all_strings_loop

store_all_strings_end:
  addq $8, %rsp
  popq %r13
  popq %r12
  ret






.section .bss
.balign 8
.equ STRING_TABLE_MAX_ENTRIES, 256
.equ STRING_TABLE_ENTRY_SIZE, 16

string_table_size:
  .skip 8

string_table:
  .skip STRING_TABLE_ENTRY_SIZE * STRING_TABLE_MAX_ENTRIES





