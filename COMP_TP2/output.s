.data
.align 2
i: .space 4

.text
.globl main
main:
    addiu $sp, $sp, -40
    sw $fp, 36($sp)
    sw $ra, 32($sp)
    addiu $fp, $sp, 40
    li $t0, 0
    sw $t0, -12($fp)
    lw $t0, -12($fp)
    sw $t0, i
__while_start_1:
    lw $t0, i
    sw $t0, -12($fp)
    li $t0, 3
    sw $t0, -20($fp)
    lw $t0, -12($fp)
    lw $t1, -20($fp)
    slt $t2, $t0, $t1
    sw $t2, -24($fp)
    lw $t0, -24($fp)
    beq $t0, $zero, __while_end_2
    lw $t0, i
    sw $t0, -12($fp)
    lw $t0, -12($fp)
    move $a0, $t0
    li $v0, 1
    syscall
    li $a0, 10
    li $v0, 11
    syscall
    lw $t0, i
    sw $t0, -12($fp)
    li $t0, 1
    sw $t0, -20($fp)
    lw $t0, -12($fp)
    lw $t1, -20($fp)
    add $t2, $t0, $t1
    sw $t2, -24($fp)
    lw $t0, -24($fp)
    sw $t0, i
    j __while_start_1
__while_end_2:
    move $sp, $fp
    lw $ra, -8($sp)
    lw $t3, -4($sp)
    move $fp, $t3
    li $v0, 10
    syscall
