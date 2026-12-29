# Week 45a: Every Line and Every Step in GDB

This is the second notebook of [Week 45](WEEK045.md), *Project: A Text Adventure, Planning a World as a Table*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `adventure.asm`: the source code

```nasm
;
; FILE: adventure.asm
;
; DESCRIPTION:
; Project: a text adventure whose world is only data.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern getchar                                                  ; reads one letter
extern printf                                                   ; writes text on the screen
extern puts                                                     ; writes one line of text

global main                                                     ; let the linker see main

NAME                          equ 0                             ; in both: address of its name
TEXT                          equ 8                             ; in a room: address of its text
WAYS                          equ 16                            ; in a room: the four ways
ROOM_SIZE                     equ 32                            ; bytes of one room
WHERE                         equ 8                             ; in a thing: number of its room
ITEM_SIZE                     equ 16                            ; bytes of one thing
ITEMS                         equ 2                             ; number of things
NO_WAY                        equ -1                            ; there is only a wall
BAG                           equ -2                            ; the thing is in the bag
START                         equ 0                             ; first room
GOAL                          equ 4                             ; last room, it is locked
KEY                           equ 0                             ; thing that opens it

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Name_0:
  db        "Lobby", 0                                          ; name of room 0
Text_0:
  db        "A dead screen. Rain at the window.", 0             ; what you see in room 0
Name_1:
  db        "Corridor", 0                                       ; name of room 1
Text_1:
  db        "Cables hang from the ceiling. "                    ; what you see in room 1
  db        "Somewhere a fan runs.", 0                          ; second part
Name_2:
  db        "Office", 0                                         ; name of room 2
Text_2:
  db        "Cold coffee. Somebody left in a hurry.", 0         ; what you see in room 2
Name_3:
  db        "Storage", 0                                        ; name of room 3
Text_3:
  db        "Shelves full of old computers.", 0                 ; what you see in room 3
Name_4:
  db        "Server room", 0                                    ; name of room 4
Text_4:
  db        "A thousand green lights. You made it.", 0          ; what you see in room 4
Item_0:
  db        "a keycard", 0                                      ; name of thing 0
Item_1:
  db        "a flashlight", 0                                   ; name of thing 1
Rooms:
  dq        Name_0, Text_0                                      ; room 0
  dd        1, -1, -1, -1                                       ; north, south, west, east
  dq        Name_1, Text_1                                      ; room 1
  dd        4, 0, 2, 3                                          ; north, south, west, east
  dq        Name_2, Text_2                                      ; room 2
  dd        -1, -1, -1, 1                                       ; north, south, west, east
  dq        Name_3, Text_3                                      ; room 3
  dd        -1, -1, 1, -1                                       ; north, south, west, east
  dq        Name_4, Text_4                                      ; room 4
  dd        -1, 1, -1, -1                                       ; north, south, west, east
Items:
  dq        Item_0                                              ; thing 0
  dd        2, 0                                                ; its room, and 4 free bytes
  dq        Item_1                                              ; thing 1
  dd        3, 0                                                ; its room, and 4 free bytes
Place:
  dd        START                                               ; room of the player
Form_Room:
  db        10, "== %s ==", 10, "%s", 10, 0                     ; name and text of a room
Form_See:
  db        "You see %s.", 10, 0                                ; thing in the room
Form_Have:
  db        "You carry %s.", 10, 0                              ; thing in the bag
Form_Take:
  db        "You take %s.", 10, 0                               ; thing that was taken
Say_Help:
  db        "Type n, s, w, e to walk, t to take, "              ; first part of the help
  db        "b for the bag, q to quit.", 0                      ; second part
Say_Wall:
  db        "There is only a wall.", 0                          ; no way
Say_Locked:
  db        "The door is locked. "                              ; first part
  db        "A small red light waits for a card.", 0            ; second part
Say_Won:
  db        "You are in. "                                      ; first part of the end
  db        "This is where your next story begins.", 0          ; second part

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Gives the address of a room.
;
; @details All rooms have the same size, so a multiplication is enough.
;
; @param   edi  number of the room
; @retval  rax  address of the room
;
Find_Room:
.Find_Room_Calculate:
  mov       eax, edi                                            ; load the number
  imul      eax, ROOM_SIZE                                      ; how far behind the first one?
  lea       rcx, [Rooms]                                        ; load address of the first one
  add       rax, rcx                                            ; add the distance
  ret                                                           ; return to caller

;
; @brief   Shows all things that are at one place.
;
; @details The place is a room or the bag.
;
; @param   edi  number of the place
; @param   rsi  line for one thing
; @retval  None
;
Show_Things:
.Show_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  push      r14                                                 ; push r14 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       r12d, edi                                           ; keep the place
  mov       r13, rsi                                            ; keep the line
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r14d, ITEMS                                         ; load the number of things
.Show_Things_Next:
  cmp       [rbx+WHERE], r12d                                   ; is the thing here?
  jne       .Show_Things_Skip                                   ; no, go on
  mov       rdi, r13                                            ; load address of the line
  mov       rsi, [rbx+NAME]                                     ; load address of the name
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.Show_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r14d                                                ; one thing less
  jnz       .Show_Things_Next                                   ; repeat for all things
.Show_Things_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r14                                                 ; pop r14 from the stack
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows where the player is and what lies there.
;
; @details It only reads the table. It knows no room by name.
;
; @param   None
; @retval  None
;
Show_Room:
.Show_Room_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  lea       rdi, [Form_Room]                                    ; load address of the line
  mov       rsi, [rax+NAME]                                     ; load address of the name
  mov       rdx, [rax+TEXT]                                     ; load address of the text
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
  mov       edi, [Place]                                        ; load the room of the player
  lea       rsi, [Form_See]                                     ; load address of the line
  call      Show_Things                                         ; show what lies here
.Show_Room_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Puts everything in this room into the bag.
;
; @details A thing is taken by writing another place into it.
;
; @param   None
; @retval  None
;
Take_Things:
.Take_Things_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, [Place]                                        ; load the room of the player
  lea       rsi, [Form_Take]                                    ; load address of the line
  call      Show_Things                                         ; say what is taken
  mov       eax, [Place]                                        ; load the room of the player
  lea       rbx, [Items]                                        ; load address of the first thing
  mov       r12d, ITEMS                                         ; load the number of things
.Take_Things_Next:
  cmp       [rbx+WHERE], eax                                    ; is the thing here?
  jne       .Take_Things_Skip                                   ; no, go on
  mov       dword [rbx+WHERE], BAG                              ; put it into the bag
.Take_Things_Skip:
  add       rbx, ITEM_SIZE                                      ; go to the next thing
  dec       r12d                                                ; one thing less
  jnz       .Take_Things_Next                                   ; repeat for all things
.Take_Things_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Goes through one of the four ways, if it can.
;
; @details 0 is north, 1 is south, 2 is west, 3 is east.
;
; @param   edi  number of the way
; @retval  None
;
Walk:
.Walk_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, edi                                            ; keep the way
  mov       edi, [Place]                                        ; load the room of the player
  call      Find_Room                                           ; get its address
  mov       ebx, [rax+WAYS+rbx*4]                               ; where does this way go?
.Walk_Check:
  lea       rdi, [Say_Wall]                                     ; expect a wall
  cmp       ebx, NO_WAY                                         ; is there no way?
  je        .Walk_Say                                           ; right, say it
  cmp       ebx, GOAL                                           ; is it the locked room?
  jne       .Walk_Go                                            ; no, go on
  lea       rdi, [Say_Locked]                                   ; expect that the key is missing
  cmp       dword [Items+KEY*ITEM_SIZE+WHERE], BAG              ; is it in the bag?
  jne       .Walk_Say                                           ; no, say it
.Walk_Go:
  mov       [Place], ebx                                        ; the player is in the new room
  call      Show_Room                                           ; show it
  jmp       .Walk_Pop_Registers                                 ; done
.Walk_Say:
  call      puts wrt ..plt                                      ; say why not
.Walk_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Does what one letter says.
;
; @details Letters that it does not know are ignored, also the Enter key.
;
; @param   edi  the letter
; @retval  None
;
Obey:
.Obey_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       eax, edi                                            ; load the letter
  cmp       eax, 't'                                            ; take?
  je        .Obey_Take                                          ; branch if it is
  cmp       eax, 'b'                                            ; bag?
  je        .Obey_Bag                                           ; branch if it is
  mov       edi, 0                                              ; way to the north
  cmp       eax, 'n'                                            ; north?
  je        .Obey_Walk                                          ; branch if it is
  mov       edi, 1                                              ; way to the south
  cmp       eax, 's'                                            ; south?
  je        .Obey_Walk                                          ; branch if it is
  mov       edi, 2                                              ; way to the west
  cmp       eax, 'w'                                            ; west?
  je        .Obey_Walk                                          ; branch if it is
  mov       edi, 3                                              ; way to the east
  cmp       eax, 'e'                                            ; east?
  je        .Obey_Walk                                          ; branch if it is
  jmp       .Obey_Pop_Registers                                 ; unknown letter
.Obey_Take:
  call      Take_Things                                         ; take everything here
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Bag:
  mov       edi, BAG                                            ; the bag is a place too
  lea       rsi, [Form_Have]                                    ; load address of the line
  call      Show_Things                                         ; show what is in it
  jmp       .Obey_Pop_Registers                                 ; done
.Obey_Walk:
  call      Walk                                                ; go there
.Obey_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  ret                                                           ; return to caller

;
; @brief   Plays until the player is in the last room or quits.
;
; @details Read a letter, obey, look if it is over: the loop of every game.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Say_Help]                                     ; load address of the help
  call      puts wrt ..plt                                      ; show it
  call      Show_Room                                           ; show the first room
.main_Next:
  call      getchar wrt ..plt                                   ; read one letter
  cmp       eax, 'q'                                            ; quit?
  je        .main_Pop_Registers                                 ; branch if it is
  cmp       eax, -1                                             ; is there no more input?
  je        .main_Pop_Registers                                 ; branch if there is none
  mov       edi, eax                                            ; load the letter
  call      Obey                                                ; do it
  cmp       dword [Place], GOAL                                 ; is the player in the last room?
  jne       .main_Next                                          ; no, go on
.main_Won:
  lea       rdi, [Say_Won]                                      ; load address of the last line
  call      puts wrt ..plt                                      ; show it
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
| 14       | `extern getchar`                                          | `getchar` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `extern puts`                                             | `puts` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 20       | `NAME equ 0`                                              | It gives a number a name: `NAME` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 21       | `TEXT equ 8`                                              | It gives a number a name: `TEXT` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 22       | `WAYS equ 16`                                             | It gives a number a name: `WAYS` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 23       | `ROOM_SIZE equ 32`                                        | It gives a number a name: `ROOM_SIZE` means `32` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `WHERE equ 8`                                             | It gives a number a name: `WHERE` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `ITEM_SIZE equ 16`                                        | It gives a number a name: `ITEM_SIZE` means `16` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `ITEMS equ 2`                                             | It gives a number a name: `ITEMS` means `2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 27       | `NO_WAY equ -1`                                           | It gives a number a name: `NO_WAY` means `-1` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 28       | `BAG equ -2`                                              | It gives a number a name: `BAG` means `-2` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 29       | `START equ 0`                                             | It gives a number a name: `START` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 30       | `GOAL equ 4`                                              | It gives a number a name: `GOAL` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 31       | `KEY equ 0`                                               | It gives a number a name: `KEY` means `0` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 37       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 38       | `Name_0:`                                                 | A name for the memory that follows. In the code, `Name_0` is the address of its first byte, and `[Name_0]` is what lies there. |
| 39       | `db "Lobby", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 40       | `Text_0:`                                                 | A name for the memory that follows. In the code, `Text_0` is the address of its first byte, and `[Text_0]` is what lies there. |
| 41       | `db "A dead screen. Rain at the window.", 0`              | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `Name_1:`                                                 | A name for the memory that follows. In the code, `Name_1` is the address of its first byte, and `[Name_1]` is what lies there. |
| 43       | `db "Corridor", 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 44       | `Text_1:`                                                 | A name for the memory that follows. In the code, `Text_1` is the address of its first byte, and `[Text_1]` is what lies there. |
| 45       | `db "Cables hang from the ceiling. "`                     | It writes text into memory. `db` means 1 byte for each letter. |
| 46       | `db "Somewhere a fan runs.", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 47       | `Name_2:`                                                 | A name for the memory that follows. In the code, `Name_2` is the address of its first byte, and `[Name_2]` is what lies there. |
| 48       | `db "Office", 0`                                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 49       | `Text_2:`                                                 | A name for the memory that follows. In the code, `Text_2` is the address of its first byte, and `[Text_2]` is what lies there. |
| 50       | `db "Cold coffee. Somebody left in a hurry.", 0`          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 51       | `Name_3:`                                                 | A name for the memory that follows. In the code, `Name_3` is the address of its first byte, and `[Name_3]` is what lies there. |
| 52       | `db "Storage", 0`                                         | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 53       | `Text_3:`                                                 | A name for the memory that follows. In the code, `Text_3` is the address of its first byte, and `[Text_3]` is what lies there. |
| 54       | `db "Shelves full of old computers.", 0`                  | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 55       | `Name_4:`                                                 | A name for the memory that follows. In the code, `Name_4` is the address of its first byte, and `[Name_4]` is what lies there. |
| 56       | `db "Server room", 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 57       | `Text_4:`                                                 | A name for the memory that follows. In the code, `Text_4` is the address of its first byte, and `[Text_4]` is what lies there. |
| 58       | `db "A thousand green lights. You made it.", 0`           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 59       | `Item_0:`                                                 | A name for the memory that follows. In the code, `Item_0` is the address of its first byte, and `[Item_0]` is what lies there. |
| 60       | `db "a keycard", 0`                                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 61       | `Item_1:`                                                 | A name for the memory that follows. In the code, `Item_1` is the address of its first byte, and `[Item_1]` is what lies there. |
| 62       | `db "a flashlight", 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 63       | `Rooms:`                                                  | A name for the memory that follows. In the code, `Rooms` is the address of its first byte, and `[Rooms]` is what lies there. |
| 64       | `dq Name_0, Text_0`                                       | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 65       | `dd 1, -1, -1, -1`                                        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 66       | `dq Name_1, Text_1`                                       | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 67       | `dd 4, 0, 2, 3`                                           | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 68       | `dq Name_2, Text_2`                                       | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 69       | `dd -1, -1, -1, 1`                                        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 70       | `dq Name_3, Text_3`                                       | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 71       | `dd -1, -1, 1, -1`                                        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 72       | `dq Name_4, Text_4`                                       | It writes 2 numbers into memory. `dq` means 8 bytes for each number. |
| 73       | `dd -1, 1, -1, -1`                                        | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 74       | `Items:`                                                  | A name for the memory that follows. In the code, `Items` is the address of its first byte, and `[Items]` is what lies there. |
| 75       | `dq Item_0`                                               | It writes a number into memory. `dq` means 8 bytes for each number. |
| 76       | `dd 2, 0`                                                 | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 77       | `dq Item_1`                                               | It writes a number into memory. `dq` means 8 bytes for each number. |
| 78       | `dd 3, 0`                                                 | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 79       | `Place:`                                                  | A name for the memory that follows. In the code, `Place` is the address of its first byte, and `[Place]` is what lies there. |
| 80       | `dd START`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 81       | `Form_Room:`                                              | A name for the memory that follows. In the code, `Form_Room` is the address of its first byte, and `[Form_Room]` is what lies there. |
| 82       | `db 10, "== %s ==", 10, "%s", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 83       | `Form_See:`                                               | A name for the memory that follows. In the code, `Form_See` is the address of its first byte, and `[Form_See]` is what lies there. |
| 84       | `db "You see %s.", 10, 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 85       | `Form_Have:`                                              | A name for the memory that follows. In the code, `Form_Have` is the address of its first byte, and `[Form_Have]` is what lies there. |
| 86       | `db "You carry %s.", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 87       | `Form_Take:`                                              | A name for the memory that follows. In the code, `Form_Take` is the address of its first byte, and `[Form_Take]` is what lies there. |
| 88       | `db "You take %s.", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 89       | `Say_Help:`                                               | A name for the memory that follows. In the code, `Say_Help` is the address of its first byte, and `[Say_Help]` is what lies there. |
| 90       | `db "Type n, s, w, e to walk, t to take, "`               | It writes text into memory. `db` means 1 byte for each letter. |
| 91       | `db "b for the bag, q to quit.", 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 92       | `Say_Wall:`                                               | A name for the memory that follows. In the code, `Say_Wall` is the address of its first byte, and `[Say_Wall]` is what lies there. |
| 93       | `db "There is only a wall.", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 94       | `Say_Locked:`                                             | A name for the memory that follows. In the code, `Say_Locked` is the address of its first byte, and `[Say_Locked]` is what lies there. |
| 95       | `db "The door is locked. "`                               | It writes text into memory. `db` means 1 byte for each letter. |
| 96       | `db "A small red light waits for a card.", 0`             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 97       | `Say_Won:`                                                | A name for the memory that follows. In the code, `Say_Won` is the address of its first byte, and `[Say_Won]` is what lies there. |
| 98       | `db "You are in. "`                                       | It writes text into memory. `db` means 1 byte for each letter. |
| 99       | `db "This is where your next story begins.", 0`           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 105      | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 115      | `Find_Room:`                                              | The function `Find_Room` begins here. What it does: Gives the address of a room. |
| 116      | `.Find_Room_Calculate:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Find_Room_Calculate`. |
| 117      | `mov eax, edi`                                            | It copies the number in `edi` into `eax`. `edi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 118      | `imul eax, ROOM_SIZE`                                     | It multiplies `eax` by the number `ROOM_SIZE` (that is 32). The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 119      | `lea rcx, [Rooms]`                                        | It works out the address of `Rooms` and puts this address into `rcx`. It only calculates: it does not read the memory. No flag changes. |
| 120      | `add rax, rcx`                                            | It adds the number in `rcx` to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 121      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 132      | `Show_Things:`                                            | The function `Show_Things` begins here. What it does: Shows all things that are at one place. |
| 133      | `.Show_Things_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Push_Registers`. |
| 134      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 135      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 136      | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 137      | `push r14`                                                | It puts the number in `r14` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 138      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 139      | `mov r12d, edi`                                           | It copies the number in `edi` into `r12d`. `edi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 140      | `mov r13, rsi`                                            | It copies the number in `rsi` into `r13`. `rsi` keeps its number, the old number in `r13` is gone. No flag changes. |
| 141      | `lea rbx, [Items]`                                        | It works out the address of `Items` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 142      | `mov r14d, ITEMS`                                         | It puts the number `ITEMS` (that is 2) into `r14d`. The old number in `r14d` is gone. Writing to `r14d` sets the upper half of `r14` to 0. No flag changes. |
| 143      | `.Show_Things_Next:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Next`. |
| 144      | `cmp [rbx+WHERE], r12d`                                   | It compares the number in memory at the address in `rbx` plus `WHERE` (that is 8) (4 bytes) with the number in `r12d`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 145      | `jne .Show_Things_Skip`                                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Show_Things_Skip`. If no, it simply goes on with the next line. |
| 146      | `mov rdi, r13`                                            | It copies the number in `r13` into `rdi`. `r13` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 147      | `mov rsi, [rbx+NAME]`                                     | It goes to the memory at the address in `rbx` plus `NAME` (that is 0), reads 8 bytes and copies them into `rsi`. The memory keeps its number. The old number in `rsi` is gone. No flag changes. |
| 148      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 149      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 150      | `.Show_Things_Skip:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Skip`. |
| 151      | `add rbx, ITEM_SIZE`                                      | It adds the number `ITEM_SIZE` (that is 16) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 152      | `dec r14d`                                                | It subtracts 1 from `r14d` (4 bytes). Writing to `r14d` sets the upper half of `r14` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 153      | `jnz .Show_Things_Next`                                   | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Show_Things_Next`. If no, it simply goes on with the next line. |
| 154      | `.Show_Things_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Things_Pop_Registers`. |
| 155      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 156      | `pop r14`                                                 | It takes the top number from the stack and puts it into `r14`, then `rsp` becomes 8 larger. No flag changes. |
| 157      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 158      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 159      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 160      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 170      | `Show_Room:`                                              | The function `Show_Room` begins here. What it does: Shows where the player is and what lies there. |
| 171      | `.Show_Room_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Push_Registers`. |
| 172      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 173      | `mov edi, [Place]`                                        | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 174      | `call Find_Room`                                          | It calls the function `Find_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Room`. When `Find_Room` is done, its `ret` comes back to the next line. What `Find_Room` does: Gives the address of a room. |
| 175      | `lea rdi, [Form_Room]`                                    | It works out the address of `Form_Room` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 176      | `mov rsi, [rax+NAME]`                                     | It goes to the memory at the address in `rax` plus `NAME` (that is 0), reads 8 bytes and copies them into `rsi`. The memory keeps its number. The old number in `rsi` is gone. No flag changes. |
| 177      | `mov rdx, [rax+TEXT]`                                     | It goes to the memory at the address in `rax` plus `TEXT` (that is 8), reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 178      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 179      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 180      | `mov edi, [Place]`                                        | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 181      | `lea rsi, [Form_See]`                                     | It works out the address of `Form_See` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 182      | `call Show_Things`                                        | It calls the function `Show_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Things`. When `Show_Things` is done, its `ret` comes back to the next line. What `Show_Things` does: Shows all things that are at one place. |
| 183      | `.Show_Room_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Room_Pop_Registers`. |
| 184      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 185      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 195      | `Take_Things:`                                            | The function `Take_Things` begins here. What it does: Puts everything in this room into the bag. |
| 196      | `.Take_Things_Push_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Push_Registers`. |
| 197      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 198      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 199      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 200      | `mov edi, [Place]`                                        | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 201      | `lea rsi, [Form_Take]`                                    | It works out the address of `Form_Take` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 202      | `call Show_Things`                                        | It calls the function `Show_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Things`. When `Show_Things` is done, its `ret` comes back to the next line. What `Show_Things` does: Shows all things that are at one place. |
| 203      | `mov eax, [Place]`                                        | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 204      | `lea rbx, [Items]`                                        | It works out the address of `Items` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 205      | `mov r12d, ITEMS`                                         | It puts the number `ITEMS` (that is 2) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 206      | `.Take_Things_Next:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Next`. |
| 207      | `cmp [rbx+WHERE], eax`                                    | It compares the number in memory at the address in `rbx` plus `WHERE` (that is 8) (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 208      | `jne .Take_Things_Skip`                                   | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Skip`. If no, it simply goes on with the next line. |
| 209      | `mov dword [rbx+WHERE], BAG`                              | It copies the number `BAG` (that is -2) into the memory at the address in `rbx` plus `WHERE` (that is 8) (4 bytes). The old number there is gone. No flag changes. |
| 210      | `.Take_Things_Skip:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Skip`. |
| 211      | `add rbx, ITEM_SIZE`                                      | It adds the number `ITEM_SIZE` (that is 16) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 212      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 213      | `jnz .Take_Things_Next`                                   | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Take_Things_Next`. If no, it simply goes on with the next line. |
| 214      | `.Take_Things_Pop_Registers:`                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Take_Things_Pop_Registers`. |
| 215      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 216      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 217      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 218      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 228      | `Walk:`                                                   | The function `Walk` begins here. What it does: Goes through one of the four ways, if it can. |
| 229      | `.Walk_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Push_Registers`. |
| 230      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 231      | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 232      | `mov edi, [Place]`                                        | It goes to the memory at the place that is called `Place`, reads 4 bytes and copies them into `edi`. The memory keeps its number. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 233      | `call Find_Room`                                          | It calls the function `Find_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Room`. When `Find_Room` is done, its `ret` comes back to the next line. What `Find_Room` does: Gives the address of a room. |
| 234      | `mov ebx, [rax+WAYS+rbx*4]`                               | It goes to the memory at the address in `rax` plus `WAYS` (that is 16) plus `rbx` times 4, reads 4 bytes and copies them into `ebx`. The memory keeps its number. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 235      | `.Walk_Check:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Check`. |
| 236      | `lea rdi, [Say_Wall]`                                     | It works out the address of `Say_Wall` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 237      | `cmp ebx, NO_WAY`                                         | It compares the number in `ebx` (4 bytes) with the number `NO_WAY` (that is -1). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 238      | `je .Walk_Say`                                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Walk_Say`. If no, it simply goes on with the next line. |
| 239      | `cmp ebx, GOAL`                                           | It compares the number in `ebx` (4 bytes) with the number `GOAL` (that is 4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 240      | `jne .Walk_Go`                                            | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Walk_Go`. If no, it simply goes on with the next line. |
| 241      | `lea rdi, [Say_Locked]`                                   | It works out the address of `Say_Locked` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 242      | `cmp dword [Items+KEY*ITEM_SIZE+WHERE], BAG`              | It compares the number in memory at the address of `Items` plus `KEY*ITEM_SIZE` plus `WHERE` (that is 8) (4 bytes) with the number `BAG` (that is -2). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 243      | `jne .Walk_Say`                                           | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Walk_Say`. If no, it simply goes on with the next line. |
| 244      | `.Walk_Go:`                                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Go`. |
| 245      | `mov [Place], ebx`                                        | It copies the number in `ebx` into the memory at the place that is called `Place` (4 bytes). The old number there is gone. No flag changes. |
| 246      | `call Show_Room`                                          | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Shows where the player is and what lies there. |
| 247      | `jmp .Walk_Pop_Registers`                                 | It jumps to `.Walk_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 248      | `.Walk_Say:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Say`. |
| 249      | `call puts wrt ..plt`                                     | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. The words `wrt ..plt` let the linker find it in a library. |
| 250      | `.Walk_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Pop_Registers`. |
| 251      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 252      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 262      | `Obey:`                                                   | The function `Obey` begins here. What it does: Does what one letter says. |
| 263      | `.Obey_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Push_Registers`. |
| 264      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 265      | `mov eax, edi`                                            | It copies the number in `edi` into `eax`. `edi` keeps its number, the old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 266      | `cmp eax, 't'`                                            | It compares the number in `eax` (4 bytes) with the letter t (code 116). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 267      | `je .Obey_Take`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Take`. If no, it simply goes on with the next line. |
| 268      | `cmp eax, 'b'`                                            | It compares the number in `eax` (4 bytes) with the letter b (code 98). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 269      | `je .Obey_Bag`                                            | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Bag`. If no, it simply goes on with the next line. |
| 270      | `mov edi, 0`                                              | It puts the number 0 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 271      | `cmp eax, 'n'`                                            | It compares the number in `eax` (4 bytes) with the letter n (code 110). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 272      | `je .Obey_Walk`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 273      | `mov edi, 1`                                              | It puts the number 1 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 274      | `cmp eax, 's'`                                            | It compares the number in `eax` (4 bytes) with the letter s (code 115). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 275      | `je .Obey_Walk`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 276      | `mov edi, 2`                                              | It puts the number 2 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 277      | `cmp eax, 'w'`                                            | It compares the number in `eax` (4 bytes) with the letter w (code 119). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 278      | `je .Obey_Walk`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 279      | `mov edi, 3`                                              | It puts the number 3 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 280      | `cmp eax, 'e'`                                            | It compares the number in `eax` (4 bytes) with the letter e (code 101). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 281      | `je .Obey_Walk`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.Obey_Walk`. If no, it simply goes on with the next line. |
| 282      | `jmp .Obey_Pop_Registers`                                 | It jumps to `.Obey_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 283      | `.Obey_Take:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Take`. |
| 284      | `call Take_Things`                                        | It calls the function `Take_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Take_Things`. When `Take_Things` is done, its `ret` comes back to the next line. What `Take_Things` does: Puts everything in this room into the bag. |
| 285      | `jmp .Obey_Pop_Registers`                                 | It jumps to `.Obey_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 286      | `.Obey_Bag:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Bag`. |
| 287      | `mov edi, BAG`                                            | It puts the number `BAG` (that is -2) into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 288      | `lea rsi, [Form_Have]`                                    | It works out the address of `Form_Have` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 289      | `call Show_Things`                                        | It calls the function `Show_Things`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Things`. When `Show_Things` is done, its `ret` comes back to the next line. What `Show_Things` does: Shows all things that are at one place. |
| 290      | `jmp .Obey_Pop_Registers`                                 | It jumps to `.Obey_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 291      | `.Obey_Walk:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Walk`. |
| 292      | `call Walk`                                               | It calls the function `Walk`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Walk`. When `Walk` is done, its `ret` comes back to the next line. What `Walk` does: Goes through one of the four ways, if it can. |
| 293      | `.Obey_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Obey_Pop_Registers`. |
| 294      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 295      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 305      | `main:`                                                   | The function `main` begins here. What it does: Plays until the player is in the last room or quits. |
| 306      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 307      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 308      | `lea rdi, [Say_Help]`                                     | It works out the address of `Say_Help` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 309      | `call puts wrt ..plt`                                     | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. The words `wrt ..plt` let the linker find it in a library. |
| 310      | `call Show_Room`                                          | It calls the function `Show_Room`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Room`. When `Show_Room` is done, its `ret` comes back to the next line. What `Show_Room` does: Shows where the player is and what lies there. |
| 311      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 312      | `call getchar wrt ..plt`                                  | It calls the function `getchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `getchar`. When `getchar` is done, its `ret` comes back to the next line. What `getchar` does: reads one letter. The words `wrt ..plt` let the linker find it in a library. |
| 313      | `cmp eax, 'q'`                                            | It compares the number in `eax` (4 bytes) with the letter q (code 113). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 314      | `je .main_Pop_Registers`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 315      | `cmp eax, -1`                                             | It compares the number in `eax` (4 bytes) with the number -1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 316      | `je .main_Pop_Registers`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 317      | `mov edi, eax`                                            | It copies the number in `eax` into `edi`. `eax` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 318      | `call Obey`                                               | It calls the function `Obey`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Obey`. When `Obey` is done, its `ret` comes back to the next line. What `Obey` does: Does what one letter says. |
| 319      | `cmp dword [Place], GOAL`                                 | It compares the number in memory at the place that is called `Place` (4 bytes) with the number `GOAL` (that is 4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 320      | `jne .main_Next`                                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 321      | `.main_Won:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Won`. |
| 322      | `lea rdi, [Say_Won]`                                      | It works out the address of `Say_Won` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 323      | `call puts wrt ..plt`                                     | It calls the function `puts`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `puts`. When `puts` is done, its `ret` comes back to the next line. What `puts` does: writes one line of text. The words `wrt ..plt` let the linker find it in a library. |
| 324      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 325      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 326      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 327      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 333      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `adventure` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK045
$ nasm -f elf64 adventure.asm
$ gcc adventure.o -o adventure
$ gdb -q ./adventure
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run < adventure.in
Breakpoint 1, 0x00005555555552df in main ()
(gdb) x/i $rip
=> 0x5555555552df <main>:    sub    rsp,0x8
```

This program waits for the keyboard. For the book we typed this, one after the other: `n`, `n`, `w`, `t`, `b`, `e`, `n`, `q`. It stands in the file `adventure.in` next to the program. The sign `<` gives this file to the program instead of the keyboard, so that you see the same steps as in the book. `gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 45 adventure
```

#### Step 1 of 752, line 307: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555552df <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeab8     140737488349880        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x7fffffffeaa8     140737488349864        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552e3     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** `rsp` held `0x7fffffffe978`. The processor calculates 0x7fffffffe978 − 8 = 0x7fffffffe970 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe978` and is now `0x7fffffffe970`. `rip` was `0x5555555552df` and is now `0x5555555552e3`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 752, line 308: `lea rdi, [Say_Help]`

*load address of the help*

```text
(gdb) x/i $rip
=> 0x5555555552e3 <main+4>:    lea    rdi,[rip+0x2f26]        # 0x555555558210
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeab8     140737488349880        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x7fffffffeaa8     140737488349864        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558210     93824992248336         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552ea     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558210` goes into `rdi`. This is the address of `Say_Help`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558210`. `rip` was `0x5555555552e3` and is now `0x5555555552ea`. The instruction is 7 bytes long (`48 8d 3d 26 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 752, line 309: `call puts wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555552ea <main+11>:    call   0x555555555030 <puts@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3e               62                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240      * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552ef     <main+16>           gs_base 0x0                0
* r8  0x3d               61                   * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `puts wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 62 (in hex `0x3e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x3e`. `rcx` was `0x555555557db0` and is now `0x7ffff7e14750`. `rdx` was `0x7fffffffeab8` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffeaa8` and is now `0x555555558210`. `rdi` was `0x555555558210` and is now `0x7ffff7e13580`. `r8` was `0x7ffff7e12680` and is now `0x3d`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555552ea` and is now `0x5555555552ef`. The instruction is 5 bytes long (`e8 41 fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 752, line 310: `call Show_Room`

*show the first room*

```text
(gdb) x/i $rip
=> 0x5555555552ef <main+16>:    call   0x5555555551b6 <Show_Room.Show_Room_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x5555555551b6     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
0x7fffffffe998:    0x00005555555552df    0x00007fffffffe9e0
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555552f4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe970` and is now `0x7fffffffe968`. `rip` was `0x5555555552ef` and is now `0x5555555551b6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe968`, holds `f4 52 55 55 55 55 00 00`. As a number that is `0x5555555552f4`.

#### Step 5 of 752, line 172: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <Show_Room.Show_Room_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551ba     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `rsp` held `0x7fffffffe968`. The processor calculates 0x7fffffffe968 − 8 = 0x7fffffffe960 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe960`. `rip` was `0x5555555551b6` and is now `0x5555555551ba`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 6 of 752, line 173: `mov edi, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x5555555551ba <Show_Room.Show_Room_Push_Registers+4>:    mov    edi,DWORD PTR [rip+0x3014]        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551c0     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `edi`. The number is `0`. Before, `edi` held `0xf7e13580`. That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7ffff7e13580` and is now `0x0`. `rip` was `0x5555555551ba` and is now `0x5555555551c0`. The instruction is 6 bytes long (`8b 3d 14 30 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d4` (`Place`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 7 of 752, line 174: `call Find_Room`

*get its address*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <Show_Room.Show_Room_Push_Registers+10>:    call   0x555555555160 <Find_Room.Find_Room_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x3e               62                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555160     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551c5    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c5`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Find_Room`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe958`. `rip` was `0x5555555551c0` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe958`, holds `c5 51 55 55 55 55 00 00`. As a number that is `0x5555555551c5`.

#### Step 8 of 752, line 117: `mov eax, edi`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <Find_Room.Find_Room_Calculate>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555162     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551c5    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is `0`. Before, `eax` held 62 (in hex `0x3e`). That old number is gone now. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x3e` and is now `0x0`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 752, line 118: `imul eax, ROOM_SIZE`

*how far behind the first one?*

```text
(gdb) x/i $rip
=> 0x555555555162 <Find_Room.Find_Room_Calculate+2>:    imul   eax,eax,0x20
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555165     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551c5    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It multiplies with a sign: 0 × 32 = 0. The result goes into `eax`.
- **Registers:**  `rip` was `0x555555555162` and is now `0x555555555165`. The instruction is 3 bytes long (`6b c0 20`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 752, line 119: `lea rcx, [Rooms]`

*load address of the first one*

```text
(gdb) x/i $rip
=> 0x555555555165 <Find_Room.Find_Room_Calculate+5>:    lea    rcx,[rip+0x2fa8]        # 0x555555558114
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x55555555516c     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551c5    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558114` goes into `rcx`. This is the address of `Rooms`.
- **Registers:**  `rcx` was `0x7ffff7e14750` and is now `0x555555558114`. `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`48 8d 0d a8 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 752, line 120: `add rax, rcx`

*add the distance*

```text
(gdb) x/i $rip
=> 0x55555555516c <Find_Room.Find_Room_Calculate+12>:    add    rax,rcx
(gdb) stepi
(gdb) info registers
* rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x55555555516f     <Find_Room.Find_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551c5    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** `rax` held `0`. `rcx` holds `0x555555558114`. The processor calculates 0 + 0x555555558114 = 0x555555558114 and puts the result into `rax`.
- **Registers:**  `rax` was `0x0` and is now `0x555555558114`. `rip` was `0x55555555516c` and is now `0x55555555516f`. The instruction is 3 bytes long (`48 01 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 752, line 121: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516f <Find_Room.Find_Room_Calculate+15>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551c5     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c5`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe960`. `rip` was `0x55555555516f` and is now `0x5555555551c5`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe958`. There stood `c5 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 13 of 752, line 175: `lea rdi, [Form_Room]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <Show_Room.Show_Room_Push_Registers+15>:    lea    rdi,[rip+0x300c]        # 0x5555555581d8
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558210     93824992248336         r13 0x1                1                      fs     0x0                0
* rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551cc     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555555581d8` goes into `rdi`. This is the address of `Form_Room`.
- **Registers:**  `rdi` was `0x0` and is now `0x5555555581d8`. `rip` was `0x5555555551c5` and is now `0x5555555551cc`. The instruction is 7 bytes long (`48 8d 3d 0c 30 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 752, line 176: `mov rsi, [rax+NAME]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x5555555551cc <Show_Room.Show_Room_Push_Registers+22>:    mov    rsi,QWORD PTR [rax]
(gdb) x/8xb 0x555555558114
0x555555558114:    0x10    0x80    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551cf     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
(gdb) x/8xb 0x555555558114
0x555555558114:    0x10    0x80    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558114`. That is the address: `0x555555558114`. That is the place that we call `Rooms`. It copies 8 bytes from the memory at `[rax+NAME]` into `rsi`. The number is `0x555555558010`. Before, `rsi` held `0x555555558210`. That old number is gone now. The memory at `[rax+NAME]` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x555555558210` and is now `0x555555558010`. `rip` was `0x5555555551cc` and is now `0x5555555551cf`. The instruction is 3 bytes long (`48 8b 30`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558114` (`Rooms`): `10 80 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555558010`.

#### Step 15 of 752, line 177: `mov rdx, [rax+TEXT]`

*load address of the text*

```text
(gdb) x/i $rip
=> 0x5555555551cf <Show_Room.Show_Room_Push_Registers+25>:    mov    rdx,QWORD PTR [rax+0x8]
(gdb) x/8xb 0x55555555811c
0x55555555811c:    0x16    0x80    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558114     93824992248084         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x555555558016     93824992247830         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551d3     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
(gdb) x/8xb 0x55555555811c
0x55555555811c:    0x16    0x80    0x55    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558114`. It calculates `rax+0x8` and gets `0x55555555811c`. That is the place that we call `Rooms+8`. It copies 8 bytes from the memory at `[rax+TEXT]` into `rdx`. The number is `0x555555558016`. Before, `rdx` held `0x7ffff7e14750`. That old number is gone now. The memory at `[rax+TEXT]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x7ffff7e14750` and is now `0x555555558016`. `rip` was `0x5555555551cf` and is now `0x5555555551d3`. The instruction is 4 bytes long (`48 8b 50 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555811c` (`Rooms+8`): `16 80 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555558016`.

#### Step 16 of 752, line 178: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551d3 <Show_Room.Show_Room_Push_Registers+29>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x555555558114     93824992248084         r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555558016     93824992247830         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x555555558010     93824992247824         r13 0x1                1                      fs     0x0                0
  rdi 0x5555555581d8     93824992248280         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551d5     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558114`.
- **Registers:**  `rax` was `0x555555558114` and is now `0x0`. `rip` was `0x5555555551d3` and is now `0x5555555551d5`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 752, line 179: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x5555555551d5 <Show_Room.Show_Room_Push_Registers+31>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0xffffffff         4294967295             ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x7fffffffe7b1     140737488349105        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe780     140737488349056        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551da     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 48 (in hex `0x30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x30`. `rcx` was `0x555555558114` and is now `0x0`. `rdx` was `0x555555558016` and is now `0x0`. `rsi` was `0x555555558010` and is now `0x7fffffffe7b1`. `rdi` was `0x5555555581d8` and is now `0x7fffffffe780`. `r10` was `0x1010` and is now `0xffffffff`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551d5` and is now `0x5555555551da`. The instruction is 5 bytes long (`e8 66 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 752, line 180: `mov edi, [Place]`

*load the room of the player*

```text
(gdb) x/i $rip
=> 0x5555555551da <Show_Room.Show_Room_Push_Registers+36>:    mov    edi,DWORD PTR [rip+0x2ff4]        # 0x5555555581d4
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x7fffffffe7b1     140737488349105        r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551e0     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
(gdb) x/4xb 0x5555555581d4
0x5555555581d4:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555555581d4`. That is the place that we call `Place`. It copies 4 bytes from the memory at `[Place]` into `edi`. The number is `0`. Before, `edi` held `0xffffe780` (with a sign that is -6272). That old number is gone now. The memory at `[Place]` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe780` and is now `0x0`. `rip` was `0x5555555551da` and is now `0x5555555551e0`. The instruction is 6 bytes long (`8b 3d f4 2f 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581d4` (`Place`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 19 of 752, line 181: `lea rsi, [Form_See]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <Show_Room.Show_Room_Push_Registers+42>:    lea    rsi,[rip+0x2fff]        # 0x5555555581e6
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551e7     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555555581e6` goes into `rsi`. This is the address of `Form_See`.
- **Registers:**  `rsi` was `0x7fffffffe7b1` and is now `0x5555555581e6`. `rip` was `0x5555555551e0` and is now `0x5555555551e7`. The instruction is 7 bytes long (`48 8d 35 ff 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 752, line 182: `call Show_Things`

*show what lies here*

```text
(gdb) x/i $rip
=> 0x5555555551e7 <Show_Room.Show_Room_Push_Registers+49>:    call   0x555555555170 <Show_Things.Show_Things_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555170     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551ec    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ec`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Things`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe958`. `rip` was `0x5555555551e7` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe958`, holds `ec 51 55 55 55 55 00 00`. As a number that is `0x5555555551ec`.

#### Step 21 of 752, line 134: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Show_Things.Show_Things_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555171     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe958` becomes `0x7fffffffe950`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe950`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe950`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 22 of 752, line 135: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <Show_Things.Show_Things_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x555555555173     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x00007fffffffeaa8    0x0000000000000000
0x7fffffffe958:    0x00005555555551ec    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe950` becomes `0x7fffffffe948`. Then the number `0x7fffffffeaa8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe950` and is now `0x7fffffffe948`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe948`, holds `a8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaa8`.

#### Step 23 of 752, line 136: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_Things.Show_Things_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x555555555175     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe948` becomes `0x7fffffffe940`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe948` and is now `0x7fffffffe940`. `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe940`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 24 of 752, line 137: `push r14`

*push r14 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555175 <Show_Things.Show_Things_Push_Registers+5>:    push   r14
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x555555555177     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe948:    0x00007fffffffeaa8    0x0000000000000000
0x7fffffffe958:    0x00005555555551ec    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe940` becomes `0x7fffffffe938`. Then the number `0x7ffff7ffd000` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe940` and is now `0x7fffffffe938`. `rip` was `0x555555555175` and is now `0x555555555177`. The instruction is 2 bytes long (`41 56`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe938`, holds `00 d0 ff f7 ff 7f 00 00`. As a number that is `0x7ffff7ffd000`.

#### Step 25 of 752, line 138: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555177 <Show_Things.Show_Things_Push_Registers+7>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555517b     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** `rsp` held `0x7fffffffe938`. The processor calculates 0x7fffffffe938 − 8 = 0x7fffffffe930 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe938` and is now `0x7fffffffe930`. `rip` was `0x555555555177` and is now `0x55555555517b`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 26 of 752, line 139: `mov r12d, edi`

*keep the place*

```text
(gdb) x/i $rip
=> 0x55555555517b <Show_Things.Show_Things_Push_Registers+11>:    mov    r12d,edi
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555517e     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It copies 4 bytes from `edi` into `r12d`. The number is `0`. Before, `r12d` held `0xffffeaa8` (with a sign that is -5464). That old number is gone now. `edi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaa8` and is now `0x0`. `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`41 89 fc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 752, line 140: `mov r13, rsi`

*keep the line*

```text
(gdb) x/i $rip
=> 0x55555555517e <Show_Things.Show_Things_Push_Registers+14>:    mov    r13,rsi
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294       * r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555181     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It copies 8 bytes from `rsi` into `r13`. The number is `0x5555555581e6`. Before, `r13` held `1`. That old number is gone now. `rsi` still holds its number, because `mov` only copies.
- **Registers:**  `r13` was `0x1` and is now `0x5555555581e6`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`49 89 f5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 752, line 141: `lea rbx, [Items]`

*load address of the first thing*

```text
(gdb) x/i $rip
=> 0x555555555181 <Show_Things.Show_Things_Push_Registers+17>:    lea    rbx,[rip+0x302c]        # 0x5555555581b4
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555188     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555555581b4` goes into `rbx`. This is the address of `Items`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555555581b4`. `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`48 8d 1d 2c 30 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 752, line 142: `mov r14d, ITEMS`

*load the number of things*

```text
(gdb) x/i $rip
=> 0x555555555188 <Show_Things.Show_Things_Push_Registers+24>:    mov    r14d,0x2
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                    * r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555518e     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It puts the number `2` into `r14d`. That fills 4 bytes. Before, `r14d` held `0xf7ffd000`. That old number is gone now. `r14d` is the lower half of `r14`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r14` was `0x7ffff7ffd000` and is now `0x2`. `rip` was `0x555555555188` and is now `0x55555555518e`. The instruction is 6 bytes long (`41 be 02 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 752, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x5555555581bc
0x5555555581bc:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555192     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
(gdb) x/4xb 0x5555555581bc
0x5555555581bc:    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581b4`. It calculates `rbx+0x8` and gets `0x5555555581bc`. That is the place that we call `Items+8`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `2`, with `r12d`, which holds `0`. Secretly it subtracts: 2 − 0 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581bc` (`Items+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 31 of 752, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x555555555192 <Show_Things.Show_Things_Next+4>:    jne    0x5555555551a1 <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581b4     93824992248244         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551a1     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555192` and is now `0x5555555551a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 752, line 151: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x2                2                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551a5     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** `rbx` held `0x5555555581b4`. The processor calculates 0x5555555581b4 + 16 = 0x5555555581c4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555581b4` and is now `0x5555555581c4`. `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 752, line 152: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                    * r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551a8     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** `r14d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r14` was `0x2` and is now `0x1`. `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 752, line 153: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Things.Show_Things_Skip+7>:    jne    0x55555555518e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x55555555518e     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551a8` and is now `0x55555555518e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 752, line 144: `cmp [rbx+WHERE], r12d`

*is the thing here?*

```text
(gdb) x/i $rip
=> 0x55555555518e <Show_Things.Show_Things_Next>:    cmp    DWORD PTR [rbx+0x8],r12d
(gdb) x/4xb 0x5555555581cc
0x5555555581cc:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x555555555192     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
(gdb) x/4xb 0x5555555581cc
0x5555555581cc:    0x03    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555555581c4`. It calculates `rbx+0x8` and gets `0x5555555581cc`. That is the place that we call `Items+24`. `cmp` compares the memory at `[rbx+WHERE]`, which holds `3`, with `r12d`, which holds `0`. Secretly it subtracts: 3 − 0 = 3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`44 39 63 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555555581cc` (`Items+24`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 36 of 752, line 145: `jne .Show_Things_Skip`

*no, go on*

```text
(gdb) x/i $rip
=> 0x555555555192 <Show_Things.Show_Things_Next+4>:    jne    0x5555555551a1 <Show_Things.Show_Things_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581c4     93824992248260         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551a1     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Things_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555192` and is now `0x5555555551a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 752, line 151: `add rbx, ITEM_SIZE`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Show_Things.Show_Things_Skip>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x1                1                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551a5     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** `rbx` held `0x5555555581c4`. The processor calculates 0x5555555581c4 + 16 = 0x5555555581d4 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555555581c4` and is now `0x5555555581d4`. `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 752, line 152: `dec r14d`

*one thing less*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Show_Things.Show_Things_Skip+4>:    dec    r14d
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                    * r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551a8     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** `r14d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r14` was `0x1` and is now `0x0`. `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`41 ff ce`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 752, line 153: `jnz .Show_Things_Next`

*repeat for all things*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Show_Things.Show_Things_Skip+7>:    jne    0x55555555518e <Show_Things.Show_Things_Next>
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe930     0x7fffffffe930       * rip    0x5555555551aa     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe930:    0x000000ba00000006    0x00007ffff7ffd000
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555551a8` and is now `0x5555555551aa`. The instruction is 2 bytes long (`75 e4`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 752, line 155: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551aa <Show_Things.Show_Things_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                      r14 0x0                0                      gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe938     0x7fffffffe938       * rip    0x5555555551ae     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe938:    0x00007ffff7ffd000    0x0000000000000001
0x7fffffffe948:    0x00007fffffffeaa8    0x0000000000000000
0x7fffffffe958:    0x00005555555551ec    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe930`. The processor calculates 0x7fffffffe930 + 8 = 0x7fffffffe938 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe930` and is now `0x7fffffffe938`. `rip` was `0x5555555551aa` and is now `0x5555555551ae`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 41 of 752, line 156: `pop r14`

*pop r14 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Show_Things.Show_Things_Pop_Registers+4>:    pop    r14
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x5555555581e6     93824992248294         fs     0x0                0
  rdi 0x0                0                    * r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe940     0x7fffffffe940       * rip    0x5555555551b0     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe940:    0x0000000000000001    0x00007fffffffeaa8
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r14`: `0x7ffff7ffd000`. Then `rsp` becomes 8 larger: `0x7fffffffe938` becomes `0x7fffffffe940`.
- **Registers:**  `rsp` was `0x7fffffffe938` and is now `0x7fffffffe940`. `r14` was `0x0` and is now `0x7ffff7ffd000`. `rip` was `0x5555555551ae` and is now `0x5555555551b0`. The instruction is 2 bytes long (`41 5e`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe938`. There stood `00 d0 ff f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 752, line 157: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <Show_Things.Show_Things_Pop_Registers+6>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x5555555581e6     93824992248294       * r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe948     0x7fffffffe948       * rip    0x5555555551b2     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe948:    0x00007fffffffeaa8    0x0000000000000000
0x7fffffffe958:    0x00005555555551ec    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe940` becomes `0x7fffffffe948`.
- **Registers:**  `rsp` was `0x7fffffffe940` and is now `0x7fffffffe948`. `r13` was `0x5555555581e6` and is now `0x1`. `rip` was `0x5555555551b0` and is now `0x5555555551b2`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe940`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 43 of 752, line 158: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <Show_Things.Show_Things_Pop_Registers+8>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555555581d4     93824992248276         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x5555555551b4     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000000000000    0x00005555555551ec
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaa8`. Then `rsp` becomes 8 larger: `0x7fffffffe948` becomes `0x7fffffffe950`.
- **Registers:**  `rsp` was `0x7fffffffe948` and is now `0x7fffffffe950`. `r12` was `0x0` and is now `0x7fffffffeaa8`. `rip` was `0x5555555551b2` and is now `0x5555555551b4`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe948`. There stood `a8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 44 of 752, line 159: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <Show_Things.Show_Things_Pop_Registers+10>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x5555555551b5     <Show_Things.Show_T…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x00005555555551ec    0x00007fffffffea20
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe950` becomes `0x7fffffffe958`.
- **Registers:**  `rbx` was `0x5555555581d4` and is now `0x0`. `rsp` was `0x7fffffffe950` and is now `0x7fffffffe958`. `rip` was `0x5555555551b4` and is now `0x5555555551b5`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe950`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 752, line 160: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551b5 <Show_Things.Show_Things_Pop_Registers+11>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x5555555551ec     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x00005555555552f4
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ec`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe960`. `rip` was `0x5555555551b5` and is now `0x5555555551ec`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe958`. There stood `ec 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 752, line 184: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ec <Show_Room.Show_Room_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x5555555551f0     <Show_Room.Show_Roo…   gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x00005555555552f4    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
0x7fffffffe998:    0x00005555555552df    0x00007fffffffe9e0
```

- **What:** `rsp` held `0x7fffffffe960`. The processor calculates 0x7fffffffe960 + 8 = 0x7fffffffe968 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe968`. `rip` was `0x5555555551ec` and is now `0x5555555551f0`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 47 of 752, line 185: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <Show_Room.Show_Room_Pop_Registers+4>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x5555555581e6     93824992248294         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552f4     <main.main_Next>    gs_base 0x0                0
  r8  0x3d               61                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555552f4`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe970`. `rip` was `0x5555555551f0` and is now `0x5555555552f4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe968`. There stood `f4 52 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 48 of 752, line 312: `call getchar wrt ..plt`

*read one letter*

```text
(gdb) x/i $rip
=> 0x5555555552f4 <main.main_Next>:    call   0x555555555050 <getchar@plt>
(gdb) nexti
(gdb) info registers
* rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x7ffff7ca0506     140737350599942      * r11 0x202              514                    ds     0x0                0
* rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
* rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552f9     <main.main_Next+5>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x217              [ CF PF AF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It calls a function that we did not write: `getchar wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 110 (in hex `0x6e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x30` and is now `0x6e`. `rcx` was `0x0` and is now `0x7ffff7ca0506`. `rdx` was `0x0` and is now `0x55555555a021`. `rsi` was `0x5555555581e6` and is now `0x55555555a020`. `r8` was `0x3d` and is now `0x0`. `r10` was `0xffffffff` and is now `0x0`. `r11` was `0x0` and is now `0x202`. `rip` was `0x5555555552f4` and is now `0x5555555552f9`. The instruction is 5 bytes long (`e8 57 fd ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 752, line 313: `cmp eax, 'q'`

*quit?*

```text
(gdb) x/i $rip
=> 0x5555555552f9 <main.main_Next+5>:    cmp    eax,0x71
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552fc     <main.main_Next+8>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 113 (in hex `0x71`). Secretly it subtracts: 110 − 113 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555552f9` and is now `0x5555555552fc`. The instruction is 3 bytes long (`83 f8 71`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 752, line 314: `je .main_Pop_Registers`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x5555555552fc <main.main_Next+8>:    je     0x55555555531f <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x5555555552fe     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x5555555552fc` and is now `0x5555555552fe`. The instruction is 2 bytes long (`74 21`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 752, line 315: `cmp eax, -1`

*is there no more input?*

```text
(gdb) x/i $rip
=> 0x5555555552fe <main.main_Next+10>:    cmp    eax,0xffffffff
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555301     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number `0xffffffff`. Secretly it subtracts: 110 − -1 = 111. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555552fe` and is now `0x555555555301`. The instruction is 3 bytes long (`83 f8 ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 752, line 316: `je .main_Pop_Registers`

*branch if there is none*

```text
(gdb) x/i $rip
=> 0x555555555301 <main.main_Next+13>:    je     0x55555555531f <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555303     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555301` and is now `0x555555555303`. The instruction is 2 bytes long (`74 1c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 752, line 317: `mov edi, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555303 <main.main_Next+15>:    mov    edi,eax
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
* rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555305     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
0x7fffffffe9a0:    0x00007fffffffe9e0    0x00007ffff7fe2d46
```

- **What:** It copies 4 bytes from `eax` into `edi`. The number is 110 (in hex `0x6e`). Before, `edi` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x0` and is now `0x6e`. `rip` was `0x555555555303` and is now `0x555555555305`. The instruction is 2 bytes long (`89 c7`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 752, line 318: `call Obey`

*do it*

```text
(gdb) x/i $rip
=> 0x555555555305 <main.main_Next+17>:    call   0x555555555281 <Obey.Obey_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x555555555281     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10217            [ CF PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x000055555555530a    0x0000000000000000
0x7fffffffe978:    0x00007ffff7c2a601    0x00007fffffffea60
0x7fffffffe988:    0x00007fffffffeaa8    0x00000001f7fc0000
0x7fffffffe998:    0x00005555555552df    0x00007fffffffe9e0
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555530a`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Obey`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe970` and is now `0x7fffffffe968`. `rip` was `0x555555555305` and is now `0x555555555281`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe968`, holds `0a 53 55 55 55 55 00 00`. As a number that is `0x55555555530a`.

#### Step 55 of 752, line 264: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555281 <Obey.Obey_Push_Registers>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555285     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `rsp` held `0x7fffffffe968`. The processor calculates 0x7fffffffe968 − 8 = 0x7fffffffe960 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe960`. `rip` was `0x555555555281` and is now `0x555555555285`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 56 of 752, line 265: `mov eax, edi`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555285 <Obey.Obey_Push_Registers+4>:    mov    eax,edi
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555287     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It copies 4 bytes from `edi` into `eax`. The number is 110 (in hex `0x6e`). The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555285` and is now `0x555555555287`. The instruction is 2 bytes long (`89 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 752, line 266: `cmp eax, 't'`

*take?*

```text
(gdb) x/i $rip
=> 0x555555555287 <Obey.Obey_Push_Registers+6>:    cmp    eax,0x74
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555528a     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 116 (in hex `0x74`). Secretly it subtracts: 110 − 116 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555287` and is now `0x55555555528a`. The instruction is 3 bytes long (`83 f8 74`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 752, line 267: `je .Obey_Take`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555528a <Obey.Obey_Push_Registers+9>:    je     0x5555555552bb <Obey.Obey_Take>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555528c     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555528a` and is now `0x55555555528c`. The instruction is 2 bytes long (`74 2f`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 752, line 268: `cmp eax, 'b'`

*bag?*

```text
(gdb) x/i $rip
=> 0x55555555528c <Obey.Obey_Push_Registers+11>:    cmp    eax,0x62
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x55555555528f     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** `cmp` compares `eax`, which holds 110 (in hex `0x6e`), with the number 98 (in hex `0x62`). Secretly it subtracts: 110 − 98 = 12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555528c` and is now `0x55555555528f`. The instruction is 3 bytes long (`83 f8 62`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 752, line 269: `je .Obey_Bag`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x55555555528f <Obey.Obey_Push_Registers+14>:    je     0x5555555552c2 <Obey.Obey_Bag>
(gdb) stepi
(gdb) info registers
  rax 0x6e               110                    r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7ca0506     140737350599942        r11 0x202              514                    ds     0x0                0
  rdx 0x55555555a021     93824992256033         r12 0x7fffffffeaa8     140737488349864        es     0x0                0
  rsi 0x55555555a020     93824992256032         r13 0x1                1                      fs     0x0                0
  rdi 0x6e               110                    r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea20     0x7fffffffea20         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555291     <Obey.Obey_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x00007fffffffea20    0x000055555555530a
0x7fffffffe970:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe980:    0x00007fffffffea60    0x00007fffffffeaa8
0x7fffffffe990:    0x00000001f7fc0000    0x00005555555552df
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555528f` and is now `0x555555555291`. The instruction is 2 bytes long (`74 31`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 60 of the 752 steps of `adventure`.** You find all of them in the extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf).

The other steps follow in [Week 46a](../WEEK046/WEEK046a.md).

---

## More Programs

The extra book [33-adventure.pdf](../textbook/steps/33-adventure.pdf) shows the steps of the other programs of this chapter, too: `drop` (1001), `larger` (645), `locks` (995).

[Back to Week 45](WEEK045.md)
