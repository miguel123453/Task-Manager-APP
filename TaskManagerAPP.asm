.data
task_titles:    .space 100     # space for 5 titles, 20 chars each
task_flags:     .space 20      # space for 20 flags (0/1)
task_count:     .word 0

newline:        .asciiz "\n"
menu:           .asciiz "\n1. Add Task\n2. Complete Task\n3. Show Tasks\n4. Exit\nChoose: "
enter_title:    .asciiz "Enter task title: "
enter_index:    .asciiz "Enter task number: "
completed_msg:  .asciiz "Task marked complete.\n"
invalid_msg:    .asciiz "Invalid choice.\n"
task_list_hdr:  .asciiz "\n--- Task List ---\n"

.text
.globl main

main:
    # menu loop
menu_loop:
    li $v0, 4
    la $a0, menu
    syscall

    li $v0, 5       # read int
    syscall
    move $t0, $v0   # choice

    beq $t0, 1, add_task
    beq $t0, 2, complete_task
    beq $t0, 3, show_tasks
    beq $t0, 4, exit_program

    # invalid choice
    li $v0, 4
    la $a0, invalid_msg
    syscall
    j menu_loop


# --- Add Task ---
add_task:
    # ask for title
    li $v0, 4
    la $a0, enter_title
    syscall

    li $v0, 8       # read string
    la $a0, task_titles
    li $a1, 20      # max length
    syscall

    # store completion flag = 0
    la $t1, task_flags
    lw $t2, task_count
    sll $t3, $t2, 2
    add $t1, $t1, $t3
    sw $zero, 0($t1)

    # increment task_count
    lw $t2, task_count
    addi $t2, $t2, 1
    sw $t2, task_count

    j menu_loop


# --- Complete Task ---
complete_task:
    li $v0, 4
    la $a0, enter_index
    syscall

    li $v0, 5       # read int
    syscall
    move $t1, $v0   # task number

    lw $t2, task_count
    bge $t1, $t2, invalid_complete

    # mark complete
    la $t3, task_flags
    sll $t4, $t1, 2
    add $t3, $t3, $t4
    li $t5, 1
    sw $t5, 0($t3)

    li $v0, 4
    la $a0, completed_msg
    syscall
    j menu_loop

invalid_complete:
    li $v0, 4
    la $a0, invalid_msg
    syscall
    j menu_loop


# --- Show Tasks ---
show_tasks:
    li $v0, 4
    la $a0, task_list_hdr
    syscall

    lw $t0, task_count
    li $t1, 0

show_loop:
    beq $t1, $t0, menu_loop

    # print task index
    li $v0, 1
    move $a0, $t1
    syscall

    # print ": "
    li $v0, 4
    la $a0, newline
    syscall

    # (for simplicity: printing one title here, expand for all tasks)
    li $v0, 4
    la $a0, task_titles
    syscall

    addi $t1, $t1, 1
    j show_loop


# --- Exit ---
exit_program:
    li $v0, 10
    syscall
