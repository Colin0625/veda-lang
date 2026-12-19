

all: build

bin/error.o: error.s constants.s
	as -g error.s -o bin/error.o

bin/io.o: io.s constants.s
	as -g io.s -o bin/io.o

bin/string.o: string.s constants.s
	as -g string.s -o bin/string.o

bin/main.o: main.s constants.s
	as -g main.s -o bin/main.o

bin/lexer.o: lexer.s constants.s
	as -g lexer.s -o bin/lexer.o

bin/parser.o: parser.s constants.s
	as -g parser.s -o bin/parser.o

bin/codegen.o: codegen.s constants.s
	as -g codegen.s -o bin/codegen.o

bin/symbols.o: symbols.s constants.s
	as -g symbols.s -o bin/symbols.o


build: bin/error.o bin/io.o bin/string.o bin/main.o bin/lexer.o bin/parser.o bin/codegen.o bin/symbols.o
	ld bin/main.o bin/error.o bin/io.o bin/string.o bin/lexer.o bin/parser.o bin/codegen.o bin/symbols.o -o veda.o

clean:
	rm bin/*.o *.o a.s a
	