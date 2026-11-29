- INSTR.hs: trata das instruções e variáveis recebidas pelo código(como texto) e cria endereços do cód interm.
  Ex: ao encontrar x, gera um endereço t1 := x

- SymbolTable.hs: constrói uma tabela de variáveis a partir de declarações
  VarDecl, guardando o PascalType de cada nome. Usa StateT para inserir e
  consultar símbolos e Either para devolver erros de declarações duplicadas
  ou variáveis não declaradas. Os nomes são tratados sem distinguir maiúsculas
  de minúsculas.

- compileExprChecked valida os nomes de uma expressão com uma tabela existente
  antes de gerar código intermédio.

- O parser atual aceita expressões aritméticas e booleanas, mas ainda não
  declarações Pascal. Por isso, a tabela ainda não é construída automaticamente
  pelo Main; essa ligação será feita quando o parser aceitar programas.
- Booleanos suportados: true, false, not, and, or e comparações =, <>, <, <=,
  > e >=. Os valores booleanos são representados em MIPS como 0 (false) e
  1 (true); and/or são operações bitwise sobre estes valores.