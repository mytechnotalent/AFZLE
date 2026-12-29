# Week 80a: Every Line and Every Step in GDB

This is the second notebook of [Week 80](WEEK080.md), *Colors, Patches and Textures: Pictures from 1993*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `colors.asm`: the source code

```nasm
;
; FILE: colors.asm
;
; DESCRIPTION:
; Shows the 256 colors of the game.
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
extern Find_Lump                                                ; finds a lump by its name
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
  db        "256 colors", 0                                     ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; here are the colors
  align     8                                                   ; begin at a multiple of 8
Name_Colors:
  dq        "PLAYPAL"                                           ; name of the lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws all colors as a board with 16 rows.
;
; @details Three bytes for each color: red, green and blue.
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
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; load it
  mov       rdi, [Name_Colors]                                  ; load the name of the lump
  call      Find_Lump                                           ; find it
  test      rax, rax                                            ; is it there?
  jz        .main_Close                                         ; branch if not
  mov       rbx, [rax+Lump.address]                             ; keep the address of the bytes
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       r12d, r12d                                          ; begin with color 0
.main_Color:
  lea       eax, [r12+r12*2]                                    ; three bytes for each color
  movzx     r10d, byte [rbx+rax+2]                              ; load blue
  shl       r10d, 8                                             ; make room
  mov       r10b, [rbx+rax+1]                                   ; load green
  shl       r10d, 8                                             ; make room
  mov       r10b, [rbx+rax]                                     ; load red
  or        r10d, 0xFF000000                                    ; it is not clear
  mov       r8d, r10d                                           ; the color is place 5
  mov       eax, r12d                                           ; copy the number
  and       eax, 15                                             ; its column
  imul      edi, eax, 24                                        ; X of the box
  add       edi, 128                                            ; the board is in the middle
  mov       eax, r12d                                           ; copy the number
  shr       eax, 4                                              ; its row
  imul      esi, eax, 24                                        ; Y of the box
  add       esi, 8                                              ; a little below the edge
  mov       edx, 22                                             ; load the width
  mov       ecx, 22                                             ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the box
  inc       r12d                                                ; go to the next color
  cmp       r12d, 256                                           ; compare with their number
  jb        .main_Color                                         ; repeat for all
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
| 19       | `extern Find_Lump`                                        | `Find_Lump` is not in this file. The linker finds it in another file. |
| 20       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 21       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 22       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 24       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 30       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 31       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 32       | `db "256 colors", 0`                                      | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 34       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 36       | `Name_Colors:`                                            | A name for the memory that follows. In the code, `Name_Colors` is the address of its first byte, and `[Name_Colors]` is what lies there. |
| 37       | `dq "PLAYPAL"`                                            | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 43       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 53       | `main:`                                                   | The function `main` begins here. What it does: Draws all colors as a board with 16 rows. |
| 54       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 55       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 56       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 57       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 58       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 60       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 62       | `mov rdi, [Name_Colors]`                                  | It goes to the memory at the place that is called `Name_Colors`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 63       | `call Find_Lump`                                          | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 64       | `test rax, rax`                                           | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 65       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 66       | `mov rbx, [rax+Lump.address]`                             | It goes to the memory at the address in `rax` plus the distance of the field `Lump.address`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 67       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 69       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 70       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 71       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 72       | `.main_Color:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Color`. |
| 73       | `lea eax, [r12+r12*2]`                                    | It works out the address in `r12` plus `r12` times 2 and puts this address into `eax`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `movzx r10d, byte [rbx+rax+2]`                            | It copies the number in memory at the address in `rbx` plus `rax` plus 2 (1 byte) into the larger register `r10d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 75       | `shl r10d, 8`                                             | It moves all bits of `r10d` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `r10d` sets the upper half of `r10` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 76       | `mov r10b, [rbx+rax+1]`                                   | It goes to the memory at the address in `rbx` plus `rax` plus 1, reads 1 byte and copies them into `r10b`. The memory keeps its number. The old number in `r10b` is gone. No flag changes. |
| 77       | `shl r10d, 8`                                             | It moves all bits of `r10d` 8 places to the left. Zeros come in at the right. That is the same as multiplying by 256. Writing to `r10d` sets the upper half of `r10` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 78       | `mov r10b, [rbx+rax]`                                     | It goes to the memory at the address in `rbx` plus `rax`, reads 1 byte and copies them into `r10b`. The memory keeps its number. The old number in `r10b` is gone. No flag changes. |
| 79       | `or r10d, 0xFF000000`                                     | It sets every bit of `r10d` to 1 where the number `0xFF000000` (4278190080) has a 1, and leaves the others alone. Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 80       | `mov r8d, r10d`                                           | It copies the number in `r10d` into `r8d`. `r10d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 81       | `mov eax, r12d`                                           | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 82       | `and eax, 15`                                             | It keeps the bits of `eax` where the number 15 also has a 1, and sets all others to 0. Writing to `eax` sets the upper half of `rax` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 83       | `imul edi, eax, 24`                                       | It multiplies the number in `eax` by 24 and puts the product into `edi`. Writing to `edi` sets the upper half of `rdi` to 0. CF and OF become 1 if the product does not fit. |
| 84       | `add edi, 128`                                            | It adds the number 128 to `edi` (4 bytes). The sum stays in `edi`. Writing to `edi` sets the upper half of `rdi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 85       | `mov eax, r12d`                                           | It copies the number in `r12d` into `eax`. `r12d` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 86       | `shr eax, 4`                                              | It moves all bits of `eax` 4 places to the right. Zeros come in at the left. That is the same as dividing by 16, and the rest is lost. Writing to `eax` sets the upper half of `rax` to 0. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 87       | `imul esi, eax, 24`                                       | It multiplies the number in `eax` by 24 and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `add esi, 8`                                              | It adds the number 8 to `esi` (4 bytes). The sum stays in `esi`. Writing to `esi` sets the upper half of `rsi` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 89       | `mov edx, 22`                                             | It puts the number 22 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 90       | `mov ecx, 22`                                             | It puts the number 22 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 91       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 92       | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 93       | `cmp r12d, 256`                                           | It compares the number in `r12d` (4 bytes) with the number 256. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 94       | `jb .main_Color`                                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Color`. If no, it simply goes on with the next line. |
| 95       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 96       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 97       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 98       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 99       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 100      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 101      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 102      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 103      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 110      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `colors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK080
$ ../engine/build.sh colors
Built: colors
$ gdb -q ./colors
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
$ ./step.sh 80 colors
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 71, line 55: `push rbx`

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
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe818` becomes `0x7fffffffe810`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe818` and is now `0x7fffffffe810`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe810`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 71, line 56: `push r12`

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
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe810` becomes `0x7fffffffe808`. Then the number `0x7fffffffe948` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe810` and is now `0x7fffffffe808`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe808`, holds `48 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe948`.

#### Step 3 of 71, line 57: `sub rsp, 8`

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
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `rsp` held `0x7fffffffe808`. The processor calculates 0x7fffffffe808 − 8 = 0x7fffffffe800 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe808` and is now `0x7fffffffe800`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 71, line 58: `lea rdi, [Title]`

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
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 71, line 59: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555564e70 <Open_Screen>
(gdb) nexti
[New LWP 100085]
[New LWP 100086]
[New LWP 100087]
[New LWP 100088]
[New LWP 100089]
[New LWP 100090]
[New LWP 100091]
[New LWP 100092]
[New LWP 100093]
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
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe958` and is now `0x71c18690`. `rsi` was `0x7fffffffe948` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 8d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 71, line 60: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    lea    rdi,[rip+0x17f431]        # 0x5555556e201b
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e201b     93824993861659         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bea     <main+26>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201b` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e201b`. `rip` was `0x555555562be3` and is now `0x555555562bea`. The instruction is 7 bytes long (`48 8d 3d 31 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 71, line 61: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bea <main+26>:    call   0x5555555660f9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x85f54593460b7605 -8794046198533360123   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e201b` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x85f54593460b7605`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 0a 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 71, line 62: `mov rdi, [Name_Colors]`

*load the name of the lump*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    mov    rdi,QWORD PTR [rip+0x17f442]        # 0x5555556e2038
(gdb) x/8xb 0x5555556e2038
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x85f54593460b7605 -8794046198533360123   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bf6     <main+38>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/8xb 0x5555556e2038
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2038`. That is the place that we call `Name_Colors`. It copies 8 bytes from the memory at `[Name_Colors]` into `rdi`. The number is `0x4c415059414c50`. Before, `rdi` held `0x7fffd2b03431`. That old number is gone now. The memory at `[Name_Colors]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x4c415059414c50`. `rip` was `0x555555562bef` and is now `0x555555562bf6`. The instruction is 7 bytes long (`48 8b 3d 42 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2038` (`Name_Colors`): `50 4c 41 59 50 41 4c 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x4c415059414c50`.

#### Step 9 of 71, line 63: `call Find_Lump`

*find it*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main+38>:    call   0x5555555661e1 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x55555589f440     93824995685440         r9  0x85f54593460b7605 -8794046198533360123   cs     0x33               51
  rbx 0x0                0                    * r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x555557976        22906501494          * r11 0x55555589d340     93824995676992         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bfb     <main+43>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555589f440`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x55555589f440`. `r10` was `0x0` and is now `0xe1a`. `r11` was `0x0` and is now `0x55555589d340`. `rip` was `0x555555562bf6` and is now `0x555555562bfb`. The instruction is 5 bytes long (`e8 e6 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 71, line 64: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main+43>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555589f440     93824995685440         r9  0x85f54593460b7605 -8794046198533360123   cs     0x33               51
  rbx 0x0                0                      r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x55555589d340     93824995676992         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562bfe     <main+46>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `test` looks at `rax`, which holds `0x55555589f440`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bfb` and is now `0x555555562bfe`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 71, line 65: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bfe <main+46>:    je     0x555555562c72 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x55555589f440     93824995685440         r9  0x85f54593460b7605 -8794046198533360123   cs     0x33               51
  rbx 0x0                0                      r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x55555589d340     93824995676992         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c00     <main+48>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bfe` and is now `0x555555562c00`. The instruction is 2 bytes long (`74 72`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 71, line 66: `mov rbx, [rax+Lump.address]`

*keep the address of the bytes*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main+48>:    mov    rbx,QWORD PTR [rax+0x8]
(gdb) x/8xb 0x55555589f448
0x55555589f448:    0x3c    0x2e    0x83    0xd1    0xff    0x7f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555589f440     93824995685440         r9  0x85f54593460b7605 -8794046198533360123   cs     0x33               51
* rbx 0x7fffd1832e3c     140736708423228        r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x55555589d340     93824995676992         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c04     <main.main_Next>    gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/8xb 0x55555589f448
0x55555589f448:    0x3c    0x2e    0x83    0xd1    0xff    0x7f    0x00    0x00
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x55555589f440`. It calculates `rax+0x8` and gets `0x55555589f448`. It copies 8 bytes from the memory at `[rax+Lump.address]` into `rbx`. The number is `0x7fffd1832e3c`. Before, `rbx` held `0`. That old number is gone now. The memory at `[rax+Lump.address]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x7fffd1832e3c`. `rip` was `0x555555562c00` and is now `0x555555562c04`. The instruction is 4 bytes long (`48 8b 58 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555589f448`: `3c 2e 83 d1 ff 7f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x7fffd1832e3c`.

#### Step 13 of 71, line 68: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main.main_Next>:    call   0x555555564e95 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0x7fffffffe620     140737488348704        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c09     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x55555589f440` and is now `0x1`. `rcx` was `0x555557976` and is now `0x2`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x1`. `rdi` was `0x4c415059414c50` and is now `0x7fffebd4d3ac`. `r8` was `0x1e0` and is now `0x1`. `r9` was `0x85f54593460b7605` and is now `0x1`. `r10` was `0xe1a` and is now `0x7fffffffe620`. `r11` was `0x55555589d340` and is now `0x1`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 8c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 71, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 71, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next+7>:    je     0x555555562c72 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0d     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c0b` and is now `0x555555562c0d`. The instruction is 2 bytes long (`74 65`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 71, line 71: `xor r12d, r12d`

*begin with color 0*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+9>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c10     <main.main_Color>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0xffffe948` (with a sign that is -5816).
- **Registers:**  `r12` was `0x7fffffffe948` and is now `0x0`. `rip` was `0x555555562c0d` and is now `0x555555562c10`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 71, line 73: `lea eax, [r12+r12*2]`

*three bytes for each color*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Color>:    lea    eax,[r12+r12*2]
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x7fffffffe620     140737488348704        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c14     <main.main_Color+4>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `0` and `r12` holds `0`. The result `0` goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`43 8d 04 64`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 71, line 74: `movzx r10d, byte [rbx+rax+2]`

*load blue*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Color+4>:    movzx  r10d,BYTE PTR [rbx+rax*1+0x2]
(gdb) x/1xb 0x7fffd1832e3e
0x7fffd1832e3e:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1a     <main.main_Color+10>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/1xb 0x7fffd1832e3e
0x7fffd1832e3e:    0x00
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffd1832e3c` and `rax` holds `0`. It calculates `rbx+rax+0x2` and gets `0x7fffd1832e3e`. It takes the small number `0` from the memory at `[rbx+rax+2]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `r10` was `0x7fffffffe620` and is now `0x0`. `rip` was `0x555555562c14` and is now `0x555555562c1a`. The instruction is 6 bytes long (`44 0f b6 54 03 02`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd1832e3e`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 19 of 71, line 75: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Color+10>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1e     <main.main_Color+14>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 71, line 76: `mov r10b, [rbx+rax+1]`

*load green*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Color+14>:    mov    r10b,BYTE PTR [rbx+rax*1+0x1]
(gdb) x/1xb 0x7fffd1832e3d
0x7fffd1832e3d:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c23     <main.main_Color+19>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/1xb 0x7fffd1832e3d
0x7fffd1832e3d:    0x00
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffd1832e3c` and `rax` holds `0`. It calculates `rbx+rax+0x1` and gets `0x7fffd1832e3d`. It copies 1 byte from the memory at `[rbx+rax+1]` into `r10b`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+rax+1]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c23`. The instruction is 5 bytes long (`44 8a 54 03 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd1832e3d`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 71, line 77: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x555555562c23 <main.main_Color+19>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c27     <main.main_Color+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x555555562c23` and is now `0x555555562c27`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 71, line 78: `mov r10b, [rbx+rax]`

*load red*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Color+23>:    mov    r10b,BYTE PTR [rbx+rax*1]
(gdb) x/1xb 0x7fffd1832e3c
0x7fffd1832e3c:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c2b     <main.main_Color+27>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/1xb 0x7fffd1832e3c
0x7fffd1832e3c:    0x00
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffd1832e3c` and `rax` holds `0`. It calculates `rbx+rax` and gets `0x7fffd1832e3c`. It copies 1 byte from the memory at `[rbx+rax]` into `r10b`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+rax]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c2b`. The instruction is 4 bytes long (`44 8a 14 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd1832e3c`: `00`. The lowest byte stands first. Reading does not change them.

#### Step 23 of 71, line 79: `or r10d, 0xFF000000`

*it is not clear*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Color+27>:    or     r10d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c32     <main.main_Color+34>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 0000 0000 0000 0000 0000 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 0000 0000 0000 0000 0000 result = -16777216`
- **Registers:**  `r10` was `0x0` and is now `0xff000000`. `rip` was `0x555555562c2b` and is now `0x555555562c32`. The instruction is 7 bytes long (`41 81 ca 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 71, line 80: `mov r8d, r10d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Color+34>:    mov    r8d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c35     <main.main_Color+37>   gs_base 0x0                0
* r8  0xff000000         4278190080             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r10d` into `r8d`. The number is `0xff000000` (with a sign that is -16777216). Before, `r8d` held `1`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff000000`. `rip` was `0x555555562c32` and is now `0x555555562c35`. The instruction is 3 bytes long (`45 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 71, line 81: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Color+37>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c38     <main.main_Color+40>   gs_base 0x0                0
  r8  0xff000000         4278190080             eflags 0x10286            [ PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c38`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 71, line 82: `and eax, 15`

*its column*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Color+40>:    and    eax,0xf
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c3b     <main.main_Color+43>   gs_base 0x0                0
  r8  0xff000000         4278190080           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0000 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 0000 result = 0`
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3b`. The instruction is 3 bytes long (`83 e0 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 71, line 83: `imul edi, eax, 24`

*X of the box*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Color+43>:    imul   edi,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c3e     <main.main_Color+46>   gs_base 0x0                0
  r8  0xff000000         4278190080             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 0 × 24 = 0. The result goes into `edi`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x0`. `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`6b f8 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 71, line 84: `add edi, 128`

*the board is in the middle*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Color+46>:    add    edi,0x80
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c44     <main.main_Color+52>   gs_base 0x0                0
  r8  0xff000000         4278190080           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `edi` held `0`. The processor calculates 0 + 128 = 128 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x0` and is now `0x80`. `rip` was `0x555555562c3e` and is now `0x555555562c44`. The instruction is 6 bytes long (`81 c7 80 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 71, line 85: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Color+52>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c47     <main.main_Color+55>   gs_base 0x0                0
  r8  0xff000000         4278190080             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c44` and is now `0x555555562c47`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 71, line 86: `shr eax, 4`

*its row*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Color+55>:    shr    eax,0x4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c4a     <main.main_Color+58>   gs_base 0x0                0
  r8  0xff000000         4278190080           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `eax` 4 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0000 before = 00000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rip` was `0x555555562c47` and is now `0x555555562c4a`. The instruction is 3 bytes long (`c1 e8 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 71, line 87: `imul esi, eax, 24`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Color+58>:    imul   esi,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c4d     <main.main_Color+61>   gs_base 0x0                0
  r8  0xff000000         4278190080             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 0 × 24 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x555555562c4a` and is now `0x555555562c4d`. The instruction is 3 bytes long (`6b f0 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 71, line 88: `add esi, 8`

*a little below the edge*

```text
(gdb) x/i $rip
=> 0x555555562c4d <main.main_Color+61>:    add    esi,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x8                8                      r13 0x1                1                      fs     0x0                0
  rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c50     <main.main_Color+64>   gs_base 0x0                0
  r8  0xff000000         4278190080           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 8 = 8 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x8`. `rip` was `0x555555562c4d` and is now `0x555555562c50`. The instruction is 3 bytes long (`83 c6 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 71, line 89: `mov edx, 22`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Color+64>:    mov    edx,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x16               22                     r12 0x0                0                      es     0x0                0
  rsi 0x8                8                      r13 0x1                1                      fs     0x0                0
  rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c55     <main.main_Color+69>   gs_base 0x0                0
  r8  0xff000000         4278190080             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x16`. `rip` was `0x555555562c50` and is now `0x555555562c55`. The instruction is 5 bytes long (`ba 16 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 71, line 90: `mov ecx, 22`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c55 <main.main_Color+69>:    mov    ecx,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
* rcx 0x16               22                     r11 0x1                1                      ds     0x0                0
  rdx 0x16               22                     r12 0x0                0                      es     0x0                0
  rsi 0x8                8                      r13 0x1                1                      fs     0x0                0
  rdi 0x80               128                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5a     <main.main_Color+74>   gs_base 0x0                0
  r8  0xff000000         4278190080             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x16`. `rip` was `0x555555562c55` and is now `0x555555562c5a`. The instruction is 5 bytes long (`b9 16 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 71, line 91: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main.main_Color+74>:    call   0x55555561b230 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043440     93825037251648         r12 0x0                0                      es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5f     <main.main_Color+79>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x16` and is now `0x0`. `rdx` was `0x16` and is now `0x555558043440`. `rsi` was `0x8` and is now `0x555558043440`. `rdi` was `0x80` and is now `0x555555905e88`. `r8` was `0xff000000` and is now `0x5555580a4d00`. `rip` was `0x555555562c5a` and is now `0x555555562c5f`. The instruction is 5 bytes long (`e8 d1 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 71, line 92: `inc r12d`

*go to the next color*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Color+79>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648       * r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c62     <main.main_Color+82>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `r12d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r12` was `0x0` and is now `0x1`. `rip` was `0x555555562c5f` and is now `0x555555562c62`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 71, line 93: `cmp r12d, 256`

*compare with their number*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Color+82>:    cmp    r12d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c69     <main.main_Color+89>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `cmp` compares `r12d`, which holds `1`, with the number 256 (in hex `0x100`). Secretly it subtracts: 1 − 256 = -255. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c62` and is now `0x555555562c69`. The instruction is 7 bytes long (`41 81 fc 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 71, line 94: `jb .main_Color`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Color+89>:    jb     0x555555562c10 <main.main_Color>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c10     <main.main_Color>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Color`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c69` and is now `0x555555562c10`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 71, line 73: `lea eax, [r12+r12*2]`

*three bytes for each color*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main.main_Color>:    lea    eax,[r12+r12*2]
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff000000         4278190080             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c14     <main.main_Color+4>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `1` and `r12` holds `1`. The result `3` goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rip` was `0x555555562c10` and is now `0x555555562c14`. The instruction is 4 bytes long (`43 8d 04 64`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 71, line 74: `movzx r10d, byte [rbx+rax+2]`

*load blue*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Color+4>:    movzx  r10d,BYTE PTR [rbx+rax*1+0x2]
(gdb) x/1xb 0x7fffd1832e41
0x7fffd1832e41:    0x0b
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xb                11                     ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1a     <main.main_Color+10>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/1xb 0x7fffd1832e41
0x7fffd1832e41:    0x0b
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffd1832e3c` and `rax` holds `3`. It calculates `rbx+rax+0x2` and gets `0x7fffd1832e41`. It takes the small number 11 (in hex `0xb`) from the memory at `[rbx+rax+2]` (1 byte) and puts it into the larger `r10d` (4 bytes). The new upper bits are filled with 0. The result is 11 (in hex `0xb`).
- **Registers:**  `r10` was `0xff000000` and is now `0xb`. `rip` was `0x555555562c14` and is now `0x555555562c1a`. The instruction is 6 bytes long (`44 0f b6 54 03 02`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd1832e41`: `0b`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 71, line 75: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Color+10>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xb00              2816                   ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c1e     <main.main_Color+14>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 1011 before = 110000 0000 0000 0000 0000 1011 0000 0000 after = 2816`
- **Registers:**  `r10` was `0xb` and is now `0xb00`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because the last bit that fell out was 0. It was 1 before. Now: **`CF=0`** **`PF=1`** `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 71, line 76: `mov r10b, [rbx+rax+1]`

*load green*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Color+14>:    mov    r10b,BYTE PTR [rbx+rax*1+0x1]
(gdb) x/1xb 0x7fffd1832e40
0x7fffd1832e40:    0x17
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xb17              2839                   ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c23     <main.main_Color+19>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/1xb 0x7fffd1832e40
0x7fffd1832e40:    0x17
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffd1832e3c` and `rax` holds `3`. It calculates `rbx+rax+0x1` and gets `0x7fffd1832e40`. It copies 1 byte from the memory at `[rbx+rax+1]` into `r10b`. The number is 23 (in hex `0x17`). Before, `r10b` held `0`. That old number is gone now. The memory at `[rbx+rax+1]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `r10` was `0xb00` and is now `0xb17`. `rip` was `0x555555562c1e` and is now `0x555555562c23`. The instruction is 5 bytes long (`44 8a 54 03 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd1832e40`: `17`. The lowest byte stands first. Reading does not change them.

#### Step 43 of 71, line 77: `shl r10d, 8`

*make room*

```text
(gdb) x/i $rip
=> 0x555555562c23 <main.main_Color+19>:    shl    r10d,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xb1700            726784                 ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c27     <main.main_Color+23>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `r10d` 8 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 1011 0001 0111 before = 28390000 0000 0000 1011 0001 0111 0000 0000 after = 726784`
- **Registers:**  `r10` was `0xb17` and is now `0xb1700`. `rip` was `0x555555562c23` and is now `0x555555562c27`. The instruction is 4 bytes long (`41 c1 e2 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 71, line 78: `mov r10b, [rbx+rax]`

*load red*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Color+23>:    mov    r10b,BYTE PTR [rbx+rax*1]
(gdb) x/1xb 0x7fffd1832e3f
0x7fffd1832e3f:    0x1f
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xb171f            726815                 ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c2b     <main.main_Color+27>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/1xb 0x7fffd1832e3f
0x7fffd1832e3f:    0x1f
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x7fffd1832e3c` and `rax` holds `3`. It calculates `rbx+rax` and gets `0x7fffd1832e3f`. It copies 1 byte from the memory at `[rbx+rax]` into `r10b`. The number is 31 (in hex `0x1f`). Before, `r10b` held `0`. That old number is gone now. The memory at `[rbx+rax]` still holds its number, because `mov` only copies. `r10b` is only 1 byte of `r10`. The other bytes of `r10` stay as they were.
- **Registers:**  `r10` was `0xb1700` and is now `0xb171f`. `rip` was `0x555555562c27` and is now `0x555555562c2b`. The instruction is 4 bytes long (`44 8a 14 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffd1832e3f`: `1f`. The lowest byte stands first. Reading does not change them.

#### Step 45 of 71, line 79: `or r10d, 0xFF000000`

*it is not clear*

```text
(gdb) x/i $rip
=> 0x555555562c2b <main.main_Color+27>:    or     r10d,0xff000000
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c32     <main.main_Color+34>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 if at least one of both bits is 1. `0000 0000 0000 1011 0001 0111 0001 1111 first1111 1111 0000 0000 0000 0000 0000 0000 second1111 1111 0000 1011 0001 0111 0001 1111 result = -16050401`
- **Registers:**  `r10` was `0xb171f` and is now `0xff0b171f`. `rip` was `0x555555562c2b` and is now `0x555555562c32`. The instruction is 7 bytes long (`41 81 ca 00 00 00 ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 71, line 80: `mov r8d, r10d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Color+34>:    mov    r8d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c35     <main.main_Color+37>   gs_base 0x0                0
* r8  0xff0b171f         4278916895             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r10d` into `r8d`. The number is `0xff0b171f` (with a sign that is -16050401). Before, `r8d` held `0x580a4d00`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4d00` and is now `0xff0b171f`. `rip` was `0x555555562c32` and is now `0x555555562c35`. The instruction is 3 bytes long (`45 89 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 71, line 81: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Color+37>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c38     <main.main_Color+40>   gs_base 0x0                0
  r8  0xff0b171f         4278916895             eflags 0x10282            [ SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `1`. Before, `eax` held `3`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3` and is now `0x1`. `rip` was `0x555555562c35` and is now `0x555555562c38`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 71, line 82: `and eax, 15`

*its column*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main.main_Color+40>:    and    eax,0xf
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c3b     <main.main_Color+43>   gs_base 0x0                0
  r8  0xff0b171f         4278916895           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 1111 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555562c38` and is now `0x555555562c3b`. The instruction is 3 bytes long (`83 e0 0f`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 71, line 83: `imul edi, eax, 24`

*X of the box*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Color+43>:    imul   edi,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x18               24                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c3e     <main.main_Color+46>   gs_base 0x0                0
  r8  0xff0b171f         4278916895           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 1 × 24 = 24. The result goes into `edi`.
- **Registers:**  `rdi` was `0x555555905e88` and is now `0x18`. `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`6b f8 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 71, line 84: `add edi, 128`

*the board is in the middle*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Color+46>:    add    edi,0x80
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c44     <main.main_Color+52>   gs_base 0x0                0
  r8  0xff0b171f         4278916895           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `edi` held 24 (in hex `0x18`). The processor calculates 24 + 128 = 152 and puts the result into `edi`.
- **Registers:**  `rdi` was `0x18` and is now `0x98`. `rip` was `0x555555562c3e` and is now `0x555555562c44`. The instruction is 6 bytes long (`81 c7 80 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 71, line 85: `mov eax, r12d`

*copy the number*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Color+52>:    mov    eax,r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c47     <main.main_Color+55>   gs_base 0x0                0
  r8  0xff0b171f         4278916895             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It copies 4 bytes from `r12d` into `eax`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c44` and is now `0x555555562c47`. The instruction is 3 bytes long (`44 89 e0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 71, line 86: `shr eax, 4`

*its row*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Color+55>:    shr    eax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c4a     <main.main_Color+58>   gs_base 0x0                0
  r8  0xff0b171f         4278916895           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It moves all bits of `eax` 4 places to the right. Zeros come in at the left side. Every place to the right halves the number. `0000 0000 0000 0000 0000 0000 0000 0001 before = 10000 0000 0000 0000 0000 0000 0000 0000 after = 0`
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c47` and is now `0x555555562c4a`. The instruction is 3 bytes long (`c1 e8 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 71, line 87: `imul esi, eax, 24`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Color+58>:    imul   esi,eax,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c4d     <main.main_Color+61>   gs_base 0x0                0
  r8  0xff0b171f         4278916895             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It multiplies with a sign: 0 × 24 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x555558043440` and is now `0x0`. `rip` was `0x555555562c4a` and is now `0x555555562c4d`. The instruction is 3 bytes long (`6b f0 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 71, line 88: `add esi, 8`

*a little below the edge*

```text
(gdb) x/i $rip
=> 0x555555562c4d <main.main_Color+61>:    add    esi,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
* rsi 0x8                8                      r13 0x1                1                      fs     0x0                0
  rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c50     <main.main_Color+64>   gs_base 0x0                0
  r8  0xff0b171f         4278916895           * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `esi` held `0`. The processor calculates 0 + 8 = 8 and puts the result into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x8`. `rip` was `0x555555562c4d` and is now `0x555555562c50`. The instruction is 3 bytes long (`83 c6 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 71, line 89: `mov edx, 22`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Color+64>:    mov    edx,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x16               22                     r12 0x1                1                      es     0x0                0
  rsi 0x8                8                      r13 0x1                1                      fs     0x0                0
  rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c55     <main.main_Color+69>   gs_base 0x0                0
  r8  0xff0b171f         4278916895             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `edx`. That fills 4 bytes. Before, `edx` held `0x58043440`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x555558043440` and is now `0x16`. `rip` was `0x555555562c50` and is now `0x555555562c55`. The instruction is 5 bytes long (`ba 16 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 71, line 90: `mov ecx, 22`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c55 <main.main_Color+69>:    mov    ecx,0x16
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
* rcx 0x16               22                     r11 0x1                1                      ds     0x0                0
  rdx 0x16               22                     r12 0x1                1                      es     0x0                0
  rsi 0x8                8                      r13 0x1                1                      fs     0x0                0
  rdi 0x98               152                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5a     <main.main_Color+74>   gs_base 0x0                0
  r8  0xff0b171f         4278916895             eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It puts the number 22 (in hex `0x16`) into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x16`. `rip` was `0x555555562c55` and is now `0x555555562c5a`. The instruction is 5 bytes long (`b9 16 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 71, line 91: `call DrawRectangle wrt ..plt`

*draw the box*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main.main_Color+74>:    call   0x55555561b230 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x555558043440     93825037251648         r12 0x1                1                      es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c5f     <main.main_Color+79>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x16` and is now `0x0`. `rdx` was `0x16` and is now `0x555558043440`. `rsi` was `0x8` and is now `0x555558043440`. `rdi` was `0x98` and is now `0x555555905e88`. `r8` was `0xff0b171f` and is now `0x5555580a4d00`. `rip` was `0x555555562c5a` and is now `0x555555562c5f`. The instruction is 5 bytes long (`e8 d1 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 71, line 92: `inc r12d`

*go to the next color*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Color+79>:    inc    r12d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648       * r12 0x2                2                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c62     <main.main_Color+82>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `r12d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r12` was `0x1` and is now `0x2`. `rip` was `0x555555562c5f` and is now `0x555555562c62`. The instruction is 3 bytes long (`41 ff c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 71, line 93: `cmp r12d, 256`

*compare with their number*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Color+82>:    cmp    r12d,0x100
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x2                2                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c69     <main.main_Color+89>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `cmp` compares `r12d`, which holds `2`, with the number 256 (in hex `0x100`). Secretly it subtracts: 2 − 256 = -254. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c62` and is now `0x555555562c69`. The instruction is 7 bytes long (`41 81 fc 00 01 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 71, line 94: `jb .main_Color`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Color+89>:    jb     0x555555562c10 <main.main_Color>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0xff0b171f         4278916895             ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x555558043440     93825037251648         r12 0x2                2                      es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c10     <main.main_Color>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Color`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c69` and is now `0x555555562c10`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+155
(gdb) continue
```

#### Step 61 of 71, line 95: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main.main_Color+91>:    call   0x555555564ed4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0x0                0                      ss     0x2b               43
* rcx 0x186f2            100082               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x100              256                    es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c70     <main.main_Color+96>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x0` and is now `0x186f2`. `rdx` was `0x555558043440` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555555905e88` and is now `0x55555596bd00`. `r8` was `0x5555580a4d00` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0xff6b6ba7` and is now `0x0`. `r11` was `0x1` and is now `0x7ffff7d00740`. `rip` was `0x555555562c6b` and is now `0x555555562c70`. The instruction is 5 bytes long (`e8 64 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 71, line 96: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c70 <main.main_Color+96>:    jmp    0x555555562c04 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x186f2            100082                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x100              256                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c04     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c70` and is now `0x555555562c04`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 71, line 68: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c04 <main.main_Next>:    call   0x555555564e95 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0x2                2                      ss     0x2b               43
  rcx 0x186f2            100082                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x100              256                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c09     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 8c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 71, line 69: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x2                2                      ss     0x2b               43
  rcx 0x186f2            100082                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x100              256                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c0b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c09` and is now `0x555555562c0b`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 71, line 70: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next+7>:    je     0x555555562c72 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x2                2                      ss     0x2b               43
  rcx 0x186f2            100082                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x100              256                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c72     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c0b` and is now `0x555555562c72`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 71, line 98: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c72 <main.main_Close>:    call   0x555555564ee2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c77
(gdb) continue
[LWP 100092 exited]
[LWP 100091 exited]
[LWP 100090 exited]
[LWP 100089 exited]
[LWP 100088 exited]
[LWP 100087 exited]
[LWP 100086 exited]
[LWP 100085 exited]
[LWP 100093 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228      * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a40     93824996248128         r12 0x100              256                    es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c77     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x186f2` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a40`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x55555596bd00` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c72` and is now `0x555555562c77`. The instruction is 5 bytes long (`e8 6b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 71, line 100: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c77 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x100              256                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x555555562c79     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000020fa1    0x00007fffffffe948
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c77` and is now `0x555555562c79`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 71, line 101: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c79 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x100              256                    es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe808     0x7fffffffe808       * rip    0x555555562c7d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe808:    0x00007fffffffe948    0x0000000000000000
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x0000555555562bd0    0x00007fffffffe870
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** `rsp` held `0x7fffffffe800`. The processor calculates 0x7fffffffe800 + 8 = 0x7fffffffe808 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe800` and is now `0x7fffffffe808`. `rip` was `0x555555562c79` and is now `0x555555562c7d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 69 of 71, line 102: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7fffd1832e3c     140736708423228        r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128       * r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe810     0x7fffffffe810       * rip    0x555555562c7f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe810:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe820:    0x0000000000000001    0x00007fffffffe948
0x7fffffffe830:    0x00000001ffffe958    0x0000555555562bd0
0x7fffffffe840:    0x00007fffffffe870    0x00007ffff7ab3eff
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe948`. Then `rsp` becomes 8 larger: `0x7fffffffe808` becomes `0x7fffffffe810`.
- **Registers:**  `rsp` was `0x7fffffffe808` and is now `0x7fffffffe810`. `r12` was `0x100` and is now `0x7fffffffe948`. `rip` was `0x555555562c7d` and is now `0x555555562c7f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe808`. There stood `48 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 70 of 71, line 103: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c7f <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe948     140737488349512        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8c0     0x7fffffffe8c0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe818     0x7fffffffe818       * rip    0x555555562c80     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe818:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe828:    0x00007fffffffe948    0x00000001ffffe958
0x7fffffffe838:    0x0000555555562bd0    0x00007fffffffe870
0x7fffffffe848:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe810` becomes `0x7fffffffe818`.
- **Registers:**  `rbx` was `0x7fffd1832e3c` and is now `0x0`. `rsp` was `0x7fffffffe810` and is now `0x7fffffffe818`. `rip` was `0x555555562c7f` and is now `0x555555562c80`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe810`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 71 of 71, line 104: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c80 <main.main_Pop_Registers+9>:    ret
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
0x7fffffffe850:    0x0000000000000000    0x2c0f5ce13ee2f545
(gdb) x/48xb 0x5555556e2010
0x5555556e2010:    0x32    0x35    0x36    0x20    0x63    0x6f    0x6c    0x6f
0x5555556e2018:    0x72    0x73    0x00    0x2e    0x2e    0x2f    0x77    0x61
0x5555556e2020:    0x64    0x73    0x2f    0x66    0x72    0x65    0x65    0x64
0x5555556e2028:    0x6f    0x6f    0x6d    0x32    0x2e    0x77    0x61    0x64
0x5555556e2030:    0x00    0x90    0x90    0x90    0x90    0x90    0x90    0x90
0x5555556e2038:    0x50    0x4c    0x41    0x59    0x50    0x41    0x4c    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe818` and is now `0x7fffffffe820`. `rip` was `0x555555562c80` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe818`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `canvas.asm`: the source code

```nasm
;
; FILE: canvas.asm
;
; DESCRIPTION:
; Shows a wall picture, painted from its patches.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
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
  db        "Canvas", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; its name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details This picture is put together from four patches.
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
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rdi, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; paint it on the canvas
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin with point 0
.main_Point:
  lea       r10, [Canvas]                                       ; load address of the canvas
  mov       eax, [r10+rbx*4]                                    ; load the color of the point
  mov       r8d, eax                                            ; the color is place 5
  mov       eax, ebx                                            ; copy the number of the point
  xor       edx, edx                                            ; div needs edx
  div       dword [Canvas_Width]                                ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      esi, eax, 3                                         ; Y of the box
  imul      edi, r10d, 3                                        ; X of the box
  mov       edx, 3                                              ; load the width
  mov       ecx, 3                                              ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the point as a box
  inc       ebx                                                 ; go to the next point
  mov       eax, [Canvas_Width]                                 ; load the width
  imul      eax, [Canvas_Height]                                ; number of all points
  cmp       ebx, eax                                            ; compare with it
  jb        .main_Point                                         ; repeat for all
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
| 17       | `extern Canvas`                                           | `Canvas` is not in this file. The linker finds it in a library. |
| 18       | `extern Canvas_Height`                                    | `Canvas_Height` is not in this file. The linker finds it in a library. |
| 19       | `extern Canvas_Width`                                     | `Canvas_Width` is not in this file. The linker finds it in a library. |
| 20       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 22       | `extern Get_Wall`                                         | `Get_Wall` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 34       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "Canvas", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 38       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 40       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 42       | `Wanted:`                                                 | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 43       | `dq "OSPRTA40"`                                           | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                                                   | The function `main` begins here. What it does: Draws every point of the canvas as a box. |
| 60       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 66       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 68       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 70       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 71       | `mov rdi, [Wanted]`                                       | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 72       | `call Get_Wall`                                           | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 73       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 74       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 75       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 76       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 77       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 78       | `.main_Point:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 79       | `lea r10, [Canvas]`                                       | It works out the address of `Canvas` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov eax, [r10+rbx*4]`                                    | It goes to the memory at the address in `r10` plus `rbx` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 81       | `mov r8d, eax`                                            | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 82       | `mov eax, ebx`                                            | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 83       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 84       | `div dword [Canvas_Width]`                                | It divides the number in `edx` and `eax` together by the number in memory at the place that is called `Canvas_Width`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 85       | `mov r10d, edx`                                           | It copies the number in `edx` into `r10d`. `edx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 86       | `imul esi, eax, 3`                                        | It multiplies the number in `eax` by 3 and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `imul edi, r10d, 3`                                       | It multiplies the number in `r10d` by 3 and puts the product into `edi`. Writing to `edi` sets the upper half of `rdi` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `mov edx, 3`                                              | It puts the number 3 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 89       | `mov ecx, 3`                                              | It puts the number 3 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 90       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 91       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `mov eax, [Canvas_Width]`                                 | It goes to the memory at the place that is called `Canvas_Width`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 93       | `imul eax, [Canvas_Height]`                               | It multiplies `eax` by the number in memory at the place that is called `Canvas_Height`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 94       | `cmp ebx, eax`                                            | It compares the number in `ebx` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 95       | `jb .main_Point`                                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 96       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 97       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 99       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 100      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 101      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 103      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 111      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `canvas` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK080
$ ../engine/build.sh canvas
Built: canvas
$ gdb -q ./canvas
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
$ ./step.sh 80 canvas
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe838` becomes `0x7fffffffe830`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe830`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 61, line 62: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00007fffffffe968    0x0000000000000000
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe830` becomes `0x7fffffffe828`. Then the number `0x7fffffffe968` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `68 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe968`.

#### Step 3 of 61, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 8 = 0x7fffffffe820 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe820`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 61, line 64: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 65: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555564e60 <Open_Screen>
(gdb) nexti
[New LWP 100204]
[New LWP 100205]
[New LWP 100206]
[New LWP 100207]
[New LWP 100208]
[New LWP 100209]
[New LWP 100210]
[New LWP 100211]
[New LWP 100212]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe978` and is now `0x71c18690`. `rsi` was `0x7fffffffe968` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 7d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 61, line 66: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    lea    rdi,[rip+0x17f42d]        # 0x5555556e2017
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2017     93824993861655         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bea     <main+26>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2017` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2017`. `rip` was `0x555555562be3` and is now `0x555555562bea`. The instruction is 7 bytes long (`48 8d 3d 2d f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 67: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562bea <main+26>:    call   0x5555555660e9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x3d642b7adc7b4cc3 4423708540669742275    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2017` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x3d642b7adc7b4cc3`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 fa 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 68: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    lea    rdi,[rip+0x17f437]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3d642b7adc7b4cc3 4423708540669742275    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bf6     <main+38>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202d`. `rip` was `0x555555562bef` and is now `0x555555562bf6`. The instruction is 7 bytes long (`48 8d 3d 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 61, line 69: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main+38>:    call   0x5555555660e9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x3d642b7adc7b4cc3 4423708540669742275    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bfb     <main+43>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e202d` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf6` and is now `0x555555562bfb`. The instruction is 5 bytes long (`e8 ee 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 61, line 70: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main+43>:    call   0x555555564710 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x3d642b7adc7b4cc3 4423708540669742275    cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787b84     93824994540420         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c00     <main+48>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x7fffbffff8e4` and is now `0x4c415059414c50`. `r10` was `0x0` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787b84`. `rip` was `0x555555562bfb` and is now `0x555555562c00`. The instruction is 5 bytes long (`e8 10 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 61, line 71: `mov rdi, [Wanted]`

*load the name of the picture*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main+48>:    mov    rdi,QWORD PTR [rip+0x17f439]        # 0x5555556e2040
(gdb) x/8xb 0x5555556e2040
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3d642b7adc7b4cc3 4423708540669742275    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd183313c     140736708423996        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787b84     93824994540420         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x303441545250534f 3473473043023549263    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c07     <main+55>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/8xb 0x5555556e2040
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2040`. That is the place that we call `Wanted`. It copies 8 bytes from the memory at `[Wanted]` into `rdi`. The number is `0x303441545250534f`. Before, `rdi` held `0x4c415059414c50`. That old number is gone now. The memory at `[Wanted]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x303441545250534f`. `rip` was `0x555555562c00` and is now `0x555555562c07`. The instruction is 7 bytes long (`48 8b 3d 39 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2040` (`Wanted`): `4f 53 50 52 54 41 34 30`. The lowest byte stands first. Reading does not change them. As a number that is `0x303441545250534f`.

#### Step 12 of 61, line 72: `call Get_Wall`

*paint it on the canvas*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main+55>:    call   0x555555564b27 <Get_Wall>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c0c
(gdb) continue
(gdb) info registers
  rax 0x1                1                    * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe710     140737488348944        ss     0x2b               43
* rcx 0x80               128                  * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c0c     <main.main_Next>    gs_base 0x0                0
* r8  0x80               128                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Get_Wall`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x80`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x555555684da8`. `rdi` was `0x303441545250534f` and is now `0x3`. `r8` was `0x1e0` and is now `0x80`. `r9` was `0x3d642b7adc7b4cc3` and is now `0x5555556ad660`. `r10` was `0x7fffd183313c` and is now `0x7fffffffe710`. `r11` was `0x555555787b84` and is now `0x555557956280`. `rip` was `0x555555562c07` and is now `0x555555562c0c`. The instruction is 5 bytes long (`e8 1b 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 61, line 74: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next>:    call   0x555555564e85 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe640     140737488348736        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c11     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x80` and is now `0x2`. `rsi` was `0x555555684da8` and is now `0x1`. `rdi` was `0x3` and is now `0x7fffebd4d3ac`. `r8` was `0x80` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x7fffffffe710` and is now `0x7fffffffe640`. `r11` was `0x555557956280` and is now `0x1`. `rip` was `0x555555562c0c` and is now `0x555555562c11`. The instruction is 5 bytes long (`e8 74 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 61, line 75: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c13     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c13`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 61, line 76: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Next+7>:    je     0x555555562c62 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c15     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c15`. The instruction is 2 bytes long (`74 4d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 61, line 77: `xor ebx, ebx`

*begin with point 0*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main.main_Next+9>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe640     140737488348736        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c17     <main.main_Point>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 61, line 79: `lea r10, [Canvas]`

*load address of the canvas*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Point>:    lea    r10,[rip+0x225366]        # 0x555555787f84
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c1e     <main.main_Point+7>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555787f84` goes into `r10`.
- **Registers:**  `r10` was `0x7fffffffe640` and is now `0x555555787f84`. `rip` was `0x555555562c17` and is now `0x555555562c1e`. The instruction is 7 bytes long (`4c 8d 15 66 53 22 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 80: `mov eax, [r10+rbx*4]`

*load the color of the point*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Point+7>:    mov    eax,DWORD PTR [r10+rbx*4]
(gdb) x/4xb 0x555555787f84
0x555555787f84:    0x23    0x23    0x23    0xff
(gdb) stepi
(gdb) info registers
* rax 0xff232323         4280492835             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c22     <main.main_Point+11>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555787f84
0x555555787f84:    0x23    0x23    0x23    0xff
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x555555787f84` and `rbx` holds `0`. It calculates `r10+rbx*4` and gets `0x555555787f84`. It copies 4 bytes from the memory at `[r10+rbx*4]` into `eax`. The number is `0xff232323` (with a sign that is -14474461). Before, `eax` held `1`. That old number is gone now. The memory at `[r10+rbx*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0xff232323`. `rip` was `0x555555562c1e` and is now `0x555555562c22`. The instruction is 4 bytes long (`41 8b 04 9a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555787f84`: `23 23 23 ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xff232323` (with a sign that is -14474461).

#### Step 19 of 61, line 81: `mov r8d, eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+11>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xff232323         4280492835             r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c25     <main.main_Point+14>   gs_base 0x0                0
* r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xff232323` (with a sign that is -14474461). Before, `r8d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff232323`. `rip` was `0x555555562c22` and is now `0x555555562c25`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 61, line 82: `mov eax, ebx`

*copy the number of the point*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Point+14>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c27     <main.main_Point+16>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `0`. Before, `eax` held `0xff232323`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff232323` and is now `0x0`. `rip` was `0x555555562c25` and is now `0x555555562c27`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 61, line 83: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Point+16>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c29     <main.main_Point+18>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c29`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 61, line 84: `div dword [Canvas_Width]`

*row in eax, column in edx*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Point+18>:    div    DWORD PTR [rip+0x325355]        # 0x555555887f84
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c2f     <main.main_Point+24>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555887f84`. The number to divide stands in `edx` and `eax` together. That is 0. It is divided by the memory at `[Canvas_Width]`, which is 128. Division gives two results: 0 : 128 = 0, remainder 0. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rip` was `0x555555562c29` and is now `0x555555562c2f`. The instruction is 6 bytes long (`f7 35 55 53 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555887f84`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 23 of 61, line 85: `mov r10d, edx`

*keep the column*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Point+24>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c32     <main.main_Point+27>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `0`. Before, `r10d` held `0x55787f84`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x555555787f84` and is now `0x0`. `rip` was `0x555555562c2f` and is now `0x555555562c32`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 61, line 86: `imul esi, eax, 3`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Point+27>:    imul   esi,eax,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c35     <main.main_Point+30>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 0 × 3 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x1` and is now `0x0`. `rip` was `0x555555562c32` and is now `0x555555562c35`. The instruction is 3 bytes long (`6b f0 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 61, line 87: `imul edi, r10d, 3`

*X of the box*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Point+30>:    imul   edi,r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c39     <main.main_Point+34>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 0 × 3 = 0. The result goes into `edi`.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x0`. `rip` was `0x555555562c35` and is now `0x555555562c39`. The instruction is 4 bytes long (`41 6b fa 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 61, line 88: `mov edx, 3`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Point+34>:    mov    edx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c3e     <main.main_Point+39>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `edx`. That fills 4 bytes. Before, `edx` held `0`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x3`. `rip` was `0x555555562c39` and is now `0x555555562c3e`. The instruction is 5 bytes long (`ba 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 61, line 89: `mov ecx, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Point+39>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x1                1                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c43     <main.main_Point+44>   gs_base 0x0                0
  r8  0xff232323         4280492835             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `2`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0x3`. `rip` was `0x555555562c3e` and is now `0x555555562c43`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 61, line 90: `call DrawRectangle wrt ..plt`

*draw the point as a box*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+44>:    call   0x55555561b230 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c48     <main.main_Point+49>   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x3` and is now `0x5555580432b0`. `rsi` was `0x0` and is now `0x5555580432b0`. `rdi` was `0x0` and is now `0x555555905e88`. `r8` was `0xff232323` and is now `0x5555580a4b30`. `rip` was `0x555555562c43` and is now `0x555555562c48`. The instruction is 5 bytes long (`e8 e8 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 61, line 91: `inc ebx`

*go to the next point*

```text
(gdb) x/i $rip
=> 0x555555562c48 <main.main_Point+49>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c4a     <main.main_Point+51>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c48` and is now `0x555555562c4a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 61, line 92: `mov eax, [Canvas_Width]`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Point+51>:    mov    eax,DWORD PTR [rip+0x325334]        # 0x555555887f84
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c50     <main.main_Point+57>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555887f84`. It copies 4 bytes from the memory at `[Canvas_Width]` into `eax`. The number is 128 (in hex `0x80`). Before, `eax` held `1`. That old number is gone now. The memory at `[Canvas_Width]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x80`. `rip` was `0x555555562c4a` and is now `0x555555562c50`. The instruction is 6 bytes long (`8b 05 34 53 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555887f84`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 31 of 61, line 93: `imul eax, [Canvas_Height]`

*number of all points*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Point+57>:    imul   eax,DWORD PTR [rip+0x325331]        # 0x555555887f88
(gdb) x/4xb 0x555555887f88
0x555555887f88:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c57     <main.main_Point+64>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555887f88
0x555555887f88:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555887f88`. It multiplies with a sign: 128 × 128 = 16384. The result goes into `eax`.
- **Registers:**  `rax` was `0x80` and is now `0x4000`. `rip` was `0x555555562c50` and is now `0x555555562c57`. The instruction is 7 bytes long (`0f af 05 31 53 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555887f88`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 32 of 61, line 94: `cmp ebx, eax`

*compare with it*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Point+64>:    cmp    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c59     <main.main_Point+66>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `cmp` compares `ebx`, which holds `1`, with `eax`, which holds 16384 (in hex `0x4000`). Secretly it subtracts: 1 − 16384 = -16383. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c59`. The instruction is 2 bytes long (`39 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 61, line 95: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c59 <main.main_Point+66>:    jb     0x555555562c17 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c17     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c59` and is now `0x555555562c17`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 61, line 79: `lea r10, [Canvas]`

*load address of the canvas*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Point>:    lea    r10,[rip+0x225366]        # 0x555555787f84
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c1e     <main.main_Point+7>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555787f84` goes into `r10`.
- **Registers:**  `r10` was `0x0` and is now `0x555555787f84`. `rip` was `0x555555562c17` and is now `0x555555562c1e`. The instruction is 7 bytes long (`4c 8d 15 66 53 22 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 61, line 80: `mov eax, [r10+rbx*4]`

*load the color of the point*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Point+7>:    mov    eax,DWORD PTR [r10+rbx*4]
(gdb) x/4xb 0x555555787f88
0x555555787f88:    0x27    0x27    0x27    0xff
(gdb) stepi
(gdb) info registers
* rax 0xff272727         4280756007             r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c22     <main.main_Point+11>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555787f88
0x555555787f88:    0x27    0x27    0x27    0xff
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. `r10` holds `0x555555787f84` and `rbx` holds `1`. It calculates `r10+rbx*4` and gets `0x555555787f88`. It copies 4 bytes from the memory at `[r10+rbx*4]` into `eax`. The number is `0xff272727` (with a sign that is -14211289). Before, `eax` held 16384 (in hex `0x4000`). That old number is gone now. The memory at `[r10+rbx*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x4000` and is now `0xff272727`. `rip` was `0x555555562c1e` and is now `0x555555562c22`. The instruction is 4 bytes long (`41 8b 04 9a`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555787f88`: `27 27 27 ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xff272727` (with a sign that is -14211289).

#### Step 36 of 61, line 81: `mov r8d, eax`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Point+11>:    mov    r8d,eax
(gdb) stepi
(gdb) info registers
  rax 0xff272727         4280756007             r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c25     <main.main_Point+14>   gs_base 0x0                0
* r8  0xff272727         4280756007             eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `eax` into `r8d`. The number is `0xff272727` (with a sign that is -14211289). Before, `r8d` held `0x580a4b30`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x5555580a4b30` and is now `0xff272727`. `rip` was `0x555555562c22` and is now `0x555555562c25`. The instruction is 3 bytes long (`41 89 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 61, line 82: `mov eax, ebx`

*copy the number of the point*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Point+14>:    mov    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c27     <main.main_Point+16>   gs_base 0x0                0
  r8  0xff272727         4280756007             eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `ebx` into `eax`. The number is `1`. Before, `eax` held `0xff272727`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0xff272727` and is now `0x1`. `rip` was `0x555555562c25` and is now `0x555555562c27`. The instruction is 2 bytes long (`89 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 61, line 83: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Point+16>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c29     <main.main_Point+18>   gs_base 0x0                0
  r8  0xff272727         4280756007           * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0x580432b0`.
- **Registers:**  `rdx` was `0x5555580432b0` and is now `0x0`. `rip` was `0x555555562c27` and is now `0x555555562c29`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 61, line 84: `div dword [Canvas_Width]`

*row in eax, column in edx*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Point+18>:    div    DWORD PTR [rip+0x325355]        # 0x555555887f84
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x555555787f84     93824994541444         ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c2f     <main.main_Point+24>   gs_base 0x0                0
  r8  0xff272727         4280756007             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555887f84`. The number to divide stands in `edx` and `eax` together. That is 1. It is divided by the memory at `[Canvas_Width]`, which is 128. Division gives two results: 1 : 128 = 0, remainder 1. The result goes into `eax` and the remainder into `edx`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rdx` was `0x0` and is now `0x1`. `rip` was `0x555555562c29` and is now `0x555555562c2f`. The instruction is 6 bytes long (`f7 35 55 53 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555887f84`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 40 of 61, line 85: `mov r10d, edx`

*keep the column*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Point+24>:    mov    r10d,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c32     <main.main_Point+27>   gs_base 0x0                0
  r8  0xff272727         4280756007             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It copies 4 bytes from `edx` into `r10d`. The number is `1`. Before, `r10d` held `0x55787f84`. That old number is gone now. `edx` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x555555787f84` and is now `0x1`. `rip` was `0x555555562c2f` and is now `0x555555562c32`. The instruction is 3 bytes long (`41 89 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 86: `imul esi, eax, 3`

*Y of the box*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Point+27>:    imul   esi,eax,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c35     <main.main_Point+30>   gs_base 0x0                0
  r8  0xff272727         4280756007             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 0 × 3 = 0. The result goes into `esi`.
- **Registers:**  `rsi` was `0x5555580432b0` and is now `0x0`. `rip` was `0x555555562c32` and is now `0x555555562c35`. The instruction is 3 bytes long (`6b f0 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 61, line 87: `imul edi, r10d, 3`

*X of the box*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Point+30>:    imul   edi,r10d,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c39     <main.main_Point+34>   gs_base 0x0                0
  r8  0xff272727         4280756007           * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It multiplies with a sign: 1 × 3 = 3. The result goes into `edi`.
- **Registers:**  `rdi` was `0x555555905e88` and is now `0x3`. `rip` was `0x555555562c35` and is now `0x555555562c39`. The instruction is 4 bytes long (`41 6b fa 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 88: `mov edx, 3`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Point+34>:    mov    edx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c3e     <main.main_Point+39>   gs_base 0x0                0
  r8  0xff272727         4280756007             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `edx`. That fills 4 bytes. Before, `edx` held `1`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x1` and is now `0x3`. `rip` was `0x555555562c39` and is now `0x555555562c3e`. The instruction is 5 bytes long (`ba 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 61, line 89: `mov ecx, 3`

*load the height*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Point+39>:    mov    ecx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x3                3                      r11 0x1                1                      ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c43     <main.main_Point+44>   gs_base 0x0                0
  r8  0xff272727         4280756007             eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It puts the number `3` into `ecx`. That fills 4 bytes. Before, `ecx` held `0`. That old number is gone now. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3`. `rip` was `0x555555562c3e` and is now `0x555555562c43`. The instruction is 5 bytes long (`b9 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 61, line 90: `call DrawRectangle wrt ..plt`

*draw the point as a box*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Point+44>:    call   0x55555561b230 <DrawRectangle>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
* rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
* rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c48     <main.main_Point+49>   gs_base 0x0                0
* r8  0x5555580a4b30     93825037650736       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `DrawRectangle wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x3` and is now `0x5555580432b0`. `rsi` was `0x0` and is now `0x5555580432b0`. `rdi` was `0x3` and is now `0x555555905e88`. `r8` was `0xff272727` and is now `0x5555580a4b30`. `rip` was `0x555555562c43` and is now `0x555555562c48`. The instruction is 5 bytes long (`e8 e8 85 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 61, line 91: `inc ebx`

*go to the next point*

```text
(gdb) x/i $rip
=> 0x555555562c48 <main.main_Point+49>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c4a     <main.main_Point+51>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x555555562c48` and is now `0x555555562c4a`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 61, line 92: `mov eax, [Canvas_Width]`

*load the width*

```text
(gdb) x/i $rip
=> 0x555555562c4a <main.main_Point+51>:    mov    eax,DWORD PTR [rip+0x325334]        # 0x555555887f84
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x80               128                    r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c50     <main.main_Point+57>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555887f84
0x555555887f84:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555887f84`. It copies 4 bytes from the memory at `[Canvas_Width]` into `eax`. The number is 128 (in hex `0x80`). Before, `eax` held `1`. That old number is gone now. The memory at `[Canvas_Width]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x80`. `rip` was `0x555555562c4a` and is now `0x555555562c50`. The instruction is 6 bytes long (`8b 05 34 53 32 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555887f84`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 48 of 61, line 93: `imul eax, [Canvas_Height]`

*number of all points*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Point+57>:    imul   eax,DWORD PTR [rip+0x325331]        # 0x555555887f88
(gdb) x/4xb 0x555555887f88
0x555555887f88:    0x80    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c57     <main.main_Point+64>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/4xb 0x555555887f88
0x555555887f88:    0x80    0x00    0x00    0x00
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555887f88`. It multiplies with a sign: 128 × 128 = 16384. The result goes into `eax`.
- **Registers:**  `rax` was `0x80` and is now `0x4000`. `rip` was `0x555555562c50` and is now `0x555555562c57`. The instruction is 7 bytes long (`0f af 05 31 53 32 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555887f88`: `80 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 128 (in hex `0x80`).

#### Step 49 of 61, line 94: `cmp ebx, eax`

*compare with it*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Point+64>:    cmp    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c59     <main.main_Point+66>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736       * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `cmp` compares `ebx`, which holds `2`, with `eax`, which holds 16384 (in hex `0x4000`). Secretly it subtracts: 2 − 16384 = -16382. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c59`. The instruction is 2 bytes long (`39 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 61, line 95: `jb .main_Point`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c59 <main.main_Point+66>:    jb     0x555555562c17 <main.main_Point>
(gdb) stepi
(gdb) info registers
  rax 0x4000             16384                  r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x1                1                      ds     0x0                0
  rdx 0x5555580432b0     93825037251248         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555580432b0     93825037251248         r13 0x1                1                      fs     0x0                0
  rdi 0x555555905e88     93824996105864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c17     <main.main_Point>   gs_base 0x0                0
  r8  0x5555580a4b30     93825037650736         eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Point`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c59` and is now `0x555555562c17`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+139
(gdb) continue
```

#### Step 51 of 61, line 96: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c5b <main.main_Point+68>:    call   0x555555564ec4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                * r10 0x0                0                      ss     0x2b               43
* rcx 0x18767            100199               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c60     <main.main_Point+73>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4000` and is now `0x0`. `rcx` was `0x7` and is now `0x18767`. `rdx` was `0x0` and is now `0x1`. `rsi` was `0x55555803e970` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x55555596bd00`. `r8` was `0x7fffebd32010` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x7c7f` and is now `0x7ffff7d00740`. `rip` was `0x555555562c5b` and is now `0x555555562c60`. The instruction is 5 bytes long (`e8 64 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 61, line 97: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main.main_Point+73>:    jmp    0x555555562c0c <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                  r10 0x0                0                      ss     0x2b               43
  rcx 0x18767            100199                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c0c     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c60` and is now `0x555555562c0c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 61, line 74: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Next>:    call   0x555555564e85 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                * r10 0x2                2                      ss     0x2b               43
  rcx 0x18767            100199                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c11     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562c0c` and is now `0x555555562c11`. The instruction is 5 bytes long (`e8 74 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 61, line 75: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c11 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                  r10 0x2                2                      ss     0x2b               43
  rcx 0x18767            100199                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c13     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c11` and is now `0x555555562c13`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 76: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Next+7>:    je     0x555555562c62 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                  r10 0x2                2                      ss     0x2b               43
  rcx 0x18767            100199                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555596bd00     93824996523264         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c62     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c62`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 61, line 99: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c62 <main.main_Close>:    call   0x555555564ed2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c67
(gdb) continue
[LWP 100211 exited]
[LWP 100210 exited]
[LWP 100209 exited]
[LWP 100208 exited]
[LWP 100204 exited]
[LWP 100205 exited]
[LWP 100206 exited]
[LWP 100207 exited]
[LWP 100212 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a40     93824996248128         r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c67     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x18767` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a40`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x55555596bd00` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c62` and is now `0x555555562c67`. The instruction is 5 bytes long (`e8 6b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 61, line 101: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                  r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562c69     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c67` and is now `0x555555562c69`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 61, line 102: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                  r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555562c6d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00007fffffffe968    0x0000000000000000
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** `rsp` held `0x7fffffffe820`. The processor calculates 0x7fffffffe820 + 8 = 0x7fffffffe828 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe820` and is now `0x7fffffffe828`. `rip` was `0x555555562c69` and is now `0x555555562c6d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 59 of 61, line 103: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c6d <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4000             16384                  r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562c6f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe968`. Then `rsp` becomes 8 larger: `0x7fffffffe828` becomes `0x7fffffffe830`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x555555562c6d` and is now `0x555555562c6f`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `68 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 61, line 104: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c6f <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x555555562c70     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
0x7fffffffe868:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe830` becomes `0x7fffffffe838`.
- **Registers:**  `rbx` was `0x4000` and is now `0x0`. `rsp` was `0x7fffffffe830` and is now `0x7fffffffe838`. `rip` was `0x555555562c6f` and is now `0x555555562c70`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe830`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 61, line 105: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c70 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a40     93824996248128         r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
0x7fffffffe870:    0x0000000000000000    0x1d0833b7c915c246
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe840`. `rip` was `0x555555562c70` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe838`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `missing.asm`: the source code

```nasm
;
; FILE: missing.asm
;
; DESCRIPTION:
; Shows what happens if a picture is missing.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Canvas                                                   ; here a picture is painted
extern Canvas_Height                                            ; height of the canvas in points
extern Canvas_Width                                             ; width of the canvas in points
extern Close_Screen                                             ; closes the window
extern DrawRectangle                                            ; draws a filled box
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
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
  db        "Canvas", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "NOTTHERE"                                          ; no picture has this name

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws every point of the canvas as a box.
;
; @details Red and black boxes shout: here is a mistake!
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
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rdi, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; paint it on the canvas
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  xor       ebx, ebx                                            ; begin with point 0
.main_Point:
  lea       r10, [Canvas]                                       ; load address of the canvas
  mov       eax, [r10+rbx*4]                                    ; load the color of the point
  mov       r8d, eax                                            ; the color is place 5
  mov       eax, ebx                                            ; copy the number of the point
  xor       edx, edx                                            ; div needs edx
  div       dword [Canvas_Width]                                ; row in eax, column in edx
  mov       r10d, edx                                           ; keep the column
  imul      esi, eax, 6                                         ; Y of the box
  imul      edi, r10d, 6                                        ; X of the box
  mov       edx, 6                                              ; load the width
  mov       ecx, 6                                              ; load the height
  call      DrawRectangle wrt ..plt                             ; draw the point as a box
  inc       ebx                                                 ; go to the next point
  mov       eax, [Canvas_Width]                                 ; load the width
  imul      eax, [Canvas_Height]                                ; number of all points
  cmp       ebx, eax                                            ; compare with it
  jb        .main_Point                                         ; repeat for all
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
| 17       | `extern Canvas`                                           | `Canvas` is not in this file. The linker finds it in a library. |
| 18       | `extern Canvas_Height`                                    | `Canvas_Height` is not in this file. The linker finds it in a library. |
| 19       | `extern Canvas_Width`                                     | `Canvas_Width` is not in this file. The linker finds it in a library. |
| 20       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 21       | `extern DrawRectangle`                                    | `DrawRectangle` is not in this file. The linker finds it in a library. |
| 22       | `extern Get_Wall`                                         | `Get_Wall` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 34       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 36       | `db "Canvas", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 38       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 39       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 40       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 41       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 42       | `Wanted:`                                                 | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 43       | `dq "NOTTHERE"`                                           | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                                                   | The function `main` begins here. What it does: Draws every point of the canvas as a box. |
| 60       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 66       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 68       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 70       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 71       | `mov rdi, [Wanted]`                                       | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 72       | `call Get_Wall`                                           | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 73       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 74       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 75       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 76       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 77       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 78       | `.main_Point:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Point`. |
| 79       | `lea r10, [Canvas]`                                       | It works out the address of `Canvas` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `mov eax, [r10+rbx*4]`                                    | It goes to the memory at the address in `r10` plus `rbx` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 81       | `mov r8d, eax`                                            | It copies the number in `eax` into `r8d`. `eax` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 82       | `mov eax, ebx`                                            | It copies the number in `ebx` into `eax`. `ebx` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 83       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 84       | `div dword [Canvas_Width]`                                | It divides the number in `edx` and `eax` together by the number in memory at the place that is called `Canvas_Width`. The quotient goes into `eax`, and what is left over goes into `edx`. The flags mean nothing afterwards. |
| 85       | `mov r10d, edx`                                           | It copies the number in `edx` into `r10d`. `edx` keeps its number, the old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 86       | `imul esi, eax, 6`                                        | It multiplies the number in `eax` by 6 and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 87       | `imul edi, r10d, 6`                                       | It multiplies the number in `r10d` by 6 and puts the product into `edi`. Writing to `edi` sets the upper half of `rdi` to 0. CF and OF become 1 if the product does not fit. |
| 88       | `mov edx, 6`                                              | It puts the number 6 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 89       | `mov ecx, 6`                                              | It puts the number 6 into `ecx`. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 90       | `call DrawRectangle wrt ..plt`                            | It calls the function `DrawRectangle`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawRectangle`. When `DrawRectangle` is done, its `ret` comes back to the next line. What `DrawRectangle` does: draws a filled box. The words `wrt ..plt` let the linker find it in a library. |
| 91       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 92       | `mov eax, [Canvas_Width]`                                 | It goes to the memory at the place that is called `Canvas_Width`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 93       | `imul eax, [Canvas_Height]`                               | It multiplies `eax` by the number in memory at the place that is called `Canvas_Height`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 94       | `cmp ebx, eax`                                            | It compares the number in `ebx` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 95       | `jb .main_Point`                                          | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Point`. If no, it simply goes on with the next line. |
| 96       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 97       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 98       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 99       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 100      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 101      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 102      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 103      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 104      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 111      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `missing` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK080
$ ../engine/build.sh missing
Built: missing
$ gdb -q ./missing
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
$ ./step.sh 80 missing
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 61, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
0x7fffffffe860:    0x00007fffffffe890    0x00007ffff7ab3eff
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe838` becomes `0x7fffffffe830`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe830`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 61, line 62: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00007fffffffe968    0x0000000000000000
0x7fffffffe838:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe848:    0x00007fffffffe968    0x00000001ffffe978
0x7fffffffe858:    0x0000555555562bd0    0x00007fffffffe890
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe830` becomes `0x7fffffffe828`. Then the number `0x7fffffffe968` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `68 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe968`.

#### Step 3 of 61, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** `rsp` held `0x7fffffffe828`. The processor calculates 0x7fffffffe828 − 8 = 0x7fffffffe820 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe820`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 61, line 64: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe978     140737488349560        r12 0x7fffffffe968     140737488349544        es     0x0                0
  rsi 0x7fffffffe968     140737488349544        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 65: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555564e60 <Open_Screen>
(gdb) nexti
[New LWP 100438]
[New LWP 100439]
[New LWP 100440]
[New LWP 100441]
[New LWP 100442]
[New LWP 100443]
[New LWP 100444]
[New LWP 100445]
[New LWP 100446]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe968     140737488349544        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8e0     0x7fffffffe8e0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe820     0x7fffffffe820       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe820:    0x0000000000000000    0x00007fffffffe968
0x7fffffffe830:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe840:    0x0000000000000001    0x00007fffffffe968
0x7fffffffe850:    0x00000001ffffe978    0x0000555555562bd0
(gdb) x/56xb 0x5555556e2010
0x5555556e2010:    0x43    0x61    0x6e    0x76    0x61    0x73    0x00    0x2e
0x5555556e2018:    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f    0x66
0x5555556e2020:    0x72    0x65    0x65    0x64    0x6f    0x6f    0x6d    0x32
0x5555556e2028:    0x2e    0x77    0x61    0x64    0x00    0x2e    0x2e    0x2f
0x5555556e2030:    0x77    0x61    0x64    0x73    0x2f    0x6f    0x74    0x65
0x5555556e2038:    0x78    0x2e    0x77    0x61    0x64    0x00    0x90    0x90
0x5555556e2040:    0x4e    0x4f    0x54    0x54    0x48    0x45    0x52    0x45
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe978` and is now `0x71c18690`. `rsi` was `0x7fffffffe968` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 7d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 5 of the 61 steps of `missing`.** You find all of them in the extra book [56-textures.pdf](../textbook/steps/56-textures.pdf).

---

## More Programs

The extra book [56-textures.pdf](../textbook/steps/56-textures.pdf) shows the steps of the other programs of this chapter, too: `broken` (61), `fixed` (61), `floor` (61), `ghost` (117), `gray` (92), `pattern` (79), `sprite` (61).

[Back to Week 80](WEEK080.md)
