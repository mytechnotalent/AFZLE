# Week 88a: Every Line and Every Step in GDB

This is the second notebook of [Week 88](WEEK088.md), *Doors and Lifts: The Ray, a Straight Line That Asks Questions*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `doors.asm`: the source code

```nasm
;
; FILE: doors.asm
;
; DESCRIPTION:
; The key E opens doors and calls lifts.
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
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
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
extern Use_Hand                                                 ; uses what is in front of us
extern Walk_Player                                              ; finds the way of the player

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Doors", 0                                          ; title of the window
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
; @brief   Walks through the map and opens doors.
;
; @details The key E uses what is in front of the player.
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
  mov       edi, 'E'                                            ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Doors                                         ; branch if it is
  call      Use_Hand                                            ; use what is in front
.main_Doors:
  call      Move_Doors                                          ; doors and lifts go on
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
| 22       | `extern IsKeyPressed`                                     | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Light`                                       | `Load_Light` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Pictures`                                    | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 27       | `extern Make_Floors`                                      | `Make_Floors` is not in this file. The linker finds it in another file. |
| 28       | `extern Move_Body`                                        | `Move_Body` is not in this file. The linker finds it in another file. |
| 29       | `extern Move_Doors`                                       | `Move_Doors` is not in this file. The linker finds it in another file. |
| 30       | `extern Move_X`                                           | `Move_X` is not in this file. The linker finds it in a library. |
| 31       | `extern Move_Y`                                           | `Move_Y` is not in this file. The linker finds it in a library. |
| 32       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 33       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 34       | `extern Place_Player`                                     | `Place_Player` is not in this file. The linker finds it in another file. |
| 35       | `extern Player`                                           | `Player` is not in this file. The linker finds it in a library. |
| 36       | `extern Set_Eye`                                          | `Set_Eye` is not in this file. The linker finds it in another file. |
| 37       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 38       | `extern Start_Light`                                      | `Start_Light` is not in this file. The linker finds it in another file. |
| 39       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 40       | `extern Stop_Light`                                       | `Stop_Light` is not in this file. The linker finds it in another file. |
| 41       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 42       | `extern Turn_Player`                                      | `Turn_Player` is not in this file. The linker finds it in another file. |
| 43       | `extern Use_Hand`                                         | `Use_Hand` is not in this file. The linker finds it in another file. |
| 44       | `extern Walk_Player`                                      | `Walk_Player` is not in this file. The linker finds it in another file. |
| 46       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 52       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 53       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 54       | `db "Doors", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 56       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 58       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 59       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 60       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 61       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 62       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 68       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 78       | `main:`                                                   | The function `main` begins here. What it does: Walks through the map and opens doors. |
| 79       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 80       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 81       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 83       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 84       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 85       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 86       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 87       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 89       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 90       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 92       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 93       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 94       | `call Make_Floors`                                        | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 95       | `call Load_Pictures`                                      | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 96       | `call Load_Light`                                         | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 97       | `call Place_Player`                                       | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 98       | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `call Drop_Body`                                          | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 100      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 101      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 102      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 103      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 104      | `call Turn_Player`                                        | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 105      | `call Walk_Player`                                        | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 106      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 107      | `movss xmm0, [Move_X]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Move_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 108      | `movss xmm1, [Move_Y]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Move_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 109      | `call Move_Body`                                          | It calls the function `Move_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Body`. When `Move_Body` is done, its `ret` comes back to the next line. What `Move_Body` does: Moves a body along the walls. |
| 110      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 111      | `call Fall_Body`                                          | It calls the function `Fall_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Fall_Body`. When `Fall_Body` is done, its `ret` comes back to the next line. What `Fall_Body` does: Lets a body stand or fall. |
| 112      | `mov edi, 'E'`                                            | It puts the letter E (code 69) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 113      | `call IsKeyPressed wrt ..plt`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. The words `wrt ..plt` let the linker find it in a library. |
| 114      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 115      | `jz .main_Doors`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Doors`. If no, it simply goes on with the next line. |
| 116      | `call Use_Hand`                                           | It calls the function `Use_Hand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Use_Hand`. When `Use_Hand` is done, its `ret` comes back to the next line. What `Use_Hand` does: Uses what is in front of us. |
| 117      | `.main_Doors:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Doors`. |
| 118      | `call Move_Doors`                                         | It calls the function `Move_Doors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Doors`. When `Move_Doors` is done, its `ret` comes back to the next line. What `Move_Doors` does: Moves all doors and lifts. |
| 119      | `call Set_Eye`                                            | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 120      | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 121      | `call Start_Light`                                        | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 122      | `call Draw_Walls`                                         | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 123      | `call Draw_Floors`                                        | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 124      | `call Stop_Light`                                         | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 125      | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 126      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 127      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 128      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 129      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 130      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 131      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 132      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 133      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 139      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `doors` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK088
$ ../engine/build.sh doors
Built: doors
$ gdb -q ./doors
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
$ ./step.sh 88 doors
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 75, line 80: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe918     140737488349464        r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe908     140737488349448        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe7d8`. The processor calculates 0x7fffffffe7d8 − 8 = 0x7fffffffe7d0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7d0`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 75, line 81: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe918     140737488349464        r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe908     140737488349448        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 75, line 82: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564eb0 <Open_Screen>
(gdb) nexti
[New LWP 104062]
[New LWP 104063]
[New LWP 104064]
[New LWP 104065]
[New LWP 104066]
[New LWP 104067]
[New LWP 104068]
[New LWP 104069]
[New LWP 104070]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe918` and is now `0x71c18690`. `rsi` was `0x7fffffffe908` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 d0 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 75, line 83: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2016`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 75, line 84: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffcab03431     140736593933361        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2016` and is now `0x7fffcab03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x6098d8d45d2e4e11`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 4d 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 75, line 85: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f439]        # 0x5555556e202c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202c     93824993861676         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202c` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffcab03431` and is now `0x5555556e202c`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 39 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 75, line 86: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbbfff8e4     140736347502820        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e202c` and is now `0x7fffbbfff8e4`. `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 41 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 75, line 87: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e203d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203d     93824993861693         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203d` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbbfff8e4` and is now `0x5555556e203d`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 75, line 88: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e203d` and is now `0x55555796b8f8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 35 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 75, line 89: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x555555564760 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffc983313c     140736574206268        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8f8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffc983313c`. `r11` was `0x0` and is now `0x555555787ba4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 57 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 75, line 90: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e204e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x6098d8d45d2e4e11 6960551630709083665    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffc983313c     140736574206268        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204e     93824993861710         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204e` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x5555556e204e`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 75, line 91: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    call   0x5555555646bb <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a5d0`. `rdi` was `0x5555556e204e` and is now `0x555557969b34`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x6098d8d45d2e4e11` and is now `0x7ffff7c12ac8`. `r10` was `0x7fffc983313c` and is now `0xa`. `r11` was `0x555555787ba4` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c10` and is now `0x555555562c15`. The instruction is 5 bytes long (`e8 a6 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 75, line 92: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c17     <main+71>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 75, line 93: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main+71>:    je     0x555555562cba <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b34     93825030069044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1d     <main+77>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1d`. The instruction is 6 bytes long (`0f 84 9d 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 75, line 94: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main+77>:    call   0x555555563bf2 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
* rcx 0x84               132                  * r11 0x555555707e60     93824994016864         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x7fffffffe0b0     140737488347312        r13 0x1                1                      fs     0x0                0
* rdi 0x55555796af22     93825030074146         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c22     <main+82>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x84`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a5d0` and is now `0x7fffffffe0b0`. `rdi` was `0x555557969b34` and is now `0x55555796af22`. `r10` was `0xa` and is now `0x44200000443c0000`. `r11` was `0x7ffff7c12ac0` and is now `0x555555707e60`. `rip` was `0x555555562c1d` and is now `0x555555562c22`. The instruction is 5 bytes long (`e8 d0 0f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 75, line 95: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main+82>:    call   0x555555564b89 <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555588812c     93824995590444         ss     0x2b               43
* rcx 0x80               128                  * r11 0x555555887fac     93824995590060         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x555555564998     93824992299416         r13 0x1                1                      fs     0x0                0
* rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c27     <main+87>           gs_base 0x0                0
* r8  0x80               128                    eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x80`. `rsi` was `0x7fffffffe0b0` and is now `0x555555564998`. `rdi` was `0x55555796af22` and is now `0x323041484345544f`. `r8` was `0x502010` and is now `0x80`. `r9` was `0x7ffff7c12ac8` and is now `0x5555556ad660`. `r10` was `0x44200000443c0000` and is now `0x55555588812c`. `r11` was `0x555555707e60` and is now `0x555555887fac`. `rip` was `0x555555562c22` and is now `0x555555562c27`. The instruction is 5 bytes long (`e8 62 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 75, line 96: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+87>:    call   0x5555555643e0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x32               50                   * r11 0x0                0                      ds     0x0                0
* rdx 0x555555afddf0     93824998170096         r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x5555583d7ee0     93825041006304         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c2c     <main+92>           gs_base 0x0                0
* r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x80` and is now `0x32`. `rdx` was `0x0` and is now `0x555555afddf0`. `rsi` was `0x555555564998` and is now `0x5555556ad88a`. `rdi` was `0x323041484345544f` and is now `0x5555583d7ee0`. `r8` was `0x80` and is now `0xaf286bca2203bab8`. `r9` was `0x5555556ad660` and is now `0x8`. `r10` was `0x55555588812c` and is now `0x8`. `r11` was `0x555555887fac` and is now `0x0`. `rip` was `0x555555562c27` and is now `0x555555562c2c`. The instruction is 5 bytes long (`e8 b4 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 75, line 97: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main+92>:    call   0x555555564e5b <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557f6a440     93825036362816         ss     0x2b               43
  rcx 0x32               50                   * r11 0x15               21                     ds     0x0                0
  rdx 0x555555afddf0     93824998170096         r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
  rdi 0x5555583d7ee0     93825041006304         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c31     <main+97>           gs_base 0x0                0
  r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x1`. `r10` was `0x8` and is now `0x555557f6a440`. `r11` was `0x0` and is now `0x15`. `rip` was `0x555555562c2c` and is now `0x555555562c31`. The instruction is 5 bytes long (`e8 2a 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 75, line 98: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main+97>:    lea    rdi,[rip+0x18277c]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557f6a440     93825036362816         ss     0x2b               43
  rcx 0x32               50                     r11 0x15               21                     ds     0x0                0
  rdx 0x555555afddf0     93824998170096         r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c38     <main+104>          gs_base 0x0                0
  r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rdi` was `0x5555583d7ee0` and is now `0x5555556e53b4`. `rip` was `0x555555562c31` and is now `0x555555562c38`. The instruction is 7 bytes long (`48 8d 3d 7c 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 75, line 99: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x555555562c38 <main+104>:    call   0x5555555652b0 <Drop_Body>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c3d
(gdb) continue
(gdb) info registers
* rax 0x0                0                      r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x32               50                     r11 0x15               21                     ds     0x0                0
  rdx 0x555555afddf0     93824998170096         r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3d     <main.main_Next>    gs_base 0x0                0
  r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x5555, 0x0, 0x0}, v2_double = {0x555543000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x55, 0x55, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4300, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x5555, 0x0, 0x0}, v2_int64 = {0x555543000000, 0x0}, uint128 = 0x555543000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rdi` was `0x5555556e53b4` and is now `0x55555796ad06`. `r10` was `0x555557f6a440` and is now `0x555557978740`. `rip` was `0x555555562c38` and is now `0x555555562c3d`. The instruction is 5 bytes long (`e8 73 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 75, line 101: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c3d <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c42     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe650, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe650, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe650, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe650, 0x7ffff4dbe82f}, v16_int8 = {0x50, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe650, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe650, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe650, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe650}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x32` and is now `0x2`. `rdx` was `0x555555afddf0` and is now `0x0`. `rsi` was `0x5555556ad88a` and is now `0x1`. `rdi` was `0x55555796ad06` and is now `0x7fffebd4d3ac`. `r8` was `0xaf286bca2203bab8` and is now `0x1`. `r9` was `0x8` and is now `0x1`. `r10` was `0x555557978740` and is now `0x7fffffffe5f0`. `r11` was `0x15` and is now `0x1`. `rip` was `0x555555562c3d` and is now `0x555555562c42`. The instruction is 5 bytes long (`e8 93 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 75, line 102: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c44     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c44`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 75, line 103: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Next+7>:    je     0x555555562cba <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5f0     140737488348656        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c46     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`74 74`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 75, line 104: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c46 <main.main_Next+9>:    call   0x555555564c3b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4b     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5f0` and is now `0x5555556e2094`. `rip` was `0x555555562c46` and is now `0x555555562c4b`. The instruction is 5 bytes long (`e8 f0 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 75, line 105: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+14>:    call   0x555555564d05 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c50     <main.main_Next+19>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_double = {0x408aaa8b, 0x0}, v16_int8 = {0x8b, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaa8b, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaa8b, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaa8b, 0x0}, uint128 = 0x408aaa8b}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c4b` and is now `0x555555562c50`. The instruction is 5 bytes long (`e8 b5 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 75, line 106: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Next+19>:    lea    rdi,[rip+0x18275d]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c57     <main.main_Next+26>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53b4`. `rip` was `0x555555562c50` and is now `0x555555562c57`. The instruction is 7 bytes long (`48 8d 3d 5d 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 75, line 107: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+26>:    movss  xmm0,DWORD PTR [rip+0x32d355]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0xab    0xaa    0x8a    0x40
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5f     <main.main_Next+34>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0xab    0xaa    0x8a    0x40
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x408aaaab, 0x0, 0x0, 0x0}, v2_double = {0x408aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x8a, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x408a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x408aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x408aaaab, 0x0}, uint128 = 0x408aaaab}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 4.333333. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5f`. The instruction is 8 bytes long (`f3 0f 10 05 55 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `ab aa 8a 40`. The lowest byte stands first. Reading does not change them. As a float that is 4.333333.

#### Step 28 of 75, line 108: `movss xmm1, [Move_Y]`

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
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c67     <main.main_Next+42>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c5f` and is now `0x555555562c67`. The instruction is 8 bytes long (`f3 0f 10 0d 51 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 29 of 75, line 109: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c67 <main.main_Next+42>:    call   0x5555555651da <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555557978740     93825030129472         ss     0x2b               43
* rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6c     <main.main_Next+47>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43000000`. `r10` was `0x5555556e2094` and is now `0x555557978740`. `rip` was `0x555555562c67` and is now `0x555555562c6c`. The instruction is 5 bytes long (`e8 6e 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 75, line 110: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c6c <main.main_Next+47>:    lea    rdi,[rip+0x182741]        # 0x5555556e53b4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c73     <main.main_Next+54>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53b4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c6c` and is now `0x555555562c73`. The instruction is 7 bytes long (`48 8d 3d 41 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 75, line 111: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+54>:    call   0x555555565247 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53b4     93824993874868         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c78     <main.main_Next+59>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 cf 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 75, line 112: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+59>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x555557978740     93825030129472         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c7d     <main.main_Next+64>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53b4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53b4` and is now `0x45`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 75, line 113: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+64>:    call   0x555555562db6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c82     <main.main_Next+69>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x555557978740` and is now `0x5555556e2094`. `rip` was `0x555555562c7d` and is now `0x555555562c82`. The instruction is 5 bytes long (`e8 34 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 75, line 114: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c82 <main.main_Next+69>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c84     <main.main_Next+71>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c82` and is now `0x555555562c84`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 75, line 115: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+71>:    je     0x555555562c8b <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8b     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 75, line 118: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562c8b <main.main_Doors>:    call   0x555555563357 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2094     93824993861780         ss     0x2b               43
  rcx 0x43000000         1124073472             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c90     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c8b` and is now `0x555555562c90`. The instruction is 5 bytes long (`e8 c7 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 36 of the 75 steps of `doors`.** You find all of them in the extra book [62-doors.pdf](../textbook/steps/62-doors.pdf).

The other steps follow in [Week 89a](../WEEK089/WEEK089a.md).

---

## More Programs

The extra book [62-doors.pdf](../textbook/steps/62-doors.pdf) shows the steps of the other programs of this chapter, too: `broken` (73), `finder` (126), `fixed` (75), `open` (84), `remote` (146), `warning` (98).

[Back to Week 88](WEEK088.md)
