

all: build

bin/error.o: error.s
	as -g error.s -o bin/error.o

bin/io.o: io.s
	as -g io.s -o bin/io.o

bin/string.o: string.s
	as -g string.s -o bin/string.o

bin/main.o: main.s
	as -g main.s -o bin/main.o

bin/lexer.o: lexer.s
	as -g lexer.s -o bin/lexer.o


build: bin/error.o bin/io.o bin/string.o bin/main.o bin/lexer.o
	ld bin/main.o bin/error.o bin/io.o bin/string.o bin/lexer.o -o aurora

clean:
	rm bin/*.o
	