# Week 92a: Every Line and Every Step in GDB

This is the second notebook of [Week 92](WEEK092.md), *A Weapon: Aiming with Two Products*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `shoot.asm`: the source code

```nasm
;
; FILE: shoot.asm
;
; DESCRIPTION:
; The player holds a weapon and shoots.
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
extern Draw_Things                                              ; draws all things
extern Draw_Walls                                               ; draws all walls of the map
extern Draw_Weapon                                              ; draws the weapon in the hand
extern Drop_Body                                                ; puts a body on the floor at once
extern Fall_Body                                                ; lets a body stand or fall
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Map                                                 ; loads all lists of a map
extern Load_Pictures                                            ; loads all pictures of the map
extern Load_Things                                              ; puts all things in their places
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Make_Floors                                              ; cuts the whole map into pieces
extern Move_Body                                                ; moves a body along the walls
extern Move_Doors                                               ; moves all doors and lifts
extern Move_X                                                   ; way to go in this picture, X
extern Move_Y                                                   ; way to go in this picture, Y
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Place_Player                                             ; puts the player on the start
extern Player                                                   ; the player as a body
extern Reset_Weapon                                             ; gives the player a new start
extern Set_Eye                                                  ; puts the eye above the player
extern Show_Picture                                             ; shows the finished picture
extern Start_Light                                              ; lets our shader draw
extern Start_View                                               ; lets the card draw the view
extern Step_Things                                              ; runs all items and effects
extern Step_Weapon                                              ; reads the keys of the weapon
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
  db        "Weapon", 0                                         ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
My_Place:
  dd        700.0, 440.0                                        ; X and Y of the start
My_Angle:
  dd        0.0                                                 ; it looks there

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the map and shoots.
;
; @details The enemies don't notice it yet.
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
  call      Load_Things                                         ; put things in place
  call      Load_Weapons                                        ; load the weapons
  call      Reset_Weapon                                        ; one pistol
  call      Place_Player                                        ; go to the start
  lea       rdi, [Player]                                       ; load the player
  call      Drop_Body                                           ; stand on the floor
  mov       rax, [My_Place]                                     ; load X and Y at once
  mov       [Player+Body.x], rax                                ; stand there
  mov       eax, [My_Angle]                                     ; load the angle
  mov       [Player+Body.angle], eax                            ; look there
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
  call      Step_Weapon                                         ; choose and shoot
  call      Step_Things                                         ; items turn, lamps are solid
  call      Set_Eye                                             ; the eye follows
  call      Start_View                                          ; now corners are places on the map
  call      Start_Light                                         ; our shader draws
  call      Draw_Walls                                          ; draw all walls
  call      Draw_Floors                                         ; draw floors and ceilings
  call      Draw_Things                                         ; draw all things
  call      Stop_Light                                          ; the usual shader draws
  call      Stop_View                                           ; now corners are pixels again
  call      Draw_Weapon                                         ; the weapon in the hand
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
| 19       | `extern Draw_Things`                                      | `Draw_Things` is not in this file. The linker finds it in another file. |
| 20       | `extern Draw_Walls`                                       | `Draw_Walls` is not in this file. The linker finds it in another file. |
| 21       | `extern Draw_Weapon`                                      | `Draw_Weapon` is not in this file. The linker finds it in another file. |
| 22       | `extern Drop_Body`                                        | `Drop_Body` is not in this file. The linker finds it in another file. |
| 23       | `extern Fall_Body`                                        | `Fall_Body` is not in this file. The linker finds it in another file. |
| 24       | `extern IsKeyPressed`                                     | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 25       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Light`                                       | `Load_Light` is not in this file. The linker finds it in another file. |
| 27       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 28       | `extern Load_Pictures`                                    | `Load_Pictures` is not in this file. The linker finds it in another file. |
| 29       | `extern Load_Things`                                      | `Load_Things` is not in this file. The linker finds it in another file. |
| 30       | `extern Load_Weapons`                                     | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 31       | `extern Make_Floors`                                      | `Make_Floors` is not in this file. The linker finds it in another file. |
| 32       | `extern Move_Body`                                        | `Move_Body` is not in this file. The linker finds it in another file. |
| 33       | `extern Move_Doors`                                       | `Move_Doors` is not in this file. The linker finds it in another file. |
| 34       | `extern Move_X`                                           | `Move_X` is not in this file. The linker finds it in a library. |
| 35       | `extern Move_Y`                                           | `Move_Y` is not in this file. The linker finds it in a library. |
| 36       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 37       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 38       | `extern Place_Player`                                     | `Place_Player` is not in this file. The linker finds it in another file. |
| 39       | `extern Player`                                           | `Player` is not in this file. The linker finds it in a library. |
| 40       | `extern Reset_Weapon`                                     | `Reset_Weapon` is not in this file. The linker finds it in another file. |
| 41       | `extern Set_Eye`                                          | `Set_Eye` is not in this file. The linker finds it in another file. |
| 42       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 43       | `extern Start_Light`                                      | `Start_Light` is not in this file. The linker finds it in another file. |
| 44       | `extern Start_View`                                       | `Start_View` is not in this file. The linker finds it in another file. |
| 45       | `extern Step_Things`                                      | `Step_Things` is not in this file. The linker finds it in another file. |
| 46       | `extern Step_Weapon`                                      | `Step_Weapon` is not in this file. The linker finds it in another file. |
| 47       | `extern Stop_Light`                                       | `Stop_Light` is not in this file. The linker finds it in another file. |
| 48       | `extern Stop_View`                                        | `Stop_View` is not in this file. The linker finds it in another file. |
| 49       | `extern Turn_Player`                                      | `Turn_Player` is not in this file. The linker finds it in another file. |
| 50       | `extern Use_Hand`                                         | `Use_Hand` is not in this file. The linker finds it in another file. |
| 51       | `extern Walk_Player`                                      | `Walk_Player` is not in this file. The linker finds it in another file. |
| 53       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 59       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 60       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 61       | `db "Weapon", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 62       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 63       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 64       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 65       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 66       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 67       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 68       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 69       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 70       | `My_Place:`                                               | A name for the memory that follows. In the code, `My_Place` is the address of its first byte, and `[My_Place]` is what lies there. |
| 71       | `dd 700.0, 440.0`                                         | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 72       | `My_Angle:`                                               | A name for the memory that follows. In the code, `My_Angle` is the address of its first byte, and `[My_Angle]` is what lies there. |
| 73       | `dd 0.0`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 79       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 89       | `main:`                                                   | The function `main` begins here. What it does: Walks through the map and shoots. |
| 90       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 91       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 92       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 93       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 94       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 95       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 96       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 97       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 98       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 100      | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 101      | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 102      | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 103      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 104      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 105      | `call Make_Floors`                                        | It calls the function `Make_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Make_Floors`. When `Make_Floors` is done, its `ret` comes back to the next line. What `Make_Floors` does: Cuts the whole map into pieces. |
| 106      | `call Load_Pictures`                                      | It calls the function `Load_Pictures`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Pictures`. When `Load_Pictures` is done, its `ret` comes back to the next line. What `Load_Pictures` does: Loads all pictures of the map. |
| 107      | `call Load_Light`                                         | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 108      | `call Load_Things`                                        | It calls the function `Load_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Things`. When `Load_Things` is done, its `ret` comes back to the next line. What `Load_Things` does: Puts all things in their places. |
| 109      | `call Load_Weapons`                                       | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 110      | `call Reset_Weapon`                                       | It calls the function `Reset_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Reset_Weapon`. When `Reset_Weapon` is done, its `ret` comes back to the next line. What `Reset_Weapon` does: Gives the player a new start. |
| 111      | `call Place_Player`                                       | It calls the function `Place_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Place_Player`. When `Place_Player` is done, its `ret` comes back to the next line. What `Place_Player` does: Puts the player on the start. |
| 112      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 113      | `call Drop_Body`                                          | It calls the function `Drop_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Drop_Body`. When `Drop_Body` is done, its `ret` comes back to the next line. What `Drop_Body` does: Puts a body on the floor at once. |
| 114      | `mov rax, [My_Place]`                                     | It goes to the memory at the place that is called `My_Place`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 115      | `mov [Player+Body.x], rax`                                | It copies the number in `rax` into the memory at the address of `Player` plus the distance of the field `Body.x` (8 bytes). The old number there is gone. No flag changes. |
| 116      | `mov eax, [My_Angle]`                                     | It goes to the memory at the place that is called `My_Angle`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 117      | `mov [Player+Body.angle], eax`                            | It copies the number in `eax` into the memory at the address of `Player` plus the distance of the field `Body.angle` (4 bytes). The old number there is gone. No flag changes. |
| 118      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 119      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 120      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 121      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 122      | `call Turn_Player`                                        | It calls the function `Turn_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Turn_Player`. When `Turn_Player` is done, its `ret` comes back to the next line. What `Turn_Player` does: Turns the player. |
| 123      | `call Walk_Player`                                        | It calls the function `Walk_Player`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk_Player`. When `Walk_Player` is done, its `ret` comes back to the next line. What `Walk_Player` does: Finds the way of the player. |
| 124      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 125      | `movss xmm0, [Move_X]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Move_X` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 126      | `movss xmm1, [Move_Y]`                                    | It reads a float (4 bytes) from the memory at the place that is called `Move_Y` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 127      | `call Move_Body`                                          | It calls the function `Move_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Body`. When `Move_Body` is done, its `ret` comes back to the next line. What `Move_Body` does: Moves a body along the walls. |
| 128      | `lea rdi, [Player]`                                       | It works out the address of `Player` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 129      | `call Fall_Body`                                          | It calls the function `Fall_Body`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Fall_Body`. When `Fall_Body` is done, its `ret` comes back to the next line. What `Fall_Body` does: Lets a body stand or fall. |
| 130      | `mov edi, 'E'`                                            | It puts the letter E (code 69) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 131      | `call IsKeyPressed wrt ..plt`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. The words `wrt ..plt` let the linker find it in a library. |
| 132      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 133      | `jz .main_Doors`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Doors`. If no, it simply goes on with the next line. |
| 134      | `call Use_Hand`                                           | It calls the function `Use_Hand`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Use_Hand`. When `Use_Hand` is done, its `ret` comes back to the next line. What `Use_Hand` does: Uses what is in front of us. |
| 135      | `.main_Doors:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Doors`. |
| 136      | `call Move_Doors`                                         | It calls the function `Move_Doors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Move_Doors`. When `Move_Doors` is done, its `ret` comes back to the next line. What `Move_Doors` does: Moves all doors and lifts. |
| 137      | `call Step_Weapon`                                        | It calls the function `Step_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Weapon`. When `Step_Weapon` is done, its `ret` comes back to the next line. What `Step_Weapon` does: Reads the keys of the weapon. |
| 138      | `call Step_Things`                                        | It calls the function `Step_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Things`. When `Step_Things` is done, its `ret` comes back to the next line. What `Step_Things` does: Runs all items and effects. |
| 139      | `call Set_Eye`                                            | It calls the function `Set_Eye`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Set_Eye`. When `Set_Eye` is done, its `ret` comes back to the next line. What `Set_Eye` does: Puts the eye above the player. |
| 140      | `call Start_View`                                         | It calls the function `Start_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_View`. When `Start_View` is done, its `ret` comes back to the next line. What `Start_View` does: Lets the card draw the view. |
| 141      | `call Start_Light`                                        | It calls the function `Start_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Light`. When `Start_Light` is done, its `ret` comes back to the next line. What `Start_Light` does: Lets our shader draw. |
| 142      | `call Draw_Walls`                                         | It calls the function `Draw_Walls`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Walls`. When `Draw_Walls` is done, its `ret` comes back to the next line. What `Draw_Walls` does: Draws all walls of the map. |
| 143      | `call Draw_Floors`                                        | It calls the function `Draw_Floors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Floors`. When `Draw_Floors` is done, its `ret` comes back to the next line. What `Draw_Floors` does: Draws all floors and ceilings. |
| 144      | `call Draw_Things`                                        | It calls the function `Draw_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Things`. When `Draw_Things` is done, its `ret` comes back to the next line. What `Draw_Things` does: Draws all things. |
| 145      | `call Stop_Light`                                         | It calls the function `Stop_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_Light`. When `Stop_Light` is done, its `ret` comes back to the next line. What `Stop_Light` does: Lets the usual shader draw. |
| 146      | `call Stop_View`                                          | It calls the function `Stop_View`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Stop_View`. When `Stop_View` is done, its `ret` comes back to the next line. What `Stop_View` does: Goes back to flat drawing. |
| 147      | `call Draw_Weapon`                                        | It calls the function `Draw_Weapon`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Weapon`. When `Draw_Weapon` is done, its `ret` comes back to the next line. What `Draw_Weapon` does: Draws the weapon in the hand. |
| 148      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 149      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 150      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 151      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 152      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 153      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 154      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 155      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 161      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `shoot` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK092
$ ../engine/build.sh shoot
Built: shoot
$ gdb -q ./shoot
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
$ ./step.sh 92 shoot
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 674, line 91: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8e8     140737488349416        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x7fffffffe8d8     140737488349400        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe7a8`. The processor calculates 0x7fffffffe7a8 − 8 = 0x7fffffffe7a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7a8` and is now `0x7fffffffe7a0`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 674, line 92: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe8e8     140737488349416        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x7fffffffe8d8     140737488349400        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 674, line 93: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564ef0 <Open_Screen>
(gdb) nexti
[New LWP 105618]
[New LWP 105619]
[New LWP 105620]
[New LWP 105621]
[New LWP 105622]
[New LWP 105623]
[New LWP 105624]
[New LWP 105625]
[New LWP 105626]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe8e8` and is now `0x71c18690`. `rsi` was `0x7fffffffe8d8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 10 23 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 674, line 94: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f430]        # 0x5555556e2017
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2017     93824993861655         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2017` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2017`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 30 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 674, line 95: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x555555566179 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2017` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x7190e4830a8f0068`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 8d 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 674, line 96: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f43a]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202d     93824993861677         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202d`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 3a f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 674, line 97: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x555555566179 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e202d` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 81 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 674, line 98: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43f]        # 0x5555556e203e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203e     93824993861694         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203e` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbffff8e4` and is now `0x5555556e203e`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 674, line 99: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x555555566179 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8d8     93825030076632         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rdi` was `0x5555556e203e` and is now `0x55555796b8d8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 75 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 674, line 100: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x5555555647a0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8d8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787ba4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 97 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 674, line 101: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    rdi,[rip+0x17f43f]        # 0x5555556e204f
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7190e4830a8f0068 8183291774401183848    cs     0x33               51
  rbx 0x0                0                      r10 0x7fffd183313c     140736708423996        ss     0x2b               43
  rcx 0x100              256                    r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204f     93824993861711         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204f` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x4c415059414c50` and is now `0x5555556e204f`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`48 8d 3d 3f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 674, line 102: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    call   0x5555555646fb <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555557f6a5f0     93825036363248         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969b14     93825030069012         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x100` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a5f0`. `rdi` was `0x5555556e204f` and is now `0x555557969b14`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x7190e4830a8f0068` and is now `0x7ffff7c12ac8`. `r10` was `0x7fffd183313c` and is now `0xa`. `r11` was `0x555555787ba4` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c10` and is now `0x555555562c15`. The instruction is 5 bytes long (`e8 e6 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 674, line 103: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555557f6a5f0     93825036363248         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b14     93825030069012         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c17     <main+71>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c15` and is now `0x555555562c17`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 674, line 104: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main+71>:    je     0x555555562cfe <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xa                10                     ss     0x2b               43
  rcx 0x55555592f0d0     93824996274384         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x19               25                     r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555557f6a5f0     93825036363248         r13 0x1                1                      fs     0x0                0
  rdi 0x555557969b14     93825030069012         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c1d     <main+77>           gs_base 0x0                0
  r8  0x502010           5251088                eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c17` and is now `0x555555562c1d`. The instruction is 6 bytes long (`0f 84 e1 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 674, line 105: `call Make_Floors`

*cut the floors*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main+77>:    call   0x555555563c32 <Make_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x44200000443c0000 4908923594978623488    ss     0x2b               43
* rcx 0x84               132                  * r11 0x555555707e60     93824994016864         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x7fffffffe080     140737488347264        r13 0x1                1                      fs     0x0                0
* rdi 0x55555796af02     93825030074114         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c22     <main+82>           gs_base 0x0                0
  r8  0x502010           5251088              * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x84`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a5f0` and is now `0x7fffffffe080`. `rdi` was `0x555557969b14` and is now `0x55555796af02`. `r10` was `0xa` and is now `0x44200000443c0000`. `r11` was `0x7ffff7c12ac0` and is now `0x555555707e60`. `rip` was `0x555555562c1d` and is now `0x555555562c22`. The instruction is 5 bytes long (`e8 10 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 674, line 106: `call Load_Pictures`

*load the pictures*

```text
(gdb) x/i $rip
=> 0x555555562c22 <main+82>:    call   0x555555564bc9 <Load_Pictures>
(gdb) nexti
(gdb) info registers
* rax 0xc                12                   * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555588812c     93824995590444         ss     0x2b               43
* rcx 0x80               128                  * r11 0x555555887fac     93824995590060         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x5555555649d8     93824992299480         r13 0x1                1                      fs     0x0                0
* rdi 0x323041484345544f 3616462279400576079    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c27     <main+87>           gs_base 0x0                0
* r8  0x80               128                    eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x1` and is now `0xc`. `rcx` was `0x84` and is now `0x80`. `rsi` was `0x7fffffffe080` and is now `0x5555555649d8`. `rdi` was `0x55555796af02` and is now `0x323041484345544f`. `r8` was `0x502010` and is now `0x80`. `r9` was `0x7ffff7c12ac8` and is now `0x5555556ad660`. `r10` was `0x44200000443c0000` and is now `0x55555588812c`. `r11` was `0x555555707e60` and is now `0x555555887fac`. `rip` was `0x555555562c22` and is now `0x555555562c27`. The instruction is 5 bytes long (`e8 a2 1f 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 674, line 107: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+87>:    call   0x555555564420 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x32               50                   * r11 0x0                0                      ds     0x0                0
* rdx 0x555555afddd0     93824998170064         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x5555583d7ed0     93825041006288         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c2c     <main+92>           gs_base 0x0                0
* r8  0xaf286bca2203bab8 -5825287602105501000 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6574, 0x7478, 0x7275, 0x3065, 0x3900, 0x3636, 0x3739, 0x6632}, v8_half = {0x6574, 0x7478, 0x7275, 0x3065, 0x3900, 0x3636, 0x3739, 0x6632}, v4_float = {0x74786574, 0x30657275, 0x36363900, 0x66323739}, v2_double = {0x3065727574786574, 0x6632373936363900}, v16_int8 = {0x74, 0x65, 0x78, 0x74, 0x75, 0x72, 0x65, 0x30, 0x0, 0x39, 0x36, 0x36, 0x39, 0x37, 0x32, 0x66}, v8_int16 = {0x6574, 0x7478, 0x7275, 0x3065, 0x3900, 0x3636, 0x3739, 0x6632}, v4_int32 = {0x74786574, 0x30657275, 0x36363900, 0x66323739}, v2_int64 = {0x3065727574786574, 0x6632373936363900}, uint128 = 0x66323739363639003065727574786574}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffffffff, 0xffffff, 0x0, 0x0}, v2_double = {0xffffffffffffff, 0x0}, v16_int8 = {0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffff, 0xffff, 0xff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffffffff, 0xffffff, 0x0, 0x0}, v2_int64 = {0xffffffffffffff, 0x0}, uint128 = 0xffffffffffffff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0xff, 0x0}, v2_double = {0x0, 0xff}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xff, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0xff, 0x0}, v2_int64 = {0x0, 0xff}, uint128 = 0xff0000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xde28, 0x584b, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xde28, 0x584b, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x584bde28, 0x5555, 0x0, 0x0}, v2_double = {0x5555584bde28, 0x0}, v16_int8 = {0x28, 0xde, 0x4b, 0x58, 0x55, 0x55, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xde28, 0x584b, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x584bde28, 0x5555, 0x0, 0x0}, v2_int64 = {0x5555584bde28, 0x0}, uint128 = 0x5555584bde28}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x1, 0x0, 0x0, 0x0}, v2_double = {0x1, 0x0}, v16_int8 = {0x1, 0x0 <repeats 15 times>}, v8_int16 = {0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x1, 0x0, 0x0, 0x0}, v2_int64 = {0x1, 0x0}, uint128 = 0x1}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x7238, 0x584d, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x7238, 0x584d, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x584d7238, 0x5555, 0x0, 0x0}, v2_double = {0x5555584d7238, 0x0}, v16_int8 = {0x38, 0x72, 0x4d, 0x58, 0x55, 0x55, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x7238, 0x584d, 0x5555, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x584d7238, 0x5555, 0x0, 0x0}, v2_int64 = {0x5555584d7238, 0x0}, uint128 = 0x5555584d7238}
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
- **Registers:**  `rax` was `0xc` and is now `0x5`. `rcx` was `0x80` and is now `0x32`. `rdx` was `0x0` and is now `0x555555afddd0`. `rsi` was `0x5555555649d8` and is now `0x5555556ad88a`. `rdi` was `0x323041484345544f` and is now `0x5555583d7ed0`. `r8` was `0x80` and is now `0xaf286bca2203bab8`. `r9` was `0x5555556ad660` and is now `0x8`. `r10` was `0x55555588812c` and is now `0x8`. `r11` was `0x555555887fac` and is now `0x0`. `rip` was `0x555555562c27` and is now `0x555555562c2c`. The instruction is 5 bytes long (`e8 f4 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 674, line 108: `call Load_Things`

*put things in place*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main+92>:    call   0x55555556568c <Load_Things>
(gdb) nexti
(gdb) info registers
* rax 0x9f               159                  * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555589aea0     93824995667616         ss     0x2b               43
* rcx 0x9f               159                  * r11 0xffffffff         4294967295             ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0xe                14                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c31     <main+97>           gs_base 0x0                0
* r8  0x7                7                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_double = {0xc6908ffbfffff, 0x0}, v16_int8 = {0xff, 0xff, 0xbf, 0xff, 0x8, 0x69, 0xc, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xffff, 0xffbf, 0x6908, 0xc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xffbfffff, 0xc6908, 0x0, 0x0}, v2_int64 = {0xc6908ffbfffff, 0x0}, uint128 = 0xc6908ffbfffff}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff, 0x0, 0x0, 0x0}, v2_double = {0xff, 0x0}, v16_int8 = {0xff, 0x0 <repeats 15 times>}, v8_int16 = {0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff, 0x0, 0x0, 0x0}, v2_int64 = {0xff, 0x0}, uint128 = 0xff}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff, 0x0, 0x0, 0x0}, v2_double = {0xff, 0x0}, v16_int8 = {0xff, 0x0 <repeats 15 times>}, v8_int16 = {0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff, 0x0, 0x0, 0x0}, v2_int64 = {0xff, 0x0}, uint128 = 0xff}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x1313, 0xff13, 0x1f17, 0xff07, 0x1313, 0xff13, 0x0, 0x0}, v8_half = {0x1313, 0xff13, 0x1f17, 0xff07, 0x1313, 0xff13, 0x0, 0x0}, v4_float = {0xff131313, 0xff071f17, 0xff131313, 0x0}, v2_double = {0xff071f17ff131313, 0xff131313}, v16_int8 = {0x13, 0x13, 0x13, 0xff, 0x17, 0x1f, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1313, 0xff13, 0x1f17, 0xff07, 0x1313, 0xff13, 0x0, 0x0}, v4_int32 = {0xff131313, 0xff071f17, 0xff131313, 0x0}, v2_int64 = {0xff071f17ff131313, 0xff131313}, uint128 = 0xff131313ff071f17ff131313}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x1313, 0xff13, 0x1f17, 0xff07, 0x1313, 0xff13, 0x0, 0x0}, v8_half = {0x1313, 0xff13, 0x1f17, 0xff07, 0x1313, 0xff13, 0x0, 0x0}, v4_float = {0xff131313, 0xff071f17, 0xff131313, 0x0}, v2_double = {0xff071f17ff131313, 0xff131313}, v16_int8 = {0x13, 0x13, 0x13, 0xff, 0x17, 0x1f, 0x7, 0xff, 0x13, 0x13, 0x13, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x1313, 0xff13, 0x1f17, 0xff07, 0x1313, 0xff13, 0x0, 0x0}, v4_int32 = {0xff131313, 0xff071f17, 0xff131313, 0x0}, v2_int64 = {0xff071f17ff131313, 0xff131313}, uint128 = 0xff131313ff071f17ff131313}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x9b, 0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9b, 0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff00009b, 0x0, 0x0, 0x0}, v2_double = {0xff00009b, 0x0}, v16_int8 = {0x9b, 0x0, 0x0, 0xff, 0x0 <repeats 12 times>}, v8_int16 = {0x9b, 0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff00009b, 0x0, 0x0, 0x0}, v2_int64 = {0xff00009b, 0x0}, uint128 = 0xff00009b}
```

- **What:** It calls a function that we did not write: `Load_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x9f`. `rcx` was `0x32` and is now `0x9f`. `rdx` was `0x555555afddd0` and is now `0xffffffff`. `rsi` was `0x5555556ad88a` and is now `0x2`. `rdi` was `0x5555583d7ed0` and is now `0xe`. `r8` was `0xaf286bca2203bab8` and is now `0x7`. `r9` was `0x8` and is now `0x5555556ad660`. `r10` was `0x8` and is now `0x55555589aea0`. `r11` was `0x0` and is now `0xffffffff`. `rip` was `0x555555562c2c` and is now `0x555555562c31`. The instruction is 5 bytes long (`e8 5b 2a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 674, line 109: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main+97>:    call   0x55555556689d <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296             r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x7                7                      ss     0x2b               43
* rcx 0x6c               108                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c36     <main+102>          gs_base 0x0                0
* r8  0x81               129                    eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x3f53, 0xff1f, 0x3f53, 0xff1f, 0x3f53, 0xff1f, 0x374b, 0xff1b}, v8_half = {0x3f53, 0xff1f, 0x3f53, 0xff1f, 0x3f53, 0xff1f, 0x374b, 0xff1b}, v4_float = {0xff1f3f53, 0xff1f3f53, 0xff1f3f53, 0xff1b374b}, v2_double = {0xff1f3f53ff1f3f53, 0xff1b374bff1f3f53}, v16_int8 = {0x53, 0x3f, 0x1f, 0xff, 0x53, 0x3f, 0x1f, 0xff, 0x53, 0x3f, 0x1f, 0xff, 0x4b, 0x37, 0x1b, 0xff}, v8_int16 = {0x3f53, 0xff1f, 0x3f53, 0xff1f, 0x3f53, 0xff1f, 0x374b, 0xff1b}, v4_int32 = {0xff1f3f53, 0xff1f3f53, 0xff1f3f53, 0xff1b374b}, v2_int64 = {0xff1f3f53ff1f3f53, 0xff1b374bff1f3f53}, uint128 = 0xff1b374bff1f3f53ff1f3f53ff1f3f53}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x2f43, 0xff1b, 0x2f3f, 0xff17, 0x2337, 0xff13, 0x1b2f, 0xff0b}, v8_half = {0x2f43, 0xff1b, 0x2f3f, 0xff17, 0x2337, 0xff13, 0x1b2f, 0xff0b}, v4_float = {0xff1b2f43, 0xff172f3f, 0xff132337, 0xff0b1b2f}, v2_double = {0xff172f3fff1b2f43, 0xff0b1b2fff132337}, v16_int8 = {0x43, 0x2f, 0x1b, 0xff, 0x3f, 0x2f, 0x17, 0xff, 0x37, 0x23, 0x13, 0xff, 0x2f, 0x1b, 0xb, 0xff}, v8_int16 = {0x2f43, 0xff1b, 0x2f3f, 0xff17, 0x2337, 0xff13, 0x1b2f, 0xff0b}, v4_int32 = {0xff1b2f43, 0xff172f3f, 0xff132337, 0xff0b1b2f}, v2_int64 = {0xff172f3fff1b2f43, 0xff0b1b2fff132337}, uint128 = 0xff0b1b2fff132337ff172f3fff1b2f43}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf17, 0xff07, 0xf17, 0xff07, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff070f17, 0xff070f17, 0x0, 0x0}, v2_double = {0xff070f17ff070f17, 0x0}, v16_int8 = {0x17, 0xf, 0x7, 0xff, 0x17, 0xf, 0x7, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0xf17, 0xff07, 0xf17, 0xff07, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff070f17, 0xff070f17, 0x0, 0x0}, v2_int64 = {0xff070f17ff070f17, 0x0}, uint128 = 0xff070f17ff070f17}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x1b2f, 0xff0b, 0x171f, 0xff0b, 0x171f, 0xff0b, 0xf17, 0xff07}, v8_half = {0x1b2f, 0xff0b, 0x171f, 0xff0b, 0x171f, 0xff0b, 0xf17, 0xff07}, v4_float = {0xff0b1b2f, 0xff0b171f, 0xff0b171f, 0xff070f17}, v2_double = {0xff0b171fff0b1b2f, 0xff070f17ff0b171f}, v16_int8 = {0x2f, 0x1b, 0xb, 0xff, 0x1f, 0x17, 0xb, 0xff, 0x1f, 0x17, 0xb, 0xff, 0x17, 0xf, 0x7, 0xff}, v8_int16 = {0x1b2f, 0xff0b, 0x171f, 0xff0b, 0x171f, 0xff0b, 0xf17, 0xff07}, v4_int32 = {0xff0b1b2f, 0xff0b171f, 0xff0b171f, 0xff070f17}, v2_int64 = {0xff0b171fff0b1b2f, 0xff070f17ff0b171f}, uint128 = 0xff070f17ff0b171fff0b171fff0b1b2f}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b, 0x2f43, 0xff1b}, v8_half = {0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b, 0x2f43, 0xff1b}, v4_float = {0xff1b374b, 0xff1b374b, 0xff1b374b, 0xff1b2f43}, v2_double = {0xff1b374bff1b374b, 0xff1b2f43ff1b374b}, v16_int8 = {0x4b, 0x37, 0x1b, 0xff, 0x4b, 0x37, 0x1b, 0xff, 0x4b, 0x37, 0x1b, 0xff, 0x43, 0x2f, 0x1b, 0xff}, v8_int16 = {0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b, 0x2f43, 0xff1b}, v4_int32 = {0xff1b374b, 0xff1b374b, 0xff1b374b, 0xff1b2f43}, v2_int64 = {0xff1b374bff1b374b, 0xff1b2f43ff1b374b}, uint128 = 0xff1b2f43ff1b374bff1b374bff1b374b}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b}, v8_half = {0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b}, v4_float = {0xff1b374b, 0xff1b374b, 0xff1b374b, 0xff1b374b}, v2_double = {0xff1b374bff1b374b, 0xff1b374bff1b374b}, v16_int8 = {0x4b, 0x37, 0x1b, 0xff, 0x4b, 0x37, 0x1b, 0xff, 0x4b, 0x37, 0x1b, 0xff, 0x4b, 0x37, 0x1b, 0xff}, v8_int16 = {0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b, 0x374b, 0xff1b}, v4_int32 = {0xff1b374b, 0xff1b374b, 0xff1b374b, 0xff1b374b}, v2_int64 = {0xff1b374bff1b374b, 0xff1b374bff1b374b}, uint128 = 0xff1b374bff1b374bff1b374bff1b374b}
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x9f` and is now `0x100000000`. `rcx` was `0x9f` and is now `0x6c`. `rdx` was `0xffffffff` and is now `0x0`. `rsi` was `0x2` and is now `0x555555684da8`. `rdi` was `0xe` and is now `0x3`. `r8` was `0x7` and is now `0x81`. `r10` was `0x55555589aea0` and is now `0x7`. `r11` was `0xffffffff` and is now `0x5555558fd6c0`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 67 3c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 674, line 110: `call Reset_Weapon`

*one pistol*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main+102>:    call   0x555555566e30 <Reset_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x100000000        4294967296             r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x7                7                      ss     0x2b               43
  rcx 0x6c               108                    r11 0x5555558fd6c0     93824996071104         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c3b     <main+107>          gs_base 0x0                0
  r8  0x81               129                    eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Reset_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 f5 41 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 674, line 111: `call Place_Player`

*go to the start*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main+107>:    call   0x555555564e9b <Place_Player>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x555557f6a460     93825036362848         ss     0x2b               43
  rcx 0x6c               108                  * r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c40     <main+112>          gs_base 0x0                0
  r8  0x81               129                  * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Place_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x1`. `r10` was `0x7` and is now `0x555557f6a460`. `r11` was `0x5555558fd6c0` and is now `0x15`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 5b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 674, line 112: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main+112>:    lea    rdi,[rip+0x18277d]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x555557f6a460     93825036362848         ss     0x2b               43
  rcx 0x6c               108                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c47     <main+119>          gs_base 0x0                0
  r8  0x81               129                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x3` and is now `0x5555556e53c4`. `rip` was `0x555555562c40` and is now `0x555555562c47`. The instruction is 7 bytes long (`48 8d 3d 7d 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 674, line 113: `call Drop_Body`

*stand on the floor*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main+119>:    call   0x5555555652f0 <Drop_Body>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x5555579787c0     93825030129600         ss     0x2b               43
  rcx 0x6c               108                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c4c     <main+124>          gs_base 0x0                0
  r8  0x81               129                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x46400000, 0x0, 0x0, 0x0}, v2_double = {0x46400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x46, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4640, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x46400000, 0x0, 0x0, 0x0}, v2_int64 = {0x46400000, 0x0}, uint128 = 0x46400000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0xf17, 0xff07, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0xf17, 0xff07, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0xff070f17, 0x0, 0x0}, v2_double = {0xff070f1743000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x17, 0xf, 0x7, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4300, 0xf17, 0xff07, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0xff070f17, 0x0, 0x0}, v2_int64 = {0xff070f1743000000, 0x0}, uint128 = 0xff070f1743000000}
```

- **What:** It calls a function that we did not write: `Drop_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rdi` was `0x5555556e53c4` and is now `0x55555796ace6`. `r10` was `0x555557f6a460` and is now `0x5555579787c0`. `rip` was `0x555555562c47` and is now `0x555555562c4c`. The instruction is 5 bytes long (`e8 a4 26 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 674, line 114: `mov rax, [My_Place]`

*load X and Y at once*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main+124>:    mov    rax,QWORD PTR [rip+0x17f402]        # 0x5555556e2055
(gdb) x/8xb 0x5555556e2055
0x5555556e2055:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
(gdb) stepi
(gdb) info registers
* rax 0x43dc0000442f0000 4889783296561446912    r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x5555579787c0     93825030129600         ss     0x2b               43
  rcx 0x6c               108                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c53     <main+131>          gs_base 0x0                0
  r8  0x81               129                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2055
0x5555556e2055:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2055`. That is the place that we call `My_Place`. It copies 8 bytes from the memory at `[My_Place]` into `rax`. The number is `0x43dc0000442f0000`. Before, `rax` held `0`. That old number is gone now. The memory at `[My_Place]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x43dc0000442f0000`. `rip` was `0x555555562c4c` and is now `0x555555562c53`. The instruction is 7 bytes long (`48 8b 05 02 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2055` (`My_Place`): `00 00 2f 44 00 00 dc 43`. The lowest byte stands first. Reading does not change them. As a number that is `0x43dc0000442f0000`.

#### Step 25 of 674, line 115: `mov [Player+Body.x], rax`

*stand there*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main+131>:    mov    QWORD PTR [rip+0x18276a],rax        # 0x5555556e53c4
(gdb) x/8xb 0x5555556e53c4
0x5555556e53c4:    0x00    0x00    0xc0    0x42    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x43dc0000442f0000 4889783296561446912    r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x5555579787c0     93825030129600         ss     0x2b               43
  rcx 0x6c               108                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c5a     <main+138>          gs_base 0x0                0
  r8  0x81               129                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e53c4
0x5555556e53c4:    0x00    0x00    0x2f    0x44    0x00    0x00    0xdc    0x43
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e53c4`. It copies 8 bytes from `rax` into the memory at `[Player+Body.x]`. The number is `0x43dc0000442f0000`. Before, the memory at `[Player+Body.x]` held `0x4340000042c00000`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c5a`. The instruction is 7 bytes long (`48 89 05 6a 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x5555556e53c4` were `00 00 c0 42 00 00 40 43` and are now `00 00 2f 44 00 00 dc 43`. The lowest byte stands first. As a number that is `0x43dc0000442f0000`.

#### Step 26 of 674, line 116: `mov eax, [My_Angle]`

*load the angle*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main+138>:    mov    eax,DWORD PTR [rip+0x17f3fd]        # 0x5555556e205d
(gdb) x/4xb 0x5555556e205d
0x5555556e205d:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x5555579787c0     93825030129600         ss     0x2b               43
  rcx 0x6c               108                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c60     <main+144>          gs_base 0x0                0
  r8  0x81               129                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e205d
0x5555556e205d:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e205d`. That is the place that we call `My_Angle`. It copies 4 bytes from the memory at `[My_Angle]` into `eax`. The number is `0`. Before, `eax` held `0x442f0000`. That old number is gone now. The memory at `[My_Angle]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x43dc0000442f0000` and is now `0x0`. `rip` was `0x555555562c5a` and is now `0x555555562c60`. The instruction is 6 bytes long (`8b 05 fd f3 17 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e205d` (`My_Angle`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 27 of 674, line 117: `mov [Player+Body.angle], eax`

*look there*

```text
(gdb) x/i $rip
=> 0x555555562c60 <main+144>:    mov    DWORD PTR [rip+0x18276a],eax        # 0x5555556e53d0
(gdb) x/4xb 0x5555556e53d0
0x5555556e53d0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x5555579787c0     93825030129600         ss     0x2b               43
  rcx 0x6c               108                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c66     <main.main_Next>    gs_base 0x0                0
  r8  0x81               129                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555556e53d0
0x5555556e53d0:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e53d0`. It copies 4 bytes from `eax` into the memory at `[Player+Body.angle]`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c60` and is now `0x555555562c66`. The instruction is 6 bytes long (`89 05 6a 27 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x5555556e53d0`: `00 00 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 28 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main.main_Next>:    call   0x555555564f15 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6b     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe620, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe620, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe620, 0x7ffff4dbe82f}, v16_int8 = {0x20, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe620, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe620, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe620}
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
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v8_half = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_float = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_double = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, v16_int8 = {0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f, 0x0, 0x0, 0x7f, 0x3f}, v8_int16 = {0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f, 0x0, 0x3f7f}, v4_int32 = {0x3f7f0000, 0x3f7f0000, 0x3f7f0000, 0x3f7f0000}, v2_int64 = {0x3f7f00003f7f0000, 0x3f7f00003f7f0000}, uint128 = 0x3f7f00003f7f00003f7f00003f7f0000}
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x6c` and is now `0x2`. `rsi` was `0x555555684da8` and is now `0x1`. `rdi` was `0x55555796ace6` and is now `0x7fffebd4d3ac`. `r8` was `0x81` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x5555579787c0` and is now `0x7fffffffe5c0`. `r11` was `0x15` and is now `0x1`. `rip` was `0x555555562c66` and is now `0x555555562c6b`. The instruction is 5 bytes long (`e8 aa 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c6b` and is now `0x555555562c6d`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c6d <main.main_Next+7>:    je     0x555555562cfe <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c73     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c6d` and is now `0x555555562c73`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+13>:    call   0x555555564c7b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c78     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5c0` and is now `0x5555556e2098`. `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 03 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+18>:    call   0x555555564d45 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7d     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`e8 c8 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 674, line 124: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+23>:    lea    rdi,[rip+0x182740]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c84     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53c4`. `rip` was `0x555555562c7d` and is now `0x555555562c84`. The instruction is 7 bytes long (`48 8d 3d 40 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d328]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c8c     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8c`. The instruction is 8 bytes long (`f3 0f 10 05 28 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 35 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d324]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c94     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c94`. The instruction is 8 bytes long (`f3 0f 10 0d 24 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 36 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c94 <main.main_Next+46>:    call   0x55555556521a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555579789a0     93825030130080         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c99     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e2098` and is now `0x5555579789a0`. `rip` was `0x555555562c94` and is now `0x555555562c99`. The instruction is 5 bytes long (`e8 81 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 674, line 128: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Next+51>:    lea    rdi,[rip+0x182724]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca0     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c99` and is now `0x555555562ca0`. The instruction is 7 bytes long (`48 8d 3d 24 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+58>:    call   0x555555565287 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca5     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca0` and is now `0x555555562ca5`. The instruction is 5 bytes long (`e8 e2 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 674, line 130: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562caa     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53c4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53c4` and is now `0x45`. `rip` was `0x555555562ca5` and is now `0x555555562caa`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 674, line 131: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562caa <main.main_Next+68>:    call   0x555555562df6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562caf     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x5555579789a0` and is now `0x5555556e2098`. `rip` was `0x555555562caa` and is now `0x555555562caf`. The instruction is 5 bytes long (`e8 47 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562caf <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cb1     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562caf` and is now `0x555555562cb1`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb1 <main.main_Next+75>:    je     0x555555562cb8 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cb8     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb1` and is now `0x555555562cb8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors>:    call   0x555555563397 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cbd     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562cbd`. The instruction is 5 bytes long (`e8 da 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x555555562cbd <main.main_Doors+5>:    call   0x555555566cf9 <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cc2     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x0`. `rip` was `0x555555562cbd` and is now `0x555555562cc2`. The instruction is 5 bytes long (`e8 37 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+10>:    call   0x5555555659f8 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cc7     <main.main_Doors+15>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3daa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3daa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3daaaaab, 0x0, 0x0, 0x0}, v2_double = {0x3daaaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0xaa, 0x3d, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3daa, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3daaaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3daaaaab, 0x0}, uint128 = 0x3daaaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x0` and is now `0x555555890758`. `r10` was `0x5555556e2098` and is now `0x5555556e565c`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 31 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+15>:    call   0x555555564e3f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ccc     <main.main_Doors+20>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 73 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+20>:    call   0x55555556603e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cd1     <main.main_Doors+25>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_double = {0xfffffbff000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0xff, 0xfb, 0xff, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xfbff, 0xffff, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xfffffbff, 0x0, 0x0}, v2_int64 = {0xfffffbff000c6908, 0x0}, uint128 = 0xfffffbff000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc08888a9}, v2_double = {0x8000000080000000, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x8000000080000000, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_float = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_double = {0xbf80001e00000000, 0x43dc003400000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x34, 0x0, 0xdc, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_int64 = {0xbf80001e00000000, 0x43dc003400000000}, uint128 = 0x43dc003400000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43400000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x555555890758` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x1` and is now `0x555557956280`. `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 6d 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 674, line 141: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+25>:    call   0x55555556444b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7                7                      r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555afddd0     93824998170064         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cd6     <main.main_Doors+30>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_double = {0x0, 0xc08888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x88, 0xc0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc088}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc08888a9}, v2_int64 = {0x0, 0xc08888a93fccccfd}, uint128 = 0xc08888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afddd0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 75 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 674, line 142: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+30>:    call   0x5555555666cf <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cdb     <main.main_Doors+35>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afddd0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043440`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d00`. `r10` was `0x5555556e565c` and is now `0x5555558fd368`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 f4 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 674, line 143: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+35>:    call   0x555555563dac <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ce0     <main.main_Doors+40>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043440`. `r11` was `0x555557956280` and is now `0x5555558fd3b8`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 cc 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 674, line 144: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Doors+40>:    call   0x555555565908 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ce5     <main.main_Doors+45>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd3b8` and is now `0x3f800000`. `rip` was `0x555555562ce0` and is now `0x555555562ce5`. The instruction is 5 bytes long (`e8 23 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 674, line 145: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562ce5 <main.main_Doors+45>:    call   0x555555564467 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cea     <main.main_Doors+50>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f8000003f008081, 0x0}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f8000003f008081, 0x0}, uint128 = 0x3f8000003f008081}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v8_half = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_float = {0x16, 0x16, 0x16, 0x16}, v2_double = {0x1600000016, 0x1600000016}, v16_int8 = {0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0}, v8_int16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_int32 = {0x16, 0x16, 0x16, 0x16}, v2_int64 = {0x1600000016, 0x1600000016}, uint128 = 0x16000000160000001600000016}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x689e, 0x4585, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x442183c84585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0xc8, 0x83, 0x21, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x442183c84585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4442183c84585689e}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x7fe5, 0x4589, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x7fe5, 0x4589, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x45897fe5, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x442183c845897fe5, 0xbcba2e373f8ba2e4}, v16_int8 = {0xe5, 0x7f, 0x89, 0x45, 0xc8, 0x83, 0x21, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x7fe5, 0x4589, 0x83c8, 0x4421, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x45897fe5, 0x442183c8, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x442183c845897fe5, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4442183c845897fe5}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_double = {0x3f008081, 0x3f800000}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x3f008081, 0x3f800000}, uint128 = 0x3f800000000000003f008081}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x689e, 0x4585, 0xc987, 0x4478, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0xc987, 0x4478, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x4478c987, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x4478c9874585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0x87, 0xc9, 0x78, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0xc987, 0x4478, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x4478c987, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x4478c9874585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e44478c9874585689e}
(gdb) info registers xmm12
xmm12          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v8_half = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_float = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_double = {0x4475bfff44240000, 0x42800000}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0xff, 0xbf, 0x75, 0x44, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_int32 = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_int64 = {0x4475bfff44240000, 0x42800000}, uint128 = 0x428000004475bfff44240000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v8_half = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_float = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_double = {0x4424000044240000, 0x447a4001447a4001}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0x0, 0x0, 0x24, 0x44, 0x1, 0x40, 0x7a, 0x44, 0x1, 0x40, 0x7a, 0x44}, v8_int16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_int32 = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_int64 = {0x4424000044240000, 0x447a4001447a4001}, uint128 = 0x447a4001447a40014424000044240000}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043440` and is now `0x555558042790`. `rdi` was `0x555558043440` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d00` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562ce5` and is now `0x555555562cea`. The instruction is 5 bytes long (`e8 7d 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 53 of 674, line 146: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cea <main.main_Doors+50>:    call   0x55555556608a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cef     <main.main_Doors+55>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x555558042790` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x555557956280`. `rip` was `0x555555562cea` and is now `0x555555562cef`. The instruction is 5 bytes long (`e8 9b 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 674, line 147: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x555555562cef <main.main_Doors+55>:    call   0x555555566d7d <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cf4     <main.main_Doors+60>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x555555905ea8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ea8`. `rsi` was `0xb44` and is now `0x555558043440`. `rdi` was `0x7fffebd32010` and is now `0x555558043440`. `r8` was `0xb44` and is now `0x5555580a4d00`. `r10` was `0x7fffebddc1c8` and is now `0x555555887fac`. `r11` was `0x555557956280` and is now `0x5555558fd6c0`. `rip` was `0x555555562cef` and is now `0x555555562cf4`. The instruction is 5 bytes long (`e8 89 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 674, line 148: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562cf4 <main.main_Doors+60>:    call   0x555555564f54 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x19c81            105601               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cf9     <main.main_Doors+65>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xcffe, 0x4bab, 0x8dd7, 0x3fec, 0x84cf, 0x8a5, 0x10, 0x3ffc}, v8_half = {0xcffe, 0x4bab, 0x8dd7, 0x3fec, 0x84cf, 0x8a5, 0x10, 0x3ffc}, v4_float = {0x4babcffe, 0x3fec8dd7, 0x8a584cf, 0x3ffc0010}, v2_double = {0x3fec8dd74babcffe, 0x3ffc001008a584cf}, v16_int8 = {0xfe, 0xcf, 0xab, 0x4b, 0xd7, 0x8d, 0xec, 0x3f, 0xcf, 0x84, 0xa5, 0x8, 0x10, 0x0, 0xfc, 0x3f}, v8_int16 = {0xcffe, 0x4bab, 0x8dd7, 0x3fec, 0x84cf, 0x8a5, 0x10, 0x3ffc}, v4_int32 = {0x4babcffe, 0x3fec8dd7, 0x8a584cf, 0x3ffc0010}, v2_int64 = {0x3fec8dd74babcffe, 0x3ffc001008a584cf}, uint128 = 0x3ffc001008a584cf3fec8dd74babcffe}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x84cf, 0x8a5, 0x10, 0x3ffc, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x84cf, 0x8a5, 0x10, 0x3ffc, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x8a584cf, 0x3ffc0010, 0x0, 0x0}, v2_double = {0x3ffc001008a584cf, 0x0}, v16_int8 = {0xcf, 0x84, 0xa5, 0x8, 0x10, 0x0, 0xfc, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x84cf, 0x8a5, 0x10, 0x3ffc, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x8a584cf, 0x3ffc0010, 0x0, 0x0}, v2_int64 = {0x3ffc001008a584cf, 0x0}, uint128 = 0x3ffc001008a584cf}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1, 0x1a91, 0x0, 0x0, 0x0, 0xff72, 0x0, 0xff5c}, v8_half = {0x1, 0x1a91, 0x0, 0x0, 0x0, 0xff72, 0x0, 0xff5c}, v4_float = {0x1a910001, 0x0, 0xff720000, 0xff5c0000}, v2_double = {0x1a910001, 0xff5c0000ff720000}, v16_int8 = {0x1, 0x0, 0x91, 0x1a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x72, 0xff, 0x0, 0x0, 0x5c, 0xff}, v8_int16 = {0x1, 0x1a91, 0x0, 0x0, 0x0, 0xff72, 0x0, 0xff5c}, v4_int32 = {0x1a910001, 0x0, 0xff720000, 0xff5c0000}, v2_int64 = {0x1a910001, 0xff5c0000ff720000}, uint128 = 0xff5c0000ff720000000000001a910001}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0}, v8_half = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0}, v4_float = {0xe55d0000, 0x0, 0x8e0000, 0x0}, v2_double = {0xe55d0000, 0x8e0000}, v16_int8 = {0x0, 0x0, 0x5d, 0xe5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0}, v4_int32 = {0xe55d0000, 0x0, 0x8e0000, 0x0}, v2_int64 = {0xe55d0000, 0x8e0000}, uint128 = 0x8e000000000000e55d0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x190, 0x190, 0x0, 0x0}, v2_double = {0x19000000190, 0x0}, v16_int8 = {0x90, 0x1, 0x0, 0x0, 0x90, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x190, 0x0, 0x190, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x190, 0x190, 0x0, 0x0}, v2_int64 = {0x19000000190, 0x0}, uint128 = 0x19000000190}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa4f60000, 0x0, 0x0, 0x0}, v2_double = {0xa4f60000, 0x0}, v16_int8 = {0x0, 0x0, 0xf6, 0xa4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa4f60000, 0x0, 0x0, 0x0}, v2_int64 = {0xa4f60000, 0x0}, uint128 = 0xa4f60000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x759b, 0xf97f, 0x0}, v8_half = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x759b, 0xf97f, 0x0}, v4_float = {0xe55d0000, 0x0, 0x759b0000, 0xf97f}, v2_double = {0xe55d0000, 0xf97f759b0000}, v16_int8 = {0x0, 0x0, 0x5d, 0xe5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9b, 0x75, 0x7f, 0xf9, 0x0, 0x0}, v8_int16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x759b, 0xf97f, 0x0}, v4_int32 = {0xe55d0000, 0x0, 0x759b0000, 0xf97f}, v2_int64 = {0xe55d0000, 0xf97f759b0000}, uint128 = 0xf97f759b000000000000e55d0000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xff72, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xff72, 0x0, 0x0}, v4_float = {0x0, 0x0, 0xff720000, 0x0}, v2_double = {0x0, 0xff720000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x72, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xff72, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0xff720000, 0x0}, v2_int64 = {0x0, 0xff720000}, uint128 = 0xff7200000000000000000000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa4f60000, 0x0, 0x0, 0x0}, v2_double = {0xa4f60000, 0x0}, v16_int8 = {0x0, 0x0, 0xf6, 0xa4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa4f60000, 0x0, 0x0, 0x0}, v2_int64 = {0xa4f60000, 0x0}, uint128 = 0xa4f60000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf980, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf980, 0x0}, v4_float = {0x0, 0x0, 0x0, 0xf980}, v2_double = {0x0, 0xf98000000000}, v16_int8 = {0x0 <repeats 12 times>, 0x80, 0xf9, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf980, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0xf980}, v2_int64 = {0x0, 0xf98000000000}, uint128 = 0xf980000000000000000000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x8, 0x0, 0x8, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8, 0x0, 0x8, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x8, 0x8, 0x0}, v2_double = {0x800000000, 0x8}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x8, 0x0, 0x0, 0x0, 0x8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8, 0x0, 0x8, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x8, 0x8, 0x0}, v2_int64 = {0x800000000, 0x8}, uint128 = 0x80000000800000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x19c81`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562cf4` and is now `0x555555562cf9`. The instruction is 5 bytes long (`e8 5b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 674, line 149: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562cf9 <main.main_Doors+65>:    jmp    0x555555562c66 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x19c81            105601                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c66     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562cf9` and is now `0x555555562c66`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main.main_Next>:    call   0x555555564f15 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6b     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe620, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe620, 0x7ffff4dbeb48}, v16_int8 = {0x20, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe620, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe620, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe620}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x19c81` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5c0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c66` and is now `0x555555562c6b`. The instruction is 5 bytes long (`e8 aa 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c6b` and is now `0x555555562c6d`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c6d <main.main_Next+7>:    je     0x555555562cfe <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c73     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c6d` and is now `0x555555562c73`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+13>:    call   0x555555564c7b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                    * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c78     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5c0` and is now `0x5555556e2098`. `r11` was `0x1` and is now `0x2`. `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 03 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+18>:    call   0x555555564d45 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7d     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`e8 c8 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 674, line 124: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+23>:    lea    rdi,[rip+0x182740]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c84     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53c4`. `rip` was `0x555555562c7d` and is now `0x555555562c84`. The instruction is 7 bytes long (`48 8d 3d 40 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d328]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c8c     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8c`. The instruction is 8 bytes long (`f3 0f 10 05 28 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 64 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d324]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c94     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c94`. The instruction is 8 bytes long (`f3 0f 10 0d 24 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 65 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c94 <main.main_Next+46>:    call   0x55555556521a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555579789a0     93825030130080         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c99     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e2098` and is now `0x5555579789a0`. `rip` was `0x555555562c94` and is now `0x555555562c99`. The instruction is 5 bytes long (`e8 81 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 674, line 128: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Next+51>:    lea    rdi,[rip+0x182724]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca0     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c99` and is now `0x555555562ca0`. The instruction is 7 bytes long (`48 8d 3d 24 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+58>:    call   0x555555565287 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca5     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca0` and is now `0x555555562ca5`. The instruction is 5 bytes long (`e8 e2 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 674, line 130: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562caa     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53c4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53c4` and is now `0x45`. `rip` was `0x555555562ca5` and is now `0x555555562caa`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 674, line 131: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562caa <main.main_Next+68>:    call   0x555555562df6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562caf     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x5555579789a0` and is now `0x5555556e2098`. `rip` was `0x555555562caa` and is now `0x555555562caf`. The instruction is 5 bytes long (`e8 47 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 70 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562caf <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cb1     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562caf` and is now `0x555555562cb1`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb1 <main.main_Next+75>:    je     0x555555562cb8 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cb8     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb1` and is now `0x555555562cb8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors>:    call   0x555555563397 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cbd     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562cbd`. The instruction is 5 bytes long (`e8 da 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x555555562cbd <main.main_Doors+5>:    call   0x555555566cf9 <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cc2     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x0`. `rip` was `0x555555562cbd` and is now `0x555555562cc2`. The instruction is 5 bytes long (`e8 37 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 74 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+10>:    call   0x5555555659f8 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cc7     <main.main_Doors+15>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_double = {0x3e2aaaab, 0x0}, v16_int8 = {0xab, 0xaa, 0x2a, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0xaaab, 0x3e2a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e2aaaab, 0x0, 0x0, 0x0}, v2_int64 = {0x3e2aaaab, 0x0}, uint128 = 0x3e2aaaab}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x0` and is now `0x555555890758`. `r10` was `0x5555556e2098` and is now `0x5555556e565c`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 31 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+15>:    call   0x555555564e3f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ccc     <main.main_Doors+20>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 73 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+20>:    call   0x55555556603e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cd1     <main.main_Doors+25>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_double = {0x8000000080000000, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x8000000080000000, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_float = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_double = {0xbf80001e00000000, 0x43dc003400000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x34, 0x0, 0xdc, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_int64 = {0xbf80001e00000000, 0x43dc003400000000}, uint128 = 0x43dc003400000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43400000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x555555890758` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x2` and is now `0x555557956280`. `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 6d 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 77 of 674, line 141: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+25>:    call   0x55555556444b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7                7                      r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555afddd0     93824998170064         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cd6     <main.main_Doors+30>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_double = {0x0, 0xc10888a93fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xa9, 0x88, 0x8, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0x88a9, 0xc108}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc10888a9}, v2_int64 = {0x0, 0xc10888a93fccccfd}, uint128 = 0xc10888a93fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afddd0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 75 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 674, line 142: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+30>:    call   0x5555555666cf <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cdb     <main.main_Doors+35>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afddd0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043440`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d00`. `r10` was `0x5555556e565c` and is now `0x5555558fd368`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 f4 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 674, line 143: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+35>:    call   0x555555563dac <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ce0     <main.main_Doors+40>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043440`. `r11` was `0x555557956280` and is now `0x5555558fd3b8`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 cc 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 674, line 144: `call Draw_Things`

*draw all things*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Doors+40>:    call   0x555555565908 <Draw_Things>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x3f800000         1065353216             ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ce5     <main.main_Doors+45>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_double = {0xbf7df3a0, 0x0}, v16_int8 = {0xa0, 0xf3, 0x7d, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xf3a0, 0xbf7d, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7df3a0, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7df3a0, 0x0}, uint128 = 0xbf7df3a0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4475bfff, 0x0, 0x0, 0x0}, v2_double = {0x4475bfff, 0x0}, v16_int8 = {0xff, 0xbf, 0x75, 0x44, 0x0 <repeats 12 times>}, v8_int16 = {0xbfff, 0x4475, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4475bfff, 0x0, 0x0, 0x0}, v2_int64 = {0x4475bfff, 0x0}, uint128 = 0x4475bfff}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42800000, 0x0, 0x0, 0x0}, v2_double = {0x42800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4280, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42800000, 0x0, 0x0, 0x0}, v2_int64 = {0x42800000, 0x0}, uint128 = 0x42800000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42400000, 0x0, 0x0, 0x0}, v2_double = {0x42400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4240, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42400000, 0x0, 0x0, 0x0}, v2_int64 = {0x42400000, 0x0}, uint128 = 0x42400000}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4257fc18, 0x0, 0x0, 0x0}, v2_double = {0x4257fc18, 0x0}, v16_int8 = {0x18, 0xfc, 0x57, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0xfc18, 0x4257, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4257fc18, 0x0, 0x0, 0x0}, v2_int64 = {0x4257fc18, 0x0}, uint128 = 0x4257fc18}
```

- **What:** It calls a function that we did not write: `Draw_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r11` was `0x5555558fd3b8` and is now `0x3f800000`. `rip` was `0x555555562ce0` and is now `0x555555562ce5`. The instruction is 5 bytes long (`e8 23 2c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 674, line 145: `call Stop_Light`

*the usual shader draws*

```text
(gdb) x/i $rip
=> 0x555555562ce5 <main.main_Doors+45>:    call   0x555555564467 <Stop_Light>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7                7                    * r11 0x7c7f             31871                  ds     0x0                0
* rdx 0x5555559c7830     93824996898864         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cea     <main.main_Doors+50>   gs_base 0x0                0
* r8  0x7fffebd32010     140737149870096      * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x10000, 0x40000, 0x0, 0x0}, v2_double = {0x4000000010000, 0x0}, v16_int8 = {0x0, 0x0, 0x1, 0x0, 0x0, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x1, 0x0, 0x4, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x10000, 0x40000, 0x0, 0x0}, v2_int64 = {0x4000000010000, 0x0}, uint128 = 0x4000000010000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f8000003f008081, 0x0}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f8000003f008081, 0x0}, uint128 = 0x3f8000003f008081}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v8_half = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_float = {0x16, 0x16, 0x16, 0x16}, v2_double = {0x1600000016, 0x1600000016}, v16_int8 = {0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0, 0x16, 0x0, 0x0, 0x0}, v8_int16 = {0x16, 0x0, 0x16, 0x0, 0x16, 0x0, 0x16, 0x0}, v4_int32 = {0x16, 0x16, 0x16, 0x16}, v2_int64 = {0x1600000016, 0x1600000016}, uint128 = 0x16000000160000001600000016}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x689e, 0x4585, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x441caa944585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0x94, 0xaa, 0x1c, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x441caa944585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4441caa944585689e}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x7fe5, 0x4589, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x7fe5, 0x4589, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x45897fe5, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x441caa9445897fe5, 0xbcba2e373f8ba2e4}, v16_int8 = {0xe5, 0x7f, 0x89, 0x45, 0x94, 0xaa, 0x1c, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x7fe5, 0x4589, 0xaa94, 0x441c, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x45897fe5, 0x441caa94, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x441caa9445897fe5, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e4441caa9445897fe5}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v8_half = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_float = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_double = {0x3f008081, 0x3f800000}, v16_int8 = {0x81, 0x80, 0x0, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x8081, 0x3f00, 0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0}, v4_int32 = {0x3f008081, 0x0, 0x3f800000, 0x0}, v2_int64 = {0x3f008081, 0x3f800000}, uint128 = 0x3f800000000000003f008081}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x689e, 0x4585, 0xf051, 0x4473, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v8_half = {0x689e, 0x4585, 0xf051, 0x4473, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_float = {0x4585689e, 0x4473f051, 0x3f8ba2e4, 0xbcba2e37}, v2_double = {0x4473f0514585689e, 0xbcba2e373f8ba2e4}, v16_int8 = {0x9e, 0x68, 0x85, 0x45, 0x51, 0xf0, 0x73, 0x44, 0xe4, 0xa2, 0x8b, 0x3f, 0x37, 0x2e, 0xba, 0xbc}, v8_int16 = {0x689e, 0x4585, 0xf051, 0x4473, 0xa2e4, 0x3f8b, 0x2e37, 0xbcba}, v4_int32 = {0x4585689e, 0x4473f051, 0x3f8ba2e4, 0xbcba2e37}, v2_int64 = {0x4473f0514585689e, 0xbcba2e373f8ba2e4}, uint128 = 0xbcba2e373f8ba2e44473f0514585689e}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v8_half = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_float = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_double = {0x4475bfff44240000, 0x42800000}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0xff, 0xbf, 0x75, 0x44, 0x0, 0x0, 0x80, 0x42, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x4424, 0xbfff, 0x4475, 0x0, 0x4280, 0x0, 0x0}, v4_int32 = {0x44240000, 0x4475bfff, 0x42800000, 0x0}, v2_int64 = {0x4475bfff44240000, 0x42800000}, uint128 = 0x428000004475bfff44240000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v8_half = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_float = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_double = {0x4424000044240000, 0x447a4001447a4001}, v16_int8 = {0x0, 0x0, 0x24, 0x44, 0x0, 0x0, 0x24, 0x44, 0x1, 0x40, 0x7a, 0x44, 0x1, 0x40, 0x7a, 0x44}, v8_int16 = {0x0, 0x4424, 0x0, 0x4424, 0x4001, 0x447a, 0x4001, 0x447a}, v4_int32 = {0x44240000, 0x44240000, 0x447a4001, 0x447a4001}, v2_int64 = {0x4424000044240000, 0x447a4001447a4001}, uint128 = 0x447a4001447a40014424000044240000}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x3f800000, 0x0, 0x0}, v2_double = {0x3f80000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x3f800000, 0x0, 0x0}, v2_int64 = {0x3f80000000000000, 0x0}, uint128 = 0x3f80000000000000}
```

- **What:** It calls a function that we did not write: `Stop_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x3`. `rcx` was `0xff` and is now `0x7`. `rdx` was `0x555555905ea8` and is now `0x5555559c7830`. `rsi` was `0x555558043440` and is now `0x555558042790`. `rdi` was `0x555558043440` and is now `0x7fffebd32010`. `r8` was `0x5555580a4d00` and is now `0x7fffebd32010`. `r9` was `0x0` and is now `0x1`. `r10` was `0x5555558fd368` and is now `0x7fffebddc1c8`. `r11` was `0x3f800000` and is now `0x7c7f`. `rip` was `0x555555562ce5` and is now `0x555555562cea`. The instruction is 5 bytes long (`e8 7d 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 674, line 146: `call Stop_View`

*now corners are pixels again*

```text
(gdb) x/i $rip
=> 0x555555562cea <main.main_Doors+50>:    call   0x55555556608a <Stop_View>
(gdb) nexti
(gdb) info registers
  rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffebddc1c8     140737150566856        ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cef     <main.main_Doors+55>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rcx` was `0x7` and is now `0x7ffff5fde2c8`. `rdx` was `0x5555559c7830` and is now `0x7ffff47a32cd`. `rsi` was `0x555558042790` and is now `0xb44`. `r8` was `0x7fffebd32010` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x7c7f` and is now `0x555557956280`. `rip` was `0x555555562cea` and is now `0x555555562cef`. The instruction is 5 bytes long (`e8 9b 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 83 of 674, line 147: `call Draw_Weapon`

*the weapon in the hand*

```text
(gdb) x/i $rip
=> 0x555555562cef <main.main_Doors+55>:    call   0x555555566d7d <Draw_Weapon>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cf4     <main.main_Doors+60>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43810000, 0x0, 0x0, 0x0}, v2_double = {0x43810000, 0x0}, v16_int8 = {0x0, 0x0, 0x81, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4381, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43810000, 0x0, 0x0, 0x0}, v2_int64 = {0x43810000, 0x0}, uint128 = 0x43810000}
```

- **What:** It calls a function that we did not write: `Draw_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x555555905ea8`. `rcx` was `0x7ffff5fde2c8` and is now `0xff`. `rdx` was `0x7ffff47a32cd` and is now `0x555555905ea8`. `rsi` was `0xb44` and is now `0x555558043440`. `rdi` was `0x7fffebd32010` and is now `0x555558043440`. `r8` was `0xb44` and is now `0x5555580a4d00`. `r10` was `0x7fffebddc1c8` and is now `0x555555887fac`. `r11` was `0x555557956280` and is now `0x5555558fd6c0`. `rip` was `0x555555562cef` and is now `0x555555562cf4`. The instruction is 5 bytes long (`e8 89 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 84 of 674, line 148: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562cf4 <main.main_Doors+60>:    call   0x555555564f54 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x19c81            105601               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cf9     <main.main_Doors+65>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xe5e4, 0xb205, 0xf480, 0x3fea, 0x9f1c, 0xff1f, 0x3332, 0x3fec}, v8_half = {0xe5e4, 0xb205, 0xf480, 0x3fea, 0x9f1c, 0xff1f, 0x3332, 0x3fec}, v4_float = {0xb205e5e4, 0x3feaf480, 0xff1f9f1c, 0x3fec3332}, v2_double = {0x3feaf480b205e5e4, 0x3fec3332ff1f9f1c}, v16_int8 = {0xe4, 0xe5, 0x5, 0xb2, 0x80, 0xf4, 0xea, 0x3f, 0x1c, 0x9f, 0x1f, 0xff, 0x32, 0x33, 0xec, 0x3f}, v8_int16 = {0xe5e4, 0xb205, 0xf480, 0x3fea, 0x9f1c, 0xff1f, 0x3332, 0x3fec}, v4_int32 = {0xb205e5e4, 0x3feaf480, 0xff1f9f1c, 0x3fec3332}, v2_int64 = {0x3feaf480b205e5e4, 0x3fec3332ff1f9f1c}, uint128 = 0x3fec3332ff1f9f1c3feaf480b205e5e4}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x9f1c, 0xff1f, 0x3332, 0x3fec, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x9f1c, 0xff1f, 0x3332, 0x3fec, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff1f9f1c, 0x3fec3332, 0x0, 0x0}, v2_double = {0x3fec3332ff1f9f1c, 0x0}, v16_int8 = {0x1c, 0x9f, 0x1f, 0xff, 0x32, 0x33, 0xec, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x9f1c, 0xff1f, 0x3332, 0x3fec, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff1f9f1c, 0x3fec3332, 0x0, 0x0}, v2_int64 = {0x3fec3332ff1f9f1c, 0x0}, uint128 = 0x3fec3332ff1f9f1c}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x1, 0x1a91, 0x0, 0x0, 0x0, 0xff72, 0x0, 0xff5c}, v8_half = {0x1, 0x1a91, 0x0, 0x0, 0x0, 0xff72, 0x0, 0xff5c}, v4_float = {0x1a910001, 0x0, 0xff720000, 0xff5c0000}, v2_double = {0x1a910001, 0xff5c0000ff720000}, v16_int8 = {0x1, 0x0, 0x91, 0x1a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x72, 0xff, 0x0, 0x0, 0x5c, 0xff}, v8_int16 = {0x1, 0x1a91, 0x0, 0x0, 0x0, 0xff72, 0x0, 0xff5c}, v4_int32 = {0x1a910001, 0x0, 0xff720000, 0xff5c0000}, v2_int64 = {0x1a910001, 0xff5c0000ff720000}, uint128 = 0xff5c0000ff720000000000001a910001}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0}, v8_half = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0}, v4_float = {0xe55d0000, 0x0, 0x8e0000, 0x0}, v2_double = {0xe55d0000, 0x8e0000}, v16_int8 = {0x0, 0x0, 0x5d, 0xe5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x8e, 0x0, 0x0}, v4_int32 = {0xe55d0000, 0x0, 0x8e0000, 0x0}, v2_int64 = {0xe55d0000, 0x8e0000}, uint128 = 0x8e000000000000e55d0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0x0, 0x0, 0x3f800000}, v2_double = {0x0, 0x3f80000000000000}, v16_int8 = {0x0 <repeats 14 times>, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0x0, 0x0, 0x3f800000}, v2_int64 = {0x0, 0x3f80000000000000}, uint128 = 0x3f800000000000000000000000000000}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v8_half = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_float = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_double = {0xbba3d70a00000000, 0x3f80000000000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0xa, 0xd7, 0xa3, 0xbb, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x0, 0xd70a, 0xbba3, 0x0, 0x0, 0x0, 0x3f80}, v4_int32 = {0x0, 0xbba3d70a, 0x0, 0x3f800000}, v2_int64 = {0xbba3d70a00000000, 0x3f80000000000000}, uint128 = 0x3f80000000000000bba3d70a00000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_float = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_double = {0x0, 0xbf800000c0000000}, v16_int8 = {0x0 <repeats 11 times>, 0xc0, 0x0, 0x0, 0x80, 0xbf}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xc000, 0x0, 0xbf80}, v4_int32 = {0x0, 0x0, 0xc0000000, 0xbf800000}, v2_int64 = {0x0, 0xbf800000c0000000}, uint128 = 0xbf800000c00000000000000000000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa4f60000, 0x0, 0x0, 0x0}, v2_double = {0xa4f60000, 0x0}, v16_int8 = {0x0, 0x0, 0xf6, 0xa4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa4f60000, 0x0, 0x0, 0x0}, v2_int64 = {0xa4f60000, 0x0}, uint128 = 0xa4f60000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x759b, 0xf97f, 0x0}, v8_half = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x759b, 0xf97f, 0x0}, v4_float = {0xe55d0000, 0x0, 0x759b0000, 0xf97f}, v2_double = {0xe55d0000, 0xf97f759b0000}, v16_int8 = {0x0, 0x0, 0x5d, 0xe5, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x9b, 0x75, 0x7f, 0xf9, 0x0, 0x0}, v8_int16 = {0x0, 0xe55d, 0x0, 0x0, 0x0, 0x759b, 0xf97f, 0x0}, v4_int32 = {0xe55d0000, 0x0, 0x759b0000, 0xf97f}, v2_int64 = {0xe55d0000, 0xf97f759b0000}, uint128 = 0xf97f759b000000000000e55d0000}
(gdb) info registers xmm10
xmm10          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xff72, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0xff72, 0x0, 0x0}, v4_float = {0x0, 0x0, 0xff720000, 0x0}, v2_double = {0x0, 0xff720000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x72, 0xff, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0xff72, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0xff720000, 0x0}, v2_int64 = {0x0, 0xff720000}, uint128 = 0xff7200000000000000000000}
(gdb) info registers xmm11
xmm11          {v8_bfloat16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xa4f60000, 0x0, 0x0, 0x0}, v2_double = {0xa4f60000, 0x0}, v16_int8 = {0x0, 0x0, 0xf6, 0xa4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xa4f6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xa4f60000, 0x0, 0x0, 0x0}, v2_int64 = {0xa4f60000, 0x0}, uint128 = 0xa4f60000}
(gdb) info registers xmm13
xmm13          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf980, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf980, 0x0}, v4_float = {0x0, 0x0, 0x0, 0xf980}, v2_double = {0x0, 0xf98000000000}, v16_int8 = {0x0 <repeats 12 times>, 0x80, 0xf9, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xf980, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0xf980}, v2_int64 = {0x0, 0xf98000000000}, uint128 = 0xf980000000000000000000000000}
(gdb) info registers xmm14
xmm14          {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm15
xmm15          {v8_bfloat16 = {0x0, 0x0, 0x8, 0x0, 0x8, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x8, 0x0, 0x8, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x8, 0x8, 0x0}, v2_double = {0x800000000, 0x8}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x8, 0x0, 0x0, 0x0, 0x8, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x8, 0x0, 0x8, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x8, 0x8, 0x0}, v2_int64 = {0x800000000, 0x8}, uint128 = 0x80000000800000000}
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x19c81`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562cf4` and is now `0x555555562cf9`. The instruction is 5 bytes long (`e8 5b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 674, line 149: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562cf9 <main.main_Doors+65>:    jmp    0x555555562c66 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x19c81            105601                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c66     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562cf9` and is now `0x555555562c66`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 674, line 119: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main.main_Next>:    call   0x555555564f15 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6b     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe620, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_double = {0x7fffffffe620, 0x7ffff4dbeb48}, v16_int8 = {0x20, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x48, 0xeb, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe620, 0xffff, 0x7fff, 0x0, 0xeb48, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe620, 0x7fff, 0xf4dbeb48, 0x7fff}, v2_int64 = {0x7fffffffe620, 0x7ffff4dbeb48}, uint128 = 0x7ffff4dbeb4800007fffffffe620}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x19c81` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe5c0`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c66` and is now `0x555555562c6b`. The instruction is 5 bytes long (`e8 aa 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 674, line 120: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c6b` and is now `0x555555562c6d`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 674, line 121: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c6d <main.main_Next+7>:    je     0x555555562cfe <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5c0     140737488348608        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c73     <main.main_Next+13>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c6d` and is now `0x555555562c73`. The instruction is 6 bytes long (`0f 84 8b 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 674, line 122: `call Turn_Player`

*where does the player look?*

```text
(gdb) x/i $rip
=> 0x555555562c73 <main.main_Next+13>:    call   0x555555564c7b <Turn_Player>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                    * r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x109              265                    r13 0x1                1                      fs     0x0                0
* rdi 0x109              265                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c78     <main.main_Next+18>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2700000, 0x0, 0x0, 0x0}, v2_double = {0xc2700000, 0x0}, v16_int8 = {0x0, 0x0, 0x70, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc270, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2700000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2700000, 0x0}, uint128 = 0xc2700000}
```

- **What:** It calls a function that we did not write: `Turn_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x109`. `rdi` was `0x7fffebd4d3ac` and is now `0x109`. `r10` was `0x7fffffffe5c0` and is now `0x5555556e2098`. `r11` was `0x1` and is now `0x3`. `rip` was `0x555555562c73` and is now `0x555555562c78`. The instruction is 5 bytes long (`e8 03 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 674, line 123: `call Walk_Player`

*where does the player go?*

```text
(gdb) x/i $rip
=> 0x555555562c78 <main.main_Next+18>:    call   0x555555564d45 <Walk_Player>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x44               68                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7d     <main.main_Next+23>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc2b40000, 0x0, 0x0, 0x0}, v2_double = {0xc2b40000, 0x0}, v16_int8 = {0x0, 0x0, 0xb4, 0xc2, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc2b4, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc2b40000, 0x0, 0x0, 0x0}, v2_int64 = {0xc2b40000, 0x0}, uint128 = 0xc2b40000}
```

- **What:** It calls a function that we did not write: `Walk_Player`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rsi` was `0x109` and is now `0x44`. `rdi` was `0x109` and is now `0x44`. `rip` was `0x555555562c78` and is now `0x555555562c7d`. The instruction is 5 bytes long (`e8 c8 20 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 674, line 124: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+23>:    lea    rdi,[rip+0x182740]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c84     <main.main_Next+30>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rdi` was `0x44` and is now `0x5555556e53c4`. `rip` was `0x555555562c7d` and is now `0x555555562c84`. The instruction is 7 bytes long (`48 8d 3d 40 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 674, line 125: `movss xmm0, [Move_X]`

*load the way, X*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Next+30>:    movss  xmm0,DWORD PTR [rip+0x32d328]        # 0x55555588ffb4
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c8c     <main.main_Next+38>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb4
0x55555588ffb4:    0x00    0x00    0x00    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb4`. It copies one float, 4 bytes, from the memory at `[Move_X]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c84` and is now `0x555555562c8c`. The instruction is 8 bytes long (`f3 0f 10 05 28 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 93 of 674, line 126: `movss xmm1, [Move_Y]`

*load the way, Y*

```text
(gdb) x/i $rip
=> 0x555555562c8c <main.main_Next+38>:    movss  xmm1,DWORD PTR [rip+0x32d324]        # 0x55555588ffb8
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x2                2                      r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c94     <main.main_Next+46>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) x/4xb 0x55555588ffb8
0x55555588ffb8:    0x00    0x00    0x00    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555588ffb8`. It copies one float, 4 bytes, from the memory at `[Move_Y]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c8c` and is now `0x555555562c94`. The instruction is 8 bytes long (`f3 0f 10 0d 24 d3 32 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555588ffb8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 94 of 674, line 127: `call Move_Body`

*go there, if there is room*

```text
(gdb) x/i $rip
=> 0x555555562c94 <main.main_Next+46>:    call   0x55555556521a <Move_Body>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555579789a0     93825030130080         ss     0x2b               43
* rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c99     <main.main_Next+51>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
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
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x2` and is now `0x43400000`. `r10` was `0x5555556e2098` and is now `0x5555579789a0`. `rip` was `0x555555562c94` and is now `0x555555562c99`. The instruction is 5 bytes long (`e8 81 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 95 of 674, line 128: `lea rdi, [Player]`

*load the player*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Next+51>:    lea    rdi,[rip+0x182724]        # 0x5555556e53c4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca0     <main.main_Next+58>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e53c4` goes into `rdi`.
- **Registers:**  `rip` was `0x555555562c99` and is now `0x555555562ca0`. The instruction is 7 bytes long (`48 8d 3d 24 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 674, line 129: `call Fall_Body`

*stand on the floor, or fall*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Next+58>:    call   0x555555565287 <Fall_Body>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e53c4     93824993874884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ca5     <main.main_Next+63>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x242              [ ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Fall_Body`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562ca0` and is now `0x555555562ca5`. The instruction is 5 bytes long (`e8 e2 25 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 97 of 674, line 130: `mov edi, 'E'`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562ca5 <main.main_Next+63>:    mov    edi,0x45
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555579789a0     93825030130080         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562caa     <main.main_Next+68>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It puts the number 69 (in hex `0x45`) into `edi`. That fills 4 bytes. Before, `edi` held `0x556e53c4`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555556e53c4` and is now `0x45`. `rip` was `0x555555562ca5` and is now `0x555555562caa`. The instruction is 5 bytes long (`bf 45 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 674, line 131: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562caa <main.main_Next+68>:    call   0x555555562df6 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562caf     <main.main_Next+73>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `r10` was `0x5555579789a0` and is now `0x5555556e2098`. `rip` was `0x555555562caa` and is now `0x555555562caf`. The instruction is 5 bytes long (`e8 47 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 674, line 132: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562caf <main.main_Next+73>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cb1     <main.main_Next+75>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562caf` and is now `0x555555562cb1`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 674, line 133: `jz .main_Doors`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562cb1 <main.main_Next+75>:    je     0x555555562cb8 <main.main_Doors>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cb8     <main.main_Doors>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Doors`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562cb1` and is now `0x555555562cb8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 674, line 136: `call Move_Doors`

*doors and lifts go on*

```text
(gdb) x/i $rip
=> 0x555555562cb8 <main.main_Doors>:    call   0x555555563397 <Move_Doors>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x45               69                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cbd     <main.main_Doors+5>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Move_Doors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562cb8` and is now `0x555555562cbd`. The instruction is 5 bytes long (`e8 da 06 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 102 of 674, line 137: `call Step_Weapon`

*choose and shoot*

```text
(gdb) x/i $rip
=> 0x555555562cbd <main.main_Doors+5>:    call   0x555555566cf9 <Step_Weapon>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e2098     93824993861784         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cc2     <main.main_Doors+10>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calls a function that we did not write: `Step_Weapon`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x45` and is now `0x0`. `rip` was `0x555555562cbd` and is now `0x555555562cc2`. The instruction is 5 bytes long (`e8 37 40 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 674, line 138: `call Step_Things`

*items turn, lamps are solid*

```text
(gdb) x/i $rip
=> 0x555555562cc2 <main.main_Doors+10>:    call   0x5555555659f8 <Step_Things>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cc7     <main.main_Doors+15>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3e800001, 0x0, 0x0, 0x0}, v2_double = {0x3e800001, 0x0}, v16_int8 = {0x1, 0x0, 0x80, 0x3e, 0x0 <repeats 12 times>}, v8_int16 = {0x1, 0x3e80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3e800001, 0x0, 0x0, 0x0}, v2_int64 = {0x3e800001, 0x0}, uint128 = 0x3e800001}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4894c800, 0x0, 0x0, 0x0}, v2_double = {0x4894c800, 0x0}, v16_int8 = {0x0, 0xc8, 0x94, 0x48, 0x0 <repeats 12 times>}, v8_int16 = {0xc800, 0x4894, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4894c800, 0x0, 0x0, 0x0}, v2_int64 = {0x4894c800, 0x0}, uint128 = 0x4894c800}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc42302fe, 0x0, 0x0, 0x0}, v2_double = {0xc42302fe, 0x0}, v16_int8 = {0xfe, 0x2, 0x23, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x2fe, 0xc423, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc42302fe, 0x0, 0x0, 0x0}, v2_int64 = {0xc42302fe, 0x0}, uint128 = 0xc42302fe}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_double = {0xc3ca0000, 0x0}, v16_int8 = {0x0, 0x0, 0xca, 0xc3, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc3ca, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc3ca0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc3ca0000, 0x0}, uint128 = 0xc3ca0000}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc40a0000, 0x0, 0x0, 0x0}, v2_double = {0xc40a0000, 0x0}, v16_int8 = {0x0, 0x0, 0xa, 0xc4, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xc40a, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc40a0000, 0x0, 0x0, 0x0}, v2_int64 = {0xc40a0000, 0x0}, uint128 = 0xc40a0000}
```

- **What:** It calls a function that we did not write: `Step_Things`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x0` and is now `0x555555890758`. `r10` was `0x5555556e2098` and is now `0x5555556e565c`. `rip` was `0x555555562cc2` and is now `0x555555562cc7`. The instruction is 5 bytes long (`e8 31 2d 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 104 of 674, line 139: `call Set_Eye`

*the eye follows*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main.main_Doors+15>:    call   0x555555564e3f <Set_Eye>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
  rcx 0x43400000         1128267776             r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8d8     140737488349400        es     0x0                0
  rsi 0x44               68                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555890758     93824995624792         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ccc     <main.main_Doors+20>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rip` was `0x555555562cc7` and is now `0x555555562ccc`. The instruction is 5 bytes long (`e8 73 21 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 674, line 140: `call Start_View`

*now corners are places on the map*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main.main_Doors+20>:    call   0x55555556603e <Start_View>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7ffff5fde2c8     140737320444616      * r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x7ffff47a32cd     140737295037133        r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0xb44              2884                   r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cd1     <main.main_Doors+25>   gs_base 0x0                0
* r8  0xb44              2884                   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_double = {0xff7fd001000c6908, 0x0}, v16_int8 = {0x8, 0x69, 0xc, 0x0, 0x1, 0xd0, 0x7f, 0xff, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x6908, 0xc, 0xd001, 0xff7f, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xc6908, 0xff7fd001, 0x0, 0x0}, v2_int64 = {0xff7fd001000c6908, 0x0}, uint128 = 0xff7fd001000c6908}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x2100, 0x1, 0x0, 0x0}, v2_double = {0x100002100, 0x0}, v16_int8 = {0x0, 0x21, 0x0, 0x0, 0x1, 0x0 <repeats 11 times>}, v8_int16 = {0x2100, 0x0, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x2100, 0x1, 0x0, 0x0}, v2_int64 = {0x100002100, 0x0}, uint128 = 0x100002100}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm4
xmm4           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v8_half = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_float = {0x80000000, 0x80000000, 0x3fccccfd, 0xc14cccfd}, v2_double = {0x8000000080000000, 0xc14cccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x80, 0x0, 0x0, 0x0, 0x80, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0x4c, 0xc1}, v8_int16 = {0x0, 0x8000, 0x0, 0x8000, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_int32 = {0x80000000, 0x80000000, 0x3fccccfd, 0xc14cccfd}, v2_int64 = {0x8000000080000000, 0xc14cccfd3fccccfd}, uint128 = 0xc14cccfd3fccccfd8000000080000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v8_half = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_float = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_double = {0xbf80001e00000000, 0x43dc003400000000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x1e, 0x0, 0x80, 0xbf, 0x0, 0x0, 0x0, 0x0, 0x34, 0x0, 0xdc, 0x43}, v8_int16 = {0x0, 0x0, 0x1e, 0xbf80, 0x0, 0x0, 0x34, 0x43dc}, v4_int32 = {0x0, 0xbf80001e, 0x0, 0x43dc0034}, v2_int64 = {0xbf80001e00000000, 0x43dc003400000000}, uint128 = 0x43dc003400000000bf80001e00000000}
(gdb) info registers xmm8
xmm8           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
(gdb) info registers xmm9
xmm9           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_float = {0x0, 0x0, 0x0, 0x80000000}, v2_double = {0x0, 0x8000000000000000}, v16_int8 = {0x0 <repeats 15 times>, 0x80}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x8000}, v4_int32 = {0x0, 0x0, 0x0, 0x80000000}, v2_int64 = {0x0, 0x8000000000000000}, uint128 = 0x80000000000000000000000000000000}
```

- **What:** It calls a function that we did not write: `Start_View`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x43400000` and is now `0x7ffff5fde2c8`. `rdx` was `0x0` and is now `0x7ffff47a32cd`. `rsi` was `0x44` and is now `0xb44`. `rdi` was `0x555555890758` and is now `0x7fffebd32010`. `r8` was `0x1` and is now `0xb44`. `r9` was `0x1` and is now `0x0`. `r11` was `0x3` and is now `0x555557956280`. `rip` was `0x555555562ccc` and is now `0x555555562cd1`. The instruction is 5 bytes long (`e8 6d 33 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 674, line 141: `call Start_Light`

*our shader draws*

```text
(gdb) x/i $rip
=> 0x555555562cd1 <main.main_Doors+25>:    call   0x55555556444b <Start_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555556e565c     93824993875548         ss     0x2b               43
* rcx 0x7                7                      r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555afddd0     93824998170064         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558042790     93825037248400         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd32010     140737149870096        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cd6     <main.main_Doors+30>   gs_base 0x0                0
* r8  0x7fffebddc1c8     140737150566856        eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm5
xmm5           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_double = {0x3f80003c, 0xc42f005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x2f, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc42f}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc42f0052}, v2_int64 = {0x3f80003c, 0xc42f005200000000}, uint128 = 0xc42f005200000000000000003f80003c}
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v8_half = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_float = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_double = {0x0, 0xc14cccfd3fccccfd}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xfd, 0xcc, 0xcc, 0x3f, 0xfd, 0xcc, 0x4c, 0xc1}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0xccfd, 0x3fcc, 0xccfd, 0xc14c}, v4_int32 = {0x0, 0x0, 0x3fccccfd, 0xc14cccfd}, v2_int64 = {0x0, 0xc14cccfd3fccccfd}, uint128 = 0xc14cccfd3fccccfd0000000000000000}
(gdb) info registers xmm7
xmm7           {v8_bfloat16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v8_half = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_float = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_double = {0x3f80003c, 0xc431005200000000}, v16_int8 = {0x3c, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x52, 0x0, 0x31, 0xc4}, v8_int16 = {0x3c, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x52, 0xc431}, v4_int32 = {0x3f80003c, 0x0, 0x0, 0xc4310052}, v2_int64 = {0x3f80003c, 0xc431005200000000}, uint128 = 0xc431005200000000000000003f80003c}
```

- **What:** It calls a function that we did not write: `Start_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0x5`. `rcx` was `0x7ffff5fde2c8` and is now `0x7`. `rdx` was `0x7ffff47a32cd` and is now `0x555555afddd0`. `rsi` was `0xb44` and is now `0x555558042790`. `r8` was `0xb44` and is now `0x7fffebddc1c8`. `rip` was `0x555555562cd1` and is now `0x555555562cd6`. The instruction is 5 bytes long (`e8 75 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 674, line 142: `call Draw_Walls`

*draw all walls*

```text
(gdb) x/i $rip
=> 0x555555562cd6 <main.main_Doors+30>:    call   0x5555555666cf <Draw_Walls>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x5555558fd368     93824996070248         ss     0x2b               43
* rcx 0xff               255                    r11 0x555557956280     93825029988992         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562cdb     <main.main_Doors+35>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rax` was `0x5` and is now `0x555555905ea8`. `rcx` was `0x7` and is now `0xff`. `rdx` was `0x555555afddd0` and is now `0x555555905ea8`. `rsi` was `0x555558042790` and is now `0x0`. `rdi` was `0x7fffebd32010` and is now `0x555558043440`. `r8` was `0x7fffebddc1c8` and is now `0x5555580a4d00`. `r10` was `0x5555556e565c` and is now `0x5555558fd368`. `rip` was `0x555555562cd6` and is now `0x555555562cdb`. The instruction is 5 bytes long (`e8 f4 39 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 108 of 674, line 143: `call Draw_Floors`

*draw floors and ceilings*

```text
(gdb) x/i $rip
=> 0x555555562cdb <main.main_Doors+35>:    call   0x555555563dac <Draw_Floors>
(gdb) nexti
(gdb) info registers
  rax 0x555555905ea8     93824996105896         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x5555558fd368     93824996070248         ss     0x2b               43
  rcx 0xff               255                  * r11 0x5555558fd3b8     93824996070328         ds     0x0                0
  rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe8d8     140737488349400        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe850     0x7fffffffe850         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562ce0     <main.main_Doors+40>   gs_base 0x0                0
  r8  0x5555580a4d00     93825037651200         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7b0:    0x0000000000000001    0x00007fffffffe8d8
0x7fffffffe7c0:    0x00000001ffffe8e8    0x0000555555562bd0
0x7fffffffe7d0:    0x00007fffffffe800    0x00007ffff7ab3eff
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
- **Registers:**  `rsi` was `0x0` and is now `0x555558043440`. `r11` was `0x555557956280` and is now `0x5555558fd3b8`. `rip` was `0x555555562cdb` and is now `0x555555562ce0`. The instruction is 5 bytes long (`e8 cc 10 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 108 of the 674 steps of `shoot`.** You find all of them in the extra book [64-weapon.pdf](../textbook/steps/64-weapon.pdf).

---

## More Programs

The extra book [64-weapon.pdf](../textbook/steps/64-weapon.pdf) shows the steps of the other programs of this chapter, too: `blast` (620), `broken` (326), `cross` (446), `fixed` (326), `kick` (789), `shotgun` (677).

[Back to Week 92](WEEK092.md)
