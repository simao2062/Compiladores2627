.data
.align 2

.text
.globl main
main:
    addiu $sp, $sp, -40
    sw $fp, 36($sp)
    sw $ra, 32($sp)
    addiu $fp, $sp, 40
    li $t0, 3
    sw $t0, -12($fp)
    li $t0, 2
    sw $t0, -16($fp)
    lw $t0, -12($fp)
    lw $t1, -16($fp)
    add $t2, $t0, $t1
    sw $t2, -20($fp)
    li $t0, 6
    sw $t0, -24($fp)
    lw $t0, -20($fp)
    lw $t1, -24($fp)
    slt $t2, $t0, $t1
    sw $t2, -28($fp)
    li $t0, 0
    sw $t0, -32($fp)
    lw $t0, -32($fp)
    seq $t2, $t0, $zero
    sw $t2, -36($fp)
    lw $t0, -28($fp)
    lw $t1, -36($fp)
    and $t2, $t0, $t1
    sw $t2, -40($fp)
    move $sp, $fp
    lw $ra, -8($sp)
    lw $t3, -4($sp)
    move $fp, $t3
    li $v0, 10
    syscall
