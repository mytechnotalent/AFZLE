# Week 87a: Every Line and Every Step in GDB

This is the second notebook of [Week 87](WEEK087.md), *Collision: Walls That Stop You and Stairs That Carry You*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `solid.asm`: the source code

```nasm
;
; FILE: solid.asm
;
; DESCRIPTION:
; You walk, slide, climb and fall.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Floors                                              ; draws all floors and ceilings
extern Draw_Walls                                               ; draws all walls of the map
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Stop_Light                                               ; lets the usual shader draw
extern Stop_View                                                ; goes back to flat drawing
extern Turn_Player                                              ; turns the player
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Solid", 0                                          ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map with a real body.
;
; @details Walls stop the player, and steps can be climbed.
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
  call      Make_Floors                                         ; cut the floors
  call      Load_Pictures                                       ; load the pictures
  call      Load_Light                                          ; build the shader
  call      Place_Player                                        ; go to the start
  lea       rdi, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Turn_Player                                         ; where does the player look?
  call      Walk_Player                                         ; where does the player go?
  lea       rdi, [Player]                                       ; load the player
  movss     xmm0, [Move_X]                                      ; load the way, X
  movss     xmm1, [Move_Y]                                      ; load the way, Y
  call      Move_Body                                           ; go there, if there is room
  lea       rdi, [Player]                                       ; load the player
  call      Fall_Body                                           ; stand on the floor, or fall
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Stop_Light                                          ; the usual shader draws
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
| 18       | `extern Draw_Floors`                                      | `Draw_Floors` is not in this file. The linker finds it in another file. |
| 19       | `extern Draw_Walls`                                       | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 20       | `extern Drop_Body`                                        | `Drop_Body` is not in this file. The linker finds it in another file. |
| 21       | `extern Fall_Body`                                        | `Fall_Body` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 23       | `extern Load_Light`                                       | `Load_Light` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Pictures`                                    | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 26       | `extern Make_Floors`                                      | `Make_Floors` is not in this file. The linker finds it in another file. |
| 27       | `extern Move_Body`                                        | `Move_Body` is not in this file. The linker finds it in another file. |
| 28       | `extern Move_X`                                           | `Move_X` is not in this file. The linker finds it in a library. |
| 29       | `extern Move_Y`                                           | `Move_Y` is not in this file. The linker finds it in a library. |
| 30       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 31       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 32       | `extern Place_Player`                                     | `Place_Player` is not in this file. The linker finds it in another file. |
| 33       | `extern Player`                                           | `Player` is not in this file. The linker finds it in a library. |
| 34       | `extern Set_Eye`                                          | `Set_Eye` is not in this file. The linker finds it in another file. |
| 35       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 36       | `extern Start_Light`                                      | `Start_Light` is not in this file. The linker finds it in another file. |
| 37       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 38       | `extern Stop_Light`                                       | `Stop_Light` is not in this file. The linker finds it in another file. |
| 39       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 40       | `extern Turn_Player`                                      | `Turn_Player` is not in this file. The linker finds it in another file. |
| 41       | `extern Walk_Player`                                      | `Walk_Player` is not in this file. The linker finds it in another file. |
| 43       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 49       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 50       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 51       | `db "Solid", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 52       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 53       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 54       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 55       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 56       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 57       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 58       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 59       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 65       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 75       | `main:`                                                   | The function `main` begins here. What it does: Walks through the map with a real body. |
| 76       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 77       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 78       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 80       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 81       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 82       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 84       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 87       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 89       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 90       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 91       | `call Make_Floors`                                        | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 92       | `call Load_Pictures`                                      | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 93       | `call Load_Light`                                         | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 94       | `call Place_Player`                                       | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 95       | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `call Drop_Body`                                          | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 97       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 98       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 99       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 100      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 101      | `call Turn_Player`                                        | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 102      | `call Walk_Player`                                        | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 103      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 104      | `movss xmm0, [Move_X]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Move_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 105      | `movss xmm1, [Move_Y]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Move_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 106      | `call Move_Body`                                          | It calls the function `Move_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Body`. When `Move_Body` is done, its `ret` comes back to the next line. What `Move_Body` does: Moves a body along the walls. |
| 107      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `call Fall_Body`                                          | It calls the function `Fall_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Fall_Body`. When `Fall_Body` is done, its `ret` comes back to the next line. What `Fall_Body` does: Lets a body stand or fall. |
| 109      | `call Set_Eye`                                            | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 110      | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 111      | `call Start_Light`                                        | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 112      | `call Draw_Walls`                                         | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 113      | `call Draw_Floors`                                        | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 114      | `call Stop_Light`                                         | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 115      | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 116      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 117      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 118      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 119      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 120      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 121      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 122      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 123      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 129      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `solid` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK087
$ ../engine/build.sh solid
Built: solid
$ gdb -q ./solid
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
$ ./step.sh 87 solid
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 64, line 77: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe7f8`. The processor calculates 0x7fffffffe7f8 − 8 = 0x7fffffffe7f0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 64, line 78: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 64, line 79: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564e90 <Open_Screen>
(gdb) nexti
[New LWP 103674]
[New LWP 103675]
[New LWP 103676]
[New LWP 103677]
[New LWP 103680]
[New LWP 103681]
[New LWP 103682]
[New LWP 103683]
[New LWP 103684]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe938` and is now `0x71c18690`. `rsi` was `0x7fffffffe928` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 b0 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 64, line 80: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2016`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 64, line 81: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2016` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x5964a963807058e9`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 2d 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 64, line 82: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f439]        # 0x5555556e202c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202c     93824993861676         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202c` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202c`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 39 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 64, line 83: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e202c` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 21 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 64, line 84: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e203d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203d     93824993861693         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203d` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbffff8e4` and is now `0x5555556e203d`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 64, line 85: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e203d` and is now `0x55555796b8f8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 15 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 64, line 86: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x555555564740 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8f8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787ba4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 37 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 64, line 87: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e204e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5964a963807058e9 6441459611868354793    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd183313c     140736708423996        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204e     93824993861710         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204e` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x5555556e204e`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 64, line 88: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    call   0x55555556469b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a5d0`. `rdi` was `0x5555556e204e` and is now `0x555557969b34`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x5964a963807058e9` and is now `0x7ffff7c12ac8`. `r10` was `0x7fffd183313c` and is now `0xa`. `r11` was `0x555555787ba4` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c10` and is now `0x555555562c15`. The instruction is 5 bytes long (`e8 86 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 64, line 89: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c17     <main+71>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 64, line 90: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main+71>:    je     0x555555562ca2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c1d     <main+77>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1d`. The instruction is 6 bytes long (`0f 84 85 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 64, line 91: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main+77>:    call   0x555555563bd2 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
* rcx 0x84               132                  * r11 0x555555707e60     93824994016864         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x7fffffffe0d0     140737488347344        r13 0x1                1                      fs     0x0                0
* rdi 0x55555796af22     93825030074146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c22     <main+82>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x84`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a5d0` and is now `0x7fffffffe0d0`. `rdi` was `0x555557969b34` and is now `0x55555796af22`. `r10` was `0xa` and is now `0x44200000443c0000`. `r11` was `0x7ffff7c12ac0` and is now `0x555555707e60`. `rip` was `0x555555562c1d` and is now `0x555555562c22`. The instruction is 5 bytes long (`e8 b0 0f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 64, line 92: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main+82>:    call   0x555555564b69 <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555588812c     93824995590444         ss     0x2b               43
* rcx 0x80               128                  * r11 0x555555887fac     93824995590060         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555555564978     93824992299384         r13 0x1                1                      fs     0x0                0
* rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c27     <main+87>           gs_base 0x0                0
* r8  0x80               128                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x80`. `rsi` was `0x7fffffffe0d0` and is now `0x555555564978`. `rdi` was `0x55555796af22` and is now `0x323041484345544f`. `r8` was `0x502010` and is now `0x80`. `r9` was `0x7ffff7c12ac8` and is now `0x5555556ad660`. `r10` was `0x44200000443c0000` and is now `0x55555588812c`. `r11` was `0x555555707e60` and is now `0x555555887fac`. `rip` was `0x555555562c22` and is now `0x555555562c27`. The instruction is 5 bytes long (`e8 42 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 64, line 93: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+87>:    call   0x5555555643c0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x32               50                   * r11 0x0                0                      ds     0x0                0
* rdx 0x555555afdde0     93824998170080         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x5555583d7ee0     93825041006304         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c2c     <main+92>           gs_base 0x0                0
* r8  0xaf286bca2203bab8 -5825287602105501000   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6574, 0x7478, 0x7275, 0x3065, 0xe00, 0xf4bb, 0x7853, 0x4cf4}, v8_half = {0x6574, 0x7478, 0x7275, 0x3065, 0xe00, 0xf4bb, 0x7853, 0x4cf4}, v4_float = {0x74786574, 0x30657275, 0xf4bb0e00, 0x4cf47853}, v2_double = {0x3065727574786574, 0x4cf47853f4bb0e00}, v16_int8 = {0x74, 0x65, 0x78, 0x74, 0x75, 0x72, 0x65, 0x30, 0x0, 0xe, 0xbb, 0xf4, 0x53, 0x78, 0xf4, 0x4c}, v8_int16 = {0x6574, 0x7478, 0x7275, 0x3065, 0xe00, 0xf4bb, 0x7853, 0x4cf4}, v4_int32 = {0x74786574, 0x30657275, 0xf4bb0e00, 0x4cf47853}, v2_int64 = {0x3065727574786574, 0x4cf47853f4bb0e00}, uint128 = 0x4cf47853f4bb0e003065727574786574}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffffff, 0xffffff, 0x0, 0x0}, v2_double = {0xffffffffffffff, 0x0}, v16_int8 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffffff, 0xffffff, 0x0, 0x0}, v2_int64 = {0xffffffffffffff, 0x0}, uint128 = 0xffffffffffffff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0xff, 0x0}, v2_double = {0x0, 0xff}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0xff, 0x0}, v2_int64 = {0x0, 0xff}, uint128 = 0xff0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xddb8, 0x584b, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xddb8, 0x584b, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x584bddb8, 0x5555, 0x0, 0x0}, v2_double = {0x5555584bddb8, 0x0}, v16_int8 = {0xb8, 0xdd, 0x4b, 0x58, 0x55, 0x55, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xddb8, 0x584b, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x584bddb8, 0x5555, 0x0, 0x0}, v2_int64 = {0x5555584bddb8, 0x0}, uint128 = 0x5555584bddb8}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1, 0x0, 0x0, 0x0}, v2_double = {0x1, 0x0}, v16_int8 = {0x1, 0x0 <repeats 15 times>}, v8_int16 = {0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1, 0x0, 0x0, 0x0}, v2_int64 = {0x1, 0x0}, uint128 = 0x1}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x71c8, 0x584d, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x71c8, 0x584d, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x584d71c8, 0x5555, 0x0, 0x0}, v2_double = {0x5555584d71c8, 0x0}, v16_int8 = {0xc8, 0x71, 0x4d, 0x58, 0x55, 0x55, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x71c8, 0x584d, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x584d71c8, 0x5555, 0x0, 0x0}, v2_int64 = {0x5555584d71c8, 0x0}, uint128 = 0x5555584d71c8}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x3566, 0x3235, 0x3630, 0x6630, 0x6662, 0x3534}, v8_half = {0x0, 0x0, 0x3566, 0x3235, 0x3630, 0x6630, 0x6662, 0x3534}, v4_float = {0x0, 0x32353566, 0x66303630, 0x35346662}, v2_double = {0x3235356600000000, 0x3534666266303630}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x66, 0x35, 0x35, 0x32, 0x30, 0x36, 0x30, 0x66, 0x62, 0x66, 0x34, 0x35}, v8_int16 = {0x0, 0x0, 0x3566, 0x3235, 0x3630, 0x6630, 0x6662, 0x3534}, v4_int32 = {0x0, 0x32353566, 0x66303630, 0x35346662}, v2_int64 = {0x3235356600000000, 0x3534666266303630}, uint128 = 0x35346662663036303235356600000000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x5c5e, 0x4040, 0x4945, 0x4758, 0x4059, 0x6352, 0x6314, 0x6969}, v8_half = {0x5c5e, 0x4040, 0x4945, 0x4758, 0x4059, 0x6352, 0x6314, 0x6969}, v4_float = {0x40405c5e, 0x47584945, 0x63524059, 0x69696314}, v2_double = {0x4758494540405c5e, 0x6969631463524059}, v16_int8 = {0x5e, 0x5c, 0x40, 0x40, 0x45, 0x49, 0x58, 0x47, 0x59, 0x40, 0x52, 0x63, 0x14, 0x63, 0x69, 0x69}, v8_int16 = {0x5c5e, 0x4040, 0x4945, 0x4758, 0x4059, 0x6352, 0x6314, 0x6969}, v4_int32 = {0x40405c5e, 0x47584945, 0x63524059, 0x69696314}, v2_int64 = {0x4758494540405c5e, 0x6969631463524059}, uint128 = 0x69696314635240594758494540405c5e}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x68de, 0x1a0, 0x4ac9, 0x1fc, 0x9283, 0x17a, 0x9fc5, 0x130}, v8_half = {0x68de, 0x1a0, 0x4ac9, 0x1fc, 0x9283, 0x17a, 0x9fc5, 0x130}, v4_float = {0x1a068de, 0x1fc4ac9, 0x17a9283, 0x1309fc5}, v2_double = {0x1fc4ac901a068de, 0x1309fc5017a9283}, v16_int8 = {0xde, 0x68, 0xa0, 0x1, 0xc9, 0x4a, 0xfc, 0x1, 0x83, 0x92, 0x7a, 0x1, 0xc5, 0x9f, 0x30, 0x1}, v8_int16 = {0x68de, 0x1a0, 0x4ac9, 0x1fc, 0x9283, 0x17a, 0x9fc5, 0x130}, v4_int32 = {0x1a068de, 0x1fc4ac9, 0x17a9283, 0x1309fc5}, v2_int64 = {0x1fc4ac901a068de, 0x1309fc5017a9283}, uint128 = 0x1309fc5017a928301fc4ac901a068de}
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x80` and is now `0x32`. `rdx` was `0x0` and is now `0x555555afdde0`. `rsi` was `0x555555564978` and is now `0x5555556ad88a`. `rdi` was `0x323041484345544f` and is now `0x5555583d7ee0`. `r8` was `0x80` and is now `0xaf286bca2203bab8`. `r9` was `0x5555556ad660` and is now `0x8`. `r10` was `0x55555588812c` and is now `0x8`. `r11` was `0x555555887fac` and is now `0x0`. `rip` was `0x555555562c27` and is now `0x555555562c2c`. The instruction is 5 bytes long (`e8 94 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 64, line 94: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main+92>:    call   0x555555564e3b <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557f6a440     93825036362816         ss     0x2b               43
  rcx 0x32               50                   * r11 0x15               21                     ds     0x0                0
  rdx 0x555555afdde0     93824998170080         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
  rdi 0x5555583d7ee0     93825041006304         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c31     <main+97>           gs_base 0x0                0
  r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `r10` was `0x8` and is now `0x555557f6a440`. `r11` was `0x0` and is now `0x15`. `rip` was `0x555555562c2c` and is now `0x555555562c31`. The instruction is 5 bytes long (`e8 0a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 64, line 95: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main+97>:    lea    rdi,[rip+0x18277c]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557f6a440     93825036362816         ss     0x2b               43
  rcx 0x32               50                     r11 0x15               21                     ds     0x0                0
  rdx 0x555555afdde0     93824998170080         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c38     <main+104>          gs_base 0x0                0
  r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rdi` was `0x5555583d7ee0` and is now `0x5555556e53b4`. `rip` was `0x555555562c31` and is now `0x555555562c38`. The instruction is 7 bytes long (`48 8d 3d 7c 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 64, line 96: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main+104>:    call   0x555555565290 <Drop_Body>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c3d
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x32               50                     r11 0x15               21                     ds     0x0                0
  rdx 0x555555afdde0     93824998170080         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c3d     <main.main_Next>    gs_base 0x0                0
  r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x5555, 0x0, 0x0}, v2_double = {0x555543000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x55, 0x55, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4300, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x5555, 0x0, 0x0}, v2_int64 = {0x555543000000, 0x0}, uint128 = 0x555543000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rdi` was `0x5555556e53b4` and is now `0x55555796ad06`. `r10` was `0x555557f6a440` and is now `0x555557978740`. `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 53 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 64, line 98: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next>:    call   0x555555564eb5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe610     140737488348688        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c42     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe670, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe670, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe670, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe670, 0x7ffff4dbe82f}, v16_int8 = {0x70, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe670, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe670, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe670, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe670}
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
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x32` and is now `0x2`. `rdx` was `0x555555afdde0` and is now `0x0`. `rsi` was `0x5555556ad88a` and is now `0x1`. `rdi` was `0x55555796ad06` and is now `0x7fffebd4d3ac`. `r8` was `0xaf286bca2203bab8` and is now `0x1`. `r9` was `0x8` and is now `0x1`. `r10` was `0x555557978740` and is now `0x7fffffffe610`. `r11` was `0x15` and is now `0x1`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`e8 73 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 64, line 99: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe610     140737488348688        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c44     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c44`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 64, line 100: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Next+7>:    je     0x555555562ca2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe610     140737488348688        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c46     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`74 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 64, line 101: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c46 <main.main_Next+9>:    call   0x555555564c1b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c4b     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe610` and is now `0x5555556e2094`. `rip` was `0x555555562c46` and is now `0x555555562c4b`. The instruction is 5 bytes long (`e8 d0 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 64, line 102: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+14>:    call   0x555555564ce5 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c50     <main.main_Next+19>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c4b` and is now `0x555555562c50`. The instruction is 5 bytes long (`e8 95 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 64, line 103: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Next+19>:    lea    rdi,[rip+0x18275d]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c57     <main.main_Next+26>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53b4`. `rip` was `0x555555562c50` and is now `0x555555562c57`. The instruction is 7 bytes long (`48 8d 3d 5d 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 64, line 104: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x32d355]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c5f     <main.main_Next+34>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5f`. The instruction is 8 bytes long (`f3 0f 10 05 55 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 28 of 64, line 105: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Next+34>:    movss  xmm1,DWORD PTR [rip+0x32d351]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c67     <main.main_Next+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5f` and is now `0x555555562c67`. The instruction is 8 bytes long (`f3 0f 10 0d 51 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 29 of 64, line 106: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+42>:    call   0x5555555651ba <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c6c     <main.main_Next+47>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43000000`. `r10` was `0x5555556e2094` and is now `0x555557978740`. `rip` was `0x555555562c67` and is now `0x555555562c6c`. The instruction is 5 bytes long (`e8 4e 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 64, line 107: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c6c <main.main_Next+47>:    lea    rdi,[rip+0x182741]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c73     <main.main_Next+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c6c` and is now `0x555555562c73`. The instruction is 7 bytes long (`48 8d 3d 41 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 64, line 108: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+54>:    call   0x555555565227 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c78     <main.main_Next+59>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 af 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 64, line 109: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+59>:    call   0x555555564ddf <Set_Eye>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c7d     <main.main_Next+64>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`e8 62 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 64, line 110: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+64>:    call   0x555555565fde <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c82     <main.main_Next+69>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xdf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, uint128 = 0xc2df79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xcf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, uint128 = 0xc2cf79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xdf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, uint128 = 0xc2df79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc08888a9}, v2_double = {0x8000000080000000, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x8000000080000000, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xc2c7, 0x3d26, 0xc9d5, 0xbf7f, 0x0, 0x0, 0xeecf, 0x433b}, v8_half = {0xc2c7, 0x3d26, 0xc9d5, 0xbf7f, 0x0, 0x0, 0xeecf, 0x433b}, v4_float = {0x3d26c2c7, 0xbf7fc9d5, 0x0, 0x433beecf}, v2_double = {0xbf7fc9d53d26c2c7, 0x433beecf00000000}, v16_int8 = {0xc7, 0xc2, 0x26, 0x3d, 0xd5, 0xc9, 0x7f, 0xbf, 0x0, 0x0, 0x0, 0x0, 0xcf, 0xee, 0x3b, 0x43}, v8_int16 = {0xc2c7, 0x3d26, 0xc9d5, 0xbf7f, 0x0, 0x0, 0xeecf, 0x433b}, v4_int32 = {0x3d26c2c7, 0xbf7fc9d5, 0x0, 0x433beecf}, v2_int64 = {0xbf7fc9d53d26c2c7, 0x433beecf00000000}, uint128 = 0x433beecf00000000bf7fc9d53d26c2c7}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43000000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x5555556e53b4` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x5555579562a0`. `rip` was `0x555555562c7d` and is now `0x555555562c82`. The instruction is 5 bytes long (`e8 5c 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 64, line 111: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+69>:    call   0x5555555643eb <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555afdde0     93824998170080         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c87     <main.main_Next+74>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xcf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, uint128 = 0xc2cf79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xdf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2df}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2df79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2df79d300000000}, uint128 = 0xc2df79d3000000003d26c2ee3f7fca11}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afdde0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562c82` and is now `0x555555562c87`. The instruction is 5 bytes long (`e8 64 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 64, line 112: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562c87 <main.main_Next+74>:    call   0x55555556666f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c8c     <main.main_Next+79>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afdde0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043450`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d10`. `r10` was `0x555557978740` and is now `0x5555558fd368`. `rip` was `0x555555562c87` and is now `0x555555562c8c`. The instruction is 5 bytes long (`e8 e3 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 64, line 113: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+79>:    call   0x555555563d4c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c91     <main.main_Next+84>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x0` and is now `0x555558043450`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562c8c` and is now `0x555555562c91`. The instruction is 5 bytes long (`e8 bb 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 64, line 114: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562c91 <main.main_Next+84>:    call   0x555555564407 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c96     <main.main_Next+89>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096        eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2d00, 0xffe3, 0x9100, 0xffba, 0x700, 0x1d, 0x9b00, 0x36}, v8_half = {0x2d00, 0xffe3, 0x9100, 0xffba, 0x700, 0x1d, 0x9b00, 0x36}, v4_float = {0xffe32d00, 0xffba9100, 0x1d0700, 0x369b00}, v2_double = {0xffba9100ffe32d00, 0x369b00001d0700}, v16_int8 = {0x0, 0x2d, 0xe3, 0xff, 0x0, 0x91, 0xba, 0xff, 0x0, 0x7, 0x1d, 0x0, 0x0, 0x9b, 0x36, 0x0}, v8_int16 = {0x2d00, 0xffe3, 0x9100, 0xffba, 0x700, 0x1d, 0x9b00, 0x36}, v4_int32 = {0xffe32d00, 0xffba9100, 0x1d0700, 0x369b00}, v2_int64 = {0xffba9100ffe32d00, 0x369b00001d0700}, uint128 = 0x369b00001d0700ffba9100ffe32d00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x6cb5, 0xfa70, 0xffff, 0xffff, 0xcc00, 0xffff, 0xd400, 0xe}, v8_half = {0x6cb5, 0xfa70, 0xffff, 0xffff, 0xcc00, 0xffff, 0xd400, 0xe}, v4_float = {0xfa706cb5, 0xffffffff, 0xffffcc00, 0xed400}, v2_double = {0xfffffffffa706cb5, 0xed400ffffcc00}, v16_int8 = {0xb5, 0x6c, 0x70, 0xfa, 0xff, 0xff, 0xff, 0xff, 0x0, 0xcc, 0xff, 0xff, 0x0, 0xd4, 0xe, 0x0}, v8_int16 = {0x6cb5, 0xfa70, 0xffff, 0xffff, 0xcc00, 0xffff, 0xd400, 0xe}, v4_int32 = {0xfa706cb5, 0xffffffff, 0xffffcc00, 0xed400}, v2_int64 = {0xfffffffffa706cb5, 0xed400ffffcc00}, uint128 = 0xed400ffffcc00fffffffffa706cb5}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xd840, 0xc21, 0x0, 0x0, 0x2d00, 0xffe3, 0x9100, 0xffba}, v8_half = {0xd840, 0xc21, 0x0, 0x0, 0x2d00, 0xffe3, 0x9100, 0xffba}, v4_float = {0xc21d840, 0x0, 0xffe32d00, 0xffba9100}, v2_double = {0xc21d840, 0xffba9100ffe32d00}, v16_int8 = {0x40, 0xd8, 0x21, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x2d, 0xe3, 0xff, 0x0, 0x91, 0xba, 0xff}, v8_int16 = {0xd840, 0xc21, 0x0, 0x0, 0x2d00, 0xffe3, 0x9100, 0xffba}, v4_int32 = {0xc21d840, 0x0, 0xffe32d00, 0xffba9100}, v2_int64 = {0xc21d840, 0xffba9100ffe32d00}, uint128 = 0xffba9100ffe32d00000000000c21d840}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v8_half = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_float = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_double = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, v16_int8 = {0x11, 0xca, 0x7f, 0x3f, 0xee, 0xc2, 0x26, 0x3d, 0x0, 0x0, 0x0, 0x0, 0xd3, 0x79, 0xcf, 0xc2}, v8_int16 = {0xca11, 0x3f7f, 0xc2ee, 0x3d26, 0x0, 0x0, 0x79d3, 0xc2cf}, v4_int32 = {0x3f7fca11, 0x3d26c2ee, 0x0, 0xc2cf79d3}, v2_int64 = {0x3d26c2ee3f7fca11, 0xc2cf79d300000000}, uint128 = 0xc2cf79d3000000003d26c2ee3f7fca11}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xecab, 0x1a46, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xecab, 0x1a46, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1a46ecab, 0x0, 0x0, 0x0}, v2_double = {0x1a46ecab, 0x0}, v16_int8 = {0xab, 0xec, 0x46, 0x1a, 0x0 <repeats 12 times>}, v8_int16 = {0xecab, 0x1a46, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1a46ecab, 0x0, 0x0, 0x0}, v2_int64 = {0x1a46ecab, 0x0}, uint128 = 0x1a46ecab}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x977d, 0xf289, 0x7790, 0x0, 0xb37c, 0xffe4, 0x8664, 0x0}, v8_half = {0x977d, 0xf289, 0x7790, 0x0, 0xb37c, 0xffe4, 0x8664, 0x0}, v4_float = {0xf289977d, 0x7790, 0xffe4b37c, 0x8664}, v2_double = {0x7790f289977d, 0x8664ffe4b37c}, v16_int8 = {0x7d, 0x97, 0x89, 0xf2, 0x90, 0x77, 0x0, 0x0, 0x7c, 0xb3, 0xe4, 0xff, 0x64, 0x86, 0x0, 0x0}, v8_int16 = {0x977d, 0xf289, 0x7790, 0x0, 0xb37c, 0xffe4, 0x8664, 0x0}, v4_int32 = {0xf289977d, 0x7790, 0xffe4b37c, 0x8664}, v2_int64 = {0x7790f289977d, 0x8664ffe4b37c}, uint128 = 0x8664ffe4b37c00007790f289977d}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x2d00, 0xffe3, 0x0, 0x0, 0xcc00, 0xffff, 0x0, 0x0}, v8_half = {0x2d00, 0xffe3, 0x0, 0x0, 0xcc00, 0xffff, 0x0, 0x0}, v4_float = {0xffe32d00, 0x0, 0xffffcc00, 0x0}, v2_double = {0xffe32d00, 0xffffcc00}, v16_int8 = {0x0, 0x2d, 0xe3, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0xcc, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2d00, 0xffe3, 0x0, 0x0, 0xcc00, 0xffff, 0x0, 0x0}, v4_int32 = {0xffe32d00, 0x0, 0xffffcc00, 0x0}, v2_int64 = {0xffe32d00, 0xffffcc00}, uint128 = 0xffffcc0000000000ffe32d00}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xecab, 0x1a46, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xecab, 0x1a46, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1a46ecab, 0x0, 0x0, 0x0}, v2_double = {0x1a46ecab, 0x0}, v16_int8 = {0xab, 0xec, 0x46, 0x1a, 0x0 <repeats 12 times>}, v8_int16 = {0xecab, 0x1a46, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1a46ecab, 0x0, 0x0, 0x0}, v2_int64 = {0x1a46ecab, 0x0}, uint128 = 0x1a46ecab}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x2b00, 0x156e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2b00, 0x156e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x156e2b00, 0x0, 0x0, 0x0}, v2_double = {0x156e2b00, 0x0}, v16_int8 = {0x0, 0x2b, 0x6e, 0x15, 0x0 <repeats 12 times>}, v8_int16 = {0x2b00, 0x156e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x156e2b00, 0x0, 0x0, 0x0}, v2_int64 = {0x156e2b00, 0x0}, uint128 = 0x156e2b00}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x7791, 0x0, 0x0, 0x0, 0x8665, 0x0}, v8_half = {0x0, 0x0, 0x7791, 0x0, 0x0, 0x0, 0x8665, 0x0}, v4_float = {0x0, 0x7791, 0x0, 0x8665}, v2_double = {0x779100000000, 0x866500000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x91, 0x77, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x65, 0x86, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x7791, 0x0, 0x0, 0x0, 0x8665, 0x0}, v4_int32 = {0x0, 0x7791, 0x0, 0x8665}, v2_int64 = {0x779100000000, 0x866500000000}, uint128 = 0x8665000000000000779100000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x443c, 0x0, 0x447c, 0x0, 0x4420, 0x0, 0x4420}, v8_half = {0x0, 0x443c, 0x0, 0x447c, 0x0, 0x4420, 0x0, 0x4420}, v4_float = {0x443c0000, 0x447c0000, 0x44200000, 0x44200000}, v2_double = {0x447c0000443c0000, 0x4420000044200000}, v16_int8 = {0x0, 0x0, 0x3c, 0x44, 0x0, 0x0, 0x7c, 0x44, 0x0, 0x0, 0x20, 0x44, 0x0, 0x0, 0x20, 0x44}, v8_int16 = {0x0, 0x443c, 0x0, 0x447c, 0x0, 0x4420, 0x0, 0x4420}, v4_int32 = {0x443c0000, 0x447c0000, 0x44200000, 0x44200000}, v2_int64 = {0x447c0000443c0000, 0x4420000044200000}, uint128 = 0x4420000044200000447c0000443c0000}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x413c, 0x0, 0xc120, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x413c, 0x0, 0xc120, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x413c0000, 0xc1200000, 0x0, 0x0}, v2_double = {0xc1200000413c0000, 0x0}, v16_int8 = {0x0, 0x0, 0x3c, 0x41, 0x0, 0x0, 0x20, 0xc1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x413c, 0x0, 0xc120, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x413c0000, 0xc1200000, 0x0, 0x0}, v2_int64 = {0xc1200000413c0000, 0x0}, uint128 = 0xc1200000413c0000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043450` and is now `0x555558042790`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x5555558fd3b8` and is now `0x7c7f`. `rip` was `0x555555562c91` and is now `0x555555562c96`. The instruction is 5 bytes long (`e8 71 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 64, line 115: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562c96 <main.main_Next+89>:    call   0x55555556602a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c9b     <main.main_Next+94>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x555558042790` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562c96` and is now `0x555555562c9b`. The instruction is 5 bytes long (`e8 8f 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 64, line 116: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c9b <main.main_Next+94>:    call   0x555555564ef4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x194f0            103664               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562ca0     <main.main_Next+99>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe74a, 0x6ac4, 0xdd68, 0x3fe1, 0x4b10, 0x15a2, 0xc31a, 0x4000}, v8_half = {0xe74a, 0x6ac4, 0xdd68, 0x3fe1, 0x4b10, 0x15a2, 0xc31a, 0x4000}, v4_float = {0x6ac4e74a, 0x3fe1dd68, 0x15a24b10, 0x4000c31a}, v2_double = {0x3fe1dd686ac4e74a, 0x4000c31a15a24b10}, v16_int8 = {0x4a, 0xe7, 0xc4, 0x6a, 0x68, 0xdd, 0xe1, 0x3f, 0x10, 0x4b, 0xa2, 0x15, 0x1a, 0xc3, 0x0, 0x40}, v8_int16 = {0xe74a, 0x6ac4, 0xdd68, 0x3fe1, 0x4b10, 0x15a2, 0xc31a, 0x4000}, v4_int32 = {0x6ac4e74a, 0x3fe1dd68, 0x15a24b10, 0x4000c31a}, v2_int64 = {0x3fe1dd686ac4e74a, 0x4000c31a15a24b10}, uint128 = 0x4000c31a15a24b103fe1dd686ac4e74a}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x4b10, 0x15a2, 0xc31a, 0x4000, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x4b10, 0x15a2, 0xc31a, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x15a24b10, 0x4000c31a, 0x0, 0x0}, v2_double = {0x4000c31a15a24b10, 0x0}, v16_int8 = {0x10, 0x4b, 0xa2, 0x15, 0x1a, 0xc3, 0x0, 0x40, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x4b10, 0x15a2, 0xc31a, 0x4000, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x15a24b10, 0x4000c31a, 0x0, 0x0}, v2_int64 = {0x4000c31a15a24b10, 0x0}, uint128 = 0x4000c31a15a24b10}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x194f0`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c9b` and is now `0x555555562ca0`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 64, line 117: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+99>:    jmp    0x555555562c3d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x194f0            103664                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c3d     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562ca0` and is now `0x555555562c3d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 64, line 98: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next>:    call   0x555555564eb5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe610     140737488348688        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c42     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe670, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe670, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe670, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe670, 0x7ffff4dbeb48}, v16_int8 = {0x70, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe670, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe670, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe670, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe670}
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
xmm7           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffffff, 0xffffffffffffffff}, v16_int8 = {0xff <repeats 16 times>}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffffff, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffffff}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x194f0` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe610`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`e8 73 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 64, line 99: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe610     140737488348688        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c44     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c44`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 64, line 100: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Next+7>:    je     0x555555562ca2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe610     140737488348688        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c46     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`74 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 64, line 101: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c46 <main.main_Next+9>:    call   0x555555564c1b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c4b     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe610` and is now `0x5555556e2094`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c46` and is now `0x555555562c4b`. The instruction is 5 bytes long (`e8 d0 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 64, line 102: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+14>:    call   0x555555564ce5 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c50     <main.main_Next+19>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c4b` and is now `0x555555562c50`. The instruction is 5 bytes long (`e8 95 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 64, line 103: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Next+19>:    lea    rdi,[rip+0x18275d]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c57     <main.main_Next+26>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53b4`. `rip` was `0x555555562c50` and is now `0x555555562c57`. The instruction is 7 bytes long (`48 8d 3d 5d 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 64, line 104: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x32d355]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c5f     <main.main_Next+34>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5f`. The instruction is 8 bytes long (`f3 0f 10 05 55 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 48 of 64, line 105: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main.main_Next+34>:    movss  xmm1,DWORD PTR [rip+0x32d351]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c67     <main.main_Next+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5f` and is now `0x555555562c67`. The instruction is 8 bytes long (`f3 0f 10 0d 51 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 49 of 64, line 106: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+42>:    call   0x5555555651ba <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c6c     <main.main_Next+47>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42600000, 0x0, 0x0, 0x0}, v2_double = {0x42600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4260, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42600000, 0x0, 0x0, 0x0}, v2_int64 = {0x42600000, 0x0}, uint128 = 0x42600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x47100000, 0x0, 0x0, 0x0}, v2_double = {0x47100000, 0x0}, v16_int8 = {0x0, 0x0, 0x10, 0x47, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4710, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x47100000, 0x0, 0x0, 0x0}, v2_int64 = {0x47100000, 0x0}, uint128 = 0x47100000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Move_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43000000`. `r10` was `0x5555556e2094` and is now `0x555557978740`. `rip` was `0x555555562c67` and is now `0x555555562c6c`. The instruction is 5 bytes long (`e8 4e 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 64, line 107: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c6c <main.main_Next+47>:    lea    rdi,[rip+0x182741]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c73     <main.main_Next+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c6c` and is now `0x555555562c73`. The instruction is 7 bytes long (`48 8d 3d 41 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 64, line 108: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+54>:    call   0x555555565227 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c78     <main.main_Next+59>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 af 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 64, line 109: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+59>:    call   0x555555564ddf <Set_Eye>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c7d     <main.main_Next+64>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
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

- **What:** It calls a function that we did not write: `Set_Eye`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`e8 62 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 64, line 110: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+64>:    call   0x555555565fde <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c82     <main.main_Next+69>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xee, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, uint128 = 0xc2ee9b3e000000003da69f883f7f271a}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xde, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, uint128 = 0xc2de9b3e000000003da69f883f7f271a}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xee, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, uint128 = 0xc2ee9b3e000000003da69f883f7f271a}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_double = {0x8000000080000000, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x8000000080000000, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x9f61, 0x3da6, 0x26de, 0xbf7f, 0x0, 0x0, 0x8dad, 0x4337}, v8_half = {0x9f61, 0x3da6, 0x26de, 0xbf7f, 0x0, 0x0, 0x8dad, 0x4337}, v4_float = {0x3da69f61, 0xbf7f26de, 0x0, 0x43378dad}, v2_double = {0xbf7f26de3da69f61, 0x43378dad00000000}, v16_int8 = {0x61, 0x9f, 0xa6, 0x3d, 0xde, 0x26, 0x7f, 0xbf, 0x0, 0x0, 0x0, 0x0, 0xad, 0x8d, 0x37, 0x43}, v8_int16 = {0x9f61, 0x3da6, 0x26de, 0xbf7f, 0x0, 0x0, 0x8dad, 0x4337}, v4_int32 = {0x3da69f61, 0xbf7f26de, 0x0, 0x43378dad}, v2_int64 = {0xbf7f26de3da69f61, 0x43378dad00000000}, uint128 = 0x43378dad00000000bf7f26de3da69f61}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43000000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x5555556e53b4` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x2` and is now `0x5555579562a0`. `rip` was `0x555555562c7d` and is now `0x555555562c82`. The instruction is 5 bytes long (`e8 5c 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 64, line 111: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+69>:    call   0x5555555643eb <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555afdde0     93824998170080         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c87     <main.main_Next+74>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xde, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, uint128 = 0xc2de9b3e000000003da69f883f7f271a}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xee, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2ee}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2ee9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2ee9b3e00000000}, uint128 = 0xc2ee9b3e000000003da69f883f7f271a}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afdde0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562c82` and is now `0x555555562c87`. The instruction is 5 bytes long (`e8 64 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 64, line 112: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562c87 <main.main_Next+74>:    call   0x55555556666f <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c8c     <main.main_Next+79>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_double = {0xbf7f1408, 0x0}, v16_int8 = {0x8, 0x14, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x1408, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7f1408, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7f1408, 0x0}, uint128 = 0xbf7f1408}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44800000, 0x0, 0x0, 0x0}, v2_double = {0x44800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4480, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44800000, 0x0, 0x0, 0x0}, v2_int64 = {0x44800000, 0x0}, uint128 = 0x44800000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3fb80000, 0x0, 0x0, 0x0}, v2_double = {0x3fb80000, 0x0}, v16_int8 = {0x0, 0x0, 0xb8, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3fb8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3fb80000, 0x0, 0x0, 0x0}, v2_int64 = {0x3fb80000, 0x0}, uint128 = 0x3fb80000}
```

- **What:** It calls a function that we did not write: `Draw_Walls`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afdde0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043450`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d10`. `r10` was `0x555557978740` and is now `0x5555558fd368`. `rip` was `0x555555562c87` and is now `0x555555562c8c`. The instruction is 5 bytes long (`e8 e3 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 64, line 113: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+79>:    call   0x555555563d4c <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c91     <main.main_Next+84>   gs_base 0x0                0
  r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_double = {0xbf7e352c, 0x0}, v16_int8 = {0x2c, 0x35, 0x7e, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x352c, 0xbf7e, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7e352c, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7e352c, 0x0}, uint128 = 0xbf7e352c}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x44180000, 0x0, 0x0, 0x0}, v2_double = {0x44180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4418, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x44180000, 0x0, 0x0, 0x0}, v2_int64 = {0x44180000, 0x0}, uint128 = 0x44180000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43600000, 0x0, 0x0, 0x0}, v2_double = {0x43600000, 0x0}, v16_int8 = {0x0, 0x0, 0x60, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4360, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43600000, 0x0, 0x0, 0x0}, v2_int64 = {0x43600000, 0x0}, uint128 = 0x43600000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc1180000, 0x0, 0x0, 0x0}, v2_double = {0xc1180000, 0x0}, v16_int8 = {0x0, 0x0, 0x18, 0xc1, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc118, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc1180000, 0x0, 0x0, 0x0}, v2_int64 = {0xc1180000, 0x0}, uint128 = 0xc1180000}
```

- **What:** It calls a function that we did not write: `Draw_Floors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x0` and is now `0x555558043450`. `r11` was `0x5555579562a0` and is now `0x5555558fd3b8`. `rip` was `0x555555562c8c` and is now `0x555555562c91`. The instruction is 5 bytes long (`e8 bb 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 64, line 114: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562c91 <main.main_Next+84>:    call   0x555555564407 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c96     <main.main_Next+89>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096        eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xd800, 0xffe4, 0x4a00, 0xffbd, 0x8a00, 0x1b, 0x8f00, 0x34}, v8_half = {0xd800, 0xffe4, 0x4a00, 0xffbd, 0x8a00, 0x1b, 0x8f00, 0x34}, v4_float = {0xffe4d800, 0xffbd4a00, 0x1b8a00, 0x348f00}, v2_double = {0xffbd4a00ffe4d800, 0x348f00001b8a00}, v16_int8 = {0x0, 0xd8, 0xe4, 0xff, 0x0, 0x4a, 0xbd, 0xff, 0x0, 0x8a, 0x1b, 0x0, 0x0, 0x8f, 0x34, 0x0}, v8_int16 = {0xd800, 0xffe4, 0x4a00, 0xffbd, 0x8a00, 0x1b, 0x8f00, 0x34}, v4_int32 = {0xffe4d800, 0xffbd4a00, 0x1b8a00, 0x348f00}, v2_int64 = {0xffbd4a00ffe4d800, 0x348f00001b8a00}, uint128 = 0x348f00001b8a00ffbd4a00ffe4d800}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xb4dc, 0xfa5e, 0xffff, 0xffff, 0x9e00, 0xffff, 0x2700, 0xe}, v8_half = {0xb4dc, 0xfa5e, 0xffff, 0xffff, 0x9e00, 0xffff, 0x2700, 0xe}, v4_float = {0xfa5eb4dc, 0xffffffff, 0xffff9e00, 0xe2700}, v2_double = {0xfffffffffa5eb4dc, 0xe2700ffff9e00}, v16_int8 = {0xdc, 0xb4, 0x5e, 0xfa, 0xff, 0xff, 0xff, 0xff, 0x0, 0x9e, 0xff, 0xff, 0x0, 0x27, 0xe, 0x0}, v8_int16 = {0xb4dc, 0xfa5e, 0xffff, 0xffff, 0x9e00, 0xffff, 0x2700, 0xe}, v4_int32 = {0xfa5eb4dc, 0xffffffff, 0xffff9e00, 0xe2700}, v2_int64 = {0xfffffffffa5eb4dc, 0xe2700ffff9e00}, uint128 = 0xe2700ffff9e00fffffffffa5eb4dc}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x2e9f, 0xb03, 0x0, 0x0, 0xd800, 0xffe4, 0x4a00, 0xffbd}, v8_half = {0x2e9f, 0xb03, 0x0, 0x0, 0xd800, 0xffe4, 0x4a00, 0xffbd}, v4_float = {0xb032e9f, 0x0, 0xffe4d800, 0xffbd4a00}, v2_double = {0xb032e9f, 0xffbd4a00ffe4d800}, v16_int8 = {0x9f, 0x2e, 0x3, 0xb, 0x0, 0x0, 0x0, 0x0, 0x0, 0xd8, 0xe4, 0xff, 0x0, 0x4a, 0xbd, 0xff}, v8_int16 = {0x2e9f, 0xb03, 0x0, 0x0, 0xd800, 0xffe4, 0x4a00, 0xffbd}, v4_int32 = {0xb032e9f, 0x0, 0xffe4d800, 0xffbd4a00}, v2_int64 = {0xb032e9f, 0xffbd4a00ffe4d800}, uint128 = 0xffbd4a00ffe4d800000000000b032e9f}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v8_half = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_float = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_double = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, v16_int8 = {0x1a, 0x27, 0x7f, 0x3f, 0x88, 0x9f, 0xa6, 0x3d, 0x0, 0x0, 0x0, 0x0, 0x3e, 0x9b, 0xde, 0xc2}, v8_int16 = {0x271a, 0x3f7f, 0x9f88, 0x3da6, 0x0, 0x0, 0x9b3e, 0xc2de}, v4_int32 = {0x3f7f271a, 0x3da69f88, 0x0, 0xc2de9b3e}, v2_int64 = {0x3da69f883f7f271a, 0xc2de9b3e00000000}, uint128 = 0xc2de9b3e000000003da69f883f7f271a}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0xcfc7, 0x19b8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcfc7, 0x19b8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x19b8cfc7, 0x0, 0x0, 0x0}, v2_double = {0x19b8cfc7, 0x0}, v16_int8 = {0xc7, 0xcf, 0xb8, 0x19, 0x0 <repeats 12 times>}, v8_int16 = {0xcfc7, 0x19b8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x19b8cfc7, 0x0, 0x0, 0x0}, v2_int64 = {0x19b8cfc7, 0x0}, uint128 = 0x19b8cfc7}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0xe928, 0xf170, 0x893e, 0x0, 0xaf4, 0xffc6, 0x9765, 0x0}, v8_half = {0xe928, 0xf170, 0x893e, 0x0, 0xaf4, 0xffc6, 0x9765, 0x0}, v4_float = {0xf170e928, 0x893e, 0xffc60af4, 0x9765}, v2_double = {0x893ef170e928, 0x9765ffc60af4}, v16_int8 = {0x28, 0xe9, 0x70, 0xf1, 0x3e, 0x89, 0x0, 0x0, 0xf4, 0xa, 0xc6, 0xff, 0x65, 0x97, 0x0, 0x0}, v8_int16 = {0xe928, 0xf170, 0x893e, 0x0, 0xaf4, 0xffc6, 0x9765, 0x0}, v4_int32 = {0xf170e928, 0x893e, 0xffc60af4, 0x9765}, v2_int64 = {0x893ef170e928, 0x9765ffc60af4}, uint128 = 0x9765ffc60af40000893ef170e928}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0xd800, 0xffe4, 0x0, 0x0, 0x9e00, 0xffff, 0x0, 0x0}, v8_half = {0xd800, 0xffe4, 0x0, 0x0, 0x9e00, 0xffff, 0x0, 0x0}, v4_float = {0xffe4d800, 0x0, 0xffff9e00, 0x0}, v2_double = {0xffe4d800, 0xffff9e00}, v16_int8 = {0x0, 0xd8, 0xe4, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9e, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xd800, 0xffe4, 0x0, 0x0, 0x9e00, 0xffff, 0x0, 0x0}, v4_int32 = {0xffe4d800, 0x0, 0xffff9e00, 0x0}, v2_int64 = {0xffe4d800, 0xffff9e00}, uint128 = 0xffff9e0000000000ffe4d800}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0xcfc7, 0x19b8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xcfc7, 0x19b8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x19b8cfc7, 0x0, 0x0, 0x0}, v2_double = {0x19b8cfc7, 0x0}, v16_int8 = {0xc7, 0xcf, 0xb8, 0x19, 0x0 <repeats 12 times>}, v8_int16 = {0xcfc7, 0x19b8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x19b8cfc7, 0x0, 0x0, 0x0}, v2_int64 = {0x19b8cfc7, 0x0}, uint128 = 0x19b8cfc7}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0xc912, 0x15f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc912, 0x15f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x15f0c912, 0x0, 0x0, 0x0}, v2_double = {0x15f0c912, 0x0}, v16_int8 = {0x12, 0xc9, 0xf0, 0x15, 0x0 <repeats 12 times>}, v8_int16 = {0xc912, 0x15f0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x15f0c912, 0x0, 0x0, 0x0}, v2_int64 = {0x15f0c912, 0x0}, uint128 = 0x15f0c912}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x893f, 0x0, 0x0, 0x0, 0x9766, 0x0}, v8_half = {0x0, 0x0, 0x893f, 0x0, 0x0, 0x0, 0x9766, 0x0}, v4_float = {0x0, 0x893f, 0x0, 0x9766}, v2_double = {0x893f00000000, 0x976600000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x3f, 0x89, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x66, 0x97, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x893f, 0x0, 0x0, 0x0, 0x9766, 0x0}, v4_int32 = {0x0, 0x893f, 0x0, 0x9766}, v2_int64 = {0x893f00000000, 0x976600000000}, uint128 = 0x9766000000000000893f00000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043450` and is now `0x555558042790`. `rdi` was `0x555558043450` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d10` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x5555558fd3b8` and is now `0x7c7f`. `rip` was `0x555555562c91` and is now `0x555555562c96`. The instruction is 5 bytes long (`e8 71 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 64, line 115: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562c96 <main.main_Next+89>:    call   0x55555556602a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x5555579562a0     93825029989024         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c9b     <main.main_Next+94>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v8_half = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_float = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_double = {0x3b4ccccd, 0xbf80000000000000}, v16_int8 = {0xcd, 0xcc, 0x4c, 0x3b, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0xcccd, 0x3b4c, 0x0, 0x0, 0x0, 0x0, 0x0, 0xbf80}, v4_int32 = {0x3b4ccccd, 0x0, 0x0, 0xbf800000}, v2_int64 = {0x3b4ccccd, 0xbf80000000000000}, uint128 = 0xbf80000000000000000000003b4ccccd}
```

- **What:** It calls a function that we did not write: `Stop_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x555558042790` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x5555579562a0`. `rip` was `0x555555562c96` and is now `0x555555562c9b`. The instruction is 5 bytes long (`e8 8f 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 64, line 116: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c9b <main.main_Next+94>:    call   0x555555564ef4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x194f0            103664               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562ca0     <main.main_Next+99>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xd6d4, 0xee28, 0xc1ef, 0x3fe3, 0x8108, 0x3620, 0x1b14, 0x3fe6}, v8_half = {0xd6d4, 0xee28, 0xc1ef, 0x3fe3, 0x8108, 0x3620, 0x1b14, 0x3fe6}, v4_float = {0xee28d6d4, 0x3fe3c1ef, 0x36208108, 0x3fe61b14}, v2_double = {0x3fe3c1efee28d6d4, 0x3fe61b1436208108}, v16_int8 = {0xd4, 0xd6, 0x28, 0xee, 0xef, 0xc1, 0xe3, 0x3f, 0x8, 0x81, 0x20, 0x36, 0x14, 0x1b, 0xe6, 0x3f}, v8_int16 = {0xd6d4, 0xee28, 0xc1ef, 0x3fe3, 0x8108, 0x3620, 0x1b14, 0x3fe6}, v4_int32 = {0xee28d6d4, 0x3fe3c1ef, 0x36208108, 0x3fe61b14}, v2_int64 = {0x3fe3c1efee28d6d4, 0x3fe61b1436208108}, uint128 = 0x3fe61b14362081083fe3c1efee28d6d4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8108, 0x3620, 0x1b14, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8108, 0x3620, 0x1b14, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x36208108, 0x3fe61b14, 0x0, 0x0}, v2_double = {0x3fe61b1436208108, 0x0}, v16_int8 = {0x8, 0x81, 0x20, 0x36, 0x14, 0x1b, 0xe6, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8108, 0x3620, 0x1b14, 0x3fe6, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x36208108, 0x3fe61b14, 0x0, 0x0}, v2_int64 = {0x3fe61b1436208108, 0x0}, uint128 = 0x3fe61b1436208108}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rcx` was `0x7ffff5fde2c8` and is now `0x194f0`. `rdx` was `0x7ffff47a32cd` and is now `0x1`. `rsi` was `0xb44` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x5555559d9de0`. `r8` was `0xb44` and is now `0x0`. `r10` was `0x7fffebddc1c8` and is now `0x0`. `r11` was `0x5555579562a0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c9b` and is now `0x555555562ca0`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 64, line 117: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+99>:    jmp    0x555555562c3d <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x194f0            103664                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562c3d     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562ca0` and is now `0x555555562c3d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run, and give the answers.** The next new line runs only when something happens outside: somebody closes the window, presses a key, or the game goes on far enough. One question of the program decides about it. So we let the program run, stop where it asks, and give the answer with our own hand. `tbreak` is a breakpoint that works only once. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. Type:

```bash
(gdb) tbreak *main+116
(gdb) continue
(gdb) set $eflags |= 0x40
(gdb) tbreak *main+210
(gdb) continue
```

#### Step 61 of 64, line 119: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562ca2 <main.main_Close>:    call   0x555555564f02 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562ca7
(gdb) continue
[LWP 103683 exited]
[LWP 103682 exited]
[LWP 103681 exited]
[LWP 103680 exited]
[LWP 103677 exited]
[LWP 103676 exited]
[LWP 103675 exited]
[LWP 103674 exited]
[LWP 103684 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a60     93824996248160         r12 0x7fffffffe928     140737488349480        es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562ca7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe5cc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xe5cc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffe5cc, 0x7fff, 0x0, 0x0}, v2_double = {0x7fffffffe5cc, 0x0}, v16_int8 = {0xcc, 0xe5, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xe5cc, 0xffff, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffe5cc, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7fffffffe5cc, 0x0}, uint128 = 0x7fffffffe5cc}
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
- **Registers:**  `rcx` was `0x194f0` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a60`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x5555559d9de0` and is now `0x3`. `r10` was `0x6f` and is now `0x0`. `rip` was `0x555555562ca2` and is now `0x555555562ca7`. The instruction is 5 bytes long (`e8 5b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 64, line 121: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a60     93824996248160         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562ca9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562ca7` and is now `0x555555562ca9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 64, line 122: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562ca9 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a60     93824996248160         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x555555562cad     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe928    0x00000001ffffe938
0x7fffffffe818:    0x0000555555562bd0    0x00007fffffffe850
0x7fffffffe828:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe7f0`. The processor calculates 0x7fffffffe7f0 + 8 = 0x7fffffffe7f8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x555555562ca9` and is now `0x555555562cad`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 64 of 64, line 123: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a60     93824996248160         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
0x7fffffffe830:    0x0000000000000000    0xd8c900ac763c33e5
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x555555562cad` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## More Programs

The extra book [61-collision.pdf](../textbook/steps/61-collision.pdf) shows the steps of the other programs of this chapter, too: `broken` (66), `fixed` (70), `ice` (82), `jump` (740), `stand` (108), `sticky` (80).

[Back to Week 87](WEEK087.md)
