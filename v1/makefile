
all: build


build: main.vd
	./vedav0 main.vd
	as -g a.s -o bin/a.o
	ld bin/a.o -o vedav1

clean:
	rm bin/*.o *.o a.s a
	