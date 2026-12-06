# Introdução:
Na segunda parte do trabalho, modificamos o nosso compilador de Pascal para gerar o código intermédio de um input dado e também o código em MIPS correspondente.
Para isso, modificamos ligeiramente o Lexer, Parser e AST(construtores de dados) antigos e criamos os seguintes ficheiros:

# SymbolTable.hs: 
Muda os construtores de AST para os tipos de Pascal e constrói uma tabela de variáveis a partir de declarações VarDecl, guardando o PascalType de cada nome. Valida expressões e statements para verificar variáveis duplicadas ou em falta, nomes de expressões e argumentos. É usada pelo INSTR.hs para as verificações.

# INSTR.hs: 
Código principal que recebe expressões e instruções da AST, usa SymbolTable para verificar expressões e statements, e converte-as em código intermédio e em MIPS. Para o código intermédio, criamos variáveis para cada instrução possível e para Atoms(correspondentes a variáveis ou temporários). Depois, definimos um registo para esse temporário.
  Ex: ao encontrar x, gera um endereço t1 := x . 
Para a geração do código em MIPS, inicialmente usamos IA que gerou o código todo de conversão sem usar alocação de registos, acedendo sempre à memória e reservando espaço na stack(o que não é suposto).
Agora, usamos registos temporários para cálculos/variáveis e labels/saltos para controlo de fluxo, controlando os registos livres ou usados. Expressões como o translateInstructions e translateSingleInstr vão converter o código intermédio para o respetivo código MIPS.

# Main.hs: 
Mudamos o Main para receber um programa como input, chamar o SymbolTable para construir a tabela de símbolos e depois gerar as instruções em código intermédio e um ficheiro Output.s com o código MIPS.

# Testes finais: 
Agora com código intermédio e código em MIPS, os testes e o output foram mais difíceis de verificar. No caso de a AST e das instruções de código intermédio, demos algumas expressões de exemplo e olhamos para o output para confirmar se estava certo. No caso do código MIPS, usamos MARS para seguir cada passo na compilação das expressões e para verificar se os registos estavam a ser usados corretamente.



# Para testar ExampleWhile:
alex Lexer.x && happy Parser.y --ghc && ghc Main.hs Lexer.hs Parser.hs -o test && ./test < ExampleWhile.txt