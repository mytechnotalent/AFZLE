# Week 83a: Every Line and Every Step in GDB

This is the second notebook of [Week 83](WEEK083.md), *Floors and Ceilings: Convex Shapes and the Tree of Cuts*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `pieces.asm`: the source code

```nasm
;
; FILE: pieces.asm
;
; DESCRIPTION:
; Shows the pieces of the map, each in its own color.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Find_Leaf                                                ; finds the piece at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Pieces", 0                                         ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Units:
  dd        2.8                                                 ; units of the map for one pixel
Left_Units:
  dd        -110.0                                              ; the window begins here, X
Top_Units:
  dd        1080.0                                              ; the window begins here, Y

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for each box of the window in which piece it is.
;
; @details The number of the piece is mixed into a color.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin at the top
.main_Row:
  xor       ebx, ebx                                            ; begin at the left edge
.main_Box:
  cvtsi2ss  xmm0, ebx                                           ; load X of the box
  mulss     xmm0, [Units]                                       ; as units of the map
  addss     xmm0, [Left_Units]                                  ; from the left edge
  cvtsi2ss  xmm2, r12d                                          ; load Y of the box
  mulss     xmm2, [Units]                                       ; as units of the map
  movss     xmm1, [Top_Units]                                   ; load the upper edge
  subss     xmm1, xmm2                                          ; the map counts up
  call      Find_Leaf                                           ; which piece is there?
  imul      eax, eax, 0x3D4C5B                                  ; mix the number into a color
  and       eax, 0x00FFFFFF                                     ; only red, green and blue
  or        eax, 0xFF303030                                     ; not clear and not too dark
  mov       r8d, eax                                            ; the color is place 5
  mov       edi, ebx                                            ; load X
  mov       esi, r12d                                           ; load Y
  mov       edx, 4                                              ; load the width
  mov       ecx, 4                                              ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the box
  add       ebx, 4                                              ; go to the right
  cmp       ebx, WIDTH                                          ; compare with the right edge
  jb        .main_Box                                           ; repeat for the whole row
  add       r12d, 4                                             ; go to the next row
  cmp       r12d, HEIGHT                                        ; compare with the bottom edge
  jb        .main_Row                                           ; repeat for all rows
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 19       | `extern Find_Leaf`                                        | `Find_Leaf` is not in this file. The linker finds it in another file. |
| 20       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 21       | `extern Make_Floors`                                      | `Make_Floors` is not in this file. The linker finds it in another file. |
| 22       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 23       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 24       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 32       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 33       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 34       | `db "Pieces", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 36       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 38       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `Units:`                                                  | A name for the memory that follows. In the code, `Units` is the address of its first byte, and `[Units]` is what lies there. |
| 40       | `dd 2.8`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 41       | `Left_Units:`                                             | A name for the memory that follows. In the code, `Left_Units` is the address of its first byte, and `[Left_Units]` is what lies there. |
| 42       | `dd -110.0`                                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 43       | `Top_Units:`                                              | A name for the memory that follows. In the code, `Top_Units` is the address of its first byte, and `[Top_Units]` is what lies there. |
| 44       | `dd 1080.0`                                               | It writes a number into memory. `dd` means 4 bytes for each number. |
| 50       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                                                   | The function `main` begins here. What it does: Asks for each box of the window in which piece it is. |
| 61       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 64       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 65       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 67       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 69       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 71       | `call Make_Floors`                                        | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 72       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 73       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 74       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 75       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 76       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 77       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 78       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 79       | `.main_Row:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Row`. |
| 80       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 81       | `.main_Box:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Box`. |
| 82       | `cvtsi2ss xmm0, ebx`                                      | It makes a float from the whole number: it takes the number in `ebx` and puts the result into `xmm0`. No flag changes. |
| 83       | `mulss xmm0, [Units]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Units`. These are floats. The result stays in `xmm0`. No flag changes. |
| 84       | `addss xmm0, [Left_Units]`                                | It adds the number in memory at the place that is called `Left_Units` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 85       | `cvtsi2ss xmm2, r12d`                                     | It makes a float from the whole number: it takes the number in `r12d` and puts the result into `xmm2`. No flag changes. |
| 86       | `mulss xmm2, [Units]`                                     | It multiplies `xmm2` by the number in memory at the place that is called `Units`. These are floats. The result stays in `xmm2`. No flag changes. |
| 87       | `movss xmm1, [Top_Units]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Top_Units` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 88       | `subss xmm1, xmm2`                                        | It subtracts the number in `xmm2` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 89       | `call Find_Leaf`                                          | It calls the function `Find_Leaf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Leaf`. When `Find_Leaf` is done, its `ret` comes back to the next line. What `Find_Leaf` does: Finds the piece at a place. |
| 90       | `imul eax, eax, 0x3D4C5B`                                 | It multiplies the number in `eax` by `0x3D4C5B` (4017243) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 91       | `and eax, 0x00FFFFFF`                                     | It keeps the bits of `eax` where the number `0x00FFFFFF` (16777215) also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 92       | `or eax, 0xFF303030`                                      | It sets every bit of `eax` to 1 where the number `0xFF303030` (4281348144) has a 1, and leaves the others alone. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 93       | `mov r8d, eax`                                            | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 94       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 95       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 96       | `mov edx, 4`                                              | It puts the number 4 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 97       | `mov ecx, 4`                                              | It puts the number 4 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 98       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 99       | `add ebx, 4`                                              | It adds the number 4 to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 100      | `cmp ebx, WIDTH`                                          | It compares the number in `ebx` (4 bytes) with the number `WIDTH` (that is 640). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 101      | `jb .main_Box`                                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Box`. If no, it simply goes on with the next line. |
| 102      | `add r12d, 4`                                             | It adds the number 4 to `r12d` (4 bytes). The sum stays in `r12d`. Writing to `r12d` sets the upper half of `r12` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 103      | `cmp r12d, HEIGHT`                                        | It compares the number in `r12d` (4 bytes) with the number `HEIGHT` (that is 400). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 104      | `jb .main_Row`                                            | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Row`. If no, it simply goes on with the next line. |
| 105      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 106      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 107      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 108      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 109      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 110      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 111      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 112      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 113      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 114      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 120      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `pieces` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK083
$ ../engine/build.sh pieces
Built: pieces
$ gdb -q ./pieces
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 83 pieces
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 72, line 62: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
0x7fffffffe840:    0x00007fffffffe870    0x00007ffff7ab3eff
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe818` becomes `0x7fffffffe810`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe818` and is now `0x7fffffffe810`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe810`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 72, line 63: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe808     0x7fffffffe808       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x0000555555562bd0    0x00007fffffffe870
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe810` becomes `0x7fffffffe808`. Then the number `0x7fffffffe948` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe810` and is now `0x7fffffffe808`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe808`, holds `48 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe948`.

#### Step 3 of 72, line 64: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `rsp` held `0x7fffffffe808`. The processor calculates 0x7fffffffe808 − 8 = 0x7fffffffe800 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe808` and is now `0x7fffffffe800`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 72, line 65: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe958     140737488349528        r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe948     140737488349512        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 72, line 66: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555564e90 <Open_Screen>
(gdb) nexti
[New LWP 101993]
[New LWP 101994]
[New LWP 101996]
[New LWP 101997]
[New LWP 101998]
[New LWP 101999]
[New LWP 102000]
[New LWP 102002]
[New LWP 102003]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v8_half = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_float = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_double = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, v16_int8 = {0xc1, 0x5c, 0x2, 0x89, 0xa1, 0x8d, 0xeb, 0xbe, 0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71}, v8_int16 = {0x5cc1, 0x8902, 0x8da1, 0xbeeb, 0x555e, 0xfb32, 0x8690, 0x71c1}, v4_int32 = {0x89025cc1, 0xbeeb8da1, 0xfb32555e, 0x71c18690}, v2_int64 = {0xbeeb8da189025cc1, 0x71c18690fb32555e}, uint128 = 0x71c18690fb32555ebeeb8da189025cc1}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_double = {0x71c18690fb32555e, 0x0}, v16_int8 = {0x5e, 0x55, 0x32, 0xfb, 0x90, 0x86, 0xc1, 0x71, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x555e, 0xfb32, 0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xfb32555e, 0x71c18690, 0x0, 0x0}, v2_int64 = {0x71c18690fb32555e, 0x0}, uint128 = 0x71c18690fb32555e}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x71c18690, 0x0, 0x0, 0x0}, v2_double = {0x71c18690, 0x0}, v16_int8 = {0x90, 0x86, 0xc1, 0x71, 0x0 <repeats 12 times>}, v8_int16 = {0x8690, 0x71c1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x71c18690, 0x0, 0x0, 0x0}, v2_int64 = {0x71c18690, 0x0}, uint128 = 0x71c18690}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_double = {0xbeeb8da1, 0x0}, v16_int8 = {0xa1, 0x8d, 0xeb, 0xbe, 0x0 <repeats 12 times>}, v8_int16 = {0x8da1, 0xbeeb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbeeb8da1, 0x0, 0x0, 0x0}, v2_int64 = {0xbeeb8da1, 0x0}, uint128 = 0xbeeb8da1}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v8_half = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v4_float = {0x41000000, 0x41000000, 0x41000000, 0x41000000}, v2_double = {0x4100000041000000, 0x4100000041000000}, v16_int8 = {0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41, 0x0, 0x0, 0x0, 0x41}, v8_int16 = {0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100, 0x0, 0x4100}, v4_int32 = {0x41000000, 0x41000000, 0x41000000, 0x41000000}, v2_int64 = {0x4100000041000000, 0x4100000041000000}, uint128 = 0x41000000410000004100000041000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2, 0x0, 0x0, 0x0}, v2_double = {0x2, 0x0}, v16_int8 = {0x2, 0x0 <repeats 15 times>}, v8_int16 = {0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2, 0x0, 0x0, 0x0}, v2_int64 = {0x2, 0x0}, uint128 = 0x2}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa, 0x0, 0x0, 0x0}, v2_double = {0xa, 0x0}, v16_int8 = {0xa, 0x0 <repeats 15 times>}, v8_int16 = {0xa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa, 0x0, 0x0, 0x0}, v2_int64 = {0xa, 0x0}, uint128 = 0xa}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_half = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_float = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_double = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, v16_int8 = {0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0}, v8_int16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_int32 = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_int64 = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, uint128 = 0xff00ff00ff00ff00ff00ff00ff00ff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_half = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_float = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_double = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, v16_int8 = {0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0, 0xff, 0x0}, v8_int16 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff}, v4_int32 = {0xff00ff, 0xff00ff, 0xff00ff, 0xff00ff}, v2_int64 = {0xff00ff00ff00ff, 0xff00ff00ff00ff}, uint128 = 0xff00ff00ff00ff00ff00ff00ff00ff}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0x0}, v2_double = {0x3b4ccccd, 0x0}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0 <repeats 12 times>}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0x0}, v2_int64 = {0x3b4ccccd, 0x0}, uint128 = 0x3b4ccccd}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v8_half = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v4_float = {0xf4650360, 0x7fff, 0xf4650180, 0x7fff}, v2_double = {0x7ffff4650360, 0x7ffff4650180}, v16_int8 = {0x60, 0x3, 0x65, 0xf4, 0xff, 0x7f, 0x0, 0x0, 0x80, 0x1, 0x65, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x360, 0xf465, 0x7fff, 0x0, 0x180, 0xf465, 0x7fff, 0x0}, v4_int32 = {0xf4650360, 0x7fff, 0xf4650180, 0x7fff}, v2_int64 = {0x7ffff4650360, 0x7ffff4650180}, uint128 = 0x7ffff465018000007ffff4650360}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v8_half = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v4_float = {0xf464da00, 0x7fff, 0xf464ea20, 0x7fff}, v2_double = {0x7ffff464da00, 0x7ffff464ea20}, v16_int8 = {0x0, 0xda, 0x64, 0xf4, 0xff, 0x7f, 0x0, 0x0, 0x20, 0xea, 0x64, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xda00, 0xf464, 0x7fff, 0x0, 0xea20, 0xf464, 0x7fff, 0x0}, v4_int32 = {0xf464da00, 0x7fff, 0xf464ea20, 0x7fff}, v2_int64 = {0x7ffff464da00, 0x7ffff464ea20}, uint128 = 0x7ffff464ea2000007ffff464da00}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v8_half = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v4_float = {0x30201, 0x4070605, 0x80b0a09, 0xc0f0e0d}, v2_double = {0x407060500030201, 0xc0f0e0d080b0a09}, v16_int8 = {0x1, 0x2, 0x3, 0x0, 0x5, 0x6, 0x7, 0x4, 0x9, 0xa, 0xb, 0x8, 0xd, 0xe, 0xf, 0xc}, v8_int16 = {0x201, 0x3, 0x605, 0x407, 0xa09, 0x80b, 0xe0d, 0xc0f}, v4_int32 = {0x30201, 0x4070605, 0x80b0a09, 0xc0f0e0d}, v2_int64 = {0x407060500030201, 0xc0f0e0d080b0a09}, uint128 = 0xc0f0e0d080b0a090407060500030201}
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe958` and is now `0x71c18690`. `rsi` was `0x7fffffffe948` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 ad 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 72, line 67: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    lea    rdi,[rip+0x17f42d]        # 0x5555556e2017
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2017     93824993861655         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bea     <main+26>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2017` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2017`. `rip` was `0x555555562be3` and is now `0x555555562bea`. The instruction is 7 bytes long (`48 8d 3d 2d f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 72, line 68: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bea <main+26>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xac1439a727cd294  774974941509243540     cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x46, 0xffff, 0x0, 0x15, 0x46, 0xffff, 0x0, 0x1c}, v8_half = {0x46, 0xffff, 0x0, 0x15, 0x46, 0xffff, 0x0, 0x1c}, v4_float = {0xffff0046, 0x150000, 0xffff0046, 0x1c0000}, v2_double = {0x150000ffff0046, 0x1c0000ffff0046}, v16_int8 = {0x46, 0x0, 0xff, 0xff, 0x0, 0x0, 0x15, 0x0, 0x46, 0x0, 0xff, 0xff, 0x0, 0x0, 0x1c, 0x0}, v8_int16 = {0x46, 0xffff, 0x0, 0x15, 0x46, 0xffff, 0x0, 0x1c}, v4_int32 = {0xffff0046, 0x150000, 0xffff0046, 0x1c0000}, v2_int64 = {0x150000ffff0046, 0x1c0000ffff0046}, uint128 = 0x1c0000ffff004600150000ffff0046}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xffff, 0x0, 0xb, 0x48, 0xffff, 0x0, 0x48, 0xffff}, v8_half = {0xffff, 0x0, 0xb, 0x48, 0xffff, 0x0, 0x48, 0xffff}, v4_float = {0xffff, 0x48000b, 0xffff, 0xffff0048}, v2_double = {0x48000b0000ffff, 0xffff00480000ffff}, v16_int8 = {0xff, 0xff, 0x0, 0x0, 0xb, 0x0, 0x48, 0x0, 0xff, 0xff, 0x0, 0x0, 0x48, 0x0, 0xff, 0xff}, v8_int16 = {0xffff, 0x0, 0xb, 0x48, 0xffff, 0x0, 0x48, 0xffff}, v4_int32 = {0xffff, 0x48000b, 0xffff, 0xffff0048}, v2_int64 = {0x48000b0000ffff, 0xffff00480000ffff}, uint128 = 0xffff00480000ffff0048000b0000ffff}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x1c, 0x4a, 0xffff, 0xc, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1c, 0x4a, 0xffff, 0xc, 0x0, 0x0, 0x0}, v4_float = {0x1c0000, 0xffff004a, 0xc, 0x0}, v2_double = {0xffff004a001c0000, 0xc}, v16_int8 = {0x0, 0x0, 0x1c, 0x0, 0x4a, 0x0, 0xff, 0xff, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1c, 0x4a, 0xffff, 0xc, 0x0, 0x0, 0x0}, v4_int32 = {0x1c0000, 0xffff004a, 0xc, 0x0}, v2_int64 = {0xffff004a001c0000, 0xc}, uint128 = 0xcffff004a001c0000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4854, 0x4e49, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v8_half = {0x4854, 0x4e49, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_float = {0x4e494854, 0x5347, 0xde, 0x41a}, v2_double = {0x53474e494854, 0x41a000000de}, v16_int8 = {0x54, 0x48, 0x49, 0x4e, 0x47, 0x53, 0x0, 0x0, 0xde, 0x0, 0x0, 0x0, 0x1a, 0x4, 0x0, 0x0}, v8_int16 = {0x4854, 0x4e49, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_int32 = {0x4e494854, 0x5347, 0xde, 0x41a}, v2_int64 = {0x53474e494854, 0x41a000000de}, uint128 = 0x41a000000de000053474e494854}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v8_half = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_float = {0x1ab6, 0x20, 0x454a4552, 0x5443}, v2_double = {0x2000001ab6, 0x5443454a4552}, v16_int8 = {0xb6, 0x1a, 0x0, 0x0, 0x20, 0x0, 0x0, 0x0, 0x52, 0x45, 0x4a, 0x45, 0x43, 0x54, 0x0, 0x0}, v8_int16 = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_int32 = {0x1ab6, 0x20, 0x454a4552, 0x5443}, v2_int64 = {0x2000001ab6, 0x5443454a4552}, uint128 = 0x5443454a45520000002000001ab6}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x157a, 0x0, 0x39c, 0x0, 0x4f4e, 0x4544, 0x53, 0x0}, v8_half = {0x157a, 0x0, 0x39c, 0x0, 0x4f4e, 0x4544, 0x53, 0x0}, v4_float = {0x157a, 0x39c, 0x45444f4e, 0x53}, v2_double = {0x39c0000157a, 0x5345444f4e}, v16_int8 = {0x7a, 0x15, 0x0, 0x0, 0x9c, 0x3, 0x0, 0x0, 0x4e, 0x4f, 0x44, 0x45, 0x53, 0x0, 0x0, 0x0}, v8_int16 = {0x157a, 0x0, 0x39c, 0x0, 0x4f4e, 0x4544, 0x53, 0x0}, v4_int32 = {0x157a, 0x39c, 0x45444f4e, 0x53}, v2_int64 = {0x39c0000157a, 0x5345444f4e}, uint128 = 0x5345444f4e0000039c0000157a}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xf76, 0x0, 0x57c, 0x0, 0x4553, 0x5347, 0x0, 0x0}, v8_half = {0xf76, 0x0, 0x57c, 0x0, 0x4553, 0x5347, 0x0, 0x0}, v4_float = {0xf76, 0x57c, 0x53474553, 0x0}, v2_double = {0x57c00000f76, 0x53474553}, v16_int8 = {0x76, 0xf, 0x0, 0x0, 0x7c, 0x5, 0x0, 0x0, 0x53, 0x45, 0x47, 0x53, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf76, 0x0, 0x57c, 0x0, 0x4553, 0x5347, 0x0, 0x0}, v4_int32 = {0xf76, 0x57c, 0x53474553, 0x0}, v2_int64 = {0x57c00000f76, 0x53474553}, uint128 = 0x534745530000057c00000f76}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x4f8, 0x0, 0x942, 0x0, 0x4953, 0x4544, 0x4544, 0x5346}, v8_half = {0x4f8, 0x0, 0x942, 0x0, 0x4953, 0x4544, 0x4544, 0x5346}, v4_float = {0x4f8, 0x942, 0x45444953, 0x53464544}, v2_double = {0x942000004f8, 0x5346454445444953}, v16_int8 = {0xf8, 0x4, 0x0, 0x0, 0x42, 0x9, 0x0, 0x0, 0x53, 0x49, 0x44, 0x45, 0x44, 0x45, 0x46, 0x53}, v8_int16 = {0x4f8, 0x0, 0x942, 0x0, 0x4953, 0x4544, 0x4544, 0x5346}, v4_int32 = {0x4f8, 0x942, 0x45444953, 0x53464544}, v2_int64 = {0x942000004f8, 0x5346454445444953}, uint128 = 0x534645444544495300000942000004f8}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2017` and is now `0x55555796b8f8`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0xac1439a727cd294`. `r10` was `0x0` and is now `0x5000000000000000`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 2a 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 72, line 69: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2028
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xac1439a727cd294  774974941509243540     cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2028     93824993861672         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bf6     <main+38>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2028` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x55555796b8f8` and is now `0x5555556e2028`. `rip` was `0x555555562bef` and is now `0x555555562bf6`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 72, line 70: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main+38>:    call   0x55555556469b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bfb     <main+43>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a5d0`. `rdi` was `0x5555556e2028` and is now `0x555557969b34`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0xac1439a727cd294` and is now `0x7ffff7c12ac8`. `r10` was `0x5000000000000000` and is now `0xa`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562bf6` and is now `0x555555562bfb`. The instruction is 5 bytes long (`e8 a0 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 72, line 71: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main+43>:    call   0x555555563bd2 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
* rcx 0x84               132                  * r11 0x555555707e40     93824994016832         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x7fffffffe0e0     140737488347360        r13 0x1                1                      fs     0x0                0
* rdi 0x55555796af22     93825030074146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c00     <main+48>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6000000, 0x0, 0x0, 0x0}, v2_double = {0xc6000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6000000, 0x0}, uint128 = 0xc6000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x443c, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v8_half = {0x0, 0x443c, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_float = {0x443c0000, 0x5347, 0xde, 0x41a}, v2_double = {0x5347443c0000, 0x41a000000de}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x47, 0x53, 0x0, 0x0, 0xde, 0x0, 0x0, 0x0, 0x1a, 0x4, 0x0, 0x0}, v8_int16 = {0x0, 0x443c, 0x5347, 0x0, 0xde, 0x0, 0x41a, 0x0}, v4_int32 = {0x443c0000, 0x5347, 0xde, 0x41a}, v2_int64 = {0x5347443c0000, 0x41a000000de}, uint128 = 0x41a000000de00005347443c0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4420, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v8_half = {0x0, 0x4420, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_float = {0x44200000, 0x20, 0x454a4552, 0x5443}, v2_double = {0x2044200000, 0x5443454a4552}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x20, 0x0, 0x0, 0x0, 0x52, 0x45, 0x4a, 0x45, 0x43, 0x54, 0x0, 0x0}, v8_int16 = {0x0, 0x4420, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_int32 = {0x44200000, 0x20, 0x454a4552, 0x5443}, v2_int64 = {0x2044200000, 0x5443454a4552}, uint128 = 0x5443454a45520000002044200000}
```

- **What:** It calls a function that we did not write: `Make_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x84`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a5d0` and is now `0x7fffffffe0e0`. `rdi` was `0x555557969b34` and is now `0x55555796af22`. `r10` was `0xa` and is now `0x44200000443c0000`. `r11` was `0x7ffff7c12ac0` and is now `0x555555707e40`. `rip` was `0x555555562bfb` and is now `0x555555562c00`. The instruction is 5 bytes long (`e8 d2 0f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 72, line 72: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main+48>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e40     93824994016832         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe0e0     140737488347360        r13 0x1                1                      fs     0x0                0
  rdi 0x55555796af22     93825030074146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c02     <main+50>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c00` and is now `0x555555562c02`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 72, line 73: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c02 <main+50>:    je     0x555555562c95 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e40     93824994016832         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x7fffffffe0e0     140737488347360        r13 0x1                1                      fs     0x0                0
  rdi 0x55555796af22     93825030074146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c08     <main.main_Next>    gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c02` and is now `0x555555562c08`. The instruction is 6 bytes long (`0f 84 8d 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 72, line 75: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next>:    call   0x555555564eb5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe620     140737488348704        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe680, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe680, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe680, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe680, 0x7ffff4dbe82f}, v16_int8 = {0x80, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe680, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe680, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe680, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe680}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47000000, 0x0, 0x0, 0x0}, v2_double = {0x47000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4700, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47000000, 0x0, 0x0, 0x0}, v2_int64 = {0x47000000, 0x0}, uint128 = 0x47000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v8_half = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_float = {0x47000000, 0x47000000, 0x47000000, 0x47000000}, v2_double = {0x4700000047000000, 0x4700000047000000}, v16_int8 = {0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47, 0x0, 0x0, 0x0, 0x47}, v8_int16 = {0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700, 0x0, 0x4700}, v4_int32 = {0x47000000, 0x47000000, 0x47000000, 0x47000000}, v2_int64 = {0x4700000047000000, 0x4700000047000000}, uint128 = 0x47000000470000004700000047000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v8_half = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_float = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_double = {0x3f8000003f800000, 0x3f8000003f800000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_int32 = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_int64 = {0x3f8000003f800000, 0x3f8000003f800000}, uint128 = 0x3f8000003f8000003f8000003f800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f7f0000, 0x0, 0x0, 0x0}, v2_double = {0x3f7f0000, 0x0}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f7f0000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f7f0000, 0x0}, uint128 = 0x3f7f0000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x84` and is now `0x2`. `rsi` was `0x7fffffffe0e0` and is now `0x1`. `rdi` was `0x55555796af22` and is now `0x7fffebd4d3ac`. `r8` was `0x502010` and is now `0x1`. `r9` was `0x7ffff7c12ac8` and is now `0x1`. `r10` was `0x44200000443c0000` and is now `0x7fffffffe620`. `r11` was `0x555555707e40` and is now `0x1`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 a8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 72, line 76: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 72, line 77: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+7>:    je     0x555555562c95 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c15     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c15`. The instruction is 6 bytes long (`0f 84 80 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 72, line 78: `xor r12d, r12d`

*begin at the top*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main.main_Next+13>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c18     <main.main_Row>     gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0xffffe948` (with a sign that is -5816).
- **Registers:**  `r12` was `0x7fffffffe948` and is now `0x0`. `rip` was `0x555555562c15` and is now `0x555555562c18`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 72, line 80: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Row>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1a     <main.main_Box>     gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1a`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 72, line 82: `cvtsi2ss xmm0, ebx`

*load X of the box*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Box>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1e     <main.main_Box+4>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fff00000000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fff00000000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fff00000000}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 72, line 83: `mulss xmm0, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Box+4>:    mulss  xmm0,DWORD PTR [rip+0x17f408]        # 0x5555556e202e
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c26     <main.main_Box+12>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fff00000000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0x0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fff00000000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fff00000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 0 × 2.8 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c26`. The instruction is 8 bytes long (`f3 0f 59 05 08 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 20 of 72, line 84: `addss xmm0, [Left_Units]`

*from the left edge*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Box+12>:    addss  xmm0,DWORD PTR [rip+0x17f404]        # 0x5555556e2032
(gdb) x/4xb 0x5555556e2032
0x5555556e2032:    0x00    0x00    0xdc    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c2e     <main.main_Box+20>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2032
0x5555556e2032:    0x00    0x00    0xdc    0xc2
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc2dc, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0x0, 0xc2dc, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xc2dc0000, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffc2dc0000, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0x0, 0xdc, 0xc2, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x0, 0xc2dc, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xc2dc0000, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffc2dc0000, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffc2dc0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2032`. That is the place that we call `Left_Units`. It calculates with the lowest float of each register: 0 + -110 = -110. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c26` and is now `0x555555562c2e`. The instruction is 8 bytes long (`f3 0f 58 05 04 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2032` (`Left_Units`): `00 00 dc c2`. The lowest byte stands first. Reading does not change them. As a float that is -110.

#### Step 21 of 72, line 85: `cvtsi2ss xmm2, r12d`

*load Y of the box*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main.main_Box+20>:    cvtsi2ss xmm2,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c33     <main.main_Box+25>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c2e` and is now `0x555555562c33`. The instruction is 5 bytes long (`f3 41 0f 2a d4`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 72, line 86: `mulss xmm2, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main.main_Box+25>:    mulss  xmm2,DWORD PTR [rip+0x17f3f3]        # 0x5555556e202e
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c3b     <main.main_Box+33>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 0 × 2.8 = 0. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c33` and is now `0x555555562c3b`. The instruction is 8 bytes long (`f3 0f 59 15 f3 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 23 of 72, line 87: `movss xmm1, [Top_Units]`

*load the upper edge*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Box+33>:    movss  xmm1,DWORD PTR [rip+0x17f3f3]        # 0x5555556e2036
(gdb) x/4xb 0x5555556e2036
0x5555556e2036:    0x00    0x00    0x87    0x44
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c43     <main.main_Box+41>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2036
0x5555556e2036:    0x00    0x00    0x87    0x44
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2036`. That is the place that we call `Top_Units`. It copies one float, 4 bytes, from the memory at `[Top_Units]` into `xmm1`. The number is 1080. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c43`. The instruction is 8 bytes long (`f3 0f 10 0d f3 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2036` (`Top_Units`): `00 00 87 44`. The lowest byte stands first. Reading does not change them. As a float that is 1080.

#### Step 24 of 72, line 88: `subss xmm1, xmm2`

*the map counts up*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Box+41>:    subss  xmm1,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c47     <main.main_Box+45>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 1080 − 0 = 1080. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c47`. The instruction is 4 bytes long (`f3 0f 5c ca`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 72, line 89: `call Find_Leaf`

*which piece is there?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Box+45>:    call   0x55555556381a <Find_Leaf>
(gdb) nexti
(gdb) info registers
* rax 0x1d               29                     r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c4c     <main.main_Box+50>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x8000, 0x47e7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8000, 0x47e7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47e78000, 0x0, 0x0, 0x0}, v2_double = {0x47e78000, 0x0}, v16_int8 = {0x0, 0x80, 0xe7, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x8000, 0x47e7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47e78000, 0x0, 0x0, 0x0}, v2_int64 = {0x47e78000, 0x0}, uint128 = 0x47e78000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v8_half = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_float = {0x43000000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_double = {0x3f80000043000000, 0x3f8000003f800000}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_int32 = {0x43000000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_int64 = {0x3f80000043000000, 0x3f8000003f800000}, uint128 = 0x3f8000003f8000003f80000043000000}
```

- **What:** It calls a function that we did not write: `Find_Leaf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 29 (in hex `0x1d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1d`. `rdi` was `0x7fffebd4d3ac` and is now `0x1b`. `r10` was `0x7fffffffe620` and is now `0x80`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 ce 0b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 72, line 90: `imul eax, eax, 0x3D4C5B`

*mix the number into a color*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Box+50>:    imul   eax,eax,0x3d4c5b
(gdb) stepi
(gdb) info registers
* rax 0x6f1a64f          116500047              r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c52     <main.main_Box+56>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It multiplies with a sign: 29 × 4017243 = 116500047. The result goes into `eax`.
- **Registers:**  `rax` was `0x1d` and is now `0x6f1a64f`. `rip` was `0x555555562c4c` and is now `0x555555562c52`. The instruction is 6 bytes long (`69 c0 5b 4c 3d 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 72, line 91: `and eax, 0x00FFFFFF`

*only red, green and blue*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Box+56>:    and    eax,0xffffff
(gdb) stepi
(gdb) info registers
* rax 0xf1a64f           15836751               r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c57     <main.main_Box+61>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0110 1111 0001 1010 0110 0100 1111 first0000 0000 1111 1111 1111 1111 1111 1111 second0000 0000 1111 0001 1010 0110 0100 1111 result = 15836751`
- **Registers:**  `rax` was `0x6f1a64f` and is now `0xf1a64f`. `rip` was `0x555555562c52` and is now `0x555555562c57`. The instruction is 5 bytes long (`25 ff ff ff 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 72, line 92: `or eax, 0xFF303030`

*not clear and not too dark*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Box+61>:    or     eax,0xff303030
(gdb) stepi
(gdb) info registers
* rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5c     <main.main_Box+66>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 1111 0001 1010 0110 0100 1111 first1111 1111 0011 0000 0011 0000 0011 0000 second1111 1111 1111 0001 1011 0110 0111 1111 result = -936321`
- **Registers:**  `rax` was `0xf1a64f` and is now `0xfff1b67f`. `rip` was `0x555555562c57` and is now `0x555555562c5c`. The instruction is 5 bytes long (`0d 30 30 30 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 72, line 93: `mov r8d, eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Box+66>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5f     <main.main_Box+69>   gs_base 0x0                0
* r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xfff1b67f` (with a sign that is -936321). Before, `r8d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xfff1b67f`. `rip` was `0x555555562c5c` and is now `0x555555562c5f`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 72, line 94: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Box+69>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c61     <main.main_Box+71>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `0`. Before, `edi` held 27 (in hex `0x1b`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1b` and is now `0x0`. `rip` was `0x555555562c5f` and is now `0x555555562c61`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 72, line 95: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c61 <main.main_Box+71>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c64     <main.main_Box+74>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0`. Before, `esi` held `1`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x555555562c61` and is now `0x555555562c64`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 72, line 96: `mov edx, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c64 <main.main_Box+74>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x4                4                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c69     <main.main_Box+79>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x555555562c64` and is now `0x555555562c69`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 72, line 97: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Box+79>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
* rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c6e     <main.main_Box+84>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x4`. `rip` was `0x555555562c69` and is now `0x555555562c6e`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 72, line 98: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Box+84>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c73     <main.main_Box+89>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3ed80000, 0x0, 0x0, 0x0}, v2_double = {0x3ed80000, 0x0}, v16_int8 = {0x0, 0x0, 0xd8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3ed8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3ed80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3ed80000, 0x0}, uint128 = 0x3ed80000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42380000, 0x0, 0x0, 0x0}, v2_double = {0x42380000, 0x0}, v16_int8 = {0x0, 0x0, 0x38, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4238, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42380000, 0x0, 0x0, 0x0}, v2_int64 = {0x42380000, 0x0}, uint128 = 0x42380000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3eb80000, 0x0, 0x0, 0x0}, v2_double = {0x3eb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3eb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3eb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3eb80000, 0x0}, uint128 = 0x3eb80000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v8_half = {0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_float = {0x40800000, 0x40800000, 0x40800000, 0x40800000}, v2_double = {0x4080000040800000, 0x4080000040800000}, v16_int8 = {0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080, 0x0, 0x4080}, v4_int32 = {0x40800000, 0x40800000, 0x40800000, 0x40800000}, v2_int64 = {0x4080000040800000, 0x4080000040800000}, uint128 = 0x40800000408000004080000040800000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xfff1b67f` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x4` and is now `0x555558043450`. `rsi` was `0x0` and is now `0x555558043450`. `rdi` was `0x0` and is now `0x555555905e88`. `r8` was `0xfff1b67f` and is now `0x5555580a4d10`. `rip` was `0x555555562c6e` and is now `0x555555562c73`. The instruction is 5 bytes long (`e8 fd 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 72, line 99: `add ebx, 4`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Box+89>:    add    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c76     <main.main_Box+92>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `ebx` held `0`. The processor calculates 0 + 4 = 4 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x4`. `rip` was `0x555555562c73` and is now `0x555555562c76`. The instruction is 3 bytes long (`83 c3 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 72, line 100: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Box+92>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c7c     <main.main_Box+98>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 640 (in hex `0x280`). Secretly it subtracts: 4 − 640 = -636. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c76` and is now `0x555555562c7c`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 72, line 101: `jb .main_Box`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c7c <main.main_Box+98>:    jb     0x555555562c1a <main.main_Box>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1a     <main.main_Box>     gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Box`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7c` and is now `0x555555562c1a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 72, line 82: `cvtsi2ss xmm0, ebx`

*load X of the box*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Box>:    cvtsi2ss xmm0,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1e     <main.main_Box+4>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40800000, 0x0, 0x0, 0x0}, v2_double = {0x40800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40800000, 0x0, 0x0, 0x0}, v2_int64 = {0x40800000, 0x0}, uint128 = 0x40800000}
```

- **What:** It makes a float from the whole number 4. The result 4 goes into `xmm0`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`f3 0f 2a c3`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 72, line 83: `mulss xmm0, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Box+4>:    mulss  xmm0,DWORD PTR [rip+0x17f408]        # 0x5555556e202e
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c26     <main.main_Box+12>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x3333, 0x4133, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4133, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x41333333, 0x0, 0x0, 0x0}, v2_double = {0x41333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x41, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4133, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x41333333, 0x0, 0x0, 0x0}, v2_int64 = {0x41333333, 0x0}, uint128 = 0x41333333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 4 × 2.8 = 11.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c26`. The instruction is 8 bytes long (`f3 0f 59 05 08 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 40 of 72, line 84: `addss xmm0, [Left_Units]`

*from the left edge*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Box+12>:    addss  xmm0,DWORD PTR [rip+0x17f404]        # 0x5555556e2032
(gdb) x/4xb 0x5555556e2032
0x5555556e2032:    0x00    0x00    0xdc    0xc2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c2e     <main.main_Box+20>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2032
0x5555556e2032:    0x00    0x00    0xdc    0xc2
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0xc2c5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0xc2c5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c5999a, 0x0, 0x0, 0x0}, v2_double = {0xc2c5999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xc5, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0xc2c5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c5999a, 0x0, 0x0, 0x0}, v2_int64 = {0xc2c5999a, 0x0}, uint128 = 0xc2c5999a}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2032`. That is the place that we call `Left_Units`. It calculates with the lowest float of each register: 11.2 + -110 = -98.8. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c26` and is now `0x555555562c2e`. The instruction is 8 bytes long (`f3 0f 58 05 04 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2032` (`Left_Units`): `00 00 dc c2`. The lowest byte stands first. Reading does not change them. As a float that is -110.

#### Step 41 of 72, line 85: `cvtsi2ss xmm2, r12d`

*load Y of the box*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main.main_Box+20>:    cvtsi2ss xmm2,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c33     <main.main_Box+25>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It makes a float from the whole number 0. The result 0 goes into `xmm2`. The value is the same, but the bits are completely different.
- **Registers:**  `rip` was `0x555555562c2e` and is now `0x555555562c33`. The instruction is 5 bytes long (`f3 41 0f 2a d4`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 72, line 86: `mulss xmm2, [Units]`

*as units of the map*

```text
(gdb) x/i $rip
=> 0x555555562c33 <main.main_Box+25>:    mulss  xmm2,DWORD PTR [rip+0x17f3f3]        # 0x5555556e202e
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c3b     <main.main_Box+33>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202e
0x5555556e202e:    0x33    0x33    0x33    0x40
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202e`. That is the place that we call `Units`. It calculates with the lowest float of each register: 0 × 2.8 = 0. The result goes into the lowest 4 bytes of `xmm2`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c33` and is now `0x555555562c3b`. The instruction is 8 bytes long (`f3 0f 59 15 f3 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202e` (`Units`): `33 33 33 40`. The lowest byte stands first. Reading does not change them. As a float that is 2.8.

#### Step 43 of 72, line 87: `movss xmm1, [Top_Units]`

*load the upper edge*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Box+33>:    movss  xmm1,DWORD PTR [rip+0x17f3f3]        # 0x5555556e2036
(gdb) x/4xb 0x5555556e2036
0x5555556e2036:    0x00    0x00    0x87    0x44
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c43     <main.main_Box+41>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2036
0x5555556e2036:    0x00    0x00    0x87    0x44
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2036`. That is the place that we call `Top_Units`. It copies one float, 4 bytes, from the memory at `[Top_Units]` into `xmm1`. The number is 1080. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c43`. The instruction is 8 bytes long (`f3 0f 10 0d f3 f3 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2036` (`Top_Units`): `00 00 87 44`. The lowest byte stands first. Reading does not change them. As a float that is 1080.

#### Step 44 of 72, line 88: `subss xmm1, xmm2`

*the map counts up*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Box+41>:    subss  xmm1,xmm2
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c47     <main.main_Box+45>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44870000, 0x0, 0x0, 0x0}, v2_double = {0x44870000, 0x0}, v16_int8 = {0x0, 0x0, 0x87, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4487, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44870000, 0x0, 0x0, 0x0}, v2_int64 = {0x44870000, 0x0}, uint128 = 0x44870000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 1080 − 0 = 1080. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562c43` and is now `0x555555562c47`. The instruction is 4 bytes long (`f3 0f 5c ca`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 72, line 89: `call Find_Leaf`

*which piece is there?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Box+45>:    call   0x55555556381a <Find_Leaf>
(gdb) nexti
(gdb) info registers
* rax 0x1d               29                     r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c4c     <main.main_Box+50>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xb333, 0x47e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xb333, 0x47e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47e4b333, 0x0, 0x0, 0x0}, v2_double = {0x47e4b333, 0x0}, v16_int8 = {0x33, 0xb3, 0xe4, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0xb333, 0x47e4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47e4b333, 0x0, 0x0, 0x0}, v2_int64 = {0x47e4b333, 0x0}, uint128 = 0x47e4b333}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Find_Leaf`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 29 (in hex `0x1d`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x1d`. `rdi` was `0x555555905e88` and is now `0x1b`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 ce 0b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 72, line 90: `imul eax, eax, 0x3D4C5B`

*mix the number into a color*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Box+50>:    imul   eax,eax,0x3d4c5b
(gdb) stepi
(gdb) info registers
* rax 0x6f1a64f          116500047              r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c52     <main.main_Box+56>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It multiplies with a sign: 29 × 4017243 = 116500047. The result goes into `eax`.
- **Registers:**  `rax` was `0x1d` and is now `0x6f1a64f`. `rip` was `0x555555562c4c` and is now `0x555555562c52`. The instruction is 6 bytes long (`69 c0 5b 4c 3d 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 72, line 91: `and eax, 0x00FFFFFF`

*only red, green and blue*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Box+56>:    and    eax,0xffffff
(gdb) stepi
(gdb) info registers
* rax 0xf1a64f           15836751               r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c57     <main.main_Box+61>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0110 1111 0001 1010 0110 0100 1111 first0000 0000 1111 1111 1111 1111 1111 1111 second0000 0000 1111 0001 1010 0110 0100 1111 result = 15836751`
- **Registers:**  `rax` was `0x6f1a64f` and is now `0xf1a64f`. `rip` was `0x555555562c52` and is now `0x555555562c57`. The instruction is 5 bytes long (`25 ff ff ff 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 72, line 92: `or eax, 0xFF303030`

*not clear and not too dark*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Box+61>:    or     eax,0xff303030
(gdb) stepi
(gdb) info registers
* rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5c     <main.main_Box+66>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 1111 0001 1010 0110 0100 1111 first1111 1111 0011 0000 0011 0000 0011 0000 second1111 1111 1111 0001 1011 0110 0111 1111 result = -936321`
- **Registers:**  `rax` was `0xf1a64f` and is now `0xfff1b67f`. `rip` was `0x555555562c57` and is now `0x555555562c5c`. The instruction is 5 bytes long (`0d 30 30 30 ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 72, line 93: `mov r8d, eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Box+66>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x1b               27                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5f     <main.main_Box+69>   gs_base 0x0                0
* r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xfff1b67f` (with a sign that is -936321). Before, `r8d` held `0x580a4d10`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4d10` and is now `0xfff1b67f`. `rip` was `0x555555562c5c` and is now `0x555555562c5f`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 72, line 94: `mov edi, ebx`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Box+69>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c61     <main.main_Box+71>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `4`. Before, `edi` held 27 (in hex `0x1b`). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1b` and is now `0x4`. `rip` was `0x555555562c5f` and is now `0x555555562c61`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 72, line 95: `mov esi, r12d`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c61 <main.main_Box+71>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c64     <main.main_Box+74>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0`. Before, `esi` held `0x58043450`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555558043450` and is now `0x0`. `rip` was `0x555555562c61` and is now `0x555555562c64`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 72, line 96: `mov edx, 4`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c64 <main.main_Box+74>:    mov    edx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x4                4                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c69     <main.main_Box+79>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It puts the number `4` into `edx`. That fills 4 bytes. Before, `edx` held `0x58043450`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043450` and is now `0x4`. `rip` was `0x555555562c64` and is now `0x555555562c69`. The instruction is 5 bytes long (`ba 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 72, line 97: `mov ecx, 4`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Box+79>:    mov    ecx,0x4
(gdb) stepi
(gdb) info registers
  rax 0xfff1b67f         4294030975             r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
* rcx 0x4                4                      r11 0x1                1                      ds     0x0                0
  rdx 0x4                4                      r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c6e     <main.main_Box+84>   gs_base 0x0                0
  r8  0xfff1b67f         4294030975             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It puts the number `4` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x4`. `rip` was `0x555555562c69` and is now `0x555555562c6e`. The instruction is 5 bytes long (`b9 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 72, line 98: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Box+84>:    call   0x55555561b270 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x80               128                    ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c73     <main.main_Box+89>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_double = {0xbf7ff972, 0x0}, v16_int8 = {0x72, 0xf9, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf972, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ff972, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ff972, 0x0}, uint128 = 0xbf7ff972}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40800000, 0x0, 0x0, 0x0}, v2_double = {0x40800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4080, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40800000, 0x0, 0x0, 0x0}, v2_int64 = {0x40800000, 0x0}, uint128 = 0x40800000}
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xfff1b67f` and is now `0x1`. `rcx` was `0x4` and is now `0x0`. `rdx` was `0x4` and is now `0x555558043450`. `rsi` was `0x0` and is now `0x555558043450`. `rdi` was `0x4` and is now `0x555555905e88`. `r8` was `0xfff1b67f` and is now `0x5555580a4d10`. `rip` was `0x555555562c6e` and is now `0x555555562c73`. The instruction is 5 bytes long (`e8 fd 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 72, line 99: `add ebx, 4`

*go to the right*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Box+89>:    add    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x8                8                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c76     <main.main_Box+92>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `ebx` held `4`. The processor calculates 4 + 4 = 8 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x4` and is now `0x8`. `rip` was `0x555555562c73` and is now `0x555555562c76`. The instruction is 3 bytes long (`83 c3 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 72, line 100: `cmp ebx, WIDTH`

*compare with the right edge*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Box+92>:    cmp    ebx,0x280
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8                8                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c7c     <main.main_Box+98>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `cmp` compares `ebx`, which holds `8`, with the number 640 (in hex `0x280`). Secretly it subtracts: 8 − 640 = -632. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c76` and is now `0x555555562c7c`. The instruction is 6 bytes long (`81 fb 80 02 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 72, line 101: `jb .main_Box`

*repeat for the whole row*

```text
(gdb) x/i $rip
=> 0x555555562c7c <main.main_Box+98>:    jb     0x555555562c1a <main.main_Box>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x8                8                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x0                0                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1a     <main.main_Box>     gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Box`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7c` and is now `0x555555562c1a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+174
(gdb) continue
```

#### Step 58 of 72, line 102: `add r12d, 4`

*go to the next row*

```text
(gdb) x/i $rip
=> 0x555555562c7e <main.main_Box+100>:    add    r12d,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x280              640                    r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664       * r12 0x4                4                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c82     <main.main_Box+104>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `r12d` held `0`. The processor calculates 0 + 4 = 4 and puts the result into `r12d`.
- **Registers:**  `r12` was `0x0` and is now `0x4`. `rip` was `0x555555562c7e` and is now `0x555555562c82`. The instruction is 4 bytes long (`41 83 c4 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 72, line 103: `cmp r12d, HEIGHT`

*compare with the bottom edge*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Box+104>:    cmp    r12d,0x190
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x280              640                    r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x4                4                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c89     <main.main_Box+111>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `cmp` compares `r12d`, which holds `4`, with the number 400 (in hex `0x190`). Secretly it subtracts: 4 − 400 = -396. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c89`. The instruction is 7 bytes long (`41 81 fc 90 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 72, line 104: `jb .main_Row`

*repeat for all rows*

```text
(gdb) x/i $rip
=> 0x555555562c89 <main.main_Box+111>:    jb     0x555555562c18 <main.main_Row>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x280              640                    r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x4                4                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c18     <main.main_Row>     gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Row`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c89` and is now `0x555555562c18`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 72, line 80: `xor ebx, ebx`

*begin at the left edge*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Row>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x0                0                      r10 0x80               128                    ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043450     93825037251664         r12 0x4                4                      es     0x0                0
  rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1a     <main.main_Box>     gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held 640 (in hex `0x280`).
- **Registers:**  `rbx` was `0x280` and is now `0x0`. `rip` was `0x555555562c18` and is now `0x555555562c1a`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+187
(gdb) continue
```

#### Step 62 of 72, line 105: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c8b <main.main_Box+113>:    call   0x555555564ef4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
* rcx 0x18e62            101986               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x190              400                    es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c90     <main.main_Box+118>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x40cc, 0xd156, 0x34ce, 0x403b, 0x5216, 0xd2a9, 0x7949, 0x403b}, v8_half = {0x40cc, 0xd156, 0x34ce, 0x403b, 0x5216, 0xd2a9, 0x7949, 0x403b}, v4_float = {0xd15640cc, 0x403b34ce, 0xd2a95216, 0x403b7949}, v2_double = {0x403b34ced15640cc, 0x403b7949d2a95216}, v16_int8 = {0xcc, 0x40, 0x56, 0xd1, 0xce, 0x34, 0x3b, 0x40, 0x16, 0x52, 0xa9, 0xd2, 0x49, 0x79, 0x3b, 0x40}, v8_int16 = {0x40cc, 0xd156, 0x34ce, 0x403b, 0x5216, 0xd2a9, 0x7949, 0x403b}, v4_int32 = {0xd15640cc, 0x403b34ce, 0xd2a95216, 0x403b7949}, v2_int64 = {0x403b34ced15640cc, 0x403b7949d2a95216}, uint128 = 0x403b7949d2a95216403b34ced15640cc}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5216, 0xd2a9, 0x7949, 0x403b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x5216, 0xd2a9, 0x7949, 0x403b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xd2a95216, 0x403b7949, 0x0, 0x0}, v2_double = {0x403b7949d2a95216, 0x0}, v16_int8 = {0x16, 0x52, 0xa9, 0xd2, 0x49, 0x79, 0x3b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x5216, 0xd2a9, 0x7949, 0x403b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xd2a95216, 0x403b7949, 0x0, 0x0}, v2_int64 = {0x403b7949d2a95216, 0x0}, uint128 = 0x403b7949d2a95216}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xa302, 0x3021, 0x21a, 0x21a3, 0x1a30, 0xc302, 0x439, 0x4746}, v8_half = {0xa302, 0x3021, 0x21a, 0x21a3, 0x1a30, 0xc302, 0x439, 0x4746}, v4_float = {0x3021a302, 0x21a3021a, 0xc3021a30, 0x47460439}, v2_double = {0x21a3021a3021a302, 0x47460439c3021a30}, v16_int8 = {0x2, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xc3, 0x39, 0x4, 0x46, 0x47}, v8_int16 = {0xa302, 0x3021, 0x21a, 0x21a3, 0x1a30, 0xc302, 0x439, 0x4746}, v4_int32 = {0x3021a302, 0x21a3021a, 0xc3021a30, 0x47460439}, v2_int64 = {0x21a3021a3021a302, 0x47460439c3021a30}, uint128 = 0x47460439c3021a3021a3021a3021a302}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x868c, 0x68c0, 0x8c08, 0x10b0, 0x6d18, 0x8e00, 0xf926, 0x10d1}, v8_half = {0x868c, 0x68c0, 0x8c08, 0x10b0, 0x6d18, 0x8e00, 0xf926, 0x10d1}, v4_float = {0x68c0868c, 0x10b08c08, 0x8e006d18, 0x10d1f926}, v2_double = {0x10b08c0868c0868c, 0x10d1f9268e006d18}, v16_int8 = {0x8c, 0x86, 0xc0, 0x68, 0x8, 0x8c, 0xb0, 0x10, 0x18, 0x6d, 0x0, 0x8e, 0x26, 0xf9, 0xd1, 0x10}, v8_int16 = {0x868c, 0x68c0, 0x8c08, 0x10b0, 0x6d18, 0x8e00, 0xf926, 0x10d1}, v4_int32 = {0x68c0868c, 0x10b08c08, 0x8e006d18, 0x10d1f926}, v2_int64 = {0x10b08c0868c0868c, 0x10d1f9268e006d18}, uint128 = 0x10d1f9268e006d1810b08c0868c0868c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x2161, 0xda30, 0x1c00, 0xf24d, 0x21a3, 0x1a30, 0xa302, 0x3021}, v8_half = {0x2161, 0xda30, 0x1c00, 0xf24d, 0x21a3, 0x1a30, 0xa302, 0x3021}, v4_float = {0xda302161, 0xf24d1c00, 0x1a3021a3, 0x3021a302}, v2_double = {0xf24d1c00da302161, 0x3021a3021a3021a3}, v16_int8 = {0x61, 0x21, 0x30, 0xda, 0x0, 0x1c, 0x4d, 0xf2, 0xa3, 0x21, 0x30, 0x1a, 0x2, 0xa3, 0x21, 0x30}, v8_int16 = {0x2161, 0xda30, 0x1c00, 0xf24d, 0x21a3, 0x1a30, 0xa302, 0x3021}, v4_int32 = {0xda302161, 0xf24d1c00, 0x1a3021a3, 0x3021a302}, v2_int64 = {0xf24d1c00da302161, 0x3021a3021a3021a3}, uint128 = 0x3021a3021a3021a3f24d1c00da302161}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x9fe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x9fe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x9fe0000, 0x0, 0x0, 0x0}, v2_double = {0x9fe0000, 0x0}, v16_int8 = {0x0, 0x0, 0xfe, 0x9, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x9fe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x9fe0000, 0x0, 0x0, 0x0}, v2_int64 = {0x9fe0000, 0x0}, uint128 = 0x9fe0000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x7b80, 0x2, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x7b80, 0x2, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x27b80, 0x0, 0x0}, v2_double = {0x27b8000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x80, 0x7b, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7b80, 0x2, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x27b80, 0x0, 0x0}, v2_int64 = {0x27b8000000000, 0x0}, uint128 = 0x27b8000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x18e62`. `rdx` was `0x555558043450` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555555905e88` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x7ffff7d00740`. `rip` was `0x555555562c8b` and is now `0x555555562c90`. The instruction is 5 bytes long (`e8 64 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 63 of 72, line 106: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c90 <main.main_Box+118>:    jmp    0x555555562c08 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x18e62            101986                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x190              400                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c08     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c90` and is now `0x555555562c08`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 72, line 75: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next>:    call   0x555555564eb5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x2                2                      ss     0x2b               43
  rcx 0x18e62            101986                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x190              400                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0d     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 a8 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 72, line 76: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x2                2                      ss     0x2b               43
  rcx 0x18e62            101986                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x190              400                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 72, line 77: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+7>:    je     0x555555562c95 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x2                2                      ss     0x2b               43
  rcx 0x18e62            101986                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x190              400                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c95     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c95`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 72, line 108: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c95 <main.main_Close>:    call   0x555555564f02 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c9a
(gdb) continue
[LWP 102002 exited]
[LWP 102000 exited]
[LWP 101999 exited]
[LWP 101998 exited]
[LWP 101993 exited]
[LWP 101994 exited]
[LWP 101996 exited]
[LWP 101997 exited]
[LWP 102003 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                  * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a40     93824996248128         r12 0x190              400                    es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c9a     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe5dc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5dc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe5dc, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe5dc, 0x0}, v16_int8 = {0xdc, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe5dc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe5dc, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe5dc, 0x0}, uint128 = 0x7fffffffe5dc}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v8_half = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_float = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_double = {0x555555975990, 0x555555975e80}, v16_int8 = {0x90, 0x59, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x80, 0x5e, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x5990, 0x5597, 0x5555, 0x0, 0x5e80, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55975990, 0x5555, 0x55975e80, 0x5555}, v2_int64 = {0x555555975990, 0x555555975e80}, uint128 = 0x555555975e800000555555975990}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v8_half = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_float = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_double = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, v16_int8 = {0x10, 0x6c, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0xa0, 0xdd, 0xff, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6c10, 0xf7fb, 0x7fff, 0x0, 0xdda0, 0xf7ff, 0x7fff, 0x0}, v4_int32 = {0xf7fb6c10, 0x7fff, 0xf7ffdda0, 0x7fff}, v2_int64 = {0x7ffff7fb6c10, 0x7ffff7ffdda0}, uint128 = 0x7ffff7ffdda000007ffff7fb6c10}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v8_half = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_float = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_double = {0x555555977660, 0x555555977cc0}, v16_int8 = {0x60, 0x76, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x7c, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x7660, 0x5597, 0x5555, 0x0, 0x7cc0, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55977660, 0x5555, 0x55977cc0, 0x5555}, v2_int64 = {0x555555977660, 0x555555977cc0}, uint128 = 0x555555977cc00000555555977660}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v8_half = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_float = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_double = {0x555555970e60, 0x555555977110}, v16_int8 = {0x60, 0xe, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x71, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0xe60, 0x5597, 0x5555, 0x0, 0x7110, 0x5597, 0x5555, 0x0}, v4_int32 = {0x55970e60, 0x5555, 0x55977110, 0x5555}, v2_int64 = {0x555555970e60, 0x555555977110}, uint128 = 0x5555559771100000555555970e60}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v8_half = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_float = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_double = {0x555555976370, 0x7ffff7fb66c0}, v16_int8 = {0x70, 0x63, 0x97, 0x55, 0x55, 0x55, 0x0, 0x0, 0xc0, 0x66, 0xfb, 0xf7, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0x6370, 0x5597, 0x5555, 0x0, 0x66c0, 0xf7fb, 0x7fff, 0x0}, v4_int32 = {0x55976370, 0x5555, 0xf7fb66c0, 0x7fff}, v2_int64 = {0x555555976370, 0x7ffff7fb66c0}, uint128 = 0x7ffff7fb66c00000555555976370}
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x18e62` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a40`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c95` and is now `0x555555562c9a`. The instruction is 5 bytes long (`e8 68 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 72, line 110: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c9a <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x190              400                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c9c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c9a` and is now `0x555555562c9c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 72, line 111: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c9c <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x190              400                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe808     0x7fffffffe808       * rip    0x555555562ca0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x0000555555562bd0    0x00007fffffffe870
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** `rsp` held `0x7fffffffe800`. The processor calculates 0x7fffffffe800 + 8 = 0x7fffffffe808 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe808`. `rip` was `0x555555562c9c` and is now `0x555555562ca0`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 70 of 72, line 112: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x280              640                    r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128       * r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x555555562ca2     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
0x7fffffffe840:    0x00007fffffffe870    0x00007ffff7ab3eff
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe948`. Then `rsp` becomes 8 larger: `0x7fffffffe808` becomes `0x7fffffffe810`.
- **Registers:**  `rsp` was `0x7fffffffe808` and is now `0x7fffffffe810`. `r12` was `0x190` and is now `0x7fffffffe948`. `rip` was `0x555555562ca0` and is now `0x555555562ca2`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe808`. There stood `48 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 72, line 113: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562ca2 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe818     0x7fffffffe818       * rip    0x555555562ca3     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x0000555555562bd0    0x00007fffffffe870
0x7fffffffe848:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe810` becomes `0x7fffffffe818`.
- **Registers:**  `rbx` was `0x280` and is now `0x0`. `rsp` was `0x7fffffffe810` and is now `0x7fffffffe818`. `rip` was `0x555555562ca2` and is now `0x555555562ca3`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe810`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 72 of 72, line 114: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562ca3 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
0x7fffffffe840:    0x00007fffffffe870    0x00007ffff7ab3eff
0x7fffffffe850:    0x0000000000000000    0xf8cf5e40bbc5528b
(gdb) x/42xb 0x5555556e2010
0x5555556e2010:    0x50    0x69    0x65    0x63    0x65    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x62
0x5555556e2020:    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64    0x00
0x5555556e2028:    0x4d    0x41    0x50    0x30    0x31    0x00    0x33    0x33
0x5555556e2030:    0x33    0x40    0x00    0x00    0xdc    0xc2    0x00    0x00
0x5555556e2038:    0x87    0x44
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe818` and is now `0x7fffffffe820`. `rip` was `0x555555562ca3` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe818`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `where.asm`: the source code

```nasm
;
; FILE: where.asm
;
; DESCRIPTION:
; Solution: tells the room and the height for some places.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Room                                                ; finds the room at a place
extern Load_Map                                                 ; loads all lists of a map
extern Make_Floors                                              ; cuts the whole map into pieces
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Form:
  db        "%5.0f %5.0f   floor %3.0f", 10, 0                  ; one line
Places:
  dd        96.0, 192.0, 880.0, 256.0                           ; X and Y of two places
  dd        880.0, 560.0, 880.0, 800.0                          ; two more
  dd        1264.0, 256.0, 1500.0, 200.0                        ; and the last two
Places_End:

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Asks for the room at six places.
;
; @details No window is needed. The cuts are only numbers.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  call      Make_Floors                                         ; cut the floors
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Places]                                       ; begin with the first place
.main_Next:
  movss     xmm0, [rbx]                                         ; load X
  movss     xmm1, [rbx+4]                                       ; load Y
  call      Find_Room                                           ; which room is there?
  mov       r12, rax                                            ; keep the room
  lea       rdi, [Form]                                         ; load address of the line
  cvtss2sd  xmm0, [rbx]                                         ; printf wants 64 bits
  cvtss2sd  xmm1, [rbx+4]                                       ; printf wants 64 bits
  cvtss2sd  xmm2, [r12+Sector.floor]                            ; printf wants 64 bits
  mov       eax, 3                                              ; numbers with a point
  call      printf wrt ..plt                                    ; show the line
  add       rbx, 8                                              ; go to the next place
  lea       rax, [Places_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both
  jb        .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to Linux

;
; Initialize the .note.GNU-stack section.
; It tells the linker that the stack never holds code.
;
section .note.GNU-stack noalloc noexec nowrite progbits         ; empty section
```

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Find_Room`                                        | `Find_Room` is not in this file. The linker finds it in another file. |
| 18       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 19       | `extern Make_Floors`                                      | `Make_Floors` is not in this file. The linker finds it in another file. |
| 20       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 22       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 30       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 32       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 34       | `db "%5.0f %5.0f floor %3.0f", 10, 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 35       | `Places:`                                                 | A name for the memory that follows. In the code, `Places` is the address of its first byte, and `[Places]` is what lies there. |
| 36       | `dd 96.0, 192.0, 880.0, 256.0`                            | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 37       | `dd 880.0, 560.0, 880.0, 800.0`                           | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 38       | `dd 1264.0, 256.0, 1500.0, 200.0`                         | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 39       | `Places_End:`                                             | A name for the memory that follows. In the code, `Places_End` is the address of its first byte, and `[Places_End]` is what lies there. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Asks for the room at six places. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 59       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 62       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 64       | `call Make_Floors`                                        | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 65       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 66       | `jz .main_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 67       | `lea rbx, [Places]`                                       | It works out the address of `Places` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 69       | `movss xmm0, [rbx]`                                       | It reads a float (4 bytes) from the memory at the address in `rbx` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 70       | `movss xmm1, [rbx+4]`                                     | It reads a float (4 bytes) from the memory at the address in `rbx` plus 4 into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 71       | `call Find_Room`                                          | It calls the function `Find_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Room`. When `Find_Room` is done, its `ret` comes back to the next line. What `Find_Room` does: Finds the room at a place. |
| 72       | `mov r12, rax`                                            | It copies the number in `rax` into `r12`. `rax` keeps its number, the old number in `r12` is gone. No flag changes. |
| 73       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `cvtss2sd xmm0, [rbx]`                                    | It makes a double from the float: it takes the number in memory at the address in `rbx` and puts the result into `xmm0`. No flag changes. |
| 75       | `cvtss2sd xmm1, [rbx+4]`                                  | It makes a double from the float: it takes the number in memory at the address in `rbx` plus 4 and puts the result into `xmm1`. No flag changes. |
| 76       | `cvtss2sd xmm2, [r12+Sector.floor]`                       | It makes a double from the float: it takes the number in memory at the address in `r12` plus the distance of the field `Sector.floor` and puts the result into `xmm2`. No flag changes. |
| 77       | `mov eax, 3`                                              | It puts the number 3 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 78       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `add rbx, 8`                                              | It adds the number 8 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 80       | `lea rax, [Places_End]`                                   | It works out the address of `Places_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 82       | `jb .main_Next`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 83       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 84       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 86       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 87       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 88       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `where` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK083
$ ../engine/build.sh where
Built: where
$ gdb -q ./where
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 83 where
```

#### Step 1 of 100, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
0x7fffffffe8a0:    0x00007fffffffe8d0    0x00007ffff7ab3eff
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe878` becomes `0x7fffffffe870`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe878` and is now `0x7fffffffe870`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe870`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 100, line 58: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001ffffe9b8
0x7fffffffe898:    0x0000555555562bd0    0x00007fffffffe8d0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe870` becomes `0x7fffffffe868`. Then the number `0x7fffffffe9a8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe870` and is now `0x7fffffffe868`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe868`, holds `a8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9a8`.

#### Step 3 of 100, line 59: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rsp` held `0x7fffffffe868`. The processor calculates 0x7fffffffe868 − 8 = 0x7fffffffe860 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 100, line 60: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 100, line 61: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x5555555660b9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x8295344ba5fa3421 -9037259577737202655   cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x55555592e        22906493230          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x555555931128     93824996282664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x10, 0x10, 0x10, 0x10, 0x31, 0x1, 0x0, 0x1e}, v8_half = {0x10, 0x10, 0x10, 0x10, 0x31, 0x1, 0x0, 0x1e}, v4_float = {0x100010, 0x100010, 0x10031, 0x1e0000}, v2_double = {0x10001000100010, 0x1e000000010031}, v16_int8 = {0x10, 0x0, 0x10, 0x0, 0x10, 0x0, 0x10, 0x0, 0x31, 0x0, 0x1, 0x0, 0x0, 0x0, 0x1e, 0x0}, v8_int16 = {0x10, 0x10, 0x10, 0x10, 0x31, 0x1, 0x0, 0x1e}, v4_int32 = {0x100010, 0x100010, 0x10031, 0x1e0000}, v2_int64 = {0x10001000100010, 0x1e000000010031}, uint128 = 0x1e0000000100310010001000100010}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x10, 0x21, 0x1d, 0x8000, 0x31, 0x1, 0x0, 0x1e}, v8_half = {0x10, 0x21, 0x1d, 0x8000, 0x31, 0x1, 0x0, 0x1e}, v4_float = {0x210010, 0x8000001d, 0x10031, 0x1e0000}, v2_double = {0x8000001d00210010, 0x1e000000010031}, v16_int8 = {0x10, 0x0, 0x21, 0x0, 0x1d, 0x0, 0x0, 0x80, 0x31, 0x0, 0x1, 0x0, 0x0, 0x0, 0x1e, 0x0}, v8_int16 = {0x10, 0x21, 0x1d, 0x8000, 0x31, 0x1, 0x0, 0x1e}, v4_int32 = {0x210010, 0x8000001d, 0x10031, 0x1e0000}, v2_int64 = {0x8000001d00210010, 0x1e000000010031}, uint128 = 0x1e0000000100318000001d00210010}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x30, 0xc000, 0x1e, 0x0, 0x0, 0x1d, 0x1e, 0x4000}, v8_half = {0x30, 0xc000, 0x1e, 0x0, 0x0, 0x1d, 0x1e, 0x4000}, v4_float = {0xc0000030, 0x1e, 0x1d0000, 0x4000001e}, v2_double = {0x1ec0000030, 0x4000001e001d0000}, v16_int8 = {0x30, 0x0, 0x0, 0xc0, 0x1e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x1d, 0x0, 0x1e, 0x0, 0x0, 0x40}, v8_int16 = {0x30, 0xc000, 0x1e, 0x0, 0x0, 0x1d, 0x1e, 0x4000}, v4_int32 = {0xc0000030, 0x1e, 0x1d0000, 0x4000001e}, v2_int64 = {0x1ec0000030, 0x4000001e001d0000}, uint128 = 0x4000001e001d00000000001ec0000030}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x9, 0x0, 0x0, 0x17, 0x14, 0x8000, 0x2e, 0x0}, v8_half = {0x9, 0x0, 0x0, 0x17, 0x14, 0x8000, 0x2e, 0x0}, v4_float = {0x9, 0x170000, 0x80000014, 0x2e}, v2_double = {0x17000000000009, 0x2e80000014}, v16_int8 = {0x9, 0x0, 0x0, 0x0, 0x0, 0x0, 0x17, 0x0, 0x14, 0x0, 0x0, 0x80, 0x2e, 0x0, 0x0, 0x0}, v8_int16 = {0x9, 0x0, 0x0, 0x17, 0x14, 0x8000, 0x2e, 0x0}, v4_int32 = {0x9, 0x170000, 0x80000014, 0x2e}, v2_int64 = {0x17000000000009, 0x2e80000014}, uint128 = 0x2e800000140017000000000009}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x200, 0x41, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v8_half = {0x200, 0x41, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_float = {0x410200, 0x80000043, 0x27, 0x1501c0}, v2_double = {0x8000004300410200, 0x1501c000000027}, v16_int8 = {0x0, 0x2, 0x41, 0x0, 0x43, 0x0, 0x0, 0x80, 0x27, 0x0, 0x0, 0x0, 0xc0, 0x1, 0x15, 0x0}, v8_int16 = {0x200, 0x41, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_int32 = {0x410200, 0x80000043, 0x27, 0x1501c0}, v2_int64 = {0x8000004300410200, 0x1501c000000027}, uint128 = 0x1501c0000000278000004300410200}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x16, 0x0, 0x28, 0x0, 0x0, 0xf, 0x44, 0x4000}, v8_half = {0x16, 0x0, 0x28, 0x0, 0x0, 0xf, 0x44, 0x4000}, v4_float = {0x16, 0x28, 0xf0000, 0x40000044}, v2_double = {0x2800000016, 0x40000044000f0000}, v16_int8 = {0x16, 0x0, 0x0, 0x0, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf, 0x0, 0x44, 0x0, 0x0, 0x40}, v8_int16 = {0x16, 0x0, 0x28, 0x0, 0x0, 0xf, 0x44, 0x4000}, v4_int32 = {0x16, 0x28, 0xf0000, 0x40000044}, v2_int64 = {0x2800000016, 0x40000044000f0000}, uint128 = 0x40000044000f00000000002800000016}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x12, 0x0, 0x0, 0x22, 0x21, 0xc000, 0x14, 0x1}, v8_half = {0x12, 0x0, 0x0, 0x22, 0x21, 0xc000, 0x14, 0x1}, v4_float = {0x12, 0x220000, 0xc0000021, 0x10014}, v2_double = {0x22000000000012, 0x10014c0000021}, v16_int8 = {0x12, 0x0, 0x0, 0x0, 0x0, 0x0, 0x22, 0x0, 0x21, 0x0, 0x0, 0xc0, 0x14, 0x0, 0x1, 0x0}, v8_int16 = {0x12, 0x0, 0x0, 0x22, 0x21, 0xc000, 0x14, 0x1}, v4_int32 = {0x12, 0x220000, 0xc0000021, 0x10014}, v2_int64 = {0x22000000000012, 0x10014c0000021}, uint128 = 0x10014c00000210022000000000012}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v8_half = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_float = {0x1ab6, 0x20, 0x454a4552, 0x5443}, v2_double = {0x2000001ab6, 0x5443454a4552}, v16_int8 = {0xb6, 0x1a, 0x0, 0x0, 0x20, 0x0, 0x0, 0x0, 0x52, 0x45, 0x4a, 0x45, 0x43, 0x54, 0x0, 0x0}, v8_int16 = {0x1ab6, 0x0, 0x20, 0x0, 0x4552, 0x454a, 0x5443, 0x0}, v4_int32 = {0x1ab6, 0x20, 0x454a4552, 0x5443}, v2_int64 = {0x2000001ab6, 0x5443454a4552}, uint128 = 0x5443454a45520000002000001ab6}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x1`. `rcx` was `0x5555556e0d58` and is now `0x55555592e`. `rdx` was `0x7fffffffe9b8` and is now `0xf`. `rsi` was `0x7fffffffe9a8` and is now `0x55555592e280`. `rdi` was `0x5555556e2010` and is now `0x555555931128`. `r8` was `0x7ffff7c12680` and is now `0x1e0`. `r9` was `0x7ffff7c13fa0` and is now `0x8295344ba5fa3421`. `r10` was `0x0` and is now `0x5000000000000000`. `r11` was `0x7ffff7aa6ee0` and is now `0x0`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 d6 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 100, line 62: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    lea    rdi,[rip+0x17f437]        # 0x5555556e2021
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8295344ba5fa3421 -9037259577737202655   cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bea     <main+26>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2021` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x555555931128` and is now `0x5555556e2021`. `rip` was `0x555555562be3` and is now `0x555555562bea`. The instruction is 7 bytes long (`48 8d 3d 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 100, line 63: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562bea <main+26>:    call   0x55555556463b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x1b0              432                    ss     0x2b               43
* rcx 0x540              1344                 * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
* rdi 0x55555592f364     93824996275044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
* r8  0x800              2048                 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x55555592e` and is now `0x540`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592e280` and is now `0x55555592ed30`. `rdi` was `0x5555556e2021` and is now `0x55555592f364`. `r8` was `0x1e0` and is now `0x800`. `r9` was `0x8295344ba5fa3421` and is now `0x7ffff7c12ac8`. `r10` was `0x5000000000000000` and is now `0x1b0`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 4c 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 100, line 64: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    call   0x555555563b72 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
* rcx 0x84               132                  * r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
* rdi 0x555555930752     93824996280146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf4     <main+36>           gs_base 0x0                0
  r8  0x800              2048                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6000000, 0x0, 0x0, 0x0}, v2_double = {0xc6000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6000000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6000000, 0x0}, uint128 = 0xc6000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x443c, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v8_half = {0x0, 0x443c, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_float = {0x443c0000, 0x80000043, 0x27, 0x1501c0}, v2_double = {0x80000043443c0000, 0x1501c000000027}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x43, 0x0, 0x0, 0x80, 0x27, 0x0, 0x0, 0x0, 0xc0, 0x1, 0x15, 0x0}, v8_int16 = {0x0, 0x443c, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_int32 = {0x443c0000, 0x80000043, 0x27, 0x1501c0}, v2_int64 = {0x80000043443c0000, 0x1501c000000027}, uint128 = 0x1501c00000002780000043443c0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x4420, 0x28, 0x0, 0x0, 0xf, 0x44, 0x4000}, v8_half = {0x0, 0x4420, 0x28, 0x0, 0x0, 0xf, 0x44, 0x4000}, v4_float = {0x44200000, 0x28, 0xf0000, 0x40000044}, v2_double = {0x2844200000, 0x40000044000f0000}, v16_int8 = {0x0, 0x0, 0x20, 0x44, 0x28, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf, 0x0, 0x44, 0x0, 0x0, 0x40}, v8_int16 = {0x0, 0x4420, 0x28, 0x0, 0x0, 0xf, 0x44, 0x4000}, v4_int32 = {0x44200000, 0x28, 0xf0000, 0x40000044}, v2_int64 = {0x2844200000, 0x40000044000f0000}, uint128 = 0x40000044000f00000000002844200000}
```

- **What:** It calls a function that we did not write: `Make_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x540` and is now `0x84`. `rsi` was `0x55555592ed30` and is now `0x7fffffffe140`. `rdi` was `0x55555592f364` and is now `0x555555930752`. `r10` was `0x1b0` and is now `0x44200000443c0000`. `r11` was `0x7ffff7c12ac0` and is now `0x555555707e80`. `rip` was `0x555555562bef` and is now `0x555555562bf4`. The instruction is 5 bytes long (`e8 7e 0f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 100, line 65: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <main+36>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930752     93824996280146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf6     <main+38>           gs_base 0x0                0
  r8  0x800              2048                 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf6`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 100, line 66: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main+38>:    je     0x555555562c40 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930752     93824996280146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf6` and is now `0x555555562bf8`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 100, line 67: `lea rbx, [Places]`

*begin with the first place*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rbx,[rip+0x17f443]        # 0x5555556e2042
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
* rbx 0x5555556e2042     93824993861698         r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930752     93824996280146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2042` goes into `rbx`. This is the address of `Places`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e2042`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 1d 43 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 100, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2042
0x5555556e2042:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930752     93824996280146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main.main_Next+4>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2042
0x5555556e2042:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42c00000, 0x0, 0x0, 0x0}, v2_double = {0x42c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x42c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42c00000, 0x0, 0x0, 0x0}, v2_int64 = {0x42c00000, 0x0}, uint128 = 0x42c00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2042`. That is the address: `0x5555556e2042`. That is the place that we call `Places`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 96. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c03`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2042` (`Places`): `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 13 of 100, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e2046
0x5555556e2046:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930752     93824996280146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2046
0x5555556e2046:    0x00    0x00    0x40    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2042`. It calculates `rbx+0x4` and gets `0x5555556e2046`. That is the place that we call `Places+4`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2046` (`Places+4`): `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 14 of 100, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    call   0x555555563860 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x55555592e810     93824996272144         r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698       * r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
* rdi 0x555555930536     93824996279606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0d     <main.main_Next+14>   gs_base 0x0                0
  r8  0x800              2048                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v8_half = {0x0, 0x4300, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_float = {0x43000000, 0x80000043, 0x27, 0x1501c0}, v2_double = {0x8000004343000000, 0x1501c000000027}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x43, 0x0, 0x0, 0x80, 0x27, 0x0, 0x0, 0x0, 0xc0, 0x1, 0x15, 0x0}, v8_int16 = {0x0, 0x4300, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_int32 = {0x43000000, 0x80000043, 0x27, 0x1501c0}, v2_int64 = {0x8000004343000000, 0x1501c000000027}, uint128 = 0x1501c0000000278000004343000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592e810`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x55555592e810`. `rdi` was `0x555555930752` and is now `0x555555930536`. `r10` was `0x44200000443c0000` and is now `0x5555559322a0`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 53 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 100, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592e810     93824996272144         r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                    * r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x555555930536     93824996279606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c10     <main.main_Next+17>   gs_base 0x0                0
  r8  0x800              2048                 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x55555592e810`. Before, `r12` held `0x7fffffffe9a8`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x7fffffffe9a8` and is now `0x55555592e810`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 100, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Next+17>:    lea    rdi,[rip+0x17f410]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x55555592e810     93824996272144         r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c17     <main.main_Next+24>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x555555930536` and is now `0x5555556e2027`. `rip` was `0x555555562c10` and is now `0x555555562c17`. The instruction is 7 bytes long (`48 8d 3d 10 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 100, line 74: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Next+24>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2042
0x5555556e2042:    0x00    0x00    0xc0    0x42
(gdb) stepi
(gdb) info registers
  rax 0x55555592e810     93824996272144         r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next+28>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2042
0x5555556e2042:    0x00    0x00    0xc0    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40580000, 0x0, 0x0}, v2_double = {0x4058000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x58, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4058, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40580000, 0x0, 0x0}, v2_int64 = {0x4058000000000000, 0x0}, uint128 = 0x4058000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2042`. That is the address: `0x5555556e2042`. That is the place that we call `Places`. It makes a double (8 bytes) from the float 96. The result is 96. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1b`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2042` (`Places`): `00 00 c0 42`. The lowest byte stands first. Reading does not change them. As a float that is 96.

#### Step 18 of 100, line 75: `cvtss2sd xmm1, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+28>:    cvtss2sd xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e2046
0x5555556e2046:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x55555592e810     93824996272144         r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+33>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2046
0x5555556e2046:    0x00    0x00    0x40    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40680000, 0x0, 0x0}, v2_double = {0x4068000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x68, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4068, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40680000, 0x0, 0x0}, v2_int64 = {0x4068000000000000, 0x0}, uint128 = 0x4068000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2042`. It calculates `rbx+0x4` and gets `0x5555556e2046`. That is the place that we call `Places+4`. It makes a double (8 bytes) from the float 192. The result is 192. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`f3 0f 5a 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2046` (`Places+4`): `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 19 of 100, line 76: `cvtss2sd xmm2, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [r12]
(gdb) x/4xb 0x55555592e810
0x55555592e810:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555592e810     93824996272144         r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c26     <main.main_Next+39>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592e810
0x55555592e810:    0x00    0x00    0x00    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `r12` holds `0x55555592e810`. That is the address: `0x55555592e810`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c26`. The instruction is 6 bytes long (`f3 41 0f 5a 14 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592e810`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 20 of 100, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+39>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e2042     93824993861698         r10 0x5555559322a0     93824996287136         ss     0x2b               43
  rcx 0x84               132                    r11 0x555555707e80     93824994016896         ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe140     140737488347456        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2b     <main.main_Next+44>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x5592e810`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x55555592e810` and is now `0x3`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 100, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+44>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2042     93824993861698       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
* rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+49>   gs_base 0x0                0
* r8  0x18               24                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2020, 0x3920, 0x2036, 0x2020, 0x3931, 0x2032, 0x2020, 0x6c66}, v8_half = {0x2020, 0x3920, 0x2036, 0x2020, 0x3931, 0x2032, 0x2020, 0x6c66}, v4_float = {0x39202020, 0x20202036, 0x20323931, 0x6c662020}, v2_double = {0x2020203639202020, 0x6c66202020323931}, v16_int8 = {0x20, 0x20, 0x20, 0x39, 0x36, 0x20, 0x20, 0x20, 0x31, 0x39, 0x32, 0x20, 0x20, 0x20, 0x66, 0x6c}, v8_int16 = {0x2020, 0x3920, 0x2036, 0x2020, 0x3931, 0x2032, 0x2020, 0x6c66}, v4_int32 = {0x39202020, 0x20202036, 0x20323931, 0x6c662020}, v2_int64 = {0x2020203639202020, 0x6c66202020323931}, uint128 = 0x6c662020203239312020203639202020}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3931, 0x2032, 0x2020, 0x6c66, 0x6f6f, 0x2072, 0x2020, 0xa30}, v8_half = {0x3931, 0x2032, 0x2020, 0x6c66, 0x6f6f, 0x2072, 0x2020, 0xa30}, v4_float = {0x20323931, 0x6c662020, 0x20726f6f, 0xa302020}, v2_double = {0x6c66202020323931, 0xa30202020726f6f}, v16_int8 = {0x31, 0x39, 0x32, 0x20, 0x20, 0x20, 0x66, 0x6c, 0x6f, 0x6f, 0x72, 0x20, 0x20, 0x20, 0x30, 0xa}, v8_int16 = {0x3931, 0x2032, 0x2020, 0x6c66, 0x6f6f, 0x2072, 0x2020, 0xa30}, v4_int32 = {0x20323931, 0x6c662020, 0x20726f6f, 0xa302020}, v2_int64 = {0x6c66202020323931, 0xa30202020726f6f}, uint128 = 0xa30202020726f6f6c66202020323931}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rcx` was `0x84` and is now `0x0`. `rsi` was `0x7fffffffe140` and is now `0x7fffffffe6b0`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe680`. `r8` was `0x800` and is now `0x18`. `r9` was `0x7ffff7c12ac8` and is now `0x0`. `r10` was `0x5555559322a0` and is now `0x1010`. `r11` was `0x555555707e80` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c2b` and is now `0x555555562c30`. The instruction is 5 bytes long (`e8 50 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 100, line 79: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+49>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e204a     93824993861706         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c34     <main.main_Next+53>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rbx` held `0x5555556e2042`. The processor calculates 0x5555556e2042 + 8 = 0x5555556e204a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2042` and is now `0x5555556e204a`. `rip` was `0x555555562c30` and is now `0x555555562c34`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 100, line 80: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+53>:    lea    rax,[rip+0x17f437]        # 0x5555556e2072
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3b     <main.main_Next+60>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2072` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2072`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 05 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 100, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+60>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3e     <main.main_Next+63>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e204a`, with `rax`, which holds `0x5555556e2072`. Secretly it subtracts: 0x5555556e204a − 0x5555556e2072 = -40. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 100, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+63>:    jb     0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 100, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e204a
0x5555556e204a:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main.main_Next+4>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e204a
0x5555556e204a:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x445c0000, 0x0, 0x0, 0x0}, v2_double = {0x445c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x445c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x445c0000, 0x0}, uint128 = 0x445c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e204a`. That is the address: `0x5555556e204a`. That is the place that we call `Places+8`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 880. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c03`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e204a` (`Places+8`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 27 of 100, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e204e
0x5555556e204e:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e204e
0x5555556e204e:    0x00    0x00    0x80    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e204a`. It calculates `rbx+0x4` and gets `0x5555556e204e`. That is the place that we call `Places+12`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e204e` (`Places+12`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 28 of 100, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    call   0x555555563860 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x55555592ea78     93824996272760         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706       * r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e810     93824996272144         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
* rdi 0x5555559302ea     93824996279018         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0d     <main.main_Next+14>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46000000, 0x0, 0x0, 0x0}, v2_double = {0x46000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4600, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46000000, 0x0, 0x0, 0x0}, v2_int64 = {0x46000000, 0x0}, uint128 = 0x46000000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592ea78`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555556e2072` and is now `0x55555592ea78`. `rdi` was `0x7fffffffe680` and is now `0x5555559302ea`. `r10` was `0x1010` and is now `0x555555932600`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 53 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 100, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592ea78     93824996272760         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                    * r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x5555559302ea     93824996279018         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c10     <main.main_Next+17>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x55555592ea78`. Before, `r12` held `0x55555592e810`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x55555592e810` and is now `0x55555592ea78`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 100, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Next+17>:    lea    rdi,[rip+0x17f410]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x55555592ea78     93824996272760         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c17     <main.main_Next+24>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x5555559302ea` and is now `0x5555556e2027`. `rip` was `0x555555562c10` and is now `0x555555562c17`. The instruction is 7 bytes long (`48 8d 3d 10 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 100, line 74: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Next+24>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e204a
0x5555556e204a:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592ea78     93824996272760         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next+28>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e204a
0x5555556e204a:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e204a`. That is the address: `0x5555556e204a`. That is the place that we call `Places+8`. It makes a double (8 bytes) from the float 880. The result is 880. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1b`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e204a` (`Places+8`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 32 of 100, line 75: `cvtss2sd xmm1, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+28>:    cvtss2sd xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e204e
0x5555556e204e:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x55555592ea78     93824996272760         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+33>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e204e
0x5555556e204e:    0x00    0x00    0x80    0x43
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40700000, 0x0, 0x0}, v2_double = {0x4070000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x70, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4070, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40700000, 0x0, 0x0}, v2_int64 = {0x4070000000000000, 0x0}, uint128 = 0x4070000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e204a`. It calculates `rbx+0x4` and gets `0x5555556e204e`. That is the place that we call `Places+12`. It makes a double (8 bytes) from the float 256. The result is 256. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`f3 0f 5a 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e204e` (`Places+12`): `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 33 of 100, line 76: `cvtss2sd xmm2, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [r12]
(gdb) x/4xb 0x55555592ea78
0x55555592ea78:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555592ea78     93824996272760         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c26     <main.main_Next+39>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592ea78
0x55555592ea78:    0x00    0x00    0x00    0x00
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0x0, 0x0, 0xffff0000, 0xffff0000}, v2_double = {0x0, 0xffff0000ffff0000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0x0, 0x0, 0xffff0000, 0xffff0000}, v2_int64 = {0x0, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff00000000000000000000}
```

- **What:** First the processor works out the address. `r12` holds `0x55555592ea78`. That is the address: `0x55555592ea78`. It makes a double (8 bytes) from the float 0. The result is 0. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c26`. The instruction is 6 bytes long (`f3 41 0f 5a 14 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592ea78`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 34 of 100, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+39>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706         r10 0x555555932600     93824996288000         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2b     <main.main_Next+44>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x5592ea78`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x55555592ea78` and is now `0x3`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 100, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+44>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e204a     93824993861706       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+49>   gs_base 0x0                0
* r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rsi` was `0x7fffffffe6b0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe680`. `r8` was `0x18` and is now `0x30`. `r10` was `0x555555932600` and is now `0x0`. `r11` was `0x7ffff7c12ac0` and is now `0x0`. `rip` was `0x555555562c2b` and is now `0x555555562c30`. The instruction is 5 bytes long (`e8 50 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 100, line 79: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+49>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e2052     93824993861714         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c34     <main.main_Next+53>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rbx` held `0x5555556e204a`. The processor calculates 0x5555556e204a + 8 = 0x5555556e2052 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e204a` and is now `0x5555556e2052`. `rip` was `0x555555562c30` and is now `0x555555562c34`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 100, line 80: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+53>:    lea    rax,[rip+0x17f437]        # 0x5555556e2072
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3b     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2072` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2072`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 05 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 100, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+60>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3e     <main.main_Next+63>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e2052`, with `rax`, which holds `0x5555556e2072`. Secretly it subtracts: 0x5555556e2052 − 0x5555556e2072 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 100, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+63>:    jb     0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 100, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2052
0x5555556e2052:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main.main_Next+4>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2052
0x5555556e2052:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x445c0000, 0x0, 0x0, 0x0}, v2_double = {0x445c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x445c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x445c0000, 0x0}, uint128 = 0x445c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2052`. That is the address: `0x5555556e2052`. That is the place that we call `Places+16`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 880. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c03`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2052` (`Places+16`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 41 of 100, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e2056
0x5555556e2056:    0x00    0x00    0x0c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2056
0x5555556e2056:    0x00    0x00    0x0c    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x440c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x440c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x440c0000, 0x0, 0x0, 0x0}, v2_double = {0x440c0000, 0x0}, v16_int8 = {0x0, 0x0, 0xc, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x440c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x440c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x440c0000, 0x0}, uint128 = 0x440c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2052`. It calculates `rbx+0x4` and gets `0x5555556e2056`. That is the place that we call `Places+20`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 560. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2056` (`Places+20`): `00 00 0c 44`. The lowest byte stands first. Reading does not change them. As a float that is 560.

#### Step 42 of 100, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    call   0x555555563860 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x55555592e9d0     93824996272592         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714       * r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592ea78     93824996272760         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x5555559306f2     93824996280050         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0d     <main.main_Next+14>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4580, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4580, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x45800000, 0x0, 0x0, 0x0}, v2_double = {0x45800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x45, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4580, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x45800000, 0x0, 0x0, 0x0}, v2_int64 = {0x45800000, 0x0}, uint128 = 0x45800000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x0, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v8_half = {0x0, 0x0, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_float = {0x0, 0x80000043, 0x27, 0x1501c0}, v2_double = {0x8000004300000000, 0x1501c000000027}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x80, 0x27, 0x0, 0x0, 0x0, 0xc0, 0x1, 0x15, 0x0}, v8_int16 = {0x0, 0x0, 0x43, 0x8000, 0x27, 0x0, 0x1c0, 0x15}, v4_int32 = {0x0, 0x80000043, 0x27, 0x1501c0}, v2_int64 = {0x8000004300000000, 0x1501c000000027}, uint128 = 0x1501c0000000278000004300000000}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592e9d0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555556e2072` and is now `0x55555592e9d0`. `rdi` was `0x7fffffffe680` and is now `0x5555559306f2`. `r10` was `0x0` and is now `0x555555932570`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 53 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 100, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592e9d0     93824996272592         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555559306f2     93824996280050         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c10     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x55555592e9d0`. Before, `r12` held `0x55555592ea78`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x55555592ea78` and is now `0x55555592e9d0`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 100, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Next+17>:    lea    rdi,[rip+0x17f410]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x55555592e9d0     93824996272592         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c17     <main.main_Next+24>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x5555559306f2` and is now `0x5555556e2027`. `rip` was `0x555555562c10` and is now `0x555555562c17`. The instruction is 7 bytes long (`48 8d 3d 10 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 100, line 74: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Next+24>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e2052
0x5555556e2052:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592e9d0     93824996272592         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next+28>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2052
0x5555556e2052:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2052`. That is the address: `0x5555556e2052`. That is the place that we call `Places+16`. It makes a double (8 bytes) from the float 880. The result is 880. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1b`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2052` (`Places+16`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 46 of 100, line 75: `cvtss2sd xmm1, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+28>:    cvtss2sd xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e2056
0x5555556e2056:    0x00    0x00    0x0c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592e9d0     93824996272592         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2056
0x5555556e2056:    0x00    0x00    0x0c    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40818000, 0x0, 0x0}, v2_double = {0x4081800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x81, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x4081, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40818000, 0x0, 0x0}, v2_int64 = {0x4081800000000000, 0x0}, uint128 = 0x4081800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e2052`. It calculates `rbx+0x4` and gets `0x5555556e2056`. That is the place that we call `Places+20`. It makes a double (8 bytes) from the float 560. The result is 560. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`f3 0f 5a 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2056` (`Places+20`): `00 00 0c 44`. The lowest byte stands first. Reading does not change them. As a float that is 560.

#### Step 47 of 100, line 76: `cvtss2sd xmm2, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [r12]
(gdb) x/4xb 0x55555592e9d0
0x55555592e9d0:    0x00    0x00    0x00    0x42
(gdb) stepi
(gdb) info registers
  rax 0x55555592e9d0     93824996272592         r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c26     <main.main_Next+39>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592e9d0
0x55555592e9d0:    0x00    0x00    0x00    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4040, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0x0, 0x0, 0x0, 0x4040, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0x0, 0x40400000, 0xffff0000, 0xffff0000}, v2_double = {0x4040000000000000, 0xffff0000ffff0000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x40, 0x40, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0x4040, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0x0, 0x40400000, 0xffff0000, 0xffff0000}, v2_int64 = {0x4040000000000000, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff00004040000000000000}
```

- **What:** First the processor works out the address. `r12` holds `0x55555592e9d0`. That is the address: `0x55555592e9d0`. It makes a double (8 bytes) from the float 32. The result is 32. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c26`. The instruction is 6 bytes long (`f3 41 0f 5a 14 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592e9d0`: `00 00 00 42`. The lowest byte stands first. Reading does not change them. As a float that is 32.

#### Step 48 of 100, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+39>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714         r10 0x555555932570     93824996287856         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2b     <main.main_Next+44>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x5592e9d0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x55555592e9d0` and is now `0x3`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 100, line 78: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Next+44>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e2052     93824993861714       * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+49>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_double = {0xffff0000ffffff00, 0xffff0000ffff0000}, v16_int8 = {0x0, 0xff, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0xff00, 0xffff, 0x0, 0xffff, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0xffffff00, 0xffff0000, 0xffff0000, 0xffff0000}, v2_int64 = {0xffff0000ffffff00, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff0000ffff0000ffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x18`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe680`. `r9` was `0x0` and is now `0x1`. `r10` was `0x555555932570` and is now `0x0`. `rip` was `0x555555562c2b` and is now `0x555555562c30`. The instruction is 5 bytes long (`e8 50 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 100, line 79: `add rbx, 8`

*go to the next place*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+49>:    add    rbx,0x8
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x1                1                      cs     0x33               51
* rbx 0x5555556e205a     93824993861722         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c34     <main.main_Next+53>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `rbx` held `0x5555556e2052`. The processor calculates 0x5555556e2052 + 8 = 0x5555556e205a and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e2052` and is now `0x5555556e205a`. `rip` was `0x555555562c30` and is now `0x555555562c34`. The instruction is 4 bytes long (`48 83 c3 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 100, line 80: `lea rax, [Places_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Next+53>:    lea    rax,[rip+0x17f437]        # 0x5555556e2072
(gdb) stepi
(gdb) info registers
* rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3b     <main.main_Next+60>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2072` goes into `rax`. This is the address of `Places+48`.
- **Registers:**  `rax` was `0x18` and is now `0x5555556e2072`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 05 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 100, line 81: `cmp rbx, rax`

*compare both*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+60>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3e     <main.main_Next+63>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `cmp` compares `rbx`, which holds `0x5555556e205a`, with `rax`, which holds `0x5555556e2072`. Secretly it subtracts: 0x5555556e205a − 0x5555556e2072 = -24. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 100, line 82: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Next+63>:    jb     0x555555562bff <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bff     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c3e` and is now `0x555555562bff`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 100, line 69: `movss xmm0, [rbx]`

*load X*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Next>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e205a
0x5555556e205a:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main.main_Next+4>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e205a
0x5555556e205a:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x445c0000, 0x0, 0x0, 0x0}, v2_double = {0x445c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x5c, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x445c, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x445c0000, 0x0, 0x0, 0x0}, v2_int64 = {0x445c0000, 0x0}, uint128 = 0x445c0000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e205a`. That is the address: `0x5555556e205a`. That is the place that we call `Places+24`. It copies one float, 4 bytes, from the memory at `[rbx]` into `xmm0`. The number is 880. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bff` and is now `0x555555562c03`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e205a` (`Places+24`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 55 of 100, line 70: `movss xmm1, [rbx+4]`

*load Y*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Next+4>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e205e
0x5555556e205e:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x5555556e2072     93824993861746         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main.main_Next+9>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e205e
0x5555556e205e:    0x00    0x00    0x48    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44480000, 0x0, 0x0, 0x0}, v2_double = {0x44480000, 0x0}, v16_int8 = {0x0, 0x0, 0x48, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4448, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44480000, 0x0, 0x0, 0x0}, v2_int64 = {0x44480000, 0x0}, uint128 = 0x44480000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e205a`. It calculates `rbx+0x4` and gets `0x5555556e205e`. That is the place that we call `Places+28`. It copies one float, 4 bytes, from the memory at `[rbx+4]` into `xmm1`. The number is 800. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e205e` (`Places+28`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 56 of 100, line 71: `call Find_Room`

*which room is there?*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main.main_Next+9>:    call   0x555555563860 <Find_Room>
(gdb) nexti
(gdb) info registers
* rax 0x55555592eab0     93824996272816         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722       * r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592e9d0     93824996272592         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x55555593063e     93824996279870         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0d     <main.main_Next+14>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6400000, 0x0, 0x0, 0x0}, v2_double = {0xc6400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0xc6, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6400000, 0x0, 0x0, 0x0}, v2_int64 = {0xc6400000, 0x0}, uint128 = 0xc6400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Find_Room`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592eab0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555556e2072` and is now `0x55555592eab0`. `rdi` was `0x7fffffffe680` and is now `0x55555593063e`. `r10` was `0x0` and is now `0x555555932630`. `rip` was `0x555555562c08` and is now `0x555555562c0d`. The instruction is 5 bytes long (`e8 53 0c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=0`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 100, line 72: `mov r12, rax`

*keep the room*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+14>:    mov    r12,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592eab0     93824996272816         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x55555593063e     93824996279870         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c10     <main.main_Next+17>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `r12`. The number is `0x55555592eab0`. Before, `r12` held `0x55555592e9d0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x55555592e9d0` and is now `0x55555592eab0`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`49 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 100, line 73: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Next+17>:    lea    rdi,[rip+0x17f410]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x55555592eab0     93824996272816         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c17     <main.main_Next+24>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x55555593063e` and is now `0x5555556e2027`. `rip` was `0x555555562c10` and is now `0x555555562c17`. The instruction is 7 bytes long (`48 8d 3d 10 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 100, line 74: `cvtss2sd xmm0, [rbx]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Next+24>:    cvtss2sd xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555556e205a
0x5555556e205a:    0x00    0x00    0x5c    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592eab0     93824996272816         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next+28>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e205a
0x5555556e205a:    0x00    0x00    0x5c    0x44
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x408b8000, 0x0, 0x0}, v2_double = {0x408b800000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x8b, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8000, 0x408b, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x408b8000, 0x0, 0x0}, v2_int64 = {0x408b800000000000, 0x0}, uint128 = 0x408b800000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e205a`. That is the address: `0x5555556e205a`. That is the place that we call `Places+24`. It makes a double (8 bytes) from the float 880. The result is 880. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1b`. The instruction is 4 bytes long (`f3 0f 5a 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e205a` (`Places+24`): `00 00 5c 44`. The lowest byte stands first. Reading does not change them. As a float that is 880.

#### Step 60 of 100, line 75: `cvtss2sd xmm1, [rbx+4]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+28>:    cvtss2sd xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555556e205e
0x5555556e205e:    0x00    0x00    0x48    0x44
(gdb) stepi
(gdb) info registers
  rax 0x55555592eab0     93824996272816         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+33>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e205e
0x5555556e205e:    0x00    0x00    0x48    0x44
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x40890000, 0x0, 0x0}, v2_double = {0x4089000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x89, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4089, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x40890000, 0x0, 0x0}, v2_int64 = {0x4089000000000000, 0x0}, uint128 = 0x4089000000000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e205a`. It calculates `rbx+0x4` and gets `0x5555556e205e`. That is the place that we call `Places+28`. It makes a double (8 bytes) from the float 800. The result is 800. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`f3 0f 5a 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e205e` (`Places+28`): `00 00 48 44`. The lowest byte stands first. Reading does not change them. As a float that is 800.

#### Step 61 of 100, line 76: `cvtss2sd xmm2, [r12+Sector.floor]`

*printf wants 64 bits*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+33>:    cvtss2sd xmm2,DWORD PTR [r12]
(gdb) x/4xb 0x55555592eab0
0x55555592eab0:    0x00    0x00    0x80    0x42
(gdb) stepi
(gdb) info registers
  rax 0x55555592eab0     93824996272816         r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c26     <main.main_Next+39>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592eab0
0x55555592eab0:    0x00    0x00    0x80    0x42
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4050, 0x0, 0xffff, 0x0, 0xffff}, v8_half = {0x0, 0x0, 0x0, 0x4050, 0x0, 0xffff, 0x0, 0xffff}, v4_float = {0x0, 0x40500000, 0xffff0000, 0xffff0000}, v2_double = {0x4050000000000000, 0xffff0000ffff0000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x50, 0x40, 0x0, 0x0, 0xff, 0xff, 0x0, 0x0, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x0, 0x4050, 0x0, 0xffff, 0x0, 0xffff}, v4_int32 = {0x0, 0x40500000, 0xffff0000, 0xffff0000}, v2_int64 = {0x4050000000000000, 0xffff0000ffff0000}, uint128 = 0xffff0000ffff00004050000000000000}
```

- **What:** First the processor works out the address. `r12` holds `0x55555592eab0`. That is the address: `0x55555592eab0`. It makes a double (8 bytes) from the float 64. The result is 64. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c26`. The instruction is 6 bytes long (`f3 41 0f 5a 14 24`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592eab0`: `00 00 80 42`. The lowest byte stands first. Reading does not change them. As a float that is 64.

#### Step 62 of 100, line 77: `mov eax, 3`

*numbers with a point*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Next+39>:    mov    eax,0x3
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555556e205a     93824993861722         r10 0x555555932630     93824996288048         ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555592eab0     93824996272816         es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2b     <main.main_Next+44>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It puts the number `3` into `eax`. That fills 4 bytes. Before, `eax` held `0x5592eab0`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x55555592eab0` and is now `0x3`. `rip` was `0x555555562c26` and is now `0x555555562c2b`. The instruction is 5 bytes long (`b8 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 62 of the 100 steps of `where`.** You find all of them in the extra book [58-floors.pdf](../textbook/steps/58-floors.pdf).

The other steps follow in [Week 84a](../WEEK084/WEEK084a.md).

---

## More Programs

The extra book [58-floors.pdf](../textbook/steps/58-floors.pdf) shows the steps of the other programs of this chapter, too: `broken` (92), `dance` (111), `fixed` (92), `flood` (105).

[Back to Week 83](WEEK083.md)
