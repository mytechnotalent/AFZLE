# Week 81a: Every Line and Every Step in GDB

This is the second notebook of [Week 81](WEEK081.md), *Walls: Corners, Triangles and Laying a Texture*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `one.asm`: the source code

```nasm
;
; FILE: one.asm
;
; DESCRIPTION:
; One wall with one picture on it.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Eye                                                      ; where the player looks from
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
extern memcpy                                                   ; copies bytes
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Stop_View                                                ; goes back to flat drawing

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "One wall", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; name of the picture
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 1.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 1.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 1.0, 1.0                         ; corner 3, at the bottom right
Start_Eye:
  dd        0.0, 0.0, 64.0                                      ; X, Y and height
  dd        70.0                                                ; degrees where it looks

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a single wall.
;
; @details Each corner knows its place on the map and in the picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rdi, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; get it
  mov       ebx, eax                                            ; keep its number
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Start_View                                          ; now corners are places on the map
  lea       rdi, [Corners]                                      ; load address of the shape
  lea       rsi, [My_Wall]                                      ; load address of our wall
  mov       edx, 4*Corner_size                                  ; load the number of bytes
  call      memcpy wrt ..plt                                    ; copy all four corners
  mov       edi, ebx                                            ; load the number of the picture
  mov       esi, 4                                              ; four corners
  mov       edx, 255                                            ; full light
  call      Draw_Shape                                          ; draw the wall
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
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

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Corners`                                          | `Corners` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Shape`                                       | `Draw_Shape` is not in this file. The linker finds it in another file. |
| 20       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Get_Wall`                                         | `Get_Wall` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern memcpy`                                           | `memcpy` is not in this file. The linker finds it in a library. |
| 24       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 27       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 29       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 31       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 37       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 39       | `db "One wall", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 41       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 43       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 45       | `Wanted:`                                                 | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 46       | `dq "OSPRTA40"`                                           | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 47       | `My_Wall:`                                                | A name for the memory that follows. In the code, `My_Wall` is the address of its first byte, and `[My_Wall]` is what lies there. |
| 48       | `dd -100.0, 150.0, 0.0, 0.0, 1.0`                         | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 49       | `dd -100.0, 150.0, 128.0, 0.0, 0.0`                       | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 50       | `dd 150.0, 150.0, 128.0, 1.0, 0.0`                        | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 51       | `dd 150.0, 150.0, 0.0, 1.0, 1.0`                          | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 52       | `Start_Eye:`                                              | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 53       | `dd 0.0, 0.0, 64.0`                                       | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 54       | `dd 70.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 70       | `main:`                                                   | The function `main` begins here. What it does: Draws a single wall. |
| 71       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 72       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 73       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 75       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 77       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 79       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 80       | `mov rdi, [Wanted]`                                       | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 81       | `call Get_Wall`                                           | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 82       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 83       | `movups xmm0, [Start_Eye]`                                | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 84       | `movups [Eye], xmm0`                                      | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 85       | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 86       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 87       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 88       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 89       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 90       | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 91       | `lea rdi, [Corners]`                                      | It works out the address of `Corners` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `lea rsi, [My_Wall]`                                      | It works out the address of `My_Wall` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `mov edx, 4*Corner_size`                                  | It puts the number `4*Corner_size` into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `call memcpy wrt ..plt`                                   | It calls the function `memcpy`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `memcpy`. When `memcpy` is done, its `ret` comes back to the next line. What `memcpy` does: copies bytes. The words `wrt ..plt` let the linker find it in a library. |
| 95       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 96       | `mov esi, 4`                                              | It puts the number 4 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 97       | `mov edx, 255`                                            | It puts the number 255 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `call Draw_Shape`                                         | It calls the function `Draw_Shape`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Shape`. When `Draw_Shape` is done, its `ret` comes back to the next line. What `Draw_Shape` does: Draws the shape in Corners. |
| 99       | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 100      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 101      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 102      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 103      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 104      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `one` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK081
$ ../engine/build.sh one
Built: one
$ gdb -q ./one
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
$ ./step.sh 81 one
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 36, line 72: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe868` becomes `0x7fffffffe860`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe860`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 36, line 73: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    lea    rdi,[rip+0x17f438]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd8     <main+8>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd1` and is now `0x555555562bd8`. The instruction is 7 bytes long (`48 8d 3d 38 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 36, line 74: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main+8>:    call   0x555555564e50 <Open_Screen>
(gdb) nexti
[New LWP 100871]
[New LWP 100872]
[New LWP 100873]
[New LWP 100874]
[New LWP 100875]
[New LWP 100876]
[New LWP 100877]
[New LWP 100878]
[New LWP 100879]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bdd     <main+13>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe9a8` and is now `0x71c18690`. `rsi` was `0x7fffffffe998` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bd8` and is now `0x555555562bdd`. The instruction is 5 bytes long (`e8 73 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 36, line 75: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bdd <main+13>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2019
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2019     93824993861657         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be4     <main+20>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2019` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2019`. `rip` was `0x555555562bdd` and is now `0x555555562be4`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 36, line 76: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main+20>:    call   0x5555555660d9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x6d79bbbdf8b45507 7888542646911915271    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be9     <main+25>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3133, 0x0, 0x1284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3133, 0x0, 0x1284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3133, 0x1b31284, 0x1000, 0x30465141}, v2_double = {0x1b3128400003133, 0x3046514100001000}, v16_int8 = {0x33, 0x31, 0x0, 0x0, 0x84, 0x12, 0xb3, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3133, 0x0, 0x1284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3133, 0x1b31284, 0x1000, 0x30465141}, v2_int64 = {0x1b3128400003133, 0x3046514100001000}, uint128 = 0x304651410000100001b3128400003133}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3932, 0x0, 0xf284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3932, 0x0, 0xf284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3932, 0x1b2f284, 0x1000, 0x30465141}, v2_double = {0x1b2f28400003932, 0x3046514100001000}, v16_int8 = {0x32, 0x39, 0x0, 0x0, 0x84, 0xf2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3932, 0x0, 0xf284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3932, 0x1b2f284, 0x1000, 0x30465141}, v2_int64 = {0x1b2f28400003932, 0x3046514100001000}, uint128 = 0x304651410000100001b2f28400003932}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3732, 0x0, 0xd284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3732, 0x0, 0xd284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3732, 0x1b2d284, 0x1000, 0x30465141}, v2_double = {0x1b2d28400003732, 0x3046514100001000}, v16_int8 = {0x32, 0x37, 0x0, 0x0, 0x84, 0xd2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3732, 0x0, 0xd284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3732, 0x1b2d284, 0x1000, 0x30465141}, v2_int64 = {0x1b2d28400003732, 0x3046514100001000}, uint128 = 0x304651410000100001b2d28400003732}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3532, 0x0, 0xb284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3532, 0x0, 0xb284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3532, 0x1b2b284, 0x1000, 0x30465141}, v2_double = {0x1b2b28400003532, 0x3046514100001000}, v16_int8 = {0x32, 0x35, 0x0, 0x0, 0x84, 0xb2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3532, 0x0, 0xb284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3532, 0x1b2b284, 0x1000, 0x30465141}, v2_int64 = {0x1b2b28400003532, 0x3046514100001000}, uint128 = 0x304651410000100001b2b28400003532}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3632, 0x0, 0xc284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3632, 0x0, 0xc284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3632, 0x1b2c284, 0x1000, 0x30465141}, v2_double = {0x1b2c28400003632, 0x3046514100001000}, v16_int8 = {0x32, 0x36, 0x0, 0x0, 0x84, 0xc2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3632, 0x0, 0xc284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3632, 0x1b2c284, 0x1000, 0x30465141}, v2_int64 = {0x1b2c28400003632, 0x3046514100001000}, uint128 = 0x304651410000100001b2c28400003632}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x3832, 0x0, 0xe284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3832, 0x0, 0xe284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3832, 0x1b2e284, 0x1000, 0x30465141}, v2_double = {0x1b2e28400003832, 0x3046514100001000}, v16_int8 = {0x32, 0x38, 0x0, 0x0, 0x84, 0xe2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3832, 0x0, 0xe284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3832, 0x1b2e284, 0x1000, 0x30465141}, v2_int64 = {0x1b2e28400003832, 0x3046514100001000}, uint128 = 0x304651410000100001b2e28400003832}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3033, 0x0, 0x284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3033, 0x0, 0x284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3033, 0x1b30284, 0x1000, 0x30465141}, v2_double = {0x1b3028400003033, 0x3046514100001000}, v16_int8 = {0x33, 0x30, 0x0, 0x0, 0x84, 0x2, 0xb3, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3033, 0x0, 0x284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3033, 0x1b30284, 0x1000, 0x30465141}, v2_int64 = {0x1b3028400003033, 0x3046514100001000}, uint128 = 0x304651410000100001b3028400003033}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_double = {0x1b66284, 0x444e455f3346}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x33, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3346}, uint128 = 0x444e455f33460000000001b66284}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2019` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x6d79bbbdf8b45507`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 f0 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 36, line 77: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main+25>:    lea    rdi,[rip+0x17f43f]        # 0x5555556e202f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x6d79bbbdf8b45507 7888542646911915271    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202f     93824993861679         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf0     <main+32>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202f` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202f`. `rip` was `0x555555562be9` and is now `0x555555562bf0`. The instruction is 7 bytes long (`48 8d 3d 3f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 36, line 78: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main+32>:    call   0x5555555660d9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x6d79bbbdf8b45507 7888542646911915271    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf5     <main+37>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x504c, 0x4454, 0x4143, 0xc9d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x4143, 0xc9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0xc9d64143, 0x1000043a, 0x544f0000}, v2_double = {0xc9d641434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x41, 0xd6, 0xc9, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x4143, 0xc9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0xc9d64143, 0x1000043a, 0x544f0000}, v2_int64 = {0xc9d641434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043ac9d641434454504c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x504c, 0x4454, 0x3843, 0xa9d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3843, 0xa9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0xa9d63843, 0x1000043a, 0x544f0000}, v2_double = {0xa9d638434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x38, 0xd6, 0xa9, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3843, 0xa9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0xa9d63843, 0x1000043a, 0x544f0000}, v2_int64 = {0xa9d638434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043aa9d638434454504c}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x504c, 0x4454, 0x3643, 0x89d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3643, 0x89d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x89d63643, 0x1000043a, 0x544f0000}, v2_double = {0x89d636434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x36, 0xd6, 0x89, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3643, 0x89d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x89d63643, 0x1000043a, 0x544f0000}, v2_int64 = {0x89d636434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a89d636434454504c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x504c, 0x4454, 0x3443, 0x69d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3443, 0x69d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x69d63443, 0x1000043a, 0x544f0000}, v2_double = {0x69d634434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x34, 0xd6, 0x69, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3443, 0x69d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x69d63443, 0x1000043a, 0x544f0000}, v2_int64 = {0x69d634434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a69d634434454504c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x504c, 0x4454, 0x3143, 0x39d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3143, 0x39d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x39d63143, 0x1000043a, 0x544f0000}, v2_double = {0x39d631434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x31, 0xd6, 0x39, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3143, 0x39d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x39d63143, 0x1000043a, 0x544f0000}, v2_int64 = {0x39d631434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a39d631434454504c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x504c, 0x4454, 0x3343, 0x59d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3343, 0x59d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x59d63343, 0x1000043a, 0x544f0000}, v2_double = {0x59d633434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x33, 0xd6, 0x59, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3343, 0x59d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x59d63343, 0x1000043a, 0x544f0000}, v2_int64 = {0x59d633434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a59d633434454504c}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x504c, 0x4454, 0x3543, 0x79d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3543, 0x79d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x79d63543, 0x1000043a, 0x544f0000}, v2_double = {0x79d635434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x35, 0xd6, 0x79, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3543, 0x79d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x79d63543, 0x1000043a, 0x544f0000}, v2_int64 = {0x79d635434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a79d635434454504c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v8_half = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_float = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_double = {0x10000442c9d6, 0x343043474e52574f}, v16_int8 = {0xd6, 0xc9, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x43, 0x30, 0x34}, v8_int16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_int32 = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_int64 = {0x10000442c9d6, 0x343043474e52574f}, uint128 = 0x343043474e52574f000010000442c9d6}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e202f` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf0` and is now `0x555555562bf5`. The instruction is 5 bytes long (`e8 e4 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 36, line 79: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main+37>:    call   0x555555564700 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x6d79bbbdf8b45507 7888542646911915271    cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787be4     93824994540516         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bfa     <main+42>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x7fffbffff8e4` and is now `0x4c415059414c50`. `r10` was `0x0` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787be4`. `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 06 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 36, line 80: `mov rdi, [Wanted]`

*load the name of the picture*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main+42>:    mov    rdi,QWORD PTR [rip+0x17f43f]        # 0x5555556e2040
(gdb) x/8xb 0x5555556e2040
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x6d79bbbdf8b45507 7888542646911915271    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd183313c     140736708423996        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787be4     93824994540516         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x303441545250534f 3473473043023549263    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c01     <main+49>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2040
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2040`. That is the place that we call `Wanted`. It copies 8 bytes from the memory at `[Wanted]` into `rdi`. The number is `0x303441545250534f`. Before, `rdi` held `0x4c415059414c50`. That old number is gone now. The memory at `[Wanted]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x303441545250534f`. `rip` was `0x555555562bfa` and is now `0x555555562c01`. The instruction is 7 bytes long (`48 8b 3d 3f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2040` (`Wanted`): `4f 53 50 52 54 41 34 30`. The lowest byte stands first. Reading does not change them. As a number that is `0x303441545250534f`.

#### Step 10 of 36, line 81: `call Get_Wall`

*get it*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main+49>:    call   0x555555564b17 <Get_Wall>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe750     140737488349008        ss     0x2b               43
* rcx 0x80               128                  * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c06     <main+54>           gs_base 0x0                0
* r8  0x80               128                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_double = {0xc6908ffbfffff, 0x0}, v16_int8 = {0xff, 0xff, 0xbf, 0xff, 0x8, 0x69, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_int64 = {0xc6908ffbfffff, 0x0}, uint128 = 0xc6908ffbfffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2323, 0xff23, 0x2323, 0xff23, 0x2b23, 0xff0f, 0x2323, 0xff23}, v8_half = {0x2323, 0xff23, 0x2323, 0xff23, 0x2b23, 0xff0f, 0x2323, 0xff23}, v4_float = {0xff232323, 0xff232323, 0xff0f2b23, 0xff232323}, v2_double = {0xff232323ff232323, 0xff232323ff0f2b23}, v16_int8 = {0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x2b, 0xf, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0x2323, 0xff23, 0x2323, 0xff23, 0x2b23, 0xff0f, 0x2323, 0xff23}, v4_int32 = {0xff232323, 0xff232323, 0xff0f2b23, 0xff232323}, v2_int64 = {0xff232323ff232323, 0xff232323ff0f2b23}, uint128 = 0xff232323ff0f2b23ff232323ff232323}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x2323, 0xff23, 0x2323, 0xff23, 0x2727, 0xff27, 0x2727, 0xff27}, v8_half = {0x2323, 0xff23, 0x2323, 0xff23, 0x2727, 0xff27, 0x2727, 0xff27}, v4_float = {0xff232323, 0xff232323, 0xff272727, 0xff272727}, v2_double = {0xff232323ff232323, 0xff272727ff272727}, v16_int8 = {0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff, 0x27, 0x27, 0x27, 0xff, 0x27, 0x27, 0x27, 0xff}, v8_int16 = {0x2323, 0xff23, 0x2323, 0xff23, 0x2727, 0xff27, 0x2727, 0xff27}, v4_int32 = {0xff232323, 0xff232323, 0xff272727, 0xff272727}, v2_int64 = {0xff232323ff232323, 0xff272727ff272727}, uint128 = 0xff272727ff272727ff232323ff232323}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23, 0x2323, 0xff23}, v8_half = {0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23, 0x2323, 0xff23}, v4_float = {0xff272727, 0xff272727, 0xff232323, 0xff232323}, v2_double = {0xff272727ff272727, 0xff232323ff232323}, v16_int8 = {0x27, 0x27, 0x27, 0xff, 0x27, 0x27, 0x27, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23, 0x2323, 0xff23}, v4_int32 = {0xff272727, 0xff272727, 0xff232323, 0xff232323}, v2_int64 = {0xff272727ff272727, 0xff232323ff232323}, uint128 = 0xff232323ff232323ff272727ff272727}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x2727, 0xff27, 0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23}, v8_half = {0x2727, 0xff27, 0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23}, v4_float = {0xff272727, 0xff272727, 0xff272727, 0xff232323}, v2_double = {0xff272727ff272727, 0xff232323ff272727}, v16_int8 = {0x27, 0x27, 0x27, 0xff, 0x27, 0x27, 0x27, 0xff, 0x27, 0x27, 0x27, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0x2727, 0xff27, 0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23}, v4_int32 = {0xff272727, 0xff272727, 0xff272727, 0xff232323}, v2_int64 = {0xff272727ff272727, 0xff232323ff272727}, uint128 = 0xff232323ff272727ff272727ff272727}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2323, 0xff23, 0x2727, 0xff27, 0x2323, 0xff23, 0x2727, 0xff27}, v8_half = {0x2323, 0xff23, 0x2727, 0xff27, 0x2323, 0xff23, 0x2727, 0xff27}, v4_float = {0xff232323, 0xff272727, 0xff232323, 0xff272727}, v2_double = {0xff272727ff232323, 0xff272727ff232323}, v16_int8 = {0x23, 0x23, 0x23, 0xff, 0x27, 0x27, 0x27, 0xff, 0x23, 0x23, 0x23, 0xff, 0x27, 0x27, 0x27, 0xff}, v8_int16 = {0x2323, 0xff23, 0x2727, 0xff27, 0x2323, 0xff23, 0x2727, 0xff27}, v4_int32 = {0xff232323, 0xff272727, 0xff232323, 0xff272727}, v2_int64 = {0xff272727ff232323, 0xff272727ff232323}, uint128 = 0xff272727ff232323ff272727ff232323}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23, 0x2323, 0xff23}, v8_half = {0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23, 0x2323, 0xff23}, v4_float = {0xff272727, 0xff272727, 0xff232323, 0xff232323}, v2_double = {0xff272727ff272727, 0xff232323ff232323}, v16_int8 = {0x27, 0x27, 0x27, 0xff, 0x27, 0x27, 0x27, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0x2727, 0xff27, 0x2727, 0xff27, 0x2323, 0xff23, 0x2323, 0xff23}, v4_int32 = {0xff272727, 0xff272727, 0xff232323, 0xff232323}, v2_int64 = {0xff272727ff272727, 0xff232323ff232323}, uint128 = 0xff232323ff232323ff272727ff272727}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x170f, 0xff00, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v8_half = {0x170f, 0xff00, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_float = {0xff00170f, 0xff070f17, 0xff131313, 0xff070f17}, v2_double = {0xff070f17ff00170f, 0xff070f17ff131313}, v16_int8 = {0xf, 0x17, 0x0, 0xff, 0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0x170f, 0xff00, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_int32 = {0xff00170f, 0xff070f17, 0xff131313, 0xff070f17}, v2_int64 = {0xff070f17ff00170f, 0xff070f17ff131313}, uint128 = 0xff070f17ff131313ff070f17ff00170f}
```

- **What:** It calls a function that we did not write: `Get_Wall`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x80`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x555555684da8`. `rdi` was `0x303441545250534f` and is now `0x3`. `r8` was `0x1e0` and is now `0x80`. `r9` was `0x6d79bbbdf8b45507` and is now `0x5555556ad660`. `r10` was `0x7fffd183313c` and is now `0x7fffffffe750`. `r11` was `0x555555787be4` and is now `0x5555579562a0`. `rip` was `0x555555562c01` and is now `0x555555562c06`. The instruction is 5 bytes long (`e8 11 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 36, line 82: `mov ebx, eax`

*keep its number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main+54>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
* rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main+56>           gs_base 0x0                0
  r8  0x80               128                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c06` and is now `0x555555562c08`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 36, line 83: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main+56>:    movups xmm0,XMMWORD PTR [rip+0x17f489]        # 0x5555556e2098
(gdb) x/16xb 0x5555556e2098
0x5555556e2098:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e20a0:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0f     <main+63>           gs_base 0x0                0
  r8  0x80               128                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/16xb 0x5555556e2098
0x5555556e2098:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e20a0:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2098`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0f`. The instruction is 7 bytes long (`0f 10 05 89 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2098` (`Start_Eye`): `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first. Reading does not change them.

#### Step 13 of 36, line 84: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main+63>:    movups XMMWORD PTR [rip+0x33a6de],xmm0        # 0x55555589d2f4
(gdb) x/16xb 0x55555589d2f4
0x55555589d2f4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2fc:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main+70>           gs_base 0x0                0
  r8  0x80               128                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/16xb 0x55555589d2f4
0x55555589d2f4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2fc:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2f4`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c16`. The instruction is 7 bytes long (`0f 11 05 de a6 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2f4` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first.

#### Step 14 of 36, line 85: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main+70>:    call   0x555555565ba0 <Set_View>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c1b
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next>    gs_base 0x0                0
  r8  0x80               128                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c16` and is now `0x555555562c1b`. The instruction is 5 bytes long (`e8 85 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 36, line 87: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next>:    call   0x555555564e75 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6e0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6e0, 0x7ffff4dbe82f}, v16_int8 = {0xe0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6e0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6e0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6e0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x80` and is now `0x2`. `rsi` was `0x555555684da8` and is now `0x1`. `rdi` was `0x3` and is now `0x7fffebd4d3ac`. `r8` was `0x80` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x7fffffffe750` and is now `0x7fffffffe680`. `r11` was `0x5555579562a0` and is now `0x1`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`e8 55 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 36, line 88: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c22     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c22`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 36, line 89: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Next+7>:    je     0x555555562c5e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c24     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c24`. The instruction is 2 bytes long (`74 3a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 36, line 90: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Next+9>:    call   0x555555565f9e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+14>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_double = {0x3f708fee3eaf1d6c, 0x8000000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0x8000000000000000}, uint128 = 0x80000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2ccccfd}, v2_double = {0x8000000080000000, 0xc2ccccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0xcc, 0xc2}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2ccccfd}, v2_int64 = {0x8000000080000000, 0xc2ccccfd3fccccfd}, uint128 = 0xc2ccccfd3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x8fb6, 0x3f70, 0x1d43, 0xbeaf, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x8fb6, 0x3f70, 0x1d43, 0xbeaf, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3f708fb6, 0xbeaf1d43, 0x0, 0x80000000}, v2_double = {0xbeaf1d433f708fb6, 0x8000000000000000}, v16_int8 = {0xb6, 0x8f, 0x70, 0x3f, 0x43, 0x1d, 0xaf, 0xbe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x8fb6, 0x3f70, 0x1d43, 0xbeaf, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3f708fb6, 0xbeaf1d43, 0x0, 0x80000000}, v2_int64 = {0xbeaf1d433f708fb6, 0x8000000000000000}, uint128 = 0x8000000000000000beaf1d433f708fb6}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x7fffebd4d3ac` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579562a0`. `rip` was `0x555555562c24` and is now `0x555555562c29`. The instruction is 5 bytes long (`e8 75 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 36, line 91: `lea rdi, [Corners]`

*load address of the shape*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+14>:    lea    rdi,[rip+0x39a778]        # 0x5555558fd3a8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+21>   gs_base 0x0                0
  r8  0xb44              2884                 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555558fd3a8` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffebd32010` and is now `0x5555558fd3a8`. `rip` was `0x555555562c29` and is now `0x555555562c30`. The instruction is 7 bytes long (`48 8d 3d 78 a7 39 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 36, line 92: `lea rsi, [My_Wall]`

*load address of our wall*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+21>:    lea    rsi,[rip+0x17f411]        # 0x5555556e2048
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
  rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c37     <main.main_Next+28>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2048` goes into `rsi`. This is the address of `My_Wall`.
- **Registers:**  `rsi` was `0xb44` and is now `0x5555556e2048`. `rip` was `0x555555562c30` and is now `0x555555562c37`. The instruction is 7 bytes long (`48 8d 35 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 36, line 93: `mov edx, 4*Corner_size`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x555555562c37 <main.main_Next+28>:    mov    edx,0x50
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
  rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3c     <main.main_Next+33>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 80 (in hex `0x50`) into `edx`. That fills 4 bytes. Before, `edx` held `0xf47a32cd`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff47a32cd` and is now `0x50`. `rip` was `0x555555562c37` and is now `0x555555562c3c`. The instruction is 5 bytes long (`ba 50 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 36, line 94: `call memcpy wrt ..plt`

*copy all four corners*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Next+33>:    call   0x55555555c990 <memcpy@plt>
(gdb) nexti
(gdb) info registers
* rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
  rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c41     <main.main_Next+38>   gs_base 0x0                0
  r8  0xb44              2884                 * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_double = {0x43160000c2c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0xc2, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_int64 = {0x43160000c2c80000, 0x0}, uint128 = 0x43160000c2c80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_float = {0x0, 0x0, 0x43160000, 0x43160000}, v2_double = {0x0, 0x4316000043160000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_int32 = {0x0, 0x0, 0x43160000, 0x43160000}, v2_int64 = {0x0, 0x4316000043160000}, uint128 = 0x43160000431600000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x4316}, v8_half = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x4316}, v4_float = {0x43000000, 0x3f800000, 0x0, 0x43160000}, v2_double = {0x3f80000043000000, 0x4316000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x4300, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x4316}, v4_int32 = {0x43000000, 0x3f800000, 0x0, 0x43160000}, v2_int64 = {0x3f80000043000000, 0x4316000000000000}, uint128 = 0x43160000000000003f80000043000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x4300}, v8_half = {0x0, 0x3f80, 0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x4300}, v4_float = {0x3f800000, 0xc2c80000, 0x43160000, 0x43000000}, v2_double = {0xc2c800003f800000, 0x4300000043160000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0xc8, 0xc2, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x0, 0x43}, v8_int16 = {0x0, 0x3f80, 0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x4300}, v4_int32 = {0x3f800000, 0xc2c80000, 0x43160000, 0x43000000}, v2_int64 = {0xc2c800003f800000, 0x4300000043160000}, uint128 = 0x4300000043160000c2c800003f800000}
```

- **What:** It calls a function that we did not write: `memcpy wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x5555558fd3a8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5555558fd3a8`. `rip` was `0x555555562c3c` and is now `0x555555562c41`. The instruction is 5 bytes long (`e8 4f 9d ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 36, line 95: `mov edi, ebx`

*load the number of the picture*

```text
(gdb) x/i $rip
=> 0x555555562c41 <main.main_Next+38>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c43     <main.main_Next+40>   gs_base 0x0                0
  r8  0xb44              2884                 * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `1`. Before, `edi` held `0x558fd3a8`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555558fd3a8` and is now `0x1`. `rip` was `0x555555562c41` and is now `0x555555562c43`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 36, line 96: `mov esi, 4`

*four corners*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Next+40>:    mov    esi,0x4
(gdb) stepi
(gdb) info registers
  rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c48     <main.main_Next+45>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It puts the number `4` into `esi`. That fills 4 bytes. Before, `esi` held `0x556e2048`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5555556e2048` and is now `0x4`. `rip` was `0x555555562c43` and is now `0x555555562c48`. The instruction is 5 bytes long (`be 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 36, line 97: `mov edx, 255`

*full light*

```text
(gdb) x/i $rip
=> 0x555555562c48 <main.main_Next+45>:    mov    edx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0xff               255                    r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c4d     <main.main_Next+50>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 255 (in hex `0xff`) into `edx`. That fills 4 bytes. Before, `edx` held 80 (in hex `0x50`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x50` and is now `0xff`. `rip` was `0x555555562c48` and is now `0x555555562c4d`. The instruction is 5 bytes long (`ba ff 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 36, line 98: `call Draw_Shape`

*draw the wall*

```text
(gdb) x/i $rip
=> 0x555555562c4d <main.main_Next+50>:    call   0x555555566218 <Draw_Shape>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x5555558fd3a8     93824996070312         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c52     <main.main_Next+55>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216       * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43160000, 0x0, 0x0, 0x0}, v2_double = {0x43160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43160000, 0x0, 0x0, 0x0}, v2_int64 = {0x43160000, 0x0}, uint128 = 0x43160000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Draw_Shape`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555558fd3a8` and is now `0x555555905ee8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0xff` and is now `0x555555905ee8`. `rsi` was `0x4` and is now `0x555558043450`. `rdi` was `0x1` and is now `0x555558043450`. `r8` was `0xb44` and is now `0x5555580a4d10`. `r10` was `0x7fffffffe680` and is now `0x5555558fd3a8`. `rip` was `0x555555562c4d` and is now `0x555555562c52`. The instruction is 5 bytes long (`e8 c6 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 36, line 99: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Next+55>:    call   0x555555565fea <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c57     <main.main_Next+60>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x5a48, 0xae46, 0x2, 0x0, 0x7900, 0x44, 0xc800, 0xfe2a}, v8_half = {0x5a48, 0xae46, 0x2, 0x0, 0x7900, 0x44, 0xc800, 0xfe2a}, v4_float = {0xae465a48, 0x2, 0x447900, 0xfe2ac800}, v2_double = {0x2ae465a48, 0xfe2ac80000447900}, v16_int8 = {0x48, 0x5a, 0x46, 0xae, 0x2, 0x0, 0x0, 0x0, 0x0, 0x79, 0x44, 0x0, 0x0, 0xc8, 0x2a, 0xfe}, v8_int16 = {0x5a48, 0xae46, 0x2, 0x0, 0x7900, 0x44, 0xc800, 0xfe2a}, v4_int32 = {0xae465a48, 0x2, 0x447900, 0xfe2ac800}, v2_int64 = {0x2ae465a48, 0xfe2ac80000447900}, uint128 = 0xfe2ac8000044790000000002ae465a48}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_double = {0x3f708fee3eaf1d6c, 0x8000000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0x8000000000000000}, uint128 = 0x80000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_double = {0x0, 0xc2ccccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0xcc, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_int64 = {0x0, 0xc2ccccfd3fccccfd}, uint128 = 0xc2ccccfd3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xef4f, 0x30e7, 0xd4ba, 0x1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef4f, 0x30e7, 0xd4ba, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x30e7ef4f, 0x1d4ba, 0x0, 0x0}, v2_double = {0x1d4ba30e7ef4f, 0x0}, v16_int8 = {0x4f, 0xef, 0xe7, 0x30, 0xba, 0xd4, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xef4f, 0x30e7, 0xd4ba, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x30e7ef4f, 0x1d4ba, 0x0, 0x0}, v2_int64 = {0x1d4ba30e7ef4f, 0x0}, uint128 = 0x1d4ba30e7ef4f}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xc380, 0xffdd, 0x4478, 0x0, 0x980, 0x15, 0xd56d, 0xffff}, v8_half = {0xc380, 0xffdd, 0x4478, 0x0, 0x980, 0x15, 0xd56d, 0xffff}, v4_float = {0xffddc380, 0x4478, 0x150980, 0xffffd56d}, v2_double = {0x4478ffddc380, 0xffffd56d00150980}, v16_int8 = {0x80, 0xc3, 0xdd, 0xff, 0x78, 0x44, 0x0, 0x0, 0x80, 0x9, 0x15, 0x0, 0x6d, 0xd5, 0xff, 0xff}, v8_int16 = {0xc380, 0xffdd, 0x4478, 0x0, 0x980, 0x15, 0xd56d, 0xffff}, v4_int32 = {0xffddc380, 0x4478, 0x150980, 0xffffd56d}, v2_int64 = {0x4478ffddc380, 0xffffd56d00150980}, uint128 = 0xffffd56d0015098000004478ffddc380}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0x0, 0x9a00, 0xffe5, 0xed00, 0xffd5, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x9a00, 0xffe5, 0xed00, 0xffd5, 0x0, 0x0}, v4_float = {0x0, 0xffe59a00, 0xffd5ed00, 0x0}, v2_double = {0xffe59a0000000000, 0xffd5ed00}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x9a, 0xe5, 0xff, 0x0, 0xed, 0xd5, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x9a00, 0xffe5, 0xed00, 0xffd5, 0x0, 0x0}, v4_int32 = {0x0, 0xffe59a00, 0xffd5ed00, 0x0}, v2_int64 = {0xffe59a0000000000, 0xffd5ed00}, uint128 = 0xffd5ed00ffe59a0000000000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xef4f, 0x30e7, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef4f, 0x30e7, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x30e7ef4f, 0x2, 0x0, 0x0}, v2_double = {0x230e7ef4f, 0x0}, v16_int8 = {0x4f, 0xef, 0xe7, 0x30, 0x2, 0x0 <repeats 11 times>}, v8_int16 = {0xef4f, 0x30e7, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x30e7ef4f, 0x2, 0x0, 0x0}, v2_int64 = {0x230e7ef4f, 0x0}, uint128 = 0x230e7ef4f}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x8eb0, 0xcfaa, 0xd4b7, 0x1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8eb0, 0xcfaa, 0xd4b7, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcfaa8eb0, 0x1d4b7, 0x0, 0x0}, v2_double = {0x1d4b7cfaa8eb0, 0x0}, v16_int8 = {0xb0, 0x8e, 0xaa, 0xcf, 0xb7, 0xd4, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8eb0, 0xcfaa, 0xd4b7, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcfaa8eb0, 0x1d4b7, 0x0, 0x0}, v2_int64 = {0x1d4b7cfaa8eb0, 0x0}, uint128 = 0x1d4b7cfaa8eb0}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x4479, 0x0, 0x0, 0x0, 0xd56d, 0xffff}, v8_half = {0x0, 0x0, 0x4479, 0x0, 0x0, 0x0, 0xd56d, 0xffff}, v4_float = {0x0, 0x4479, 0x0, 0xffffd56d}, v2_double = {0x447900000000, 0xffffd56d00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x79, 0x44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x6d, 0xd5, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x4479, 0x0, 0x0, 0x0, 0xd56d, 0xffff}, v4_int32 = {0x0, 0x4479, 0x0, 0xffffd56d}, v2_int64 = {0x447900000000, 0xffffd56d00000000}, uint128 = 0xffffd56d000000000000447900000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2, 0x2, 0x0, 0x0}, v2_double = {0x200000002, 0x0}, v16_int8 = {0x2, 0x0, 0x0, 0x0, 0x2, 0x0 <repeats 11 times>}, v8_int16 = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2, 0x2, 0x0, 0x0}, v2_int64 = {0x200000002, 0x0}, uint128 = 0x200000002}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ee8` and is now `0x7ffff47a32cd`. `rsi` was `0x555558043450` and is now `0xb44`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd3a8` and is now `0x7fffebddc1c8`. `rip` was `0x555555562c52` and is now `0x555555562c57`. The instruction is 5 bytes long (`e8 93 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 36, line 100: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+60>:    call   0x555555564eb4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18a04            100868               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c5c     <main.main_Next+65>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe388, 0xb8df, 0xa7a3, 0x3ff9, 0x90ff, 0x7b53, 0x13de, 0x400a}, v8_half = {0xe388, 0xb8df, 0xa7a3, 0x3ff9, 0x90ff, 0x7b53, 0x13de, 0x400a}, v4_float = {0xb8dfe388, 0x3ff9a7a3, 0x7b5390ff, 0x400a13de}, v2_double = {0x3ff9a7a3b8dfe388, 0x400a13de7b5390ff}, v16_int8 = {0x88, 0xe3, 0xdf, 0xb8, 0xa3, 0xa7, 0xf9, 0x3f, 0xff, 0x90, 0x53, 0x7b, 0xde, 0x13, 0xa, 0x40}, v8_int16 = {0xe388, 0xb8df, 0xa7a3, 0x3ff9, 0x90ff, 0x7b53, 0x13de, 0x400a}, v4_int32 = {0xb8dfe388, 0x3ff9a7a3, 0x7b5390ff, 0x400a13de}, v2_int64 = {0x3ff9a7a3b8dfe388, 0x400a13de7b5390ff}, uint128 = 0x400a13de7b5390ff3ff9a7a3b8dfe388}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x90ff, 0x7b53, 0x13de, 0x400a, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x90ff, 0x7b53, 0x13de, 0x400a, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x7b5390ff, 0x400a13de, 0x0, 0x0}, v2_double = {0x400a13de7b5390ff, 0x0}, v16_int8 = {0xff, 0x90, 0x53, 0x7b, 0xde, 0x13, 0xa, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x90ff, 0x7b53, 0x13de, 0x400a, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x7b5390ff, 0x400a13de, 0x0, 0x0}, v2_int64 = {0x400a13de7b5390ff, 0x0}, uint128 = 0x400a13de7b5390ff}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xd18, 0xd181, 0x1810, 0x810d, 0x10d1, 0xd18, 0xd181, 0x1810}, v8_half = {0xd18, 0xd181, 0x1810, 0x810d, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_float = {0xd1810d18, 0x810d1810, 0xd1810d1, 0x1810d181}, v2_double = {0x810d1810d1810d18, 0x1810d1810d1810d1}, v16_int8 = {0x18, 0xd, 0x81, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18}, v8_int16 = {0xd18, 0xd181, 0x1810, 0x810d, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_int32 = {0xd1810d18, 0x810d1810, 0xd1810d1, 0x1810d181}, v2_int64 = {0x810d1810d1810d18, 0x1810d1810d1810d1}, uint128 = 0x1810d1810d1810d1810d1810d1810d18}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x434, 0x4346, 0x3460, 0x4604, 0x6043, 0x8584, 0x68c0, 0x7003}, v8_half = {0x434, 0x4346, 0x3460, 0x4604, 0x6043, 0x8584, 0x68c0, 0x7003}, v4_float = {0x43460434, 0x46043460, 0x85846043, 0x700368c0}, v2_double = {0x4604346043460434, 0x700368c085846043}, v16_int8 = {0x34, 0x4, 0x46, 0x43, 0x60, 0x34, 0x4, 0x46, 0x43, 0x60, 0x84, 0x85, 0xc0, 0x68, 0x3, 0x70}, v8_int16 = {0x434, 0x4346, 0x3460, 0x4604, 0x6043, 0x8584, 0x68c0, 0x7003}, v4_int32 = {0x43460434, 0x46043460, 0x85846043, 0x700368c0}, v2_int64 = {0x4604346043460434, 0x700368c085846043}, uint128 = 0x700368c0858460434604346043460434}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6d1, 0x68e0, 0x181a, 0x810d, 0x10d1, 0xd18, 0xd181, 0x1810}, v8_half = {0x6d1, 0x68e0, 0x181a, 0x810d, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_float = {0x68e006d1, 0x810d181a, 0xd1810d1, 0x1810d181}, v2_double = {0x810d181a68e006d1, 0x1810d1810d1810d1}, v16_int8 = {0xd1, 0x6, 0xe0, 0x68, 0x1a, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18}, v8_int16 = {0x6d1, 0x68e0, 0x181a, 0x810d, 0x10d1, 0xd18, 0xd181, 0x1810}, v4_int32 = {0x68e006d1, 0x810d181a, 0xd1810d1, 0x1810d181}, v2_int64 = {0x810d181a68e006d1, 0x1810d1810d1810d1}, uint128 = 0x1810d1810d1810d1810d181a68e006d1}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18a04`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c57` and is now `0x555555562c5c`. The instruction is 5 bytes long (`e8 58 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 36, line 101: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Next+65>:    jmp    0x555555562c1b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18a04            100868                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c5c` and is now `0x555555562c1b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 36, line 87: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next>:    call   0x555555564e75 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x18a04            100868                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`e8 55 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 36, line 88: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x18a04            100868                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c22     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c22`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 36, line 89: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Next+7>:    je     0x555555562c5e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x18a04            100868                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c5e     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c5e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 36, line 103: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Close>:    call   0x555555564ec2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c63
(gdb) continue
[LWP 100878 exited]
[LWP 100877 exited]
[LWP 100876 exited]
[LWP 100875 exited]
[LWP 100874 exited]
[LWP 100873 exited]
[LWP 100872 exited]
[LWP 100871 exited]
[LWP 100879 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c63     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe63c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe63c, 0x0}, v16_int8 = {0x3c, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe63c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe63c, 0x0}, uint128 = 0x7fffffffe63c}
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
- **Registers:**  `rcx` was `0x18a04` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928aa0`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c5e` and is now `0x555555562c63`. The instruction is 5 bytes long (`e8 5f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 36, line 105: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c63 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c65     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c63` and is now `0x555555562c65`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 36, line 106: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555562c66     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe998    0x00000001ffffe9a8
0x7fffffffe888:    0x0000555555562bd0    0x00007fffffffe8c0
0x7fffffffe898:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe860` becomes `0x7fffffffe868`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x555555562c65` and is now `0x555555562c66`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe860`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 36 of 36, line 107: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
0x7fffffffe8a0:    0x0000000000000000    0x2e31ed709a22d395
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x555555562c66` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `tiles.asm`: the source code

```nasm
;
; FILE: tiles.asm
;
; DESCRIPTION:
; Solution: the same picture four times.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Corners                                                  ; corners of the shape to draw
extern Draw_Shape                                               ; draws the shape in Corners
extern Eye                                                      ; where the player looks from
extern Get_Wall                                                 ; gets a picture for walls
extern Load_Colors                                              ; loads the 256 colors of the game
extern memcpy                                                   ; copies bytes
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Stop_View                                                ; goes back to flat drawing

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "One wall", 0                                       ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
  align     8                                                   ; begin at a multiple of 8
Wanted:
  dq        "OSPRTA40"                                          ; name of the picture
My_Wall:
  dd        -100.0, 150.0, 0.0, 0.0, 2.0                        ; corner 0, at the bottom left
  dd        -100.0, 150.0, 128.0, 0.0, 0.0                      ; corner 1, at the top left
  dd        150.0, 150.0, 128.0, 2.0, 0.0                       ; corner 2, at the top right
  dd        150.0, 150.0, 0.0, 2.0, 2.0                         ; corner 3, at the bottom right
Start_Eye:
  dd        0.0, 0.0, 64.0                                      ; X, Y and height
  dd        70.0                                                ; degrees where it looks

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Draws a single wall.
;
; @details Numbers above 1 repeat the picture.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  call      Load_Colors                                         ; load the colors
  mov       rdi, [Wanted]                                       ; load the name of the picture
  call      Get_Wall                                            ; get it
  mov       ebx, eax                                            ; keep its number
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
  call      Set_View                                            ; make the three arrows
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Start_View                                          ; now corners are places on the map
  lea       rdi, [Corners]                                      ; load address of the shape
  lea       rsi, [My_Wall]                                      ; load address of our wall
  mov       edx, 4*Corner_size                                  ; load the number of bytes
  call      memcpy wrt ..plt                                    ; copy all four corners
  mov       edi, ebx                                            ; load the number of the picture
  mov       esi, 4                                              ; four corners
  mov       edx, 255                                            ; full light
  call      Draw_Shape                                          ; draw the wall
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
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

Every line in words:

| **Line** | **Code**                                                  | **What it does**                                             |
| -------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| 12       | `default rel`                                             | It tells NASM to write addresses as distances from `rip`. The program then works at any place in memory. |
| 14       | `%include "engine.inc"`                                   | It puts the text of the file "engine.inc" here, as if you had typed it. |
| 16       | `extern Add_Wad`                                          | `Add_Wad` is not in this file. The linker finds it in another file. |
| 17       | `extern Close_Screen`                                     | `Close_Screen` is not in this file. The linker finds it in another file. |
| 18       | `extern Corners`                                          | `Corners` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Shape`                                       | `Draw_Shape` is not in this file. The linker finds it in another file. |
| 20       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 21       | `extern Get_Wall`                                         | `Get_Wall` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern memcpy`                                           | `memcpy` is not in this file. The linker finds it in a library. |
| 24       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 25       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 27       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 29       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 31       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 37       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 39       | `db "One wall", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 41       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 43       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 45       | `Wanted:`                                                 | A name for the memory that follows. In the code, `Wanted` is the address of its first byte, and `[Wanted]` is what lies there. |
| 46       | `dq "OSPRTA40"`                                           | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 47       | `My_Wall:`                                                | A name for the memory that follows. In the code, `My_Wall` is the address of its first byte, and `[My_Wall]` is what lies there. |
| 48       | `dd -100.0, 150.0, 0.0, 0.0, 2.0`                         | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 49       | `dd -100.0, 150.0, 128.0, 0.0, 0.0`                       | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 50       | `dd 150.0, 150.0, 128.0, 2.0, 0.0`                        | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 51       | `dd 150.0, 150.0, 0.0, 2.0, 2.0`                          | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 52       | `Start_Eye:`                                              | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 53       | `dd 0.0, 0.0, 64.0`                                       | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 54       | `dd 70.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 70       | `main:`                                                   | The function `main` begins here. What it does: Draws a single wall. |
| 71       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 72       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 73       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 75       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 76       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 77       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 78       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 79       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 80       | `mov rdi, [Wanted]`                                       | It goes to the memory at the place that is called `Wanted`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 81       | `call Get_Wall`                                           | It calls the function `Get_Wall`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Get_Wall`. When `Get_Wall` is done, its `ret` comes back to the next line. What `Get_Wall` does: Gets a picture for walls. |
| 82       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 83       | `movups xmm0, [Start_Eye]`                                | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 84       | `movups [Eye], xmm0`                                      | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 85       | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 86       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 87       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 88       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 89       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 90       | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 91       | `lea rdi, [Corners]`                                      | It works out the address of `Corners` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 92       | `lea rsi, [My_Wall]`                                      | It works out the address of `My_Wall` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `mov edx, 4*Corner_size`                                  | It puts the number `4*Corner_size` into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 94       | `call memcpy wrt ..plt`                                   | It calls the function `memcpy`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `memcpy`. When `memcpy` is done, its `ret` comes back to the next line. What `memcpy` does: copies bytes. The words `wrt ..plt` let the linker find it in a library. |
| 95       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 96       | `mov esi, 4`                                              | It puts the number 4 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 97       | `mov edx, 255`                                            | It puts the number 255 into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 98       | `call Draw_Shape`                                         | It calls the function `Draw_Shape`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Shape`. When `Draw_Shape` is done, its `ret` comes back to the next line. What `Draw_Shape` does: Draws the shape in Corners. |
| 99       | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 100      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 101      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 102      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 103      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 104      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `tiles` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK081
$ ../engine/build.sh tiles
Built: tiles
$ gdb -q ./tiles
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
$ ./step.sh 81 tiles
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 36, line 72: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe868` becomes `0x7fffffffe860`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe860`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 36, line 73: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    lea    rdi,[rip+0x17f438]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9a8     140737488349608        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x7fffffffe998     140737488349592        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd8     <main+8>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd1` and is now `0x555555562bd8`. The instruction is 7 bytes long (`48 8d 3d 38 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 36, line 74: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <main+8>:    call   0x555555564e50 <Open_Screen>
(gdb) nexti
[New LWP 100988]
[New LWP 100989]
[New LWP 100990]
[New LWP 100991]
[New LWP 100992]
[New LWP 100993]
[New LWP 100994]
[New LWP 100995]
[New LWP 100996]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bdd     <main+13>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe9a8` and is now `0x71c18690`. `rsi` was `0x7fffffffe998` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562bd8` and is now `0x555555562bdd`. The instruction is 5 bytes long (`e8 73 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 36, line 75: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bdd <main+13>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2019
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2019     93824993861657         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be4     <main+20>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2019` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2019`. `rip` was `0x555555562bdd` and is now `0x555555562be4`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 36, line 76: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main+20>:    call   0x5555555660d9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xa176412fd3328200 -6812185712688725504   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffcab03431     140736593933361        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be9     <main+25>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x5f34, 0x31, 0x3284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v8_half = {0x5f34, 0x31, 0x3284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_float = {0x315f34, 0x1b63284, 0x1000, 0x524c4653}, v2_double = {0x1b6328400315f34, 0x524c465300001000}, v16_int8 = {0x34, 0x5f, 0x31, 0x0, 0x84, 0x32, 0xb6, 0x1, 0x0, 0x10, 0x0, 0x0, 0x53, 0x46, 0x4c, 0x52}, v8_int16 = {0x5f34, 0x31, 0x3284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_int32 = {0x315f34, 0x1b63284, 0x1000, 0x524c4653}, v2_int64 = {0x1b6328400315f34, 0x524c465300001000}, uint128 = 0x524c46530000100001b6328400315f34}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x5f35, 0x31, 0x5284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v8_half = {0x5f35, 0x31, 0x5284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_float = {0x315f35, 0x1b65284, 0x1000, 0x524c4653}, v2_double = {0x1b6528400315f35, 0x524c465300001000}, v16_int8 = {0x35, 0x5f, 0x31, 0x0, 0x84, 0x52, 0xb6, 0x1, 0x0, 0x10, 0x0, 0x0, 0x53, 0x46, 0x4c, 0x52}, v8_int16 = {0x5f35, 0x31, 0x5284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c}, v4_int32 = {0x315f35, 0x1b65284, 0x1000, 0x524c4653}, v2_int64 = {0x1b6528400315f35, 0x524c465300001000}, uint128 = 0x524c46530000100001b6528400315f35}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x535f}, v8_half = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x535f}, v4_float = {0x444e, 0x1b66284, 0x0, 0x535f3246}, v2_double = {0x1b662840000444e, 0x535f324600000000}, v16_int8 = {0x4e, 0x44, 0x0, 0x0, 0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x32, 0x5f, 0x53}, v8_int16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x535f}, v4_int32 = {0x444e, 0x1b66284, 0x0, 0x535f3246}, v2_int64 = {0x1b662840000444e, 0x535f324600000000}, uint128 = 0x535f32460000000001b662840000444e}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x535f}, v8_half = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x535f}, v4_float = {0x444e, 0x1b66284, 0x0, 0x535f3346}, v2_double = {0x1b662840000444e, 0x535f334600000000}, v16_int8 = {0x4e, 0x44, 0x0, 0x0, 0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x33, 0x5f, 0x53}, v8_int16 = {0x444e, 0x0, 0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x535f}, v4_int32 = {0x444e, 0x1b66284, 0x0, 0x535f3346}, v2_int64 = {0x1b662840000444e, 0x535f334600000000}, uint128 = 0x535f33460000000001b662840000444e}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_double = {0x1b66284, 0x444e455f3346}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x33, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3346}, uint128 = 0x444e455f33460000000001b66284}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3246, 0x444e}, v2_double = {0x1b66284, 0x444e455f3246}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x32, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3246, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3246, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3246}, uint128 = 0x444e455f32460000000001b66284}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3146, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3146, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3146, 0x444e}, v2_double = {0x1b66284, 0x444e455f3146}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x31, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3146, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3146, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3146}, uint128 = 0x444e455f31460000000001b66284}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x4284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c, 0x5f35, 0x31}, v8_half = {0x4284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c, 0x5f35, 0x31}, v4_float = {0x1b64284, 0x1000, 0x524c4653, 0x315f35}, v2_double = {0x100001b64284, 0x315f35524c4653}, v16_int8 = {0x84, 0x42, 0xb6, 0x1, 0x0, 0x10, 0x0, 0x0, 0x53, 0x46, 0x4c, 0x52, 0x35, 0x5f, 0x31, 0x0}, v8_int16 = {0x4284, 0x1b6, 0x1000, 0x0, 0x4653, 0x524c, 0x5f35, 0x31}, v4_int32 = {0x1b64284, 0x1000, 0x524c4653, 0x315f35}, v2_int64 = {0x100001b64284, 0x315f35524c4653}, uint128 = 0x315f35524c46530000100001b64284}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2019` and is now `0x7fffcab03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0xa176412fd3328200`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562be4` and is now `0x555555562be9`. The instruction is 5 bytes long (`e8 f0 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 36, line 77: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main+25>:    lea    rdi,[rip+0x17f43f]        # 0x5555556e202f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xa176412fd3328200 -6812185712688725504   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202f     93824993861679         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf0     <main+32>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202f` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffcab03431` and is now `0x5555556e202f`. `rip` was `0x555555562be9` and is now `0x555555562bf0`. The instruction is 7 bytes long (`48 8d 3d 3f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 36, line 78: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf0 <main+32>:    call   0x5555555660d9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xa176412fd3328200 -6812185712688725504   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbbfff8e4     140736347502820        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf5     <main+37>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x4e52, 0x4147, 0x3133, 0x29d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4147, 0x3133, 0x29d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x41474e52, 0x29d63133, 0x10000442, 0x574f0000}, v2_double = {0x29d6313341474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x41, 0x33, 0x31, 0xd6, 0x29, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4147, 0x3133, 0x29d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x41474e52, 0x29d63133, 0x10000442, 0x574f0000}, v2_int64 = {0x29d6313341474e52, 0x574f000010000442}, uint128 = 0x574f00001000044229d6313341474e52}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4e52, 0x4147, 0x3333, 0x49d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4147, 0x3333, 0x49d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x41474e52, 0x49d63333, 0x10000442, 0x574f0000}, v2_double = {0x49d6333341474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x41, 0x33, 0x33, 0xd6, 0x49, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4147, 0x3333, 0x49d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x41474e52, 0x49d63333, 0x10000442, 0x574f0000}, v2_int64 = {0x49d6333341474e52, 0x574f000010000442}, uint128 = 0x574f00001000044249d6333341474e52}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x4e52, 0x4247, 0x3130, 0x69d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4247, 0x3130, 0x69d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x42474e52, 0x69d63130, 0x10000442, 0x574f0000}, v2_double = {0x69d6313042474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x42, 0x30, 0x31, 0xd6, 0x69, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4247, 0x3130, 0x69d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x42474e52, 0x69d63130, 0x10000442, 0x574f0000}, v2_int64 = {0x69d6313042474e52, 0x574f000010000442}, uint128 = 0x574f00001000044269d6313042474e52}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4e52, 0x4247, 0x3434, 0x89d6, 0x442, 0x1000, 0x0, 0x574f}, v8_half = {0x4e52, 0x4247, 0x3434, 0x89d6, 0x442, 0x1000, 0x0, 0x574f}, v4_float = {0x42474e52, 0x89d63434, 0x10000442, 0x574f0000}, v2_double = {0x89d6343442474e52, 0x574f000010000442}, v16_int8 = {0x52, 0x4e, 0x47, 0x42, 0x34, 0x34, 0xd6, 0x89, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57}, v8_int16 = {0x4e52, 0x4247, 0x3434, 0x89d6, 0x442, 0x1000, 0x0, 0x574f}, v4_int32 = {0x42474e52, 0x89d63434, 0x10000442, 0x574f0000}, v2_int64 = {0x89d6343442474e52, 0x574f000010000442}, uint128 = 0x574f00001000044289d6343442474e52}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v8_half = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_float = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_double = {0x10000442c9d6, 0x343043474e52574f}, v16_int8 = {0xd6, 0xc9, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x43, 0x30, 0x34}, v8_int16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_int32 = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_int64 = {0x10000442c9d6, 0x343043474e52574f}, uint128 = 0x343043474e52574f000010000442c9d6}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xa9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3230}, v8_half = {0xa9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3230}, v4_float = {0x442a9d6, 0x1000, 0x4e52574f, 0x32304347}, v2_double = {0x10000442a9d6, 0x323043474e52574f}, v16_int8 = {0xd6, 0xa9, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x43, 0x30, 0x32}, v8_int16 = {0xa9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3230}, v4_int32 = {0x442a9d6, 0x1000, 0x4e52574f, 0x32304347}, v2_int64 = {0x10000442a9d6, 0x323043474e52574f}, uint128 = 0x323043474e52574f000010000442a9d6}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x89d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3333}, v8_half = {0x89d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3333}, v4_float = {0x44289d6, 0x1000, 0x4e52574f, 0x33334247}, v2_double = {0x1000044289d6, 0x333342474e52574f}, v16_int8 = {0xd6, 0x89, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x42, 0x33, 0x33}, v8_int16 = {0x89d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3333}, v4_int32 = {0x44289d6, 0x1000, 0x4e52574f, 0x33334247}, v2_int64 = {0x1000044289d6, 0x333342474e52574f}, uint128 = 0x333342474e52574f00001000044289d6}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x69d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3230}, v8_half = {0x69d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3230}, v4_float = {0x44269d6, 0x1000, 0x4e52574f, 0x32304247}, v2_double = {0x1000044269d6, 0x323042474e52574f}, v16_int8 = {0xd6, 0x69, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x42, 0x30, 0x32}, v8_int16 = {0x69d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4247, 0x3230}, v4_int32 = {0x44269d6, 0x1000, 0x4e52574f, 0x32304247}, v2_int64 = {0x1000044269d6, 0x323042474e52574f}, uint128 = 0x323042474e52574f00001000044269d6}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e202f` and is now `0x7fffbbfff8e4`. `rip` was `0x555555562bf0` and is now `0x555555562bf5`. The instruction is 5 bytes long (`e8 e4 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 36, line 79: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562bf5 <main+37>:    call   0x555555564700 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xa176412fd3328200 -6812185712688725504   cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffc983313c     140736574206268        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787be4     93824994540516         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bfa     <main+42>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x7fffbbfff8e4` and is now `0x4c415059414c50`. `r10` was `0x0` and is now `0x7fffc983313c`. `r11` was `0x0` and is now `0x555555787be4`. `rip` was `0x555555562bf5` and is now `0x555555562bfa`. The instruction is 5 bytes long (`e8 06 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 36, line 80: `mov rdi, [Wanted]`

*load the name of the picture*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main+42>:    mov    rdi,QWORD PTR [rip+0x17f43f]        # 0x5555556e2040
(gdb) x/8xb 0x5555556e2040
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xa176412fd3328200 -6812185712688725504   cs     0x33               51
  rbx 0x0                0                      r10 0x7fffc983313c     140736574206268        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787be4     93824994540516         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x303441545250534f 3473473043023549263    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c01     <main+49>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2040
0x5555556e2040:    0x4f    0x53    0x50    0x52    0x54    0x41    0x34    0x30
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2040`. That is the place that we call `Wanted`. It copies 8 bytes from the memory at `[Wanted]` into `rdi`. The number is `0x303441545250534f`. Before, `rdi` held `0x4c415059414c50`. That old number is gone now. The memory at `[Wanted]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x303441545250534f`. `rip` was `0x555555562bfa` and is now `0x555555562c01`. The instruction is 7 bytes long (`48 8b 3d 3f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2040` (`Wanted`): `4f 53 50 52 54 41 34 30`. The lowest byte stands first. Reading does not change them. As a number that is `0x303441545250534f`.

#### Step 10 of 36, line 81: `call Get_Wall`

*get it*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main+49>:    call   0x555555564b17 <Get_Wall>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe750     140737488349008        ss     0x2b               43
* rcx 0x80               128                  * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c06     <main+54>           gs_base 0x0                0
* r8  0x80               128                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_double = {0xc6908ffbfffff, 0x0}, v16_int8 = {0xff, 0xff, 0xbf, 0xff, 0x8, 0x69, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_int64 = {0xc6908ffbfffff, 0x0}, uint128 = 0xc6908ffbfffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x170f, 0xff00, 0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13}, v8_half = {0x170f, 0xff00, 0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13}, v4_float = {0xff00170f, 0xff070f17, 0xff070f17, 0xff131313}, v2_double = {0xff070f17ff00170f, 0xff131313ff070f17}, v16_int8 = {0xf, 0x17, 0x0, 0xff, 0x17, 0xf, 0x7, 0xff, 0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff}, v8_int16 = {0x170f, 0xff00, 0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13}, v4_int32 = {0xff00170f, 0xff070f17, 0xff070f17, 0xff131313}, v2_int64 = {0xff070f17ff00170f, 0xff131313ff070f17}, uint128 = 0xff131313ff070f17ff070f17ff00170f}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x170f, 0xff00, 0x1313, 0xff13}, v8_half = {0xf17, 0xff07, 0xf17, 0xff07, 0x170f, 0xff00, 0x1313, 0xff13}, v4_float = {0xff070f17, 0xff070f17, 0xff00170f, 0xff131313}, v2_double = {0xff070f17ff070f17, 0xff131313ff00170f}, v16_int8 = {0x17, 0xf, 0x7, 0xff, 0x17, 0xf, 0x7, 0xff, 0xf, 0x17, 0x0, 0xff, 0x13, 0x13, 0x13, 0xff}, v8_int16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x170f, 0xff00, 0x1313, 0xff13}, v4_int32 = {0xff070f17, 0xff070f17, 0xff00170f, 0xff131313}, v2_int64 = {0xff070f17ff070f17, 0xff131313ff00170f}, uint128 = 0xff131313ff00170fff070f17ff070f17}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v8_half = {0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_float = {0xff070f17, 0xff070f17, 0xff131313, 0xff070f17}, v2_double = {0xff070f17ff070f17, 0xff070f17ff131313}, v16_int8 = {0x17, 0xf, 0x7, 0xff, 0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_int32 = {0xff070f17, 0xff070f17, 0xff131313, 0xff070f17}, v2_int64 = {0xff070f17ff070f17, 0xff070f17ff131313}, uint128 = 0xff070f17ff131313ff070f17ff070f17}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x170f, 0xff00, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v8_half = {0x170f, 0xff00, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_float = {0xff00170f, 0xff070f17, 0xff131313, 0xff070f17}, v2_double = {0xff070f17ff00170f, 0xff070f17ff131313}, v16_int8 = {0xf, 0x17, 0x0, 0xff, 0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0x170f, 0xff00, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_int32 = {0xff00170f, 0xff070f17, 0xff131313, 0xff070f17}, v2_int64 = {0xff070f17ff00170f, 0xff070f17ff131313}, uint128 = 0xff070f17ff131313ff070f17ff00170f}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0xf17, 0xff07, 0x1313, 0xff13, 0x1313, 0xff13, 0xf17, 0xff07}, v8_half = {0xf17, 0xff07, 0x1313, 0xff13, 0x1313, 0xff13, 0xf17, 0xff07}, v4_float = {0xff070f17, 0xff131313, 0xff131313, 0xff070f17}, v2_double = {0xff131313ff070f17, 0xff070f17ff131313}, v16_int8 = {0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x13, 0x13, 0x13, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0xf17, 0xff07, 0x1313, 0xff13, 0x1313, 0xff13, 0xf17, 0xff07}, v4_int32 = {0xff070f17, 0xff131313, 0xff131313, 0xff070f17}, v2_int64 = {0xff131313ff070f17, 0xff070f17ff131313}, uint128 = 0xff070f17ff131313ff131313ff070f17}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xf17, 0xff07, 0x1313, 0xff13, 0x1313, 0xff13, 0xf17, 0xff07}, v8_half = {0xf17, 0xff07, 0x1313, 0xff13, 0x1313, 0xff13, 0xf17, 0xff07}, v4_float = {0xff070f17, 0xff131313, 0xff131313, 0xff070f17}, v2_double = {0xff131313ff070f17, 0xff070f17ff131313}, v16_int8 = {0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x13, 0x13, 0x13, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0xf17, 0xff07, 0x1313, 0xff13, 0x1313, 0xff13, 0xf17, 0xff07}, v4_int32 = {0xff070f17, 0xff131313, 0xff131313, 0xff070f17}, v2_int64 = {0xff131313ff070f17, 0xff070f17ff131313}, uint128 = 0xff070f17ff131313ff131313ff070f17}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v8_half = {0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_float = {0xff070f17, 0xff070f17, 0xff131313, 0xff070f17}, v2_double = {0xff070f17ff070f17, 0xff070f17ff131313}, v16_int8 = {0x17, 0xf, 0x7, 0xff, 0x17, 0xf, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x1313, 0xff13, 0xf17, 0xff07}, v4_int32 = {0xff070f17, 0xff070f17, 0xff131313, 0xff070f17}, v2_int64 = {0xff070f17ff070f17, 0xff070f17ff131313}, uint128 = 0xff070f17ff131313ff070f17ff070f17}
```

- **What:** It calls a function that we did not write: `Get_Wall`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x80`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x555555684da8`. `rdi` was `0x303441545250534f` and is now `0x3`. `r8` was `0x1e0` and is now `0x80`. `r9` was `0xa176412fd3328200` and is now `0x5555556ad660`. `r10` was `0x7fffc983313c` and is now `0x7fffffffe750`. `r11` was `0x555555787be4` and is now `0x5555579562a0`. `rip` was `0x555555562c01` and is now `0x555555562c06`. The instruction is 5 bytes long (`e8 11 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 36, line 82: `mov ebx, eax`

*keep its number*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main+54>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
* rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main+56>           gs_base 0x0                0
  r8  0x80               128                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c06` and is now `0x555555562c08`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 36, line 83: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main+56>:    movups xmm0,XMMWORD PTR [rip+0x17f489]        # 0x5555556e2098
(gdb) x/16xb 0x5555556e2098
0x5555556e2098:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e20a0:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0f     <main+63>           gs_base 0x0                0
  r8  0x80               128                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/16xb 0x5555556e2098
0x5555556e2098:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x5555556e20a0:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2098`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x555555562c08` and is now `0x555555562c0f`. The instruction is 7 bytes long (`0f 10 05 89 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2098` (`Start_Eye`): `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first. Reading does not change them.

#### Step 13 of 36, line 84: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main+63>:    movups XMMWORD PTR [rip+0x33a6de],xmm0        # 0x55555589d2f4
(gdb) x/16xb 0x55555589d2f4
0x55555589d2f4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2fc:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main+70>           gs_base 0x0                0
  r8  0x80               128                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) x/16xb 0x55555589d2f4
0x55555589d2f4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2fc:    0x00    0x00    0x80    0x42    0x00    0x00    0x8c    0x42
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_float = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_double = {0x0, 0x428c000042800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x8c, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4280, 0x0, 0x428c}, v4_int32 = {0x0, 0x0, 0x42800000, 0x428c0000}, v2_int64 = {0x0, 0x428c000042800000}, uint128 = 0x428c0000428000000000000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2f4`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 0 0 64 70`
- **Registers:**  `rip` was `0x555555562c0f` and is now `0x555555562c16`. The instruction is 7 bytes long (`0f 11 05 de a6 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2f4` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 00 00 00 00 00 00 00 00 80 42 00 00 8c 42`. The lowest byte stands first.

#### Step 14 of 36, line 85: `call Set_View`

*make the three arrows*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main+70>:    call   0x555555565ba0 <Set_View>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c1b
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe750     140737488349008        ss     0x2b               43
  rcx 0x80               128                    r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next>    gs_base 0x0                0
  r8  0x80               128                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f80001e, 0x0, 0x0, 0x0}, v2_double = {0x3f80001e, 0x0}, v16_int8 = {0x1e, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x1e, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f80001e, 0x0, 0x0, 0x0}, v2_int64 = {0x3f80001e, 0x0}, uint128 = 0x3f80001e}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_double = {0x3f22f9a9, 0x0}, v16_int8 = {0xa9, 0xf9, 0x22, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0xf9a9, 0x3f22, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f22f9a9, 0x0, 0x0, 0x0}, v2_int64 = {0x3f22f9a9, 0x0}, uint128 = 0x3f22f9a9}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x80000000, 0x0, 0x0, 0x0}, v2_double = {0x80000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x8000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x80000000, 0x0, 0x0, 0x0}, v2_int64 = {0x80000000, 0x0}, uint128 = 0x80000000}
```

- **What:** It calls a function that we did not write: `Set_View`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c16` and is now `0x555555562c1b`. The instruction is 5 bytes long (`e8 85 2f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 36, line 87: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next>:    call   0x555555564e75 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe6e0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe6e0, 0x7ffff4dbe82f}, v16_int8 = {0xe0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe6e0, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe6e0, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe6e0, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe6e0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x80` and is now `0x2`. `rsi` was `0x555555684da8` and is now `0x1`. `rdi` was `0x3` and is now `0x7fffebd4d3ac`. `r8` was `0x80` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x7fffffffe750` and is now `0x7fffffffe680`. `r11` was `0x5555579562a0` and is now `0x1`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`e8 55 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 36, line 88: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c22     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c22`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 36, line 89: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Next+7>:    je     0x555555562c5e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c24     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c24`. The instruction is 2 bytes long (`74 3a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 36, line 90: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Next+9>:    call   0x555555565f9e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+14>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_double = {0x3f708fee3eaf1d6c, 0x8000000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0x8000000000000000}, uint128 = 0x80000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2ccccfd}, v2_double = {0x8000000080000000, 0xc2ccccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0xcc, 0xc2}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc2ccccfd}, v2_int64 = {0x8000000080000000, 0xc2ccccfd3fccccfd}, uint128 = 0xc2ccccfd3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x8fb6, 0x3f70, 0x1d43, 0xbeaf, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x8fb6, 0x3f70, 0x1d43, 0xbeaf, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3f708fb6, 0xbeaf1d43, 0x0, 0x80000000}, v2_double = {0xbeaf1d433f708fb6, 0x8000000000000000}, v16_int8 = {0xb6, 0x8f, 0x70, 0x3f, 0x43, 0x1d, 0xaf, 0xbe, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x8fb6, 0x3f70, 0x1d43, 0xbeaf, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3f708fb6, 0xbeaf1d43, 0x0, 0x80000000}, v2_int64 = {0xbeaf1d433f708fb6, 0x8000000000000000}, uint128 = 0x8000000000000000beaf1d433f708fb6}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rcx` was `0x2` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x1` and is now `0xb44`. `rdi` was `0x7fffebd4d3ac` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579562a0`. `rip` was `0x555555562c24` and is now `0x555555562c29`. The instruction is 5 bytes long (`e8 75 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 36, line 91: `lea rdi, [Corners]`

*load address of the shape*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+14>:    lea    rdi,[rip+0x39a778]        # 0x5555558fd3a8
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Next+21>   gs_base 0x0                0
  r8  0xb44              2884                 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555558fd3a8` goes into `rdi`.
- **Registers:**  `rdi` was `0x7fffebd32010` and is now `0x5555558fd3a8`. `rip` was `0x555555562c29` and is now `0x555555562c30`. The instruction is 7 bytes long (`48 8d 3d 78 a7 39 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 36, line 92: `lea rsi, [My_Wall]`

*load address of our wall*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next+21>:    lea    rsi,[rip+0x17f411]        # 0x5555556e2048
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
  rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c37     <main.main_Next+28>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2048` goes into `rsi`. This is the address of `My_Wall`.
- **Registers:**  `rsi` was `0xb44` and is now `0x5555556e2048`. `rip` was `0x555555562c30` and is now `0x555555562c37`. The instruction is 7 bytes long (`48 8d 35 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 36, line 93: `mov edx, 4*Corner_size`

*load the number of bytes*

```text
(gdb) x/i $rip
=> 0x555555562c37 <main.main_Next+28>:    mov    edx,0x50
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
  rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c3c     <main.main_Next+33>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 80 (in hex `0x50`) into `edx`. That fills 4 bytes. Before, `edx` held `0xf47a32cd`. That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7ffff47a32cd` and is now `0x50`. `rip` was `0x555555562c37` and is now `0x555555562c3c`. The instruction is 5 bytes long (`ba 50 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 36, line 94: `call memcpy wrt ..plt`

*copy all four corners*

```text
(gdb) x/i $rip
=> 0x555555562c3c <main.main_Next+33>:    call   0x55555555c990 <memcpy@plt>
(gdb) nexti
(gdb) info registers
* rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
  rdi 0x5555558fd3a8     93824996070312         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c41     <main.main_Next+38>   gs_base 0x0                0
  r8  0xb44              2884                 * eflags 0x283              [ CF SF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_double = {0x43160000c2c80000, 0x0}, v16_int8 = {0x0, 0x0, 0xc8, 0xc2, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2c80000, 0x43160000, 0x0, 0x0}, v2_int64 = {0x43160000c2c80000, 0x0}, uint128 = 0x43160000c2c80000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_float = {0x0, 0x0, 0x43160000, 0x43160000}, v2_double = {0x0, 0x4316000043160000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x4316, 0x0, 0x4316}, v4_int32 = {0x0, 0x0, 0x43160000, 0x43160000}, v2_int64 = {0x0, 0x4316000043160000}, uint128 = 0x43160000431600000000000000000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x4316}, v8_half = {0x0, 0x4300, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x4316}, v4_float = {0x43000000, 0x40000000, 0x0, 0x43160000}, v2_double = {0x4000000043000000, 0x4316000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x16, 0x43}, v8_int16 = {0x0, 0x4300, 0x0, 0x4000, 0x0, 0x0, 0x0, 0x4316}, v4_int32 = {0x43000000, 0x40000000, 0x0, 0x43160000}, v2_int64 = {0x4000000043000000, 0x4316000000000000}, uint128 = 0x43160000000000004000000043000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x4300}, v8_half = {0x0, 0x4000, 0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x4300}, v4_float = {0x40000000, 0xc2c80000, 0x43160000, 0x43000000}, v2_double = {0xc2c8000040000000, 0x4300000043160000}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0xc8, 0xc2, 0x0, 0x0, 0x16, 0x43, 0x0, 0x0, 0x0, 0x43}, v8_int16 = {0x0, 0x4000, 0x0, 0xc2c8, 0x0, 0x4316, 0x0, 0x4300}, v4_int32 = {0x40000000, 0xc2c80000, 0x43160000, 0x43000000}, v2_int64 = {0xc2c8000040000000, 0x4300000043160000}, uint128 = 0x4300000043160000c2c8000040000000}
```

- **What:** It calls a function that we did not write: `memcpy wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x5555558fd3a8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5555558fd3a8`. `rip` was `0x555555562c3c` and is now `0x555555562c41`. The instruction is 5 bytes long (`e8 4f 9d ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 36, line 95: `mov edi, ebx`

*load the number of the picture*

```text
(gdb) x/i $rip
=> 0x555555562c41 <main.main_Next+38>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556e2048     93824993861704         r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c43     <main.main_Next+40>   gs_base 0x0                0
  r8  0xb44              2884                 * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `1`. Before, `edi` held `0x558fd3a8`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555558fd3a8` and is now `0x1`. `rip` was `0x555555562c41` and is now `0x555555562c43`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 36, line 96: `mov esi, 4`

*four corners*

```text
(gdb) x/i $rip
=> 0x555555562c43 <main.main_Next+40>:    mov    esi,0x4
(gdb) stepi
(gdb) info registers
  rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x50               80                     r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c48     <main.main_Next+45>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It puts the number `4` into `esi`. That fills 4 bytes. Before, `esi` held `0x556e2048`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5555556e2048` and is now `0x4`. `rip` was `0x555555562c43` and is now `0x555555562c48`. The instruction is 5 bytes long (`be 04 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 36, line 97: `mov edx, 255`

*full light*

```text
(gdb) x/i $rip
=> 0x555555562c48 <main.main_Next+45>:    mov    edx,0xff
(gdb) stepi
(gdb) info registers
  rax 0x5555558fd3a8     93824996070312         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe680     140737488348800        ss     0x2b               43
  rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0xff               255                    r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c4d     <main.main_Next+50>   gs_base 0x0                0
  r8  0xb44              2884                   eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It puts the number 255 (in hex `0xff`) into `edx`. That fills 4 bytes. Before, `edx` held 80 (in hex `0x50`). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x50` and is now `0xff`. `rip` was `0x555555562c48` and is now `0x555555562c4d`. The instruction is 5 bytes long (`ba ff 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 36, line 98: `call Draw_Shape`

*draw the wall*

```text
(gdb) x/i $rip
=> 0x555555562c4d <main.main_Next+50>:    call   0x555555566218 <Draw_Shape>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ee8     93824996105960         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x5555558fd3a8     93824996070312         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ee8     93824996105960         r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x555558043300     93825037251328         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043300     93825037251328         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c52     <main.main_Next+55>   gs_base 0x0                0
* r8  0x5555580a4be0     93825037650912       * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43160000, 0x0, 0x0, 0x0}, v2_double = {0x43160000, 0x0}, v16_int8 = {0x0, 0x0, 0x16, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4316, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43160000, 0x0, 0x0, 0x0}, v2_int64 = {0x43160000, 0x0}, uint128 = 0x43160000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Draw_Shape`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5555558fd3a8` and is now `0x555555905ee8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0xff` and is now `0x555555905ee8`. `rsi` was `0x4` and is now `0x555558043300`. `rdi` was `0x1` and is now `0x555558043300`. `r8` was `0xb44` and is now `0x5555580a4be0`. `r10` was `0x7fffffffe680` and is now `0x5555558fd3a8`. `rip` was `0x555555562c4d` and is now `0x555555562c52`. The instruction is 5 bytes long (`e8 c6 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 36, line 99: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Next+55>:    call   0x555555565fea <Stop_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616        r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c57     <main.main_Next+60>   gs_base 0x0                0
* r8  0xb44              2884                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x5a48, 0xae46, 0x2, 0x0, 0x7900, 0x44, 0xc800, 0xfe2a}, v8_half = {0x5a48, 0xae46, 0x2, 0x0, 0x7900, 0x44, 0xc800, 0xfe2a}, v4_float = {0xae465a48, 0x2, 0x447900, 0xfe2ac800}, v2_double = {0x2ae465a48, 0xfe2ac80000447900}, v16_int8 = {0x48, 0x5a, 0x46, 0xae, 0x2, 0x0, 0x0, 0x0, 0x0, 0x79, 0x44, 0x0, 0x0, 0xc8, 0x2a, 0xfe}, v8_int16 = {0x5a48, 0xae46, 0x2, 0x0, 0x7900, 0x44, 0xc800, 0xfe2a}, v4_int32 = {0xae465a48, 0x2, 0x447900, 0xfe2ac800}, v2_int64 = {0x2ae465a48, 0xfe2ac80000447900}, uint128 = 0xfe2ac8000044790000000002ae465a48}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_double = {0x3f708fee3eaf1d6c, 0x8000000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0x80000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0x8000000000000000}, uint128 = 0x80000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_double = {0x0, 0xc2ccccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0xcc, 0xc2}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc2cc}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc2ccccfd}, v2_int64 = {0x0, 0xc2ccccfd3fccccfd}, uint128 = 0xc2ccccfd3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v8_half = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_float = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_double = {0x3f708fee3eaf1d6c, 0xc100000000000000}, v16_int8 = {0x6c, 0x1d, 0xaf, 0x3e, 0xee, 0x8f, 0x70, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xc1}, v8_int16 = {0x1d6c, 0x3eaf, 0x8fee, 0x3f70, 0x0, 0x0, 0x0, 0xc100}, v4_int32 = {0x3eaf1d6c, 0x3f708fee, 0x0, 0xc1000000}, v2_int64 = {0x3f708fee3eaf1d6c, 0xc100000000000000}, uint128 = 0xc1000000000000003f708fee3eaf1d6c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xef4f, 0x30e7, 0xd4ba, 0x1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef4f, 0x30e7, 0xd4ba, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x30e7ef4f, 0x1d4ba, 0x0, 0x0}, v2_double = {0x1d4ba30e7ef4f, 0x0}, v16_int8 = {0x4f, 0xef, 0xe7, 0x30, 0xba, 0xd4, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xef4f, 0x30e7, 0xd4ba, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x30e7ef4f, 0x1d4ba, 0x0, 0x0}, v2_int64 = {0x1d4ba30e7ef4f, 0x0}, uint128 = 0x1d4ba30e7ef4f}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xc380, 0xffdd, 0x4478, 0x0, 0x980, 0x15, 0xd56d, 0xffff}, v8_half = {0xc380, 0xffdd, 0x4478, 0x0, 0x980, 0x15, 0xd56d, 0xffff}, v4_float = {0xffddc380, 0x4478, 0x150980, 0xffffd56d}, v2_double = {0x4478ffddc380, 0xffffd56d00150980}, v16_int8 = {0x80, 0xc3, 0xdd, 0xff, 0x78, 0x44, 0x0, 0x0, 0x80, 0x9, 0x15, 0x0, 0x6d, 0xd5, 0xff, 0xff}, v8_int16 = {0xc380, 0xffdd, 0x4478, 0x0, 0x980, 0x15, 0xd56d, 0xffff}, v4_int32 = {0xffddc380, 0x4478, 0x150980, 0xffffd56d}, v2_int64 = {0x4478ffddc380, 0xffffd56d00150980}, uint128 = 0xffffd56d0015098000004478ffddc380}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0x0, 0x9a00, 0xffe5, 0xed00, 0xffd5, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x9a00, 0xffe5, 0xed00, 0xffd5, 0x0, 0x0}, v4_float = {0x0, 0xffe59a00, 0xffd5ed00, 0x0}, v2_double = {0xffe59a0000000000, 0xffd5ed00}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x9a, 0xe5, 0xff, 0x0, 0xed, 0xd5, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x9a00, 0xffe5, 0xed00, 0xffd5, 0x0, 0x0}, v4_int32 = {0x0, 0xffe59a00, 0xffd5ed00, 0x0}, v2_int64 = {0xffe59a0000000000, 0xffd5ed00}, uint128 = 0xffd5ed00ffe59a0000000000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xef4f, 0x30e7, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xef4f, 0x30e7, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x30e7ef4f, 0x2, 0x0, 0x0}, v2_double = {0x230e7ef4f, 0x0}, v16_int8 = {0x4f, 0xef, 0xe7, 0x30, 0x2, 0x0 <repeats 11 times>}, v8_int16 = {0xef4f, 0x30e7, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x30e7ef4f, 0x2, 0x0, 0x0}, v2_int64 = {0x230e7ef4f, 0x0}, uint128 = 0x230e7ef4f}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x8eb0, 0xcfaa, 0xd4b7, 0x1, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8eb0, 0xcfaa, 0xd4b7, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xcfaa8eb0, 0x1d4b7, 0x0, 0x0}, v2_double = {0x1d4b7cfaa8eb0, 0x0}, v16_int8 = {0xb0, 0x8e, 0xaa, 0xcf, 0xb7, 0xd4, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8eb0, 0xcfaa, 0xd4b7, 0x1, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xcfaa8eb0, 0x1d4b7, 0x0, 0x0}, v2_int64 = {0x1d4b7cfaa8eb0, 0x0}, uint128 = 0x1d4b7cfaa8eb0}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x4479, 0x0, 0x0, 0x0, 0xd56d, 0xffff}, v8_half = {0x0, 0x0, 0x4479, 0x0, 0x0, 0x0, 0xd56d, 0xffff}, v4_float = {0x0, 0x4479, 0x0, 0xffffd56d}, v2_double = {0x447900000000, 0xffffd56d00000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x79, 0x44, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x6d, 0xd5, 0xff, 0xff}, v8_int16 = {0x0, 0x0, 0x4479, 0x0, 0x0, 0x0, 0xd56d, 0xffff}, v4_int32 = {0x0, 0x4479, 0x0, 0xffffd56d}, v2_int64 = {0x447900000000, 0xffffd56d00000000}, uint128 = 0xffffd56d000000000000447900000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2, 0x2, 0x0, 0x0}, v2_double = {0x200000002, 0x0}, v16_int8 = {0x2, 0x0, 0x0, 0x0, 0x2, 0x0 <repeats 11 times>}, v8_int16 = {0x2, 0x0, 0x2, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2, 0x2, 0x0, 0x0}, v2_int64 = {0x200000002, 0x0}, uint128 = 0x200000002}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ee8` and is now `0x3`. `rcx` was `0xff` and is now `0x7ffff5fde2c8`. `rdx` was `0x555555905ee8` and is now `0x7ffff47a32cd`. `rsi` was `0x555558043300` and is now `0xb44`. `rdi` was `0x555558043300` and is now `0x7fffebd32010`. `r8` was `0x5555580a4be0` and is now `0xb44`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd3a8` and is now `0x7fffebddc1c8`. `rip` was `0x555555562c52` and is now `0x555555562c57`. The instruction is 5 bytes long (`e8 93 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 28 of 36, line 100: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+60>:    call   0x555555564eb4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                    * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x18a79            100985               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c5c     <main.main_Next+65>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xb4c, 0x49d0, 0x16fe, 0x3fe7, 0x990a, 0xf535, 0x1cdd, 0x3ffa}, v8_half = {0xb4c, 0x49d0, 0x16fe, 0x3fe7, 0x990a, 0xf535, 0x1cdd, 0x3ffa}, v4_float = {0x49d00b4c, 0x3fe716fe, 0xf535990a, 0x3ffa1cdd}, v2_double = {0x3fe716fe49d00b4c, 0x3ffa1cddf535990a}, v16_int8 = {0x4c, 0xb, 0xd0, 0x49, 0xfe, 0x16, 0xe7, 0x3f, 0xa, 0x99, 0x35, 0xf5, 0xdd, 0x1c, 0xfa, 0x3f}, v8_int16 = {0xb4c, 0x49d0, 0x16fe, 0x3fe7, 0x990a, 0xf535, 0x1cdd, 0x3ffa}, v4_int32 = {0x49d00b4c, 0x3fe716fe, 0xf535990a, 0x3ffa1cdd}, v2_int64 = {0x3fe716fe49d00b4c, 0x3ffa1cddf535990a}, uint128 = 0x3ffa1cddf535990a3fe716fe49d00b4c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x990a, 0xf535, 0x1cdd, 0x3ffa, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x990a, 0xf535, 0x1cdd, 0x3ffa, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf535990a, 0x3ffa1cdd, 0x0, 0x0}, v2_double = {0x3ffa1cddf535990a, 0x0}, v16_int8 = {0xa, 0x99, 0x35, 0xf5, 0xdd, 0x1c, 0xfa, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x990a, 0xf535, 0x1cdd, 0x3ffa, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf535990a, 0x3ffa1cdd, 0x0, 0x0}, v2_int64 = {0x3ffa1cddf535990a, 0x0}, uint128 = 0x3ffa1cddf535990a}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x810d, 0x10d1, 0xd18, 0xd181, 0x1810, 0x21ce, 0x3a30, 0x3802}, v8_half = {0x810d, 0x10d1, 0xd18, 0xd181, 0x1810, 0x21ce, 0x3a30, 0x3802}, v4_float = {0x10d1810d, 0xd1810d18, 0x21ce1810, 0x38023a30}, v2_double = {0xd1810d1810d1810d, 0x38023a3021ce1810}, v16_int8 = {0xd, 0x81, 0xd1, 0x10, 0x18, 0xd, 0x81, 0xd1, 0x10, 0x18, 0xce, 0x21, 0x30, 0x3a, 0x2, 0x38}, v8_int16 = {0x810d, 0x10d1, 0xd18, 0xd181, 0x1810, 0x21ce, 0x3a30, 0x3802}, v4_int32 = {0x10d1810d, 0xd1810d18, 0x21ce1810, 0x38023a30}, v2_int64 = {0xd1810d1810d1810d, 0x38023a3021ce1810}, uint128 = 0x38023a3021ce1810d1810d1810d1810d}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x4604, 0x6043, 0x8584, 0x68c0, 0x7003, 0xc934, 0x868f, 0x68c0}, v8_half = {0x4604, 0x6043, 0x8584, 0x68c0, 0x7003, 0xc934, 0x868f, 0x68c0}, v4_float = {0x60434604, 0x68c08584, 0xc9347003, 0x68c0868f}, v2_double = {0x68c0858460434604, 0x68c0868fc9347003}, v16_int8 = {0x4, 0x46, 0x43, 0x60, 0x84, 0x85, 0xc0, 0x68, 0x3, 0x70, 0x34, 0xc9, 0x8f, 0x86, 0xc0, 0x68}, v8_int16 = {0x4604, 0x6043, 0x8584, 0x68c0, 0x7003, 0xc934, 0x868f, 0x68c0}, v4_int32 = {0x60434604, 0x68c08584, 0xc9347003, 0x68c0868f}, v2_int64 = {0x68c0858460434604, 0x68c0868fc9347003}, uint128 = 0x68c0868fc934700368c0858460434604}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x368, 0x3470, 0x8c0d, 0xc086, 0x868, 0x868c, 0x68c0, 0x8c08}, v8_half = {0x368, 0x3470, 0x8c0d, 0xc086, 0x868, 0x868c, 0x68c0, 0x8c08}, v4_float = {0x34700368, 0xc0868c0d, 0x868c0868, 0x8c0868c0}, v2_double = {0xc0868c0d34700368, 0x8c0868c0868c0868}, v16_int8 = {0x68, 0x3, 0x70, 0x34, 0xd, 0x8c, 0x86, 0xc0, 0x68, 0x8, 0x8c, 0x86, 0xc0, 0x68, 0x8, 0x8c}, v8_int16 = {0x368, 0x3470, 0x8c0d, 0xc086, 0x868, 0x868c, 0x68c0, 0x8c08}, v4_int32 = {0x34700368, 0xc0868c0d, 0x868c0868, 0x8c0868c0}, v2_int64 = {0xc0868c0d34700368, 0x8c0868c0868c0868}, uint128 = 0x8c0868c0868c0868c0868c0d34700368}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x18a79`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r9` was `0x1` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c57` and is now `0x555555562c5c`. The instruction is 5 bytes long (`e8 58 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 36, line 101: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Next+65>:    jmp    0x555555562c1b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x18a79            100985                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c5c` and is now `0x555555562c1b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 36, line 87: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next>:    call   0x555555564e75 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x18a79            100985                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x2`. `rip` was `0x555555562c1b` and is now `0x555555562c20`. The instruction is 5 bytes long (`e8 55 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 36, line 88: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x18a79            100985                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c22     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c20` and is now `0x555555562c22`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 36, line 89: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main.main_Next+7>:    je     0x555555562c5e <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x18a79            100985                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c5e     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c5e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 36, line 103: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Close>:    call   0x555555564ec2 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c63
(gdb) continue
[LWP 100995 exited]
[LWP 100994 exited]
[LWP 100992 exited]
[LWP 100993 exited]
[LWP 100991 exited]
[LWP 100990 exited]
[LWP 100989 exited]
[LWP 100988 exited]
[LWP 100996 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c63     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe63c, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe63c, 0x0}, v16_int8 = {0x3c, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe63c, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe63c, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe63c, 0x0}, uint128 = 0x7fffffffe63c}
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
- **Registers:**  `rcx` was `0x18a79` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928aa0`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `rip` was `0x555555562c5e` and is now `0x555555562c63`. The instruction is 5 bytes long (`e8 5f 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 36, line 105: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c63 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c65     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c63` and is now `0x555555562c65`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 36, line 106: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555562c66     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe878:    0x00007fffffffe998    0x00000001ffffe9a8
0x7fffffffe888:    0x0000555555562bd0    0x00007fffffffe8c0
0x7fffffffe898:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe860` becomes `0x7fffffffe868`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `rip` was `0x555555562c65` and is now `0x555555562c66`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe860`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 36 of 36, line 107: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928aa0     93824996248224         r12 0x7fffffffe998     140737488349592        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe910     0x7fffffffe910         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe870     0x7fffffffe870       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe870:    0x0000000000000001    0x00007fffffffe998
0x7fffffffe880:    0x00000001ffffe9a8    0x0000555555562bd0
0x7fffffffe890:    0x00007fffffffe8c0    0x00007ffff7ab3eff
0x7fffffffe8a0:    0x0000000000000000    0x642dd9ccd6a0aded
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe870`. `rip` was `0x555555562c66` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe868`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `door.asm`: the source code

```nasm
;
; FILE: door.asm
;
; DESCRIPTION:
; Solution: a door that opens by itself.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Walls                                               ; draws all walls of the map
extern Eye                                                      ; where the player looks from
extern Eye_Angle                                                ; where the player looks
extern IsKeyDown                                                ; asks if a key is held down
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Sector_List                                              ; all rooms of the map
extern Set_View                                                 ; finds the three arrows of the eye
extern Show_Picture                                             ; shows the finished picture
extern Start_View                                               ; lets the card draw the view
extern Step                                                     ; seconds since the last picture
extern Stop_View                                                ; goes back to flat drawing
extern To_Front                                                 ; arrow in front of the eye

global main                                                     ; let the linker see main

KEY_RIGHT                     equ 262                           ; number of the key
KEY_LEFT                      equ 263                           ; number of the key
KEY_UP                        equ 265                           ; number of the key
DOOR_ROOM                     equ 3                             ; number of the door on the map

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Door", 0                                           ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Start_Eye:
  dd        300.0, 192.0, 56.0                                  ; X, Y and height
  dd        0.0                                                 ; degrees where it looks
Turn_Speed:
  dd        90.0                                                ; degrees in one second
Fly_Speed:
  dd        200.0                                               ; units in one second
Highest:
  dd        120.0                                               ; so high the door opens
Door_Speed:
  dd        40.0                                                ; units in one second

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Opens the door slowly.
;
; @details Only one number changes, the height of a ceiling.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  call      Load_Colors                                         ; load the colors
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
  call      Load_Pictures                                       ; load the pictures
  movups    xmm0, [Start_Eye]                                   ; load all four numbers
  movups    [Eye], xmm0                                         ; the angle lies behind the height
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  mov       edi, KEY_LEFT                                       ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Right                                         ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  addss     xmm1, xmm0                                          ; turn to the left
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Right:
  mov       edi, KEY_RIGHT                                      ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_Fly                                           ; branch if it is
  movss     xmm0, [Turn_Speed]                                  ; degrees in one second
  mulss     xmm0, [Step]                                        ; degrees in this picture
  movss     xmm1, [Eye_Angle]                                   ; load the angle
  subss     xmm1, xmm0                                          ; turn to the right
  movss     [Eye_Angle], xmm1                                   ; store it
.main_Fly:
  mov       edi, KEY_UP                                         ; load the key
  call      IsKeyDown wrt ..plt                                 ; is it held?
  test      al, al                                              ; is the answer no?
  jz        .main_World                                         ; branch if it is
  movss     xmm2, [Fly_Speed]                                   ; units in one second
  mulss     xmm2, [Step]                                        ; units in this picture
  movss     xmm0, [To_Front]                                    ; X of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye]                                         ; add the old place
  movss     [Eye], xmm0                                         ; store it
  movss     xmm0, [To_Front+4]                                  ; Y of the arrow
  mulss     xmm0, xmm2                                          ; as long as one step
  addss     xmm0, [Eye+4]                                       ; add the old place
  movss     [Eye+4], xmm0                                       ; store it
.main_World:
  mov       r10, [Sector_List+List.items]                       ; load address of the rooms
  movss     xmm0, [Door_Speed]                                  ; units in one second
  mulss     xmm0, [Step]                                        ; units in this picture
  addss     xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]    ; add the height
  minss     xmm0, [Highest]                                     ; no higher than that
  movss     [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0    ; store it
  call      Set_View                                            ; make the three arrows
  call      Start_View                                          ; now corners are places on the map
  call      Draw_Walls                                          ; draw all walls
  call      Stop_View                                           ; now corners are pixels again
  call      Show_Picture                                        ; show it
  jmp       .main_Next                                          ; next picture
.main_Close:
  call      Close_Screen                                        ; close the window
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  add       rsp, 8                                              ; release the stack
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
| 18       | `extern Draw_Walls`                                       | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 19       | `extern Eye`                                              | `Eye` is not in this file. The linker finds it in a library. |
| 20       | `extern Eye_Angle`                                        | `Eye_Angle` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyDown`                                        | `IsKeyDown` is not in this file. The linker finds it in a library. |
| 22       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Pictures`                                    | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 25       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 27       | `extern Sector_List`                                      | `Sector_List` is not in this file. The linker finds it in a library. |
| 28       | `extern Set_View`                                         | `Set_View` is not in this file. The linker finds it in another file. |
| 29       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 30       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 31       | `extern Step`                                             | `Step` is not in this file. The linker finds it in a library. |
| 32       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 33       | `extern To_Front`                                         | `To_Front` is not in this file. The linker finds it in a library. |
| 35       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 37       | `KEY_RIGHT equ 262`                                       | It gives a number a name: `KEY_RIGHT` means `262` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 38       | `KEY_LEFT equ 263`                                        | It gives a number a name: `KEY_LEFT` means `263` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 39       | `KEY_UP equ 265`                                          | It gives a number a name: `KEY_UP` means `265` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 40       | `DOOR_ROOM equ 3`                                         | It gives a number a name: `DOOR_ROOM` means `3` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 46       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 47       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 48       | `db "Door", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 50       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 52       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 54       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 56       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `Start_Eye:`                                              | A name for the memory that follows. In the code, `Start_Eye` is the address of its first byte, and `[Start_Eye]` is what lies there. |
| 58       | `dd 300.0, 192.0, 56.0`                                   | It writes 3 numbers into memory. `dd` means 4 bytes for each number. |
| 59       | `dd 0.0`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 60       | `Turn_Speed:`                                             | A name for the memory that follows. In the code, `Turn_Speed` is the address of its first byte, and `[Turn_Speed]` is what lies there. |
| 61       | `dd 90.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 62       | `Fly_Speed:`                                              | A name for the memory that follows. In the code, `Fly_Speed` is the address of its first byte, and `[Fly_Speed]` is what lies there. |
| 63       | `dd 200.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 64       | `Highest:`                                                | A name for the memory that follows. In the code, `Highest` is the address of its first byte, and `[Highest]` is what lies there. |
| 65       | `dd 120.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 66       | `Door_Speed:`                                             | A name for the memory that follows. In the code, `Door_Speed` is the address of its first byte, and `[Door_Speed]` is what lies there. |
| 67       | `dd 40.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 73       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 83       | `main:`                                                   | The function `main` begins here. What it does: Opens the door slowly. |
| 84       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 85       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 86       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 88       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 89       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 90       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 92       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 94       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 95       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 97       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 98       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 99       | `call Load_Pictures`                                      | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 100      | `movups xmm0, [Start_Eye]`                                | It copies four floats (16 bytes) from the memory at the place that is called `Start_Eye` into `xmm0`. The address may be any address. No flag changes. |
| 101      | `movups [Eye], xmm0`                                      | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Eye`. The address may be any address. No flag changes. |
| 102      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 103      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 104      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 105      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 106      | `mov edi, KEY_LEFT`                                       | It puts the number `KEY_LEFT` (that is 263) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 107      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 108      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 109      | `jz .main_Right`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Right`. If no, it simply goes on with the next line. |
| 110      | `movss xmm0, [Turn_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 111      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 112      | `movss xmm1, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 113      | `addss xmm1, xmm0`                                        | It adds the number in `xmm0` to `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 114      | `movss [Eye_Angle], xmm1`                                 | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 115      | `.main_Right:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Right`. |
| 116      | `mov edi, KEY_RIGHT`                                      | It puts the number `KEY_RIGHT` (that is 262) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 117      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 118      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 119      | `jz .main_Fly`                                            | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fly`. If no, it simply goes on with the next line. |
| 120      | `movss xmm0, [Turn_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Turn_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 121      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 122      | `movss xmm1, [Eye_Angle]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Eye_Angle` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 123      | `subss xmm1, xmm0`                                        | It subtracts the number in `xmm0` from `xmm1`. These are floats. The result stays in `xmm1`. No flag changes. |
| 124      | `movss [Eye_Angle], xmm1`                                 | It copies the float (4 bytes) in `xmm1` into the memory at the place that is called `Eye_Angle`. No flag changes. |
| 125      | `.main_Fly:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fly`. |
| 126      | `mov edi, KEY_UP`                                         | It puts the number `KEY_UP` (that is 265) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 127      | `call IsKeyDown wrt ..plt`                                | It calls the function `IsKeyDown`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyDown`. When `IsKeyDown` is done, its `ret` comes back to the next line. What `IsKeyDown` does: asks if a key is held down. The words `wrt ..plt` let the linker find it in a library. |
| 128      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 129      | `jz .main_World`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_World`. If no, it simply goes on with the next line. |
| 130      | `movss xmm2, [Fly_Speed]`                                 | It reads a float (4 bytes) from the memory at the place that is called `Fly_Speed` into `xmm2`. The rest of `xmm2` becomes 0. No flag changes. |
| 131      | `mulss xmm2, [Step]`                                      | It multiplies `xmm2` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm2`. No flag changes. |
| 132      | `movss xmm0, [To_Front]`                                  | It reads a float (4 bytes) from the memory at the place that is called `To_Front` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 133      | `mulss xmm0, xmm2`                                        | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 134      | `addss xmm0, [Eye]`                                       | It adds the number in memory at the place that is called `Eye` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 135      | `movss [Eye], xmm0`                                       | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Eye`. No flag changes. |
| 136      | `movss xmm0, [To_Front+4]`                                | It reads a float (4 bytes) from the memory at the address of `To_Front` plus 4 into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 137      | `mulss xmm0, xmm2`                                        | It multiplies `xmm0` by the number in `xmm2`. These are floats. The result stays in `xmm0`. No flag changes. |
| 138      | `addss xmm0, [Eye+4]`                                     | It adds the number in memory at the address of `Eye` plus 4 to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 139      | `movss [Eye+4], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the address of `Eye` plus 4. No flag changes. |
| 140      | `.main_World:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_World`. |
| 141      | `mov r10, [Sector_List+List.items]`                       | It goes to the memory at the address of `Sector_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 142      | `movss xmm0, [Door_Speed]`                                | It reads a float (4 bytes) from the memory at the place that is called `Door_Speed` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 143      | `mulss xmm0, [Step]`                                      | It multiplies `xmm0` by the number in memory at the place that is called `Step`. These are floats. The result stays in `xmm0`. No flag changes. |
| 144      | `addss xmm0, [r10+DOOR_ROOM*Sector_size+Sector.ceiling]`  | It adds the number in memory at the address in `r10` plus `DOOR_ROOM*Sector_size` plus the distance of the field `Sector.ceiling` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 145      | `minss xmm0, [Highest]`                                   | It compares the float in `xmm0` with the number in memory at the place that is called `Highest`, and keeps the smaller one in `xmm0`. There is no jump. No flag changes. |
| 146      | `movss [r10+DOOR_ROOM*Sector_size+Sector.ceiling], xmm0`  | It copies the float (4 bytes) in `xmm0` into the memory at the address in `r10` plus `DOOR_ROOM*Sector_size` plus the distance of the field `Sector.ceiling`. No flag changes. |
| 147      | `call Set_View`                                           | It calls the function `Set_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_View`. When `Set_View` is done, its `ret` comes back to the next line. What `Set_View` does: Finds the three arrows of the eye. |
| 148      | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 149      | `call Draw_Walls`                                         | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 150      | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 151      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 152      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 153      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 154      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 155      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 156      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 157      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 158      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 164      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `door` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK081
$ ../engine/build.sh door
Built: door
$ gdb -q ./door
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562bd0 in main ()
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 81 door
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 98, line 85: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8c8     140737488349384        r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x7fffffffe8b8     140737488349368        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe788`. The processor calculates 0x7fffffffe788 − 8 = 0x7fffffffe780 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe788` and is now `0x7fffffffe780`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 98, line 86: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8c8     140737488349384        r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x7fffffffe8b8     140737488349368        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 98, line 87: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564f40 <Open_Screen>
(gdb) nexti
[New LWP 101176]
[New LWP 101177]
[New LWP 101178]
[New LWP 101179]
[New LWP 101180]
[New LWP 101181]
[New LWP 101182]
[New LWP 101183]
[New LWP 101184]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe8c8` and is now `0x71c18690`. `rsi` was `0x7fffffffe8b8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 60 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 98, line 88: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f42e]        # 0x5555556e2015
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2015     93824993861653         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2015` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2015`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 2e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 98, line 89: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x5555555661c9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3133, 0x0, 0x1284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3133, 0x0, 0x1284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3133, 0x1b31284, 0x1000, 0x30465141}, v2_double = {0x1b3128400003133, 0x3046514100001000}, v16_int8 = {0x33, 0x31, 0x0, 0x0, 0x84, 0x12, 0xb3, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3133, 0x0, 0x1284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3133, 0x1b31284, 0x1000, 0x30465141}, v2_int64 = {0x1b3128400003133, 0x3046514100001000}, uint128 = 0x304651410000100001b3128400003133}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3932, 0x0, 0xf284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3932, 0x0, 0xf284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3932, 0x1b2f284, 0x1000, 0x30465141}, v2_double = {0x1b2f28400003932, 0x3046514100001000}, v16_int8 = {0x32, 0x39, 0x0, 0x0, 0x84, 0xf2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3932, 0x0, 0xf284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3932, 0x1b2f284, 0x1000, 0x30465141}, v2_int64 = {0x1b2f28400003932, 0x3046514100001000}, uint128 = 0x304651410000100001b2f28400003932}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3732, 0x0, 0xd284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3732, 0x0, 0xd284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3732, 0x1b2d284, 0x1000, 0x30465141}, v2_double = {0x1b2d28400003732, 0x3046514100001000}, v16_int8 = {0x32, 0x37, 0x0, 0x0, 0x84, 0xd2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3732, 0x0, 0xd284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3732, 0x1b2d284, 0x1000, 0x30465141}, v2_int64 = {0x1b2d28400003732, 0x3046514100001000}, uint128 = 0x304651410000100001b2d28400003732}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3532, 0x0, 0xb284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3532, 0x0, 0xb284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3532, 0x1b2b284, 0x1000, 0x30465141}, v2_double = {0x1b2b28400003532, 0x3046514100001000}, v16_int8 = {0x32, 0x35, 0x0, 0x0, 0x84, 0xb2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3532, 0x0, 0xb284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3532, 0x1b2b284, 0x1000, 0x30465141}, v2_int64 = {0x1b2b28400003532, 0x3046514100001000}, uint128 = 0x304651410000100001b2b28400003532}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3632, 0x0, 0xc284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3632, 0x0, 0xc284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3632, 0x1b2c284, 0x1000, 0x30465141}, v2_double = {0x1b2c28400003632, 0x3046514100001000}, v16_int8 = {0x32, 0x36, 0x0, 0x0, 0x84, 0xc2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3632, 0x0, 0xc284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3632, 0x1b2c284, 0x1000, 0x30465141}, v2_int64 = {0x1b2c28400003632, 0x3046514100001000}, uint128 = 0x304651410000100001b2c28400003632}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x3832, 0x0, 0xe284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3832, 0x0, 0xe284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3832, 0x1b2e284, 0x1000, 0x30465141}, v2_double = {0x1b2e28400003832, 0x3046514100001000}, v16_int8 = {0x32, 0x38, 0x0, 0x0, 0x84, 0xe2, 0xb2, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3832, 0x0, 0xe284, 0x1b2, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3832, 0x1b2e284, 0x1000, 0x30465141}, v2_int64 = {0x1b2e28400003832, 0x3046514100001000}, uint128 = 0x304651410000100001b2e28400003832}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3033, 0x0, 0x284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v8_half = {0x3033, 0x0, 0x284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_float = {0x3033, 0x1b30284, 0x1000, 0x30465141}, v2_double = {0x1b3028400003033, 0x3046514100001000}, v16_int8 = {0x33, 0x30, 0x0, 0x0, 0x84, 0x2, 0xb3, 0x1, 0x0, 0x10, 0x0, 0x0, 0x41, 0x51, 0x46, 0x30}, v8_int16 = {0x3033, 0x0, 0x284, 0x1b3, 0x1000, 0x0, 0x5141, 0x3046}, v4_int32 = {0x3033, 0x1b30284, 0x1000, 0x30465141}, v2_int64 = {0x1b3028400003033, 0x3046514100001000}, uint128 = 0x304651410000100001b3028400003033}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v8_half = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_float = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_double = {0x1b66284, 0x444e455f3346}, v16_int8 = {0x84, 0x62, 0xb6, 0x1, 0x0, 0x0, 0x0, 0x0, 0x46, 0x33, 0x5f, 0x45, 0x4e, 0x44, 0x0, 0x0}, v8_int16 = {0x6284, 0x1b6, 0x0, 0x0, 0x3346, 0x455f, 0x444e, 0x0}, v4_int32 = {0x1b66284, 0x0, 0x455f3346, 0x444e}, v2_int64 = {0x1b66284, 0x444e455f3346}, uint128 = 0x444e455f33460000000001b66284}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2015` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x8841d52b94a2256e`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 dd 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 98, line 90: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f438]        # 0x5555556e202b
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202b     93824993861675         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202b` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202b`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 38 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 98, line 91: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x5555555661c9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x504c, 0x4454, 0x4143, 0xc9d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x4143, 0xc9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0xc9d64143, 0x1000043a, 0x544f0000}, v2_double = {0xc9d641434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x41, 0xd6, 0xc9, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x4143, 0xc9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0xc9d64143, 0x1000043a, 0x544f0000}, v2_int64 = {0xc9d641434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043ac9d641434454504c}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x504c, 0x4454, 0x3843, 0xa9d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3843, 0xa9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0xa9d63843, 0x1000043a, 0x544f0000}, v2_double = {0xa9d638434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x38, 0xd6, 0xa9, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3843, 0xa9d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0xa9d63843, 0x1000043a, 0x544f0000}, v2_int64 = {0xa9d638434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043aa9d638434454504c}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x504c, 0x4454, 0x3643, 0x89d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3643, 0x89d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x89d63643, 0x1000043a, 0x544f0000}, v2_double = {0x89d636434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x36, 0xd6, 0x89, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3643, 0x89d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x89d63643, 0x1000043a, 0x544f0000}, v2_int64 = {0x89d636434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a89d636434454504c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x504c, 0x4454, 0x3443, 0x69d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3443, 0x69d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x69d63443, 0x1000043a, 0x544f0000}, v2_double = {0x69d634434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x34, 0xd6, 0x69, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3443, 0x69d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x69d63443, 0x1000043a, 0x544f0000}, v2_int64 = {0x69d634434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a69d634434454504c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x504c, 0x4454, 0x3143, 0x39d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3143, 0x39d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x39d63143, 0x1000043a, 0x544f0000}, v2_double = {0x39d631434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x31, 0xd6, 0x39, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3143, 0x39d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x39d63143, 0x1000043a, 0x544f0000}, v2_int64 = {0x39d631434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a39d631434454504c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x504c, 0x4454, 0x3343, 0x59d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3343, 0x59d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x59d63343, 0x1000043a, 0x544f0000}, v2_double = {0x59d633434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x33, 0xd6, 0x59, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3343, 0x59d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x59d63343, 0x1000043a, 0x544f0000}, v2_int64 = {0x59d633434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a59d633434454504c}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x504c, 0x4454, 0x3543, 0x79d6, 0x43a, 0x1000, 0x0, 0x544f}, v8_half = {0x504c, 0x4454, 0x3543, 0x79d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_float = {0x4454504c, 0x79d63543, 0x1000043a, 0x544f0000}, v2_double = {0x79d635434454504c, 0x544f00001000043a}, v16_int8 = {0x4c, 0x50, 0x54, 0x44, 0x43, 0x35, 0xd6, 0x79, 0x3a, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x54}, v8_int16 = {0x504c, 0x4454, 0x3543, 0x79d6, 0x43a, 0x1000, 0x0, 0x544f}, v4_int32 = {0x4454504c, 0x79d63543, 0x1000043a, 0x544f0000}, v2_int64 = {0x79d635434454504c, 0x544f00001000043a}, uint128 = 0x544f00001000043a79d635434454504c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v8_half = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_float = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_double = {0x10000442c9d6, 0x343043474e52574f}, v16_int8 = {0xd6, 0xc9, 0x42, 0x4, 0x0, 0x10, 0x0, 0x0, 0x4f, 0x57, 0x52, 0x4e, 0x47, 0x43, 0x30, 0x34}, v8_int16 = {0xc9d6, 0x442, 0x1000, 0x0, 0x574f, 0x4e52, 0x4347, 0x3430}, v4_int32 = {0x442c9d6, 0x1000, 0x4e52574f, 0x34304347}, v2_int64 = {0x10000442c9d6, 0x343043474e52574f}, uint128 = 0x343043474e52574f000010000442c9d6}
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e202b` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 d1 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 98, line 92: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43d]        # 0x5555556e203c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203c     93824993861692         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203c` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbffff8e4` and is now `0x5555556e203c`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3d f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 98, line 93: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x5555555661c9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e203c` and is now `0x55555796b8f8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 c5 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 98, line 94: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x5555555647f0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8f8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787bc4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 e7 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 98, line 95: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    rdi,[rip+0x17f43d]        # 0x5555556e204d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8841d52b94a2256e -8628381027911195282   cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd183313c     140736708423996        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204d     93824993861709         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204d` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x5555556e204d`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`48 8d 3d 3d f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 98, line 96: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    call   0x55555556474b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a5d0`. `rdi` was `0x5555556e204d` and is now `0x555557969b34`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x8841d52b94a2256e` and is now `0x7ffff7c12ac8`. `r10` was `0x7fffd183313c` and is now `0xa`. `r11` was `0x555555787bc4` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c10` and is now `0x555555562c15`. The instruction is 5 bytes long (`e8 36 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 98, line 97: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c17     <main+71>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 98, line 98: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main+71>:    je     0x555555562d46 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c1d     <main+77>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1d`. The instruction is 6 bytes long (`0f 84 29 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 98, line 99: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main+77>:    call   0x555555564c19 <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555588814c     93824995590476         ss     0x2b               43
* rcx 0x80               128                  * r11 0x555555887fcc     93824995590092         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x555555564a28     93824992299560         r13 0x1                1                      fs     0x0                0
* rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c22     <main+82>           gs_base 0x0                0
* r8  0x80               128                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_double = {0xc6908ffbfffff, 0x0}, v16_int8 = {0xff, 0xff, 0xbf, 0xff, 0x8, 0x69, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_int64 = {0xc6908ffbfffff, 0x0}, uint128 = 0xc6908ffbfffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x1b1b, 0xff1b, 0x4343, 0xff43, 0x4747, 0xff47, 0x4747, 0xff47}, v8_half = {0x1b1b, 0xff1b, 0x4343, 0xff43, 0x4747, 0xff47, 0x4747, 0xff47}, v4_float = {0xff1b1b1b, 0xff434343, 0xff474747, 0xff474747}, v2_double = {0xff434343ff1b1b1b, 0xff474747ff474747}, v16_int8 = {0x1b, 0x1b, 0x1b, 0xff, 0x43, 0x43, 0x43, 0xff, 0x47, 0x47, 0x47, 0xff, 0x47, 0x47, 0x47, 0xff}, v8_int16 = {0x1b1b, 0xff1b, 0x4343, 0xff43, 0x4747, 0xff47, 0x4747, 0xff47}, v4_int32 = {0xff1b1b1b, 0xff434343, 0xff474747, 0xff474747}, v2_int64 = {0xff434343ff1b1b1b, 0xff474747ff474747}, uint128 = 0xff474747ff474747ff434343ff1b1b1b}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb0b, 0xff0b, 0x4343, 0xff43, 0x2f2f, 0xff2f, 0x707, 0xff07}, v8_half = {0xb0b, 0xff0b, 0x4343, 0xff43, 0x2f2f, 0xff2f, 0x707, 0xff07}, v4_float = {0xff0b0b0b, 0xff434343, 0xff2f2f2f, 0xff070707}, v2_double = {0xff434343ff0b0b0b, 0xff070707ff2f2f2f}, v16_int8 = {0xb, 0xb, 0xb, 0xff, 0x43, 0x43, 0x43, 0xff, 0x2f, 0x2f, 0x2f, 0xff, 0x7, 0x7, 0x7, 0xff}, v8_int16 = {0xb0b, 0xff0b, 0x4343, 0xff43, 0x2f2f, 0xff2f, 0x707, 0xff07}, v4_int32 = {0xff0b0b0b, 0xff434343, 0xff2f2f2f, 0xff070707}, v2_int64 = {0xff434343ff0b0b0b, 0xff070707ff2f2f2f}, uint128 = 0xff070707ff2f2f2fff434343ff0b0b0b}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v8_half = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_float = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_double = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, v16_int8 = {0xb, 0xb, 0xb, 0xff, 0xb, 0xb, 0xb, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_int32 = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_int64 = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, uint128 = 0xff232323ff232323ff0b0b0bff0b0b0b}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x2727, 0xff27, 0x1313, 0xff13, 0x707, 0xff07, 0x707, 0xff07}, v8_half = {0x2727, 0xff27, 0x1313, 0xff13, 0x707, 0xff07, 0x707, 0xff07}, v4_float = {0xff272727, 0xff131313, 0xff070707, 0xff070707}, v2_double = {0xff131313ff272727, 0xff070707ff070707}, v16_int8 = {0x27, 0x27, 0x27, 0xff, 0x13, 0x13, 0x13, 0xff, 0x7, 0x7, 0x7, 0xff, 0x7, 0x7, 0x7, 0xff}, v8_int16 = {0x2727, 0xff27, 0x1313, 0xff13, 0x707, 0xff07, 0x707, 0xff07}, v4_int32 = {0xff272727, 0xff131313, 0xff070707, 0xff070707}, v2_int64 = {0xff131313ff272727, 0xff070707ff070707}, uint128 = 0xff070707ff070707ff131313ff272727}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x1b1b, 0xff1b, 0x2727, 0xff27, 0x2323, 0xff23, 0x1b1b, 0xff1b}, v8_half = {0x1b1b, 0xff1b, 0x2727, 0xff27, 0x2323, 0xff23, 0x1b1b, 0xff1b}, v4_float = {0xff1b1b1b, 0xff272727, 0xff232323, 0xff1b1b1b}, v2_double = {0xff272727ff1b1b1b, 0xff1b1b1bff232323}, v16_int8 = {0x1b, 0x1b, 0x1b, 0xff, 0x27, 0x27, 0x27, 0xff, 0x23, 0x23, 0x23, 0xff, 0x1b, 0x1b, 0x1b, 0xff}, v8_int16 = {0x1b1b, 0xff1b, 0x2727, 0xff27, 0x2323, 0xff23, 0x1b1b, 0xff1b}, v4_int32 = {0xff1b1b1b, 0xff272727, 0xff232323, 0xff1b1b1b}, v2_int64 = {0xff272727ff1b1b1b, 0xff1b1b1bff232323}, uint128 = 0xff1b1b1bff232323ff272727ff1b1b1b}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x2f2f, 0xff2f, 0x3737, 0xff37, 0xb0b, 0xff0b, 0x1b1b, 0xff1b}, v8_half = {0x2f2f, 0xff2f, 0x3737, 0xff37, 0xb0b, 0xff0b, 0x1b1b, 0xff1b}, v4_float = {0xff2f2f2f, 0xff373737, 0xff0b0b0b, 0xff1b1b1b}, v2_double = {0xff373737ff2f2f2f, 0xff1b1b1bff0b0b0b}, v16_int8 = {0x2f, 0x2f, 0x2f, 0xff, 0x37, 0x37, 0x37, 0xff, 0xb, 0xb, 0xb, 0xff, 0x1b, 0x1b, 0x1b, 0xff}, v8_int16 = {0x2f2f, 0xff2f, 0x3737, 0xff37, 0xb0b, 0xff0b, 0x1b1b, 0xff1b}, v4_int32 = {0xff2f2f2f, 0xff373737, 0xff0b0b0b, 0xff1b1b1b}, v2_int64 = {0xff373737ff2f2f2f, 0xff1b1b1bff0b0b0b}, uint128 = 0xff1b1b1bff0b0b0bff373737ff2f2f2f}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v8_half = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_float = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_double = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, v16_int8 = {0xb, 0xb, 0xb, 0xff, 0xb, 0xb, 0xb, 0xff, 0x23, 0x23, 0x23, 0xff, 0x23, 0x23, 0x23, 0xff}, v8_int16 = {0xb0b, 0xff0b, 0xb0b, 0xff0b, 0x2323, 0xff23, 0x2323, 0xff23}, v4_int32 = {0xff0b0b0b, 0xff0b0b0b, 0xff232323, 0xff232323}, v2_int64 = {0xff0b0b0bff0b0b0b, 0xff232323ff232323}, uint128 = 0xff232323ff232323ff0b0b0bff0b0b0b}
```

- **What:** It calls a function that we did not write: `Load_Pictures`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x55555592f0d0` and is now `0x80`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a5d0` and is now `0x555555564a28`. `rdi` was `0x555557969b34` and is now `0x323041484345544f`. `r8` was `0x502010` and is now `0x80`. `r9` was `0x7ffff7c12ac8` and is now `0x5555556ad660`. `r10` was `0xa` and is now `0x55555588814c`. `r11` was `0x7ffff7c12ac0` and is now `0x555555887fcc`. `rip` was `0x555555562c1d` and is now `0x555555562c22`. The instruction is 5 bytes long (`e8 f7 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 98, line 100: `movups xmm0, [Start_Eye]`

*load all four numbers*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main+82>:    movups xmm0,XMMWORD PTR [rip+0x17f42a]        # 0x5555556e2053
(gdb) x/16xb 0x5555556e2053
0x5555556e2053:    0x00    0x00    0x96    0x43    0x00    0x00    0x40    0x43
0x5555556e205b:    0x00    0x00    0x60    0x42    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555588814c     93824995590476         ss     0x2b               43
  rcx 0x80               128                    r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x555555564a28     93824992299560         r13 0x1                1                      fs     0x0                0
  rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c29     <main+89>           gs_base 0x0                0
  r8  0x80               128                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/16xb 0x5555556e2053
0x5555556e2053:    0x00    0x00    0x96    0x43    0x00    0x00    0x40    0x43
0x5555556e205b:    0x00    0x00    0x60    0x42    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_float = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_double = {0x4340000043960000, 0x42600000}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0, 0x0, 0x40, 0x43, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_int32 = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_int64 = {0x4340000043960000, 0x42600000}, uint128 = 0x426000004340000043960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2053`. That is the place that we call `Start_Eye`. It copies 16 bytes at once from the memory at `[Start_Eye]` into `xmm0`. These are four floats: ` 300 192 56 0`
- **Registers:**  `rip` was `0x555555562c22` and is now `0x555555562c29`. The instruction is 7 bytes long (`0f 10 05 2a f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2053` (`Start_Eye`): `00 00 96 43 00 00 40 43 00 00 60 42 00 00 00 00`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 98, line 101: `movups [Eye], xmm0`

*the angle lies behind the height*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main+89>:    movups XMMWORD PTR [rip+0x33a6a4],xmm0        # 0x55555589d2d4
(gdb) x/16xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x55555589d2dc:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc                12                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555588814c     93824995590476         ss     0x2b               43
  rcx 0x80               128                    r11 0x555555887fcc     93824995590092         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x555555564a28     93824992299560         r13 0x1                1                      fs     0x0                0
  rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c30     <main.main_Next>    gs_base 0x0                0
  r8  0x80               128                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) x/16xb 0x55555589d2d4
0x55555589d2d4:    0x00    0x00    0x96    0x43    0x00    0x00    0x40    0x43
0x55555589d2dc:    0x00    0x00    0x60    0x42    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v8_half = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_float = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_double = {0x4340000043960000, 0x42600000}, v16_int8 = {0x0, 0x0, 0x96, 0x43, 0x0, 0x0, 0x40, 0x43, 0x0, 0x0, 0x60, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4396, 0x0, 0x4340, 0x0, 0x4260, 0x0, 0x0}, v4_int32 = {0x43960000, 0x43400000, 0x42600000, 0x0}, v2_int64 = {0x4340000043960000, 0x42600000}, uint128 = 0x426000004340000043960000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555589d2d4`. It copies 16 bytes at once from `xmm0` into the memory at `[Eye]`. These are four floats: ` 300 192 56 0`
- **Registers:**  `rip` was `0x555555562c29` and is now `0x555555562c30`. The instruction is 7 bytes long (`0f 11 05 a4 a6 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555589d2d4` were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 96 43 00 00 40 43 00 00 60 42 00 00 00 00`. The lowest byte stands first.

#### Step 18 of 98, line 103: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Next>:    call   0x555555564f65 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c35     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe600, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe600, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe600, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe600, 0x7ffff4dbe82f}, v16_int8 = {0x0, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe600, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe600, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe600, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe600}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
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
- **Registers:**  `rax` was `0xc` and is now `0x1`. `rcx` was `0x80` and is now `0x2`. `rsi` was `0x555555564a28` and is now `0x1`. `rdi` was `0x323041484345544f` and is now `0x7fffebd4d3ac`. `r8` was `0x80` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x55555588814c` and is now `0x7fffffffe5a0`. `r11` was `0x555555887fcc` and is now `0x1`. `rip` was `0x555555562c30` and is now `0x555555562c35`. The instruction is 5 bytes long (`e8 30 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 98, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c37     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c37`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 98, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c37 <main.main_Next+7>:    je     0x555555562d46 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c3d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c37` and is now `0x555555562c3d`. The instruction is 6 bytes long (`0f 84 09 01 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 98, line 106: `mov edi, KEY_LEFT`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next+13>:    mov    edi,0x107
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5a0     140737488348576        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c42     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It puts the number 263 (in hex `0x107`) into `edi`. That fills 4 bytes. Before, `edi` held `0xebd4d3ac`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x107`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`bf 07 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 98, line 107: `call IsKeyDown wrt ..plt`

*is it held?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+18>:    call   0x555555562e16 <IsKeyDown>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c47     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyDown wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x7fffffffe5a0` and is now `0x5555556e209c`. `rip` was `0x555555562c42` and is now `0x555555562c47`. The instruction is 5 bytes long (`e8 cf 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 98, line 108: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main.main_Next+23>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c49     <main.main_Next+25>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c47` and is now `0x555555562c49`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 98, line 109: `jz .main_Right`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+25>:    je     0x555555562c6f <main.main_Right>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e209c     93824993861788         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8b8     140737488349368        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x107              263                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe830     0x7fffffffe830         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c6f     <main.main_Right>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe790:    0x0000000000000001    0x00007fffffffe8b8
0x7fffffffe7a0:    0x00000001ffffe8c8    0x0000555555562bd0
0x7fffffffe7b0:    0x00007fffffffe7e0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Right`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c6f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 24 of the 98 steps of `door`.** You find all of them in the extra book [57-walls.pdf](../textbook/steps/57-walls.pdf).

The other steps follow in [Week 82a](../WEEK082/WEEK082a.md).

---

## More Programs

The extra book [57-walls.pdf](../textbook/steps/57-walls.pdf) shows the steps of the other programs of this chapter, too: `broken` (36), `fixed` (36), `flicker` (99), `poster` (123).

[Back to Week 81](WEEK081.md)
