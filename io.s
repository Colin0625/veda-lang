.include "constants.s"

.section .text

.global .check_cl_arguments
.global .load_source
.global .open_file
.global .read_file
.global .close_file
.global .open_new_file



# .check_cl_arguments
# Input:
#   %rdi = pointer to argc
#
# Output: 
#   %rax = number of command line arguments
#   %rdx = pointer to argv[1]
#
# Clobbers:
#   None
.check_cl_arguments:
  movq (%rdi), %rax   # load number of arguments
  cmpq $2, %rax       # compare with 2
  jl .exit_error      # exit if less than 2
  movq 16(%rdi), %rdx # save pointer to argv[1] to %rdx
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
  movq $SYS_OPEN, %rax       # open syscall
  movq $O_RDONLY, %rsi       # access mode, 0 for read only
  syscall             # calls the open syscall
  cmpq $0, %rax
  jl .exit_error
  ret


# .open_new_file
# Input:
#   %rdi = pointer to file name
# Output:
#   %rax = file descriptor of file
#
# Clobbers:
#   %rsi
.open_new_file:
  movq $2, %rax                   # syscall number for sys_open
  movq $0101, %rsi                # 2nd arg: flags (O_WRONLY | O_CREAT in octal: 01 | 0100 = 0101)
  movq $0644, %rdx                # 3rd arg: file permissions (-rw-r--r--)
  syscall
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
  movq $SYS_READ, %rax       # read syscall code
  syscall
  cmpq $0, %rax
  jl .exit_error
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
  movq $SYS_CLOSE, %rax       # close syscall
  syscall
  cmpq $0, %rax
  jl .exit_error
  ret


# .load_source
# Input:
#   %rdi = pointer to filename
#   %rsi = output buffer address
#   %rdx = source file name buffer
#
# Output:
#   %rax = number of bytes read
#
# Clobbers:
#   %rax, %rdi, %rsi, %rdx, %r14
#
# Registers:
#   %r12 = number of bytes read
#   %r13 = source file descriptor
.load_source:
  pushq %rdi
  pushq %rsi
  pushq %rdx

  movq %rdi, (%rdx)             # save input file name to memory
  movq %rsi, %r14

  call .open_file
  movq %rax, %r13             # save input file descriptor to memory

  movq %rax, %rdi             # file descriptor
  movq %r14, %rsi             # location of buffer
  movq $SOURCE_CAPACITY, %rdx # max number of bytes to read
  call .read_file
  movq %rax, %r12

  movq %r13, %rdi
  call .close_file

  movq %r12, %rax

  popq %rdx
  popq %rsi
  popq %rdi
  ret
