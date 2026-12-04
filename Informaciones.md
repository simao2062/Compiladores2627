# Elimar ficheiros desnessários
rm *.hi *.o Lexer.hs Parser.hs test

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
