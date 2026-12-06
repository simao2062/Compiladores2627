Introdução:
Na segunda parte do trabalho, modificamos o nosso compilador de Pascal para gerar o código intermédio de um input dado e também o código em MIPS correspondente.
Para isso, criamos os seguintes ficheiros:

- INSTR.hs: Código principal que trata das instruções e variáveis recebidas pelo código e converte-as em código intermédio e em instruções MIPS.
Para o código intermédio, criamos variáveis para cada instrução possível e para Atoms(correspondentes a variáveis ou números). 
  Ex: ao encontrar x, gera um endereço t1 := x

- SymbolTable.hs: constrói uma tabela de variáveis a partir de declarações
  VarDecl, guardando o PascalType de cada nome. Usa StateT para inserir e
  consultar símbolos e Either para devolver erros de declarações duplicadas
  ou variáveis não declaradas. Os nomes são tratados sem distinguir maiúsculas
  de minúsculas.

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