# $(error Unimplemented)

#TODO : Implement the Makefile
C_SRC   =$(sort $(wildcard *.c))
OBJ     =$(patsubst %.c,%.o,$(C_SRC))

all:$(OBJ)

%.o:%.c
	$(GCC) $(CFLAG) -c $< -o $@

clean:
	rm -f $(OBJ)