

all: build

bin/error.o: error.s
	as error.s -o bin/error.o

bin/io.o: io.s
	as io.s -o bin/io.o

bin/string.o: string.s
	as string.s -o bin/string.o

bin/main.o: main.s
	as main.s -o bin/main.o


build: bin/error.o bin/io.o bin/string.o bin/main.o
	ld bin/main.o bin/error.o bin/io.o bin/string.o -o aurora

clean:
	rm bin/*.o
	