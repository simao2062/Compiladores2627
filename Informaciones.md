- compileExprChecked valida os nomes de uma expressão com uma tabela existente
  antes de gerar código intermédio.

- O parser atual aceita expressões aritméticas/booleanas e statements, mas ainda
  não declarações Pascal. buildSymbolTable converte declarações VarDecl para
  tipos da tabela; compileExprChecked e compileStatementsChecked validam nomes
  quando recebem uma tabela. Main ainda não chama estes métodos porque o parser
  não fornece declarações. A validação confirma existência, não compatibilidade
  de tipos.
- Booleanos suportados: true, false, not, and, or e comparações =, <>, <, <=,
  > e >=. Os valores booleanos são representados em MIPS como 0 (false) e
  1 (true); and/or são operações bitwise sobre estes valores.

- Atribuições simples também são suportadas, por exemplo:
  x := 7; y := x * 2; writeln(y)
  A variável de destino é reservada na secção .data e recebe o resultado
  calculado pela expressão à direita. Ainda não há verificação de declarações
  nem de compatibilidade de tipos, pois o parser de programas e declarações
  ainda não está integrado.

- Condicionais if/then/else também são compiladas. O código intermédio usa
  ifFalse/goto e rótulos; o MIPS usa beq/j. Os corpos podem ser uma instrução
  ou um bloco begin/end. Exemplo:
  if 2 < 3 then begin writeln(1); writeln(2) end else writeln(3)

- Ciclos while também são compilados. O gerador marca o início do ciclo,
  volta a avaliar a condição em cada iteração e salta para o fim quando ela
  é falsa. Exemplo:
  i := 0; while i < 3 do begin writeln(i); i := i + 1 end


# Elimar ficheiros desnessários
rm *.hi *.o Lexer.hs Parser.hs test *.s

# exemplo:

t2 := t1 + 3 === AssignBinOp "t2" (VarAtom "t1") PLUS (Number 3.0)

# Para compilar e testar expr. aritm.:

alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && printf 'x - 2\*5\n' | ./test

# Para compilar e testar expr. bool.:

alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && printf '3 + 2 < 6 and not false\n' | ./test

# Para testar read/write (valores inteiros e booleanos):

alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && printf 'x := 7; readln(x); writeln(x)\n' | ./test

# Para testar atribuições e uso de uma variável no cálculo seguinte:

ghc Main.hs Lexer.hs Parser.hs -o test && printf 'x := 7; y := x \* 2; writeln(y)\n' | ./test

# Para testar if/then/else no MARS:

alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && printf 'if 2 < 3 then writeln(1) else writeln(2)\n' | ./test
Abrir output.s no MARS; o resultado esperado é 1.

# Para testar while no MARS:

alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && printf 'i := 0; while i < 3 do begin writeln(i); i := i + 1 end\n' | ./test

alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && ./test < ExampleWhile.txt


Abrir output.s no MARS; o resultado esperado é 0, 1, 2 (um por linha).

O programa mostra as instruções intermédias e grava o MIPS em output.s.
No MARS, syscall 5 lê inteiros e syscall 1 imprime inteiros/booleanos (false=0,
true=1). write não acrescenta quebra de linha; writeln acrescenta.
Programas têm de incluir uma secção `var` com pelo menos uma declaração; os
nomes declarados são reservados na secção `.data` do MIPS, sem validação de
declarações ou tipos pela SymbolTable.
`write` e `writeln` também aceitam literais de texto, impressos com syscall 4.
readln sem argumentos descarta os caracteres até ao fim da linha.
Argumentos formatados (expr:largura:precisão) e números reais ainda não são
suportados pelo backend MIPS atual.






.data
.align 2
percentage: .space 4
score: .space 4
maxscore: .space 4
__string_11: .asciiz "percentage is higher!"

.text
.globl main
main:
    addiu $sp, $sp, -48
    sw $fp, 44($sp)
    sw $ra, 40($sp)
    addiu $fp, $sp, 48
    li $t0, 80
    sw $t0, percentage
    li $t0, 16
    sw $t0, score
    li $t0, 20
    sw $t0, maxscore
__while_start_1:
    lw $t0, percentage
    li $t1, 40
    sge $t0, $t0, $t1
    beq $t0, $zero, __while_end_2
    la $a0, __string_11
    li $v0, 4
    syscall
    li $a0, 10
    li $v0, 11
    syscall
    lw $t0, percentage
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, percentage
    j __while_start_1
__while_end_2:
_readline_19:
    li $v0, 12
    syscall
    li $t0, 10
    bne $v0, $t0, _readline_19
    move $sp, $fp
    lw $ra, -8($sp)
    lw $t3, -4($sp)
    move $fp, $t3
    li $v0, 10
    syscall



.data
.align 2
percentage: .space 4
score: .space 4
maxscore: .space 4
__string_11: .asciiz "percentage is higher!"

.text
.globl main
main:
    li $t0, 80
    sw $t0, percentage
    li $t0, 16
    sw $t0, score
    li $t0, 20
    sw $t0, maxscore
__while_start_1:
    lw $t0, percentage
    li $t1, 40
    sge $t0, $t0, $t1
    beq $t0, $zero, __while_end_2
    la $a0, __string_11
    li $v0, 4
    syscall
    li $a0, 10
    li $v0, 11
    syscall
    lw $t0, percentage
    li $t1, 1
    sub $t0, $t0, $t1
    sw $t0, percentage
    j __while_start_1
__while_end_2:
_readline_19:
    li $v0, 12
    syscall
    li $t0, 10
    bne $v0, $t0, _readline_19
    li $v0, 10
    syscall