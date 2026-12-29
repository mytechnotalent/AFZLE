# =============================================================
# FILE: Makefile
#
# DESCRIPTION:
# Build the programs of this week.
#
# BRIEF:
# make        builds every working program with NASM/GCC.
# make NAME   builds one program, broken.asm included.
# make clean  removes the programs and object files.
#
# AUTHOR: Kevin Thomas
# CREATION DATE: December 28, 2026
# UPDATE DATE: December 28, 2026
# =============================================================

# Programs of this week
PROGRAMS := price_fixed counted tests pointer_fixed pointer twins_fixed beeps treasure beeps_fixed highest_fixed highest half_fixed twins price half

# Build every program but broken.asm by default
all: $(filter-out broken,$(PROGRAMS))

# Assemble a program into an object file
%.o: %.asm
	nasm -f elf64 $< -o $@

# Link a program from its object file
%: %.o
	gcc $< -o $@

# Remove the programs and the object files
clean:
	rm -f $(PROGRAMS) *.o

# Mark the rules that do not make a file
.PHONY: all clean
