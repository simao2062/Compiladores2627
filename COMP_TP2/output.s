.data
.align 2
x: .space 4

.text
.globl main
main:
    addiu $sp, $sp, -32
    sw $fp, 28($sp)
    sw $ra, 24($sp)
    addiu $fp, $sp, 32
    lw $t0, x
    sw $t0, -12($fp)
    li $t0, 2
    sw $t0, -16($fp)
    li $t0, 5
    sw $t0, -20($fp)
    lw $t0, -16($fp)
    lw $t1, -20($fp)
    mul $t2, $t0, $t1
    sw $t2, -24($fp)
    lw $t0, -12($fp)
    lw $t1, -24($fp)
    sub $t2, $t0, $t1
    sw $t2, -28($fp)
    move $sp, $fp
    lw $ra, -8($sp)
    lw $t3, -4($sp)
    move $fp, $t3
    li $v0, 10
    syscall
