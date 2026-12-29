# Week 95a: Every Line and Every Step in GDB

This is the second notebook of [Week 95](WEEK095.md), *Health, Damage and the End of a Level*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `game.asm`: the source code

```nasm
;
; FILE: game.asm
;
; DESCRIPTION:
; The whole game, but still without sound.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DisableCursor                                            ; hides the mouse pointer
extern Draw_Level_Now                                           ; draws the whole level
extern Health                                                   ; health of the player
extern IsKeyPressed                                             ; asks if a key was just pressed
extern Level_Done                                               ; says if the level is finished
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern printf                                                   ; writes text on the screen
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

KEY_ENTER                     equ 257                           ; number of the key

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "My engine", 0                                      ; title of the window
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Text_Fault:
  db        "A WAD file or the map is missing.", 10, 0          ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Plays a map from Ultimate Doom Builder.
;
; @details There is no word about any level in the whole engine.
;
; @param   edi  number of words in the command
; @param   rsi  address of their addresses
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       r12, [File_Map]                                     ; expect our own map
  cmp       edi, 2                                              ; was a file named?
  jb        .main_Open                                          ; branch if not
  mov       r12, [rsi+8]                                        ; load its name
.main_Open:
  lea       rdi, [Title]                                        ; load the title
  call      Open_Screen                                         ; open the window
  call      DisableCursor wrt ..plt                             ; the mouse turns the player
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  mov       ebx, eax                                            ; keep if it worked
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  and       ebx, eax                                            ; both must work
  mov       rdi, r12                                            ; load the name of the file
  call      Add_Wad                                             ; the map
  and       ebx, eax                                            ; all three must work
  jz        .main_Fault                                         ; branch if one didn't
  call      Load_Colors                                         ; load the colors
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  lea       rdi, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Draw_Level_Now                                      ; then one picture of it
  call      Show_Picture                                        ; show it
  mov       edi, KEY_ENTER                                      ; load the key
  call      IsKeyPressed wrt ..plt                              ; was it just pressed?
  test      al, al                                              ; is the answer no?
  jz        .main_Next                                          ; next picture
  mov       eax, [Health]                                       ; load the health
  test      eax, eax                                            ; is the player dead?
  jz        .main_Again                                         ; branch if so
  cmp       dword [Level_Done], 0                               ; or is the level finished?
  je        .main_Next                                          ; if not, just go on
.main_Again:
  lea       rdi, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; begin it again
  jmp       .main_Next                                          ; next picture
.main_Fault:
  lea       rdi, [Text_Fault]                                   ; load the text
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; say what is wrong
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
| 18       | `extern DisableCursor`                                    | `DisableCursor` is not in this file. The linker finds it in a library. |
| 19       | `extern Draw_Level_Now`                                   | `Draw_Level_Now` is not in this file. The linker finds it in another file. |
| 20       | `extern Health`                                           | `Health` is not in this file. The linker finds it in a library. |
| 21       | `extern IsKeyPressed`                                     | `IsKeyPressed` is not in this file. The linker finds it in a library. |
| 22       | `extern Level_Done`                                       | `Level_Done` is not in this file. The linker finds it in a library. |
| 23       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 24       | `extern Load_Light`                                       | `Load_Light` is not in this file. The linker finds it in another file. |
| 25       | `extern Load_Screen`                                      | `Load_Screen` is not in this file. The linker finds it in another file. |
| 26       | `extern Load_Weapons`                                     | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 27       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 28       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 29       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 30       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 31       | `extern Start_Level`                                      | `Start_Level` is not in this file. The linker finds it in another file. |
| 32       | `extern Step_Level`                                       | `Step_Level` is not in this file. The linker finds it in another file. |
| 34       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 36       | `KEY_ENTER equ 257`                                       | It gives a number a name: `KEY_ENTER` means `257` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 42       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 43       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 44       | `db "My engine", 0`                                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 45       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 46       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 48       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 50       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 52       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `Text_Fault:`                                             | A name for the memory that follows. In the code, `Text_Fault` is the address of its first byte, and `[Text_Fault]` is what lies there. |
| 54       | `db "A WAD file or the map is missing.", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 60       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 71       | `main:`                                                   | The function `main` begins here. What it does: Plays a map from Ultimate Doom Builder. |
| 72       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 73       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 74       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 75       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 76       | `lea r12, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `cmp edi, 2`                                              | It compares the number in `edi` (4 bytes) with the number 2. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 78       | `jb .main_Open`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 79       | `mov r12, [rsi+8]`                                        | It goes to the memory at the address in `rsi` plus 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 80       | `.main_Open:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 81       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 83       | `call DisableCursor wrt ..plt`                            | It calls the function `DisableCursor`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DisableCursor`. When `DisableCursor` is done, its `ret` comes back to the next line. What `DisableCursor` does: hides the mouse pointer. The words `wrt ..plt` let the linker find it in a library. |
| 84       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 85       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 86       | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 87       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 89       | `and ebx, eax`                                            | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 90       | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 91       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 92       | `and ebx, eax`                                            | It keeps the bits of `ebx` where the number in `eax` also has a 1, and sets all others to 0. Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF and OF become 0. |
| 93       | `jz .main_Fault`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 94       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 95       | `call Load_Light`                                         | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 96       | `call Load_Weapons`                                       | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 97       | `call Load_Screen`                                        | It calls the function `Load_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Screen`. When `Load_Screen` is done, its `ret` comes back to the next line. What `Load_Screen` does: Loads numbers and letters. |
| 98       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `call Start_Level`                                        | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 100      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 101      | `jz .main_Fault`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 102      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 103      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 104      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 105      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 106      | `call Step_Level`                                         | It calls the function `Step_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Level`. When `Step_Level` is done, its `ret` comes back to the next line. What `Step_Level` does: Runs the whole level. |
| 107      | `call Draw_Level_Now`                                     | It calls the function `Draw_Level_Now`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Level_Now`. When `Draw_Level_Now` is done, its `ret` comes back to the next line. What `Draw_Level_Now` does: Draws the whole level. |
| 108      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 109      | `mov edi, KEY_ENTER`                                      | It puts the number `KEY_ENTER` (that is 257) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 110      | `call IsKeyPressed wrt ..plt`                             | It calls the function `IsKeyPressed`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `IsKeyPressed`. When `IsKeyPressed` is done, its `ret` comes back to the next line. What `IsKeyPressed` does: asks if a key was just pressed. The words `wrt ..plt` let the linker find it in a library. |
| 111      | `test al, al`                                             | It looks at `al` without changing it. ZF becomes 1 if `al` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 112      | `jz .main_Next`                                           | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 113      | `mov eax, [Health]`                                       | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 114      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 115      | `jz .main_Again`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Again`. If no, it simply goes on with the next line. |
| 116      | `cmp dword [Level_Done], 0`                               | It compares the number in memory at the place that is called `Level_Done` (4 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 117      | `je .main_Next`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 118      | `.main_Again:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Again`. |
| 119      | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 120      | `call Start_Level`                                        | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 121      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 122      | `.main_Fault:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fault`. |
| 123      | `lea rdi, [Text_Fault]`                                   | It works out the address of `Text_Fault` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 124      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 125      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 126      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 127      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 128      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 129      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 130      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 131      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 132      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 133      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 139      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `game` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK095
$ ../engine/build.sh game
Built: game
$ gdb -q ./game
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
$ ./step.sh 95 game
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 62, line 73: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7f8` becomes `0x7fffffffe7f0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe7f0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7f0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 62, line 74: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e8     0x7fffffffe7e8       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e8:    0x00007fffffffe928    0x0000000000000000
0x7fffffffe7f8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe928    0x00000001ffffe938
0x7fffffffe818:    0x0000555555562bd0    0x00007fffffffe850
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7f0` becomes `0x7fffffffe7e8`. Then the number `0x7fffffffe928` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7e8`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7e8`, holds `28 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe928`.

#### Step 3 of 62, line 75: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `rsp` held `0x7fffffffe7e8`. The processor calculates 0x7fffffffe7e8 − 8 = 0x7fffffffe7e0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7e0`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 62, line 76: `lea r12, [File_Map]`

*expect our own map*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    r12,[rip+0x17f463]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496      * r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r12`. This is the address of `File_Map`.
- **Registers:**  `r12` was `0x7fffffffe928` and is now `0x5555556e2041`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`4c 8d 25 63 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 62, line 77: `cmp edi, 2`

*was a file named?*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    cmp    edi,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562be1     <main+17>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `cmp` compares `edi`, which holds `1`, with the number `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bde` and is now `0x555555562be1`. The instruction is 3 bytes long (`83 ff 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 62, line 78: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main+17>:    jb     0x555555562be7 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562be7     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562be1` and is now `0x555555562be7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 62, line 81: `lea rdi, [Title]`

*load the title*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Open>:    lea    rdi,[rip+0x17f422]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bee     <main.main_Open+7>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562be7` and is now `0x555555562bee`. The instruction is 7 bytes long (`48 8d 3d 22 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 62, line 82: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bee <main.main_Open+7>:    call   0x555555564e90 <Open_Screen>
(gdb) nexti
[New LWP 107355]
[New LWP 107356]
[New LWP 107357]
[New LWP 107358]
[New LWP 107359]
[New LWP 107360]
[New LWP 107361]
[New LWP 107362]
[New LWP 107363]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bf3     <main.main_Open+12>   gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe938` and is now `0x71c18690`. `rsi` was `0x7fffffffe928` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bee` and is now `0x555555562bf3`. The instruction is 5 bytes long (`e8 9d 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 62, line 83: `call DisableCursor wrt ..plt`

*the mouse turns the player*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main.main_Open+12>:    call   0x555555562de2 <DisableCursor>
(gdb) nexti
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
  rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bf8     <main.main_Open+17>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `DisableCursor wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 ea 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 62, line 84: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main.main_Open+17>:    lea    rdi,[rip+0x17f41b]        # 0x5555556e201a
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e201a     93824993861658         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562bff     <main.main_Open+24>   gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e201a` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e201a`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 1b f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 62, line 85: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562bff <main.main_Open+24>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffcab03431     140736593933361        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c04     <main.main_Open+29>   gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e201a` and is now `0x7fffcab03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0xf4df3f1efa0b902d`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 15 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 62, line 86: `mov ebx, eax`

*keep if it worked*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main.main_Open+29>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffcab03431     140736593933361        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c06     <main.main_Open+31>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is `1`. Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c04` and is now `0x555555562c06`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 62, line 87: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c06 <main.main_Open+31>:    lea    rdi,[rip+0x17f423]        # 0x5555556e2030
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2030     93824993861680         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c0d     <main.main_Open+38>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2030` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffcab03431` and is now `0x5555556e2030`. `rip` was `0x555555562c06` and is now `0x555555562c0d`. The instruction is 7 bytes long (`48 8d 3d 23 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 62, line 88: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Open+38>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbbfff8e4     140736347502820        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c12     <main.main_Open+43>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e2030` and is now `0x7fffbbfff8e4`. `rip` was `0x555555562c0d` and is now `0x555555562c12`. The instruction is 5 bytes long (`e8 07 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 62, line 89: `and ebx, eax`

*both must work*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Open+43>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x7fffbbfff8e4     140736347502820        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c14     <main.main_Open+45>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555562c12` and is now `0x555555562c14`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 62, line 90: `mov rdi, r12`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Open+45>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2041     93824993861697         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c17     <main.main_Open+48>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x5555556e2041`. Before, `rdi` held `0x7fffbbfff8e4`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffbbfff8e4` and is now `0x5555556e2041`. `rip` was `0x555555562c14` and is now `0x555555562c17`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 62, line 91: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562c17 <main.main_Open+48>:    call   0x555555566119 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c1c     <main.main_Open+53>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e2041` and is now `0x55555796b8f8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562c17` and is now `0x555555562c1c`. The instruction is 5 bytes long (`e8 fd 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 62, line 92: `and ebx, eax`

*all three must work*

```text
(gdb) x/i $rip
=> 0x555555562c1c <main.main_Open+53>:    and    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c1e     <main.main_Open+55>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It works on each pair of bits. The result bit is 1 only if both bits are 1. `0000 0000 0000 0000 0000 0000 0000 0001 first0000 0000 0000 0000 0000 0000 0000 0001 second0000 0000 0000 0000 0000 0000 0000 0001 result = 1`
- **Registers:**  `rip` was `0x555555562c1c` and is now `0x555555562c1e`. The instruction is 2 bytes long (`21 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 62, line 93: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Open+55>:    je     0x555555562c8b <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c20     <main.main_Open+57>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`74 6b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 62, line 94: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Open+57>:    call   0x555555564740 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0xf4df3f1efa0b902d -801852806372028371    cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffc983313c     140736574206268        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787bc4     93824994540484         ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c25     <main.main_Open+62>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8f8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffc983313c`. `r11` was `0x0` and is now `0x555555787bc4`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 1b 1b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 62, line 95: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Open+62>:    call   0x5555555643c0 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x8                8                      cs     0x33               51
  rbx 0x1                1                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x32               50                   * r11 0x0                0                      ds     0x0                0
* rdx 0x555555afddf0     93824998170096         r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x555557978240     93825030128192         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c2a     <main.main_Open+67>   gs_base 0x0                0
* r8  0xaf286bca2203bab8 -5825287602105501000   eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x100` and is now `0x32`. `rdx` was `0xf` and is now `0x555555afddf0`. `rsi` was `0x55555592f0d0` and is now `0x5555556ad88a`. `rdi` was `0x4c415059414c50` and is now `0x555557978240`. `r8` was `0x1e0` and is now `0xaf286bca2203bab8`. `r9` was `0xf4df3f1efa0b902d` and is now `0x8`. `r10` was `0x7fffc983313c` and is now `0x8`. `r11` was `0x555555787bc4` and is now `0x0`. `rip` was `0x555555562c25` and is now `0x555555562c2a`. The instruction is 5 bytes long (`e8 96 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 62, line 96: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x555555562c2a <main.main_Open+67>:    call   0x55555556683d <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x7                7                      ss     0x2b               43
* rcx 0x6c               108                  * r11 0x5555558fd6e0     93824996071136         ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c2f     <main.main_Open+72>   gs_base 0x0                0
* r8  0x81               129                    eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x100000000`. `rcx` was `0x32` and is now `0x6c`. `rdx` was `0x555555afddf0` and is now `0x0`. `rsi` was `0x5555556ad88a` and is now `0x555555684da8`. `rdi` was `0x555557978240` and is now `0x3`. `r8` was `0xaf286bca2203bab8` and is now `0x81`. `r9` was `0x8` and is now `0x5555556ad660`. `r10` was `0x8` and is now `0x7`. `r11` was `0x0` and is now `0x5555558fd6e0`. `rip` was `0x555555562c2a` and is now `0x555555562c2f`. The instruction is 5 bytes long (`e8 0e 3c 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 62, line 97: `call Load_Screen`

*load numbers and letters*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Open+72>:    call   0x555555563da0 <Load_Screen>
(gdb) nexti
(gdb) info registers
* rax 0x53               83                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x555555787aa4     93824994540196         ss     0x2b               43
* rcx 0x7                7                    * r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c34     <main.main_Open+77>   gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x53`. `rcx` was `0x6c` and is now `0x7`. `r8` was `0x81` and is now `0x7`. `r10` was `0x7` and is now `0x555555787aa4`. `r11` was `0x5555558fd6e0` and is now `0x5555579562a0`. `rip` was `0x555555562c2f` and is now `0x555555562c34`. The instruction is 5 bytes long (`e8 6c 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 62, line 98: `lea rdi, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Open+77>:    lea    rdi,[rip+0x17f417]        # 0x5555556e2052
(gdb) stepi
(gdb) info registers
  rax 0x53               83                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x555555787aa4     93824994540196         ss     0x2b               43
  rcx 0x7                7                      r11 0x5555579562a0     93825029989024         ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2052     93824993861714         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c3b     <main.main_Open+84>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2052` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x3` and is now `0x5555556e2052`. `rip` was `0x555555562c34` and is now `0x555555562c3b`. The instruction is 7 bytes long (`48 8d 3d 17 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 62, line 99: `call Start_Level`

*load the map*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Open+84>:    call   0x555555564358 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                    * r10 0x55555847b250     93825041674832         ss     0x2b               43
* rcx 0xee               238                  * r11 0x15               21                     ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c40     <main.main_Open+89>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x53` and is now `0x1`. `rcx` was `0x7` and is now `0xee`. `rdx` was `0x0` and is now `0xffffffff`. `rsi` was `0x555555684da8` and is now `0x2`. `rdi` was `0x5555556e2052` and is now `0x55555796ad06`. `r10` was `0x555555787aa4` and is now `0x55555847b250`. `r11` was `0x5555579562a0` and is now `0x15`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 18 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 62, line 100: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Open+89>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x55555847b250     93825041674832         ss     0x2b               43
  rcx 0xee               238                    r11 0x15               21                     ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c42     <main.main_Open+91>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c42`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 62, line 101: `jz .main_Fault`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c42 <main.main_Open+91>:    je     0x555555562c8b <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x1                1                      r10 0x55555847b250     93825041674832         ss     0x2b               43
  rcx 0xee               238                    r11 0x15               21                     ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c44     <main.main_Next>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c42` and is now `0x555555562c44`. The instruction is 2 bytes long (`74 47`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 62, line 103: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Next>:    call   0x555555564eb5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x7fffffffe600     140737488348672        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c49     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xee` and is now `0x2`. `rdx` was `0xffffffff` and is now `0x0`. `rsi` was `0x2` and is now `0x1`. `rdi` was `0x55555796ad06` and is now `0x7fffebd4d3ac`. `r8` was `0x7` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x55555847b250` and is now `0x7fffffffe600`. `r11` was `0x15` and is now `0x1`. `rip` was `0x555555562c44` and is now `0x555555562c49`. The instruction is 5 bytes long (`e8 6c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 62, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe600     140737488348672        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c4b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c4b`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 62, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+7>:    je     0x555555562c99 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                      r10 0x7fffffffe600     140737488348672        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c4d     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c4b` and is now `0x555555562c4d`. The instruction is 2 bytes long (`74 4c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 62, line 106: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c4d <main.main_Next+9>:    call   0x5555555642c6 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x555558479dd0     93825041669584         ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x5555558fd724     93824996071204         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c030     93825041678384         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c52     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd724`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c030`. `r10` was `0x7fffffffe600` and is now `0x0`. `r11` was `0x1` and is now `0x555558479dd0`. `rip` was `0x555555562c4d` and is now `0x555555562c52`. The instruction is 5 bytes long (`e8 74 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 62, line 107: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c52 <main.main_Next+14>:    call   0x555555564314 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ec8     93824996105928       * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x555555887fcc     93824995590092         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6e0     93824996071136         ds     0x0                0
* rdx 0x555555905ec8     93824996105928         r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x555558043450     93825037251664         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043450     93825037251664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c57     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d10     93825037651216         eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ec8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ec8`. `rsi` was `0x5555558fd724` and is now `0x555558043450`. `rdi` was `0x55555847c030` and is now `0x555558043450`. `r8` was `0x1` and is now `0x5555580a4d10`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fcc`. `r11` was `0x555558479dd0` and is now `0x5555558fd6e0`. `rip` was `0x555555562c52` and is now `0x555555562c57`. The instruction is 5 bytes long (`e8 bd 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 62, line 108: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Next+19>:    call   0x555555564ef4 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a358            107352               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c5c     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ec8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a358`. `rdx` was `0x555555905ec8` and is now `0x1`. `rsi` was `0x555558043450` and is now `0x0`. `rdi` was `0x555558043450` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d10` and is now `0x0`. `r10` was `0x555555887fcc` and is now `0x0`. `r11` was `0x5555558fd6e0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c57` and is now `0x555555562c5c`. The instruction is 5 bytes long (`e8 98 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 34 of 62, line 109: `mov edi, KEY_ENTER`

*load the key*

```text
(gdb) x/i $rip
=> 0x555555562c5c <main.main_Next+24>:    mov    edi,0x101
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a358            107352                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c61     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It puts the number 257 (in hex `0x101`) into `edi`. That fills 4 bytes. Before, `edi` held `0x559d9de0`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555559d9de0` and is now `0x101`. `rip` was `0x555555562c5c` and is now `0x555555562c61`. The instruction is 5 bytes long (`bf 01 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 62, line 110: `call IsKeyPressed wrt ..plt`

*was it just pressed?*

```text
(gdb) x/i $rip
=> 0x555555562c61 <main.main_Next+29>:    call   0x555555562d96 <IsKeyPressed>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a358            107352               * r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c66     <main.main_Next+34>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `IsKeyPressed wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x0` and is now `0x5555556e20a4`. `r11` was `0x7ffff7d00740` and is now `0x2`. `rip` was `0x555555562c61` and is now `0x555555562c66`. The instruction is 5 bytes long (`e8 30 01 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 62, line 111: `test al, al`

*is the answer no?*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main.main_Next+34>:    test   al,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a358            107352                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c68     <main.main_Next+36>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `test` looks at `al`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c66` and is now `0x555555562c68`. The instruction is 2 bytes long (`84 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 62, line 112: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Next+36>:    je     0x555555562c44 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a358            107352                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c44     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c44`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 62, line 103: `call Next_Picture`

*begin a new picture*

> **Your turn: close the window.** The program asks the window: did somebody close you? Now we want to see the end of the program, so the answer must be yes. So give the answer yourself: right after `nexti`, type `set $eax = 0` and then go on with `info registers`.

```text
(gdb) x/i $rip
=> 0x555555562c44 <main.main_Next>:    call   0x555555564eb5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x1a358            107352                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c49     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `r10` was `0x5555556e20a4` and is now `0x2`. `rip` was `0x555555562c44` and is now `0x555555562c49`. The instruction is 5 bytes long (`e8 6c 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 62, line 104: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1a358            107352                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c4b     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `0`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c49` and is now `0x555555562c4b`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 62, line 105: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c4b <main.main_Next+7>:    je     0x555555562c99 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x2                2                      ss     0x2b               43
  rcx 0x1a358            107352                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c99     <main.main_Close>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Close`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c4b` and is now `0x555555562c99`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 62, line 127: `call Close_Screen`

*close the window*

```text
(gdb) x/i $rip
=> 0x555555562c99 <main.main_Close>:    call   0x555555564f02 <Close_Screen>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562c9e
(gdb) continue
[LWP 107362 exited]
[LWP 107361 exited]
[LWP 107360 exited]
[LWP 107359 exited]
[LWP 107357 exited]
[LWP 107356 exited]
[LWP 107355 exited]
[LWP 107358 exited]
[LWP 107363 exited]
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                    * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x555555928a80     93824996248192         r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c9e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Close_Screen`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x1a358` and is now `0x2`. `rdx` was `0x1` and is now `0x555555928a80`. `rsi` was `0x0` and is now `0x5555556ad8ce`. `rdi` was `0x101` and is now `0x3`. `r10` was `0x2` and is now `0x0`. `r11` was `0x2` and is now `0x7ffff7d00740`. `rip` was `0x555555562c99` and is now `0x555555562c9e`. The instruction is 5 bytes long (`e8 64 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 62, line 129: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c9e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562ca0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c9e` and is now `0x555555562ca0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 62, line 130: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562ca0 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e8     0x7fffffffe7e8       * rip    0x555555562ca4     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e8:    0x00007fffffffe928    0x0000000000000000
0x7fffffffe7f8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe928    0x00000001ffffe938
0x7fffffffe818:    0x0000555555562bd0    0x00007fffffffe850
```

- **What:** `rsp` held `0x7fffffffe7e0`. The processor calculates 0x7fffffffe7e0 + 8 = 0x7fffffffe7e8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7e0` and is now `0x7fffffffe7e8`. `rip` was `0x555555562ca0` and is now `0x555555562ca4`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 44 of 62, line 131: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562ca4 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192       * r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f0     0x7fffffffe7f0       * rip    0x555555562ca6     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe928`. Then `rsp` becomes 8 larger: `0x7fffffffe7e8` becomes `0x7fffffffe7f0`.
- **Registers:**  `rsp` was `0x7fffffffe7e8` and is now `0x7fffffffe7f0`. `r12` was `0x5555556e2041` and is now `0x7fffffffe928`. `rip` was `0x555555562ca4` and is now `0x555555562ca6`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7e8`. There stood `28 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 62, line 132: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562ca6 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7f8     0x7fffffffe7f8       * rip    0x555555562ca7     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7f8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe808:    0x00007fffffffe928    0x00000001ffffe938
0x7fffffffe818:    0x0000555555562bd0    0x00007fffffffe850
0x7fffffffe828:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe7f0` becomes `0x7fffffffe7f8`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rsp` was `0x7fffffffe7f0` and is now `0x7fffffffe7f8`. `rip` was `0x555555562ca6` and is now `0x555555562ca7`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 62, line 133: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562ca7 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x555555928a80     93824996248192         r12 0x7fffffffe928     140737488349480        es     0x0                0
  rsi 0x5555556ad8ce     93824993646798         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe800     0x7fffffffe800       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
0x7fffffffe820:    0x00007fffffffe850    0x00007ffff7ab3eff
0x7fffffffe830:    0x0000000000000000    0x9fbdf98d995d10d9
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7f8` and is now `0x7fffffffe800`. `rip` was `0x555555562ca7` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7f8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `CF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x1` is the place of `CF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+17
(gdb) continue
(gdb) set $eflags &= ~0x1
```

#### Step 47 of 62, line 78: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main+17>:    jb     0x555555562be7 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496        r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562be1` and is now `0x555555562be3`. The instruction is 2 bytes long (`72 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 62, line 79: `mov r12, [rsi+8]`

*load its name*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    mov    r12,QWORD PTR [rsi+0x8]
(gdb) x/8xb 0x7fffffffe930
0x7fffffffe930:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe938     140737488349496      * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe928     140737488349480        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562be7     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10296            [ PF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
(gdb) x/8xb 0x7fffffffe930
0x7fffffffe930:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rsi` holds `0x7fffffffe928`. It calculates `rsi+0x8` and gets `0x7fffffffe930`. It copies 8 bytes from the memory at `[rsi+8]` into `r12`. The number is `0`. Before, `r12` held `0x5555556e2041`. That old number is gone now. The memory at `[rsi+8]` still holds its number, because `mov` only copies.
- **Registers:**  `r12` was `0x5555556e2041` and is now `0x0`. `rip` was `0x555555562be3` and is now `0x555555562be7`. The instruction is 4 bytes long (`4c 8b 66 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x7fffffffe930`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+78
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 49 of 62, line 93: `jz .main_Fault`

*branch if one didn't*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Open+55>:    je     0x555555562c8b <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x71e0924cd46a588e 8205719379747952782    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796b8f8     93825030076664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c8b     <main.main_Fault>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fault`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c8b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 62, line 123: `lea rdi, [Text_Fault]`

*load the text*

```text
(gdb) x/i $rip
=> 0x555555562c8b <main.main_Fault>:    lea    rdi,[rip+0x17f3c6]        # 0x5555556e2058
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x71e0924cd46a588e 8205719379747952782    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2058     93824993861720         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c92     <main.main_Fault+7>   gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2058` goes into `rdi`. This is the address of `Text_Fault`.
- **Registers:**  `rdi` was `0x55555796b8f8` and is now `0x5555556e2058`. `rip` was `0x555555562c8b` and is now `0x555555562c92`. The instruction is 7 bytes long (`48 8d 3d c6 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 62, line 124: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c92 <main.main_Fault+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x71e0924cd46a588e 8205719379747952782    cs     0x33               51
  rbx 0x1                1                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2058     93824993861720         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c94     <main.main_Fault+9>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c92` and is now `0x555555562c94`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 62, line 125: `call printf wrt ..plt`

*say what is wrong*

```text
(gdb) x/i $rip
=> 0x555555562c94 <main.main_Fault+9>:    call   0x55555555c080 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 6 at 0x555555562c99
(gdb) continue
(gdb) info registers
* rax 0x22               34                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x7fffffffe630     140737488348720        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5e0     140737488348640        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c99     <main.main_Close>   gs_base 0x0                0
* r8  0x22               34                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x555557976` and is now `0x0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592f0d0` and is now `0x7fffffffe630`. `rdi` was `0x5555556e2058` and is now `0x7fffffffe5e0`. `r8` was `0x1e0` and is now `0x22`. `r9` was `0x71e0924cd46a588e` and is now `0x0`. `r10` was `0x5000000000000000` and is now `0x1010`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c94` and is now `0x555555562c99`. The instruction is 5 bytes long (`e8 e7 93 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The signs `&= ~` write a 0 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+152
(gdb) continue
(gdb) set $eflags &= ~0x40
```

#### Step 53 of 62, line 112: `jz .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Next+36>:    je     0x555555562c44 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3cb            107467                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c6a     <main.main_Next+38>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6a`. The instruction is 2 bytes long (`74 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 62, line 113: `mov eax, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555562c6a <main.main_Next+38>:    mov    eax,DWORD PTR [rip+0x1823f0]        # 0x5555556e5060
(gdb) x/4xb 0x5555556e5060
0x5555556e5060:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3cb            107467                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c70     <main.main_Next+44>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
(gdb) x/4xb 0x5555556e5060
0x5555556e5060:    0x64    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5060`. It copies 4 bytes from the memory at `[Health]` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x64`. `rip` was `0x555555562c6a` and is now `0x555555562c70`. The instruction is 6 bytes long (`8b 05 f0 23 18 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5060`: `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 55 of 62, line 114: `test eax, eax`

*is the player dead?*

```text
(gdb) x/i $rip
=> 0x555555562c70 <main.main_Next+44>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3cb            107467                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c72     <main.main_Next+46>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds 100 (in hex `0x64`). It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c70` and is now `0x555555562c72`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 62, line 115: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x555555562c72 <main.main_Next+46>:    je     0x555555562c7d <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3cb            107467                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c74     <main.main_Next+48>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c72` and is now `0x555555562c74`. The instruction is 2 bytes long (`74 09`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 62, line 116: `cmp dword [Level_Done], 0`

*or is the level finished?*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main.main_Next+48>:    cmp    DWORD PTR [rip+0x184da5],0x0        # 0x5555556e7a20
(gdb) x/4xb 0x5555556e7a20
0x5555556e7a20:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3cb            107467                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c7b     <main.main_Next+55>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
(gdb) x/4xb 0x5555556e7a20
0x5555556e7a20:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e7a20`. `cmp` compares the memory at `[Level_Done]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c74` and is now `0x555555562c7b`. The instruction is 7 bytes long (`83 3d a5 4d 18 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e7a20`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 58 of 62, line 117: `je .main_Next`

*if not, just go on*

```text
(gdb) x/i $rip
=> 0x555555562c7b <main.main_Next+55>:    je     0x555555562c44 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3cb            107467                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c44     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562c44`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**The other way.** This jump asks a question, and so far the answer has always been the same. We want to see the other way, too. Start the program again, and stop at the jump. We only come there if we turn the jumps before it, too. Then turn `ZF` around with your own hand. Now the jump gets the other answer. The sign `|=` writes a 1 into the flag. Here `0x40` is the place of `ZF`. If `gdb` asks, answer `y`:

```bash
(gdb) run
(gdb) tbreak *main+152
(gdb) continue
(gdb) set $eflags ^= 0x40
(gdb) tbreak *main+162
(gdb) continue
(gdb) set $eflags |= 0x40
```

#### Step 59 of 62, line 115: `jz .main_Again`

*branch if so*

```text
(gdb) x/i $rip
=> 0x555555562c72 <main.main_Next+46>:    je     0x555555562c7d <main.main_Again>
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3d7            107479                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x101              257                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c7d     <main.main_Again>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Again`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c72` and is now `0x555555562c7d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 62, line 119: `lea rdi, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Again>:    lea    rdi,[rip+0x17f3ce]        # 0x5555556e2052
(gdb) stepi
(gdb) info registers
  rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x5555556e20a4     93824993861796         ss     0x2b               43
  rcx 0x1a3d7            107479                 r11 0x2                2                      ds     0x0                0
  rdx 0x1                1                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2052     93824993861714         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c84     <main.main_Again+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10242            [ ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2052` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x101` and is now `0x5555556e2052`. `rip` was `0x555555562c7d` and is now `0x555555562c84`. The instruction is 7 bytes long (`48 8d 3d ce f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 62, line 120: `call Start_Level`

*begin it again*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main.main_Again+7>:    call   0x555555564358 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x55555881c5a0     93825045480864         ss     0x2b               43
* rcx 0x84               132                  * r11 0x15               21                     ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
* rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c89     <main.main_Again+12>   gs_base 0x0                0
* r8  0xe0               224                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x64` and is now `0x1`. `rcx` was `0x1a3d7` and is now `0x84`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x555557f6a5d0`. `rdi` was `0x5555556e2052` and is now `0x55555796ad06`. `r8` was `0x0` and is now `0xe0`. `r9` was `0x0` and is now `0x7ffff7c12ac8`. `r10` was `0x5555556e20a4` and is now `0x55555881c5a0`. `r11` was `0x2` and is now `0x15`. `rip` was `0x555555562c84` and is now `0x555555562c89`. The instruction is 5 bytes long (`e8 cf 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 62 of 62, line 121: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c89 <main.main_Again+12>:    jmp    0x555555562c44 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555881c5a0     93825045480864         ss     0x2b               43
  rcx 0x84               132                    r11 0x15               21                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2041     93824993861697         es     0x0                0
  rsi 0x555557f6a5d0     93825036363216         r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ad06     93825030073606         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8a0     0x7fffffffe8a0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x555555562c44     <main.main_Next>    gs_base 0x0                0
  r8  0xe0               224                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000000    0x00007fffffffe928
0x7fffffffe7f0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe800:    0x0000000000000001    0x00007fffffffe928
0x7fffffffe810:    0x00000001ffffe938    0x0000555555562bd0
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c89` and is now `0x555555562c44`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

---

## `level.asm`: the source code

```nasm
;
; FILE: level.asm
;
; DESCRIPTION:
; The rules of the game in two calls.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern Draw_Level_Now                                           ; draws the whole level
extern Load_Colors                                              ; loads the 256 colors of the game
extern Load_Light                                               ; builds our shader
extern Load_Screen                                              ; loads numbers and letters
extern Load_Weapons                                             ; loads the pictures of all weapons
extern Next_Picture                                             ; begins the next picture
extern Open_Screen                                              ; opens the window
extern Show_Picture                                             ; shows the finished picture
extern Start_Level                                              ; loads a map and begins it
extern Step_Level                                               ; runs the whole level

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Title:
  db        "Level", 0                                          ; title of the window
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
; @brief   Plays our map.
;
; @details All rules are in the engine, all places in the map.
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
  call      Load_Light                                          ; build the shader
  call      Load_Weapons                                        ; load the weapons
  call      Load_Screen                                         ; load numbers and letters
  lea       rdi, [Name_Of_Map]                                  ; load the name
  call      Start_Level                                         ; load the map
  test      eax, eax                                            ; did it work?
  jz        .main_Close                                         ; branch if not
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Step_Level                                          ; first one step of the world
  call      Draw_Level_Now                                      ; then one picture of it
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
| 18       | `extern Draw_Level_Now`                                   | `Draw_Level_Now` is not in this file. The linker finds it in another file. |
| 19       | `extern Load_Colors`                                      | `Load_Colors` is not in this file. The linker finds it in another file. |
| 20       | `extern Load_Light`                                       | `Load_Light` is not in this file. The linker finds it in another file. |
| 21       | `extern Load_Screen`                                      | `Load_Screen` is not in this file. The linker finds it in another file. |
| 22       | `extern Load_Weapons`                                     | `Load_Weapons` is not in this file. The linker finds it in another file. |
| 23       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 24       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 25       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 26       | `extern Start_Level`                                      | `Start_Level` is not in this file. The linker finds it in another file. |
| 27       | `extern Step_Level`                                       | `Step_Level` is not in this file. The linker finds it in another file. |
| 29       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 35       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 36       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 37       | `db "Level", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 39       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 41       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 43       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 45       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 61       | `main:`                                                   | The function `main` begins here. What it does: Plays our map. |
| 62       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 63       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 66       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 68       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 70       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 72       | `call Load_Colors`                                        | It calls the function `Load_Colors`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Colors`. When `Load_Colors` is done, its `ret` comes back to the next line. What `Load_Colors` does: Loads the 256 colors of the game. |
| 73       | `call Load_Light`                                         | It calls the function `Load_Light`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Light`. When `Load_Light` is done, its `ret` comes back to the next line. What `Load_Light` does: Builds our shader. |
| 74       | `call Load_Weapons`                                       | It calls the function `Load_Weapons`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Weapons`. When `Load_Weapons` is done, its `ret` comes back to the next line. What `Load_Weapons` does: Loads the pictures of all weapons. |
| 75       | `call Load_Screen`                                        | It calls the function `Load_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Screen`. When `Load_Screen` is done, its `ret` comes back to the next line. What `Load_Screen` does: Loads numbers and letters. |
| 76       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `call Start_Level`                                        | It calls the function `Start_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Start_Level`. When `Start_Level` is done, its `ret` comes back to the next line. What `Start_Level` does: Loads a map and begins it. |
| 78       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 79       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 80       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 81       | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 82       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 83       | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 84       | `call Step_Level`                                         | It calls the function `Step_Level`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Step_Level`. When `Step_Level` is done, its `ret` comes back to the next line. What `Step_Level` does: Runs the whole level. |
| 85       | `call Draw_Level_Now`                                     | It calls the function `Draw_Level_Now`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Level_Now`. When `Draw_Level_Now` is done, its `ret` comes back to the next line. What `Draw_Level_Now` does: Draws the whole level. |
| 86       | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 87       | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 88       | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 89       | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 90       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 91       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 92       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 93       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 99       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `level` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK095
$ ../engine/build.sh level
Built: level
$ gdb -q ./level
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
$ ./step.sh 95 level
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 304, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bd4     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `rsp` held `0x7fffffffe848`. The processor calculates 0x7fffffffe848 − 8 = 0x7fffffffe840 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe840`. `rip` was `0x555555562bd0` and is now `0x555555562bd4`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 304, line 64: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562bd4 <main+4>:    lea    rdi,[rip+0x17f435]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bdb     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 304, line 65: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555564e30 <Open_Screen>
(gdb) nexti
[New LWP 107534]
[New LWP 107535]
[New LWP 107536]
[New LWP 107537]
[New LWP 107538]
[New LWP 107539]
[New LWP 107540]
[New LWP 107541]
[New LWP 107542]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x206              518                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Open_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe988` and is now `0x71c18690`. `rsi` was `0x7fffffffe978` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x206`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 50 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 304, line 66: `lea rdi, [File_Base]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e2016
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x206              518                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2016     93824993861654         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2016` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2016`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 304, line 67: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    call   0x5555555660b9 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x8ffb56569db81b3b -8071762977118217413   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffd2b03431     140736728151089        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bec     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2016` and is now `0x7fffd2b03431`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x8ffb56569db81b3b`. `r11` was `0x206` and is now `0x0`. `rip` was `0x555555562be7` and is now `0x555555562bec`. The instruction is 5 bytes long (`e8 cd 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 304, line 68: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bec <main+28>:    lea    rdi,[rip+0x17f439]        # 0x5555556e202c
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8ffb56569db81b3b -8071762977118217413   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e202c     93824993861676         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202c` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffd2b03431` and is now `0x5555556e202c`. `rip` was `0x555555562bec` and is now `0x555555562bf3`. The instruction is 7 bytes long (`48 8d 3d 39 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 304, line 69: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    call   0x5555555660b9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8ffb56569db81b3b -8071762977118217413   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x7fffbffff8e4     140736414611684        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e202c` and is now `0x7fffbffff8e4`. `rip` was `0x555555562bf3` and is now `0x555555562bf8`. The instruction is 5 bytes long (`e8 c1 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 304, line 70: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    lea    rdi,[rip+0x17f43e]        # 0x5555556e203d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x8ffb56569db81b3b -8071762977118217413   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e203d     93824993861693         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562bff     <main+47>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e203d` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffbffff8e4` and is now `0x5555556e203d`. `rip` was `0x555555562bf8` and is now `0x555555562bff`. The instruction is 7 bytes long (`48 8d 3d 3e f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 304, line 71: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562bff <main+47>:    call   0x5555555660b9 <Add_Wad>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8ffb56569db81b3b -8071762977118217413   cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b8d8     93825030076632         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c04     <main+52>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rdi` was `0x5555556e203d` and is now `0x55555796b8d8`. `r10` was `0x0` and is now `0x5000000000000000`. `rip` was `0x555555562bff` and is now `0x555555562c04`. The instruction is 5 bytes long (`e8 b5 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 304, line 72: `call Load_Colors`

*load the colors*

```text
(gdb) x/i $rip
=> 0x555555562c04 <main+52>:    call   0x5555555646e0 <Load_Colors>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                      r9  0x8ffb56569db81b3b -8071762977118217413   cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffd183313c     140736708423996        ss     0x2b               43
* rcx 0x100              256                  * r11 0x555555787ba4     93824994540452         ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x4c415059414c50   21463911580650576      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Colors`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x100`. `rdi` was `0x55555796b8d8` and is now `0x4c415059414c50`. `r10` was `0x5000000000000000` and is now `0x7fffd183313c`. `r11` was `0x0` and is now `0x555555787ba4`. `rip` was `0x555555562c04` and is now `0x555555562c09`. The instruction is 5 bytes long (`e8 d7 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 304, line 73: `call Load_Light`

*build the shader*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    call   0x555555564360 <Load_Light>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x8                8                      cs     0x33               51
  rbx 0x0                0                    * r10 0x8                8                      ss     0x2b               43
* rcx 0x32               50                   * r11 0x0                0                      ds     0x0                0
* rdx 0x555555afddd0     93824998170064         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555556ad88a     93824993646730         r13 0x1                1                      fs     0x0                0
* rdi 0x5555579782c0     93825030128320         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c0e     <main+62>           gs_base 0x0                0
* r8  0xaf286bca2203bab8 -5825287602105501000   eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Light`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x5`. `rcx` was `0x100` and is now `0x32`. `rdx` was `0xf` and is now `0x555555afddd0`. `rsi` was `0x55555592f0d0` and is now `0x5555556ad88a`. `rdi` was `0x4c415059414c50` and is now `0x5555579782c0`. `r8` was `0x1e0` and is now `0xaf286bca2203bab8`. `r9` was `0x8ffb56569db81b3b` and is now `0x8`. `r10` was `0x7fffd183313c` and is now `0x8`. `r11` was `0x555555787ba4` and is now `0x0`. `rip` was `0x555555562c09` and is now `0x555555562c0e`. The instruction is 5 bytes long (`e8 52 17 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 304, line 74: `call Load_Weapons`

*load the weapons*

```text
(gdb) x/i $rip
=> 0x555555562c0e <main+62>:    call   0x5555555667dd <Load_Weapons>
(gdb) nexti
(gdb) info registers
* rax 0x100000000        4294967296           * r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x7                7                      ss     0x2b               43
* rcx 0x6c               108                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c13     <main+67>           gs_base 0x0                0
* r8  0x81               129                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Weapons`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x5` and is now `0x100000000`. `rcx` was `0x32` and is now `0x6c`. `rdx` was `0x555555afddd0` and is now `0x0`. `rsi` was `0x5555556ad88a` and is now `0x555555684da8`. `rdi` was `0x5555579782c0` and is now `0x3`. `r8` was `0xaf286bca2203bab8` and is now `0x81`. `r9` was `0x8` and is now `0x5555556ad660`. `r10` was `0x8` and is now `0x7`. `r11` was `0x0` and is now `0x5555558fd6c0`. `rip` was `0x555555562c0e` and is now `0x555555562c13`. The instruction is 5 bytes long (`e8 ca 3b 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 304, line 75: `call Load_Screen`

*load numbers and letters*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main+67>:    call   0x555555563d40 <Load_Screen>
(gdb) nexti
(gdb) info registers
* rax 0x53               83                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x555555787a84     93824994540164         ss     0x2b               43
* rcx 0x7                7                    * r11 0x555557956280     93825029988992         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c18     <main+72>           gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Load_Screen`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x100000000` and is now `0x53`. `rcx` was `0x6c` and is now `0x7`. `r8` was `0x81` and is now `0x7`. `r10` was `0x7` and is now `0x555555787a84`. `r11` was `0x5555558fd6c0` and is now `0x555557956280`. `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`e8 28 11 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 14 of 304, line 76: `lea rdi, [Name_Of_Map]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main+72>:    lea    rdi,[rip+0x17f42f]        # 0x5555556e204e
(gdb) stepi
(gdb) info registers
  rax 0x53               83                     r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x555555787a84     93824994540164         ss     0x2b               43
  rcx 0x7                7                      r11 0x555557956280     93825029988992         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x555555684da8     93824993480104         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e204e     93824993861710         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c1f     <main+79>           gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e204e` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x3` and is now `0x5555556e204e`. `rip` was `0x555555562c18` and is now `0x555555562c1f`. The instruction is 7 bytes long (`48 8d 3d 2f f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 304, line 77: `call Start_Level`

*load the map*

```text
(gdb) x/i $rip
=> 0x555555562c1f <main+79>:    call   0x5555555642f8 <Start_Level>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                    * r10 0x55555847bad0     93825041677008         ss     0x2b               43
* rcx 0xee               238                  * r11 0x15               21                     ds     0x0                0
* rdx 0xffffffff         4294967295             r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c24     <main+84>           gs_base 0x0                0
  r8  0x7                7                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Start_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x53` and is now `0x1`. `rcx` was `0x7` and is now `0xee`. `rdx` was `0x0` and is now `0xffffffff`. `rsi` was `0x555555684da8` and is now `0x2`. `rdi` was `0x5555556e204e` and is now `0x55555796ace6`. `r10` was `0x555555787a84` and is now `0x55555847bad0`. `r11` was `0x555557956280` and is now `0x15`. `rip` was `0x555555562c1f` and is now `0x555555562c24`. The instruction is 5 bytes long (`e8 d4 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 304, line 78: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main+84>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555847bad0     93825041677008         ss     0x2b               43
  rcx 0xee               238                    r11 0x15               21                     ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c26     <main+86>           gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c24` and is now `0x555555562c26`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 304, line 79: `jz .main_Close`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main+86>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556ad660     93824993646176         cs     0x33               51
  rbx 0x0                0                      r10 0x55555847bad0     93825041677008         ss     0x2b               43
  rcx 0xee               238                    r11 0x15               21                     ds     0x0                0
  rdx 0xffffffff         4294967295             r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555796ace6     93825030073574         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c26` and is now `0x555555562c28`. The instruction is 2 bytes long (`74 1a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0xee` and is now `0x2`. `rdx` was `0xffffffff` and is now `0x0`. `rsi` was `0x2` and is now `0x1`. `rdi` was `0x55555796ace6` and is now `0x7fffebd4d3ac`. `r8` was `0x7` and is now `0x1`. `r9` was `0x5555556ad660` and is now `0x1`. `r10` was `0x55555847bad0` and is now `0x7fffffffe660`. `r11` was `0x15` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 26 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 31 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 37 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 47 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 52 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 54 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 58 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 61 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 64 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 65 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 68 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 71 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 72 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 79 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 80 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 82 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 85 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 86 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 89 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 92 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 93 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 94 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 100 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 101 of 304, line 87: `jmp .main_Next`

*next picture*

```text
(gdb) x/i $rip
=> 0x555555562c40 <main.main_Next+24>:    jmp    0x555555562c28 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1a40b            107531                 r11 0x7ffff7d00740     140737350993728        ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c28     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** This jump asks nothing. It always goes to `.main_Next`. That stands further up, so the lines from there on run once more. The only thing that changes is `rip`.
- **Registers:**  `rip` was `0x555555562c40` and is now `0x555555562c28`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 304, line 81: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562c28 <main.main_Next>:    call   0x555555564e55 <Next_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe660     140737488348768        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2d     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Next_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rcx` was `0x1a40b` and is now `0x2`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x0` and is now `0x1`. `rdi` was `0x5555559d9de0` and is now `0x7fffebd4d3ac`. `r8` was `0x0` and is now `0x1`. `r9` was `0x0` and is now `0x1`. `r10` was `0x0` and is now `0x7fffffffe660`. `r11` was `0x7ffff7d00740` and is now `0x1`. `rip` was `0x555555562c28` and is now `0x555555562c2d`. The instruction is 5 bytes long (`e8 28 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 103 of 304, line 82: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562c2d <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c2f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c2d` and is now `0x555555562c2f`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 304, line 83: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562c2f <main.main_Next+7>:    je     0x555555562c42 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe660     140737488348768        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c31     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2f` and is now `0x555555562c31`. The instruction is 2 bytes long (`74 11`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 105 of 304, line 84: `call Step_Level`

*first one step of the world*

```text
(gdb) x/i $rip
=> 0x555555562c31 <main.main_Next+9>:    call   0x555555564266 <Step_Level>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x43600000         1130364928           * r11 0x55555847a650     93825041671760         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x5555558fd704     93824996071172         r13 0x1                1                      fs     0x0                0
* rdi 0x55555847c8b0     93825041680560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c36     <main.main_Next+14>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Step_Level`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rcx` was `0x2` and is now `0x43600000`. `rsi` was `0x1` and is now `0x5555558fd704`. `rdi` was `0x7fffebd4d3ac` and is now `0x55555847c8b0`. `r10` was `0x7fffffffe660` and is now `0x0`. `r11` was `0x1` and is now `0x55555847a650`. `rip` was `0x555555562c31` and is now `0x555555562c36`. The instruction is 5 bytes long (`e8 30 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 106 of 304, line 85: `call Draw_Level_Now`

*then one picture of it*

```text
(gdb) x/i $rip
=> 0x555555562c36 <main.main_Next+14>:    call   0x5555555642b4 <Draw_Level_Now>
(gdb) nexti
(gdb) info registers
* rax 0x555555905ea8     93824996105896       * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555887fac     93824995590060         ss     0x2b               43
* rcx 0xff               255                  * r11 0x5555558fd6c0     93824996071104         ds     0x0                0
* rdx 0x555555905ea8     93824996105896         r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x555558043440     93825037251648         r13 0x1                1                      fs     0x0                0
* rdi 0x555558043440     93825037251648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c3b     <main.main_Next+19>   gs_base 0x0                0
* r8  0x5555580a4d00     93825037651200         eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Draw_Level_Now`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x555555905ea8`. `rcx` was `0x43600000` and is now `0xff`. `rdx` was `0x0` and is now `0x555555905ea8`. `rsi` was `0x5555558fd704` and is now `0x555558043440`. `rdi` was `0x55555847c8b0` and is now `0x555558043440`. `r8` was `0x1` and is now `0x5555580a4d00`. `r9` was `0x1` and is now `0x0`. `r10` was `0x0` and is now `0x555555887fac`. `r11` was `0x55555847a650` and is now `0x5555558fd6c0`. `rip` was `0x555555562c36` and is now `0x555555562c3b`. The instruction is 5 bytes long (`e8 79 16 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 304, line 86: `call Show_Picture`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Next+19>:    call   0x555555564e94 <Show_Picture>
(gdb) nexti
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x1a40b            107531               * r11 0x7ffff7d00740     140737350993728        ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555559d9de0     93824996974048         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555562c40     <main.main_Next+24>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe850:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe860:    0x00000001ffffe988    0x0000555555562bd0
0x7fffffffe870:    0x00007fffffffe8a0    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Show_Picture`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555905ea8` and is now `0x0`. `rcx` was `0xff` and is now `0x1a40b`. `rdx` was `0x555555905ea8` and is now `0x1`. `rsi` was `0x555558043440` and is now `0x0`. `rdi` was `0x555558043440` and is now `0x5555559d9de0`. `r8` was `0x5555580a4d00` and is now `0x0`. `r10` was `0x555555887fac` and is now `0x0`. `r11` was `0x5555558fd6c0` and is now `0x7ffff7d00740`. `rip` was `0x555555562c3b` and is now `0x555555562c40`. The instruction is 5 bytes long (`e8 54 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

**This page shows the steps 1 to 107 of the 304 steps of `level`.** You find all of them in the extra book [66-health.pdf](../textbook/steps/66-health.pdf).

---

## More Programs

The extra book [66-health.pdf](../textbook/steps/66-health.pdf) shows the steps of the other programs of this chapter, too: `broken` (303), `fixed` (304), `heal` (751), `next` (394), `time` (53), `waves` (449).

[Back to Week 95](WEEK095.md)
