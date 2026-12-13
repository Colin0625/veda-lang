.section .text
.global _start

_start:
  call .check_cl_arguments

  movq %rdx, %rdi             # save pointer to first command line argument
  call .open_file
  movq %rax, %r14             # %r14 holds file descriptor
  movq %rdi, input_file_name  # save input file name to memory

  movq %r14, input_fd         # save input file descriptor to memory

  movq %r14, %rdi             # file descriptor
  movq $buffer, %rsi          # location of buffer
  movq $buffer_len, %rdx      # max number of bytes to read
  call .read_file

  movq $buffer, %rsi           # pointer to file contents
  movq %rax, %rdx
  call .print_str
  call .print_newline

















  movq input_fd, %rdi
  call .close_file
  jmp .exit

  

  
  



























# .check_cl_arguments
# Input:
#   None
#
# Output: 
#   %rax = number of command line arguments
#   %rdx = pointer to argv[1]
#
# Clobbers:
#   None
.check_cl_arguments:
  movq 8(%rsp), %rax   # load number of arguments
  cmpq $2, %rax       # compare with 2
  jl .exit_error      # exit if less than 2
  movq 24(%rsp), %rdx # save pointer to argv[1] to %rdx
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
count_loop:
  cmpb $0, (%rdi, %rax, 1)
  je end_loop
  incq %rax
  jmp count_loop
end_loop:
  ret



# .open_file
# Input:
#   %rdi = pointer to file name
#
# Output:
#   %rax = file descriptor of file
#
# Clobbers:
#   %rsi
.open_file:
  movq $2, %rax       # open syscall
  movq $0, %rsi       # access mode, 0 for read only
  syscall             # calls the open syscall

  # check success
  cmpq $0, %rax
  jl .exit_error
  ret


# .read_file
# Input:
#   %rdi = file descriptor
#   %rsi = address of buffer
#   %rdx = max number of bytes to read
#
# Output:
#   %rax = number of bytes read
#
# Clobbers:
#   None
.read_file:
  movq $0, %rax       # read syscall code
  syscall
  ret





# .close_file
# Input:
#   %rdi = file descriptor of file to close
#
# Output:
#   None
#
# Clobbers:
#   None
.close_file:
  movq $3, %rax       # close syscall
  syscall
  ret



# .print_str
# Input:
#   %rsi = pointer to string
#   %rdx = size of string
#
# Output:
#   %rax = characters written?
#
# Clobbers:
#   None
.print_str:
  movq $1, %rax       # write syscall
  movq $1, %rdi       # stdout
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
  movq $1, %rax
  movq $1, %rdi
  movq $newline, %rsi
  movq $1, %rdx
  syscall
  ret



.exit_error:
  movq $60, %rax
  movq $1, %rdi
  syscall

.exit:  
  # exit the program
  movq $60, %rax      # exit syscall
  movq $0, %rdi       # set exit code to 0
  syscall


.exit_with_code:
  movq $60, %rax
  syscall


.equ buffer_len, 4096

.section .rodata
newline:
  .ascii "\n"

.section .bss
buffer:
  .skip buffer_len

input_file_name:
  .skip 8

input_fd:
  .skip 8

output_fd:
  .skip 8

input_file_length:
  .skip 8




