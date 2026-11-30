.data
.align 2
x: .space 4

.text
.globl main
main:
    addiu $sp, $sp, -16
    sw $fp, 12($sp)
    sw $ra, 8($sp)
    addiu $fp, $sp, 16
    li $t0, 7
    sw $t0, -12($fp)
    lw $t0, -12($fp)
    sw $t0, x
    li $v0, 5
    syscall
    sw $v0, x
    lw $t0, x
    sw $t0, -12($fp)
    lw $t0, -12($fp)
    move $a0, $t0
    li $v0, 1
    syscall
    li $a0, 10
    li $v0, 11
    syscall
    move $sp, $fp
    lw $ra, -8($sp)
    lw $t3, -4($sp)
    move $fp, $t3
    li $v0, 10
    syscall
