# Week 65: Inside a Program File: The ELF Format and the Linker

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Read the first bytes of a program
- Say what the linker does, byte by byte
- List the sections of your own program from inside
- Follow the way from the file to the first instruction

This week belongs to **Chapter 46: Inside a program file** of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf).

## Review from Week 64

Last week was about *Threads: Locks, Deadlocks and Loading While the Game Goes On*. You should be able to explain these sentences in your own words:

- A lock lets only one thread through the door
- Always give the lock back
- The best lock is no lock
- Loading in the background keeps the game smooth

---

You have built many programs by now. But what is in such a file? Let us open one. There is no magic in it, only bytes. And at the end your program will read **itself**.

---

## Part 1: Three files

| **File**    | **Size**     | **What is in it**                            |
| ----------- | ------------ | -------------------------------------------- |
| `order.asm` | text         | what you have written                        |
| `order.o`   | 1,152 bytes  | your machine code, with holes                |
| `order`     | 16,040 bytes | everything that the system needs to start it |

The machine code of `main` has only 45 bytes. The rest is lists, names and start code. With `gcc -s` the names are left out, and the program has only 14,400 bytes.

---

## Part 2: The holes in the object file

NASM translates one file. It doesn’t know where the data will lie later, and it doesn’t know where `printf` is. So it leaves holes, and it writes a list: **here is a hole, and this name belongs into it.** An entry of this list is a relocation. The tool `objdump` belongs to GCC and shows both:

```bash
$ objdump -dr -M intel order.o

   4:  0f b7 05 00 00 00 00    movzx  eax,WORD PTR [rip+0x0]
                7: R_X86_64_PC32  .data-0x4
   b:  3d 4d 5a 00 00          cmp    eax,0x5a4d
  ...
  21:  e8 00 00 00 00          call   26
                22: R_X86_64_PLT32  printf-0x4
```

You know `E8` from chapter 14: it is `call`, and four bytes with a distance follow. Here they are `00 00 00 00`. A hole! The line below says which name must go there. The linker puts all pieces one behind the other. Then every address is fixed, and it fills the holes:

```bash
$ objdump -d -M intel order

    1144:  0f b7 05 c5 2e 00 00    movzx  eax,WORD PTR [rip+0x2ec5]
    114b:  3d 4d 5a 00 00          cmp    eax,0x5a4d
    ...
    1161:  e8 ca fe ff ff          call   1030 <printf@plt>
```

Let us check the linker. The next instruction after `call` is at `0x1161` + 5 = `0x1166`. The distance is `0xFFFFFECA`, a number below zero: −310. In hex that is −`0x136`. `0x1166` − `0x136` = `0x1030`, and there lies the way to `printf`.

The other bytes are the same as before. This is all that linking is: **put pieces together, and calculate distances.**

---

## Part 3: The first bytes

```bash
$ xxd -l 64 order

00000000: 7f45 4c46 0201 0100 0000 0000 0000 0000  .ELF............
00000010: 0300 3e00 0100 0000 5010 0000 0000 0000  ..>.....P.......
00000020: 4000 0000 0000 0000 2837 0000 0000 0000  @.......(7......
00000030: 0000 0000 4000 3800 0e00 4000 1e00 1d00  ....@.8...@.....
```

Every program for Linux begins with `7F` and the letters `ELF`: *executable and linkable format*. This is a struct, and you can read it with your finger:

| **Place** | **Bytes**    | **Meaning**                           |
| --------- | ------------ | ------------------------------------- |
| `0x04`    | `02`         | 64 bits (1 would be 32 bits)          |
| `0x05`    | `01`         | the lowest byte comes first           |
| `0x12`    | `3E 00`      | the number for x64 processors         |
| `0x18`    | `50 10 00 …` | the first instruction is at `0x1050`  |
| `0x20`    | `40 00 00 …` | the list of segments begins at `0x40` |
| `0x36`    | `38 00`      | an entry of this list has 56 bytes    |
| `0x38`    | `0E 00`      | it has 14 entries                     |

The program `header` reads its own file and looks at exactly these places. On Linux `/proc/self/exe` is always the file of the program that is running.

**`WEEK065/header.asm`**

```nasm
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  movzx     esi, byte [rbx]                                     ; load the first byte
  movzx     edx, byte [rbx+1]                                   ; load the letter E
  movzx     ecx, byte [rbx+2]                                   ; load the letter L
  movzx     r8d, byte [rbx+3]                                   ; load the letter F
  movzx     r9d, byte [rbx+4]                                   ; 1 for 32 bits, 2 for 64 bits
  shl       r9d, 5                                              ; make 32 or 64 out of it
  movzx     eax, word [rbx+18]                                  ; load the kind of processor
  sub       rsp, 8                                              ; keep the stack aligned
  push      rax                                                 ; place 7 goes to the stack
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
```

**`WEEK065/header.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Path:
  db        "/proc/self/exe", 0                                 ; Linux: always this program
Text:
  db        "%02X %c%c%c, %d bits, machine %04X", 10, 0         ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Path]                                         ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Bytes]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, MOST                                           ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read the beginning
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.Load_Myself_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  movzx     esi, byte [rbx]                                     ; load the first byte
  movzx     edx, byte [rbx+1]                                   ; load the letter E
  movzx     ecx, byte [rbx+2]                                   ; load the letter L
  movzx     r8d, byte [rbx+3]                                   ; load the letter F
  movzx     r9d, byte [rbx+4]                                   ; 1 for 32 bits, 2 for 64 bits
  shl       r9d, 5                                              ; make 32 or 64 out of it
  movzx     eax, word [rbx+18]                                  ; load the kind of processor
  sub       rsp, 8                                              ; keep the stack aligned
  push      rax                                                 ; place 7 goes to the stack
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rsp, 16                                             ; release place 7
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```bash
$ nasm -f elf64 header.asm
$ gcc header.o -o header
$ ./header
7F ELF, 64 bits, machine 003E
```

---

## Part 4: The list of parts

At place 32 of the header stands where the list of segments begins. A segment is a piece of the file that the system puts into memory. Each entry is a struct with 56 bytes. It begins with the kind and the rights, and at place 32 stands the size in the file. So our program can walk through the list:

**`WEEK065/sections.asm`**

```nasm
.main_Next:
  mov       esi, [rbx]                                          ; load the kind of segment
  mov       edx, [rbx+4]                                        ; load what is allowed
  mov       rcx, [rbx+32]                                       ; load the size in the file
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rbx, 56                                             ; every entry has 56 bytes
  dec       r12d                                                ; one entry less
  jnz       .main_Next                                          ; repeat for all
```

```bash
$ nasm -f elf64 sections.asm
$ gcc sections.o -o sections
$ ./sections
kind 00000006  rights 4     784 bytes
kind 00000003  rights 4      28 bytes
kind 00000001  rights 4    1712 bytes
kind 00000001  rights 5     509 bytes
kind 00000001  rights 4     216 bytes
kind 00000001  rights 6     676 bytes
kind 00000002  rights 6     496 bytes
...
```

The important ones have kind 1: **put this into memory**. Rights are bits, as in chapter 37, but in the file the numbers are others: 4 is reading, 2 is writing, 1 is running. The system translates them.

| **Kind** | **Rights**        | **What is in it**                                |
| -------- | ----------------- | ------------------------------------------------ |
| 1        | 4, read           | headers and names                                |
| 1        | 5, read and run   | `.text`, your machine code                       |
| 1        | 4, read           | data that never changes                          |
| 1        | 6, read and write | `.data`, and room for `.bss`                     |
| 2        | 6, read and write | which libraries are needed                       |
| 3        | 4, read           | the name of the program that loads the libraries |

Nowhere is a 7. No part may be written **and** run.

---

## Part 5: From the file to main

What happens after you press Enter?

1. The system opens the file and checks the first bytes.
2. It makes a new, empty address space with its own page tables.
3. It maps the parts of the file into it, each one with its own rights. Nothing is read yet. A page is loaded when somebody touches it for the first time.
4. It picks **a random address** for all this. An attacker should not know where anything lies. Because all our distances count from `rip`, the code works at every address. That is why `default rel` stands in every file of this book.
5. It looks at the list of libraries, for us only `libc.so.6`, and maps them, too. The address of `printf` is written into a table in our program.
6. It makes the first thread with a stack, and jumps to the entry point. This is not `main`! It is the start code of the library. It prepares everything and calls `main`.
7. `main` returns with 0 in `eax`. The start code gives this number to the system. The system takes all pages back.

You have now seen every step from the text in your editor to the last byte in memory. There is nothing hidden left.

---

## Part 6: Code is data

`.text` may be read, not only run. So a program can look at its own machine code:

**`WEEK065/myself.asm`**

```nasm
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rdi, [Form]                                         ; load address of the line
  movzx     esi, byte [rax+rbx]                                 ; load one byte of code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
  jl        .main_Next                                          ; repeat for all
```

**`WEEK065/myself.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Form:
  db        "%02X ", 0                                          ; one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies a number by 3.
;
; @details It is never called. We only read it.
;
; @param   edi  the number
; @retval  eax  three times the number
;
Triple:
.Triple_Calculate:
  lea       eax, [rdi+rdi*2]                                    ; one time and two times
  ret                                                           ; return to caller
Triple_End:

;
; @brief   Reads code as if it were data.
;
; @details Reading is allowed in .text, writing is not.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Triple]                                       ; load address of the function
  lea       rdi, [Form]                                         ; load address of the line
  movzx     esi, byte [rax+rbx]                                 ; load one byte of code
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, Triple_End-Triple                              ; compare with its size
  jl        .main_Next                                          ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

```bash
$ nasm -f elf64 myself.asm
$ gcc myself.o -o myself
$ ./myself
8D 04 7F C3
```

`8D` is `lea`, and `C3` is `ret`. The loop runs `Triple_End - Triple` times. The names are addresses, and their difference is the size of the function.

---

## Part 7: The code of this lesson

**`WEEK065/header.asm`**

```nasm
default rel                                                     ; addresses are relative to rip

extern fclose                                                   ; closes a file
extern fopen                                                    ; opens a file
extern fread                                                    ; reads bytes from a file
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

MOST                          equ 4096                          ; how much of the file we read

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Mode_Read:
  db        "rb", 0                                             ; read bytes
Path:
  db        "/proc/self/exe", 0                                 ; Linux: always this program
Text:
  db        "%02X %c%c%c, %d bits, machine %04X", 10, 0         ; line

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Bytes:
  resb      MOST                                                ; the beginning of the file

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads the beginning of its own file.
;
; @details The system knows where the file lies.
;
; @param   None
; @retval  eax  how many bytes were read
;
Load_Myself:
.Load_Myself_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Path]                                         ; load address of the name
  lea       rsi, [Mode_Read]                                    ; load address of the way
  call      fopen wrt ..plt                                     ; open the file
  mov       rbx, rax                                            ; keep the file
  lea       rdi, [Bytes]                                        ; place 1: address in memory
  mov       esi, 1                                              ; place 2: bytes of one thing
  mov       edx, MOST                                           ; place 3: how many things
  mov       rcx, rbx                                            ; place 4: the file
  call      fread wrt ..plt                                     ; read the beginning
  mov       rdi, rbx                                            ; load the file
  call      fclose wrt ..plt                                    ; close it
.Load_Myself_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first signs of its own file.
;
; @details These bytes tell the system what kind of file it is.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  call      Load_Myself                                         ; read the file
  lea       rbx, [Bytes]                                        ; load address of the bytes
  movzx     esi, byte [rbx]                                     ; load the first byte
  movzx     edx, byte [rbx+1]                                   ; load the letter E
  movzx     ecx, byte [rbx+2]                                   ; load the letter L
  movzx     r8d, byte [rbx+3]                                   ; load the letter F
  movzx     r9d, byte [rbx+4]                                   ; 1 for 32 bits, 2 for 64 bits
  shl       r9d, 5                                              ; make 32 or 64 out of it
  movzx     eax, word [rbx+18]                                  ; load the kind of processor
  sub       rsp, 8                                              ; keep the stack aligned
  push      rax                                                 ; place 7 goes to the stack
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rsp, 16                                             ; release place 7
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

The last part of this chapter explains each of these lines in words, and then runs them one by one in `gdb`.

> **Try it**
>
> 1. Look at the first bytes of other programs with `hexdump` from chapter 40.
> 2. Put `times 10000 db 1` into `.data` of a program, and then `resb 10000` into `.bss`. How does the size of the file change each time?
> 3. Build a program with and without `-s` and compare the sizes. Where did the bytes go?

---

## Part 8: Common mistakes

- **`undefined reference to`.** The linker has a relocation with this name, but no file has the name. Often it is a typing mistake, or a library is missing.
- **`multiple definition of`.** Two files have the same public name.
- **Letters compared in the wrong order.** The first letter is in the lowest byte.
- **A place in the file is taken for an address in memory.** The two are different. The table of parts holds both.

See every line of the programs of this chapter at work in [WEEK065a.md](WEEK065a.md).

---

## Part 9: Your turn

Work in a folder of your own. All finished programs lie in the folders of the weeks, and the answers are at the end of the FREE book. Try first, then look.

### 1. Fill the hole

A `call` lies at `0x1200`. Its bytes are `E8 00 00 00 00`. The function lies at `0x1500`. Which four bytes does the linker write? Remember the length of the instruction.

### 2. Read a header

A file begins with `7F 45 4C 46 01`. At place `0x18` stands `00 80 04 08`. How many bits does this program have, and where is its first instruction?

### 3. Put the lines in order

The answer should be 1 if the first two bytes are `MZ`.

```nasm
[  ]  sete      al
[  ]  movzx     eax, word [Magic]
[  ]  movzx     eax, al
[  ]  cmp       eax, 0x5A4D
```

### 4. Be the repair shop

The file really begins with `MZ`, but the program says 0. Why?

**`WEEK065/broken.asm`**

```nasm
  xor       r10d, r10d                                          ; expect no
  cmp       word [Magic], 0x4D5A                                ; compare with MZ
  jne       .main_Show                                          ; it is something else
  mov       r10d, 1                                             ; yes, it is one
```

### 5. Which section?

Where does it belong: the text `"Game over"`, a picture buffer with 8 MB, the function `Move`, the number of points? And how many bytes does each one need in the file, if the texts and numbers are small and the function has 60 bytes?

### 6. Read the machine code

What does `Triple` do in the bytes `8D 04 7F`? Write the last byte in binary and cut it into 2, 3 and 3 bits. They are the factor, the register that is multiplied, and the register that is added.

### 7. What kind of file is it?

Write `kind.asm` with a table of beginnings: `MZ` and `90 00`, `7F` and `ELF`, `89` and `PNG`, `PWAD`. A function gets the first four bytes and returns the address of a name, or “unknown”. Test it with five beginnings.

### 8. For the game

FighterVex asks each file if it is a WAD before it loads it. Which four letters are allowed at the beginning? What should the program do if somebody gives it a picture by mistake? Write down three more checks that are good before you believe a number from a file.

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf). Try each exercise first. The programs that solve them are in the folder of this week.

---

## Part 10: Review

1. What is a relocation?
2. What do the first two or four bytes of a program tell the system?
3. Why does `.bss` need no room in the file?
4. What is the entry point?
5. Why does the system choose a random address?
6. Who calls `main`?
7. *Chapter 14:* From where does the distance of a `call` count?
8. *Chapter 37:* Why may no page be written and run?
9. *Chapter 36:* How do you go to the next entry of a list of structs?

---

## Part 11: The Programs of This Week

All programs of this chapter lie in the folder `WEEK065`. Open the terminal, and go there:

```bash
$ cd ~/AFZLE/WEEK065
```

| Program | What it does |
| --- | --- |
| [broken.asm](broken.asm) | Exercise: this program has a mistake. Find it. |
| [fixed.asm](fixed.asm) | Solution: the repaired program. *(solution of an exercise)* |
| [header.asm](header.asm) | A program that looks at its own file. |
| [kind.asm](kind.asm) | Solution: what kind of file is it? *(solution of an exercise)* |
| [myself.asm](myself.asm) | Shows the machine code of one of its functions. |
| [order.asm](order.asm) | Exercise: the lines of this program are mixed in the book. *(solution of an exercise)* |
| [sections.asm](sections.asm) | Lists the sections of its own file. |

Build a program and run it like this:

```bash
$ nasm -f elf64 broken.asm
$ gcc broken.o -o broken
$ ./broken
```

The program `broken` has a mistake on purpose. Finding it is one of the exercises.

Some programs wait for the keyboard. Files that end in `.in` hold what we typed in the test, and `.txt` or `.png` files show what came out. `results.txt` lists the result of every program.

### Now watch every line in GDB

Go to [WEEK065a.md](WEEK065a.md). There you find the complete source code, every line in words, the way into `gdb`, and every step with all registers, flags and memory. The extra book [46-exe.pdf](../textbook/steps/46-exe.pdf) has the same for *all* programs of this chapter.

---

## Key Takeaways

1. An object file has holes that the linker fills.
2. A Linux program begins with 7F and the letters ELF.
3. The header lists all sections.
4. Linux maps the file into memory and starts it at the entry point.
5. Code is data that may be executed.

---

## Glossary

|                 |                                                        |
| --------------- | ------------------------------------------------------ |
| **relocation**  | A note for the linker: this hole needs that address.   |
| **header**      | A struct at the beginning of a file that describes it. |
| **ELF**         | The format of programs for Linux.                      |
| **entry point** | The address of the first instruction of a program.     |
| **library**     | A file with ready-made functions.                      |

---

## Additional Resources

- [Slides of this week](WEEK065-SLIDES.pdf)
- [Every step in GDB](WEEK065a.md)
- [Extra book: all programs of this chapter, step by step](../textbook/steps/46-exe.pdf)
- [FREE book: Assembler from Zero (Linux Edition)](https://github.com/mytechnotalent/AFZLE/blob/main/textbook/Assembler-from-Zero-Linux-Edition.pdf)
- [Intel 64 and IA-32 Architectures Software Developer Manuals](https://www.intel.com/content/www/us/en/developer/articles/technical/intel-sdm.html)
- [NASM documentation](https://www.nasm.us/docs.php)

---

[Week 64](../WEEK064/WEEK064.md) | [All weeks](../README.md#syllabus) | [Week 66](../WEEK066/WEEK066.md)
