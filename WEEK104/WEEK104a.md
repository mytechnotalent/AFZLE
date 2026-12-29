# Week 104a: Every Line and Every Step in GDB

This is the second notebook of [Week 104](WEEK104.md), *Testing the Map in Your Own Engine: The Last Step, and the First*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `check.asm`: the source code

```nasm
;
; FILE: check.asm
;
; DESCRIPTION:
; Looks for three mistakes on a map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
extern Place_List                                               ; all things that the map asks for
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../72-items/my_map.wad", 0                         ; our map, if no other one is named
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Known:
  dd        0, 1, 31, 62, 11                                    ; actions of our engine
Known_End:
Form_Start:
  db        "starts of the player  %d", 10, 0                   ; it should be 1
Form_Exit:
  db        "exits                 %d", 10, 0                   ; at least 1
Form_Strange:
  db        "unknown actions       %d", 10, 0                   ; it should be 0
Form_Fault:
  db        "This file has no MAP01.", 10, 0                    ; what is wrong

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Counts starts, exits and unknown actions.
;
; @details The name of a WAD may follow the name of the program.
;
; @param   None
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
  mov       rdi, r12                                            ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
  test      eax, eax                                            ; did it work?
  jz        .main_Fault                                         ; branch if not
  xor       ebx, ebx                                            ; no start so far
  mov       r10, [Place_List+List.items]                        ; begin with the first thing
  mov       r11d, [Place_List+List.count]                       ; load the number of things
.main_Thing:
  cmp       dword [r10+Place.type], 1                           ; is it the start of the player?
  sete      al                                                  ; 1 if it is
  movzx     eax, al                                             ; make it 32 bits wide
  add       ebx, eax                                            ; count it
  add       r10, Place_size                                     ; go to the next thing
  dec       r11d                                                ; one less to do
  jnz       .main_Thing                                         ; repeat for all
  lea       rdi, [Form_Start]                                   ; load address of the line
  mov       esi, ebx                                            ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the line
  xor       ebx, ebx                                            ; no exit so far
  xor       r12d, r12d                                          ; nothing strange so far
  mov       r10, [Line_List+List.items]                         ; begin with the first line
  mov       r11d, [Line_List+List.count]                        ; load the number of lines
.main_Line:
  mov       eax, [r10+Line.action]                              ; load its action
  cmp       eax, 11                                             ; is it the exit?
  jne       .main_Look                                          ; branch if not
  inc       ebx                                                 ; count it
.main_Look:
  lea       r8, [Known]                                         ; begin with the first action
  lea       r9, [Known_End]                                     ; load address behind the last one
.main_Compare:
  cmp       [r8], eax                                           ; is it this one?
  je        .main_Next                                          ; branch if it is
  add       r8, 4                                               ; go to the next action
  cmp       r8, r9                                              ; compare with the end
  jb        .main_Compare                                       ; repeat for all
  inc       r12d                                                ; nobody knows it
.main_Next:
  add       r10, Line_size                                      ; go to the next line
  dec       r11d                                                ; one less to do
  jnz       .main_Line                                          ; repeat for all
  lea       rdi, [Form_Exit]                                    ; load address of the line
  mov       esi, ebx                                            ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the line
  lea       rdi, [Form_Strange]                                 ; load address of the line
  mov       esi, r12d                                           ; load the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the line
  jmp       .main_Pop_Registers                                 ; done
.main_Fault:
  lea       rdi, [Form_Fault]                                   ; load address of the text
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; say what is wrong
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
| 17       | `extern Line_List`                                        | `Line_List` is not in this file. The linker finds it in a library. |
| 18       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 19       | `extern Place_List`                                       | `Place_List` is not in this file. The linker finds it in a library. |
| 20       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 22       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 30       | `db "../72-items/my_map.wad", 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 32       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Known:`                                                  | A name for the memory that follows. In the code, `Known` is the address of its first byte, and `[Known]` is what lies there. |
| 34       | `dd 0, 1, 31, 62, 11`                                     | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 35       | `Known_End:`                                              | A name for the memory that follows. In the code, `Known_End` is the address of its first byte, and `[Known_End]` is what lies there. |
| 36       | `Form_Start:`                                             | A name for the memory that follows. In the code, `Form_Start` is the address of its first byte, and `[Form_Start]` is what lies there. |
| 37       | `db "starts of the player %d", 10, 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `Form_Exit:`                                              | A name for the memory that follows. In the code, `Form_Exit` is the address of its first byte, and `[Form_Exit]` is what lies there. |
| 39       | `db "exits %d", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 40       | `Form_Strange:`                                           | A name for the memory that follows. In the code, `Form_Strange` is the address of its first byte, and `[Form_Strange]` is what lies there. |
| 41       | `db "unknown actions %d", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `Form_Fault:`                                             | A name for the memory that follows. In the code, `Form_Fault` is the address of its first byte, and `[Form_Fault]` is what lies there. |
| 43       | `db "This file has no MAP01.", 10, 0`                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `main:`                                                   | The function `main` begins here. What it does: Counts starts, exits and unknown actions. |
| 60       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 61       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `lea r12, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `cmp edi, 2`                                              | It compares the number in `edi` (4 bytes) with the number 2. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 66       | `jb .main_Open`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Open`. If no, it simply goes on with the next line. |
| 67       | `mov r12, [rsi+8]`                                        | It goes to the memory at the address in `rsi` plus 8, reads 8 bytes and copies them into `r12`. The memory keeps its number. The old number in `r12` is gone. No flag changes. |
| 68       | `.main_Open:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Open`. |
| 69       | `mov rdi, r12`                                            | It copies the number in `r12` into `rdi`. `r12` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 70       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 71       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 72       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 73       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 74       | `jz .main_Fault`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Fault`. If no, it simply goes on with the next line. |
| 75       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 76       | `mov r10, [Place_List+List.items]`                        | It goes to the memory at the address of `Place_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 77       | `mov r11d, [Place_List+List.count]`                       | It goes to the memory at the address of `Place_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r11d`. The memory keeps its number. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 78       | `.main_Thing:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Thing`. |
| 79       | `cmp dword [r10+Place.type], 1`                           | It compares the number in memory at the address in `r10` plus the distance of the field `Place.type` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 80       | `sete al`                                                 | It writes 1 into `al` if both numbers were equal (ZF is 1), and 0 if not. No flag changes. |
| 81       | `movzx eax, al`                                           | It copies the number in `al` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 82       | `add ebx, eax`                                            | It adds the number in `eax` to `ebx` (4 bytes). The sum stays in `ebx`. Writing to `ebx` sets the upper half of `rbx` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 83       | `add r10, Place_size`                                     | It adds the number `Place_size` (the bytes of one whole `Place`) to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 84       | `dec r11d`                                                | It subtracts 1 from `r11d` (4 bytes). Writing to `r11d` sets the upper half of `r11` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 85       | `jnz .main_Thing`                                         | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Thing`. If no, it simply goes on with the next line. |
| 86       | `lea rdi, [Form_Start]`                                   | It works out the address of `Form_Start` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 88       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 89       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 90       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 91       | `xor r12d, r12d`                                          | It compares `r12d` with itself, bit by bit. Equal bits give 0, so `r12d` becomes 0. This is the short way to write 0 into a register. Writing to `r12d` sets the upper half of `r12` to 0. ZF becomes 1. |
| 92       | `mov r10, [Line_List+List.items]`                         | It goes to the memory at the address of `Line_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `r10`. The memory keeps its number. The old number in `r10` is gone. No flag changes. |
| 93       | `mov r11d, [Line_List+List.count]`                        | It goes to the memory at the address of `Line_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r11d`. The memory keeps its number. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 94       | `.main_Line:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Line`. |
| 95       | `mov eax, [r10+Line.action]`                              | It goes to the memory at the address in `r10` plus the distance of the field `Line.action`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 96       | `cmp eax, 11`                                             | It compares the number in `eax` (4 bytes) with the number 11. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 97       | `jne .main_Look`                                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Look`. If no, it simply goes on with the next line. |
| 98       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 99       | `.main_Look:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Look`. |
| 100      | `lea r8, [Known]`                                         | It works out the address of `Known` and puts this address into `r8`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `lea r9, [Known_End]`                                     | It works out the address of `Known_End` and puts this address into `r9`. It only calculates: it does not read the memory. No flag changes. |
| 102      | `.main_Compare:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Compare`. |
| 103      | `cmp [r8], eax`                                           | It compares the number in memory at the address in `r8` (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 104      | `je .main_Next`                                           | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 105      | `add r8, 4`                                               | It adds the number 4 to `r8` (8 bytes). The sum stays in `r8`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 106      | `cmp r8, r9`                                              | It compares the number in `r8` (8 bytes) with the number in `r9`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 107      | `jb .main_Compare`                                        | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Compare`. If no, it simply goes on with the next line. |
| 108      | `inc r12d`                                                | It adds 1 to `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 109      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 110      | `add r10, Line_size`                                      | It adds the number `Line_size` (the bytes of one whole `Line`) to `r10` (8 bytes). The sum stays in `r10`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 111      | `dec r11d`                                                | It subtracts 1 from `r11d` (4 bytes). Writing to `r11d` sets the upper half of `r11` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 112      | `jnz .main_Line`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Line`. If no, it simply goes on with the next line. |
| 113      | `lea rdi, [Form_Exit]`                                    | It works out the address of `Form_Exit` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 114      | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 115      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 116      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 117      | `lea rdi, [Form_Strange]`                                 | It works out the address of `Form_Strange` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 118      | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 119      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 120      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 121      | `jmp .main_Pop_Registers`                                 | It jumps to `.main_Pop_Registers`, always, without a question. The program goes on there. No flag changes. |
| 122      | `.main_Fault:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fault`. |
| 123      | `lea rdi, [Form_Fault]`                                   | It works out the address of `Form_Fault` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 124      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 125      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 126      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 127      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 128      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 129      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 130      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 131      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 137      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `check` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK104
$ ../engine/build.sh check
Built: check
$ gdb -q ./check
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
$ ./step.sh 104 check
```

#### Step 1 of 496, line 61: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7c8` becomes `0x7fffffffe7c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7c0`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 496, line 62: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b8     0x7fffffffe7b8       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
0x7fffffffe7e8:    0x0000555555562bd0    0x00007fffffffe820
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7c0` becomes `0x7fffffffe7b8`. Then the number `0x7fffffffe8f8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7b8`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b8`, holds `f8 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe8f8`.

#### Step 3 of 496, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `rsp` held `0x7fffffffe7b8`. The processor calculates 0x7fffffffe7b8 − 8 = 0x7fffffffe7b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7b8` and is now `0x7fffffffe7b0`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 496, line 64: `lea r12, [File_Map]`

*expect our own map*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    r12,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448      * r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `r12`. This is the address of `File_Map`.
- **Registers:**  `r12` was `0x7fffffffe8f8` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`4c 8d 25 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 496, line 65: `cmp edi, 2`

*was a file named?*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    cmp    edi,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562be1     <main+17>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `edi`, which holds `1`, with the number `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562bde` and is now `0x555555562be1`. The instruction is 3 bytes long (`83 ff 02`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 496, line 66: `jb .main_Open`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main+17>:    jb     0x555555562be7 <main.main_Open>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562be7     <main.main_Open>    gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Open`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562be1` and is now `0x555555562be7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 496, line 69: `mov rdi, r12`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main.main_Open>:    mov    rdi,r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bea     <main.main_Open+3>   gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `r12` into `rdi`. The number is `0x5555556e2010`. Before, `rdi` held `1`. That old number is gone now. `r12` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562be7` and is now `0x555555562bea`. The instruction is 3 bytes long (`4c 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 496, line 70: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bea <main.main_Open+3>:    call   0x555555566129 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0xde587bf4da9a13a3 -2425052107769244765   cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x55555592e        22906493230          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x5555556e2010     93824993861648         es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x555555930120     93824996278560         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bef     <main.main_Open+8>   gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x1`. `rcx` was `0x5555556e0d58` and is now `0x55555592e`. `rdx` was `0x7fffffffe908` and is now `0xf`. `rsi` was `0x7fffffffe8f8` and is now `0x55555592e280`. `rdi` was `0x5555556e2010` and is now `0x555555930120`. `r8` was `0x7ffff7c12680` and is now `0x1e0`. `r9` was `0x7ffff7c13fa0` and is now `0xde587bf4da9a13a3`. `r10` was `0x0` and is now `0x5000000000000000`. `r11` was `0x7ffff7aa6ee0` and is now `0x0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 3a 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 496, line 71: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562bef <main.main_Open+8>:    lea    rdi,[rip+0x17f431]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0xde587bf4da9a13a3 -2425052107769244765   cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bf6     <main.main_Open+15>   gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x555555930120` and is now `0x5555556e2027`. `rip` was `0x555555562bef` and is now `0x555555562bf6`. The instruction is 7 bytes long (`48 8d 3d 31 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 496, line 72: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562bf6 <main.main_Open+15>:    call   0x5555555646ab <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xe0               224                    ss     0x2b               43
* rcx 0x5555559308a0     93824996280480       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
* rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
* rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bfb     <main.main_Open+20>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x55555592e` and is now `0x5555559308a0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592e280` and is now `0x555555930884`. `rdi` was `0x5555556e2027` and is now `0x55555592f2f6`. `r8` was `0x1e0` and is now `0x0`. `r9` was `0xde587bf4da9a13a3` and is now `0x7ffff7c12ac8`. `r10` was `0x5000000000000000` and is now `0xe0`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562bf6` and is now `0x555555562bfb`. The instruction is 5 bytes long (`e8 b0 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 496, line 73: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main.main_Open+20>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xe0               224                    ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562bfd     <main.main_Open+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bfb` and is now `0x555555562bfd`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 496, line 74: `jz .main_Fault`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bfd <main.main_Open+22>:    je     0x555555562ca2 <main.main_Fault>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xe0               224                    ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c03     <main.main_Open+28>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bfd` and is now `0x555555562c03`. The instruction is 6 bytes long (`0f 84 9f 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 496, line 75: `xor ebx, ebx`

*no start so far*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main.main_Open+28>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0xe0               224                    ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c05     <main.main_Open+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c05`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 496, line 76: `mov r10, [Place_List+List.items]`

*begin with the first thing*

```text
(gdb) x/i $rip
=> 0x555555562c05 <main.main_Open+30>:    mov    r10,QWORD PTR [rip+0x1827a4]        # 0x5555556e53b0
(gdb) x/8xb 0x5555556e53b0
0x5555556e53b0:    0xd0    0x07    0x93    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x5555559307d0     93824996280272         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c0c     <main.main_Open+37>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/8xb 0x5555556e53b0
0x5555556e53b0:    0xd0    0x07    0x93    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e53b0`. It copies 8 bytes from the memory at `[Place_List+List.items]` into `r10`. The number is `0x5555559307d0`. Before, `r10` held 224 (in hex `0xe0`). That old number is gone now. The memory at `[Place_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0xe0` and is now `0x5555559307d0`. `rip` was `0x555555562c05` and is now `0x555555562c0c`. The instruction is 7 bytes long (`4c 8b 15 a4 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e53b0`: `d0 07 93 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x5555559307d0`.

#### Step 15 of 496, line 77: `mov r11d, [Place_List+List.count]`

*load the number of things*

```text
(gdb) x/i $rip
=> 0x555555562c0c <main.main_Open+37>:    mov    r11d,DWORD PTR [rip+0x1827a5]        # 0x5555556e53b8
(gdb) x/4xb 0x5555556e53b8
0x5555556e53b8:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x5555559307d0     93824996280272         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e53b8
0x5555556e53b8:    0x0a    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e53b8`. It copies 4 bytes from the memory at `[Place_List+List.count]` into `r11d`. The number is 10 (in hex `0xa`). Before, `r11d` held `0xf7c12ac0`. That old number is gone now. The memory at `[Place_List+List.count]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x7ffff7c12ac0` and is now `0xa`. `rip` was `0x555555562c0c` and is now `0x555555562c13`. The instruction is 7 bytes long (`44 8b 1d a5 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e53b8`: `0a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 10 (in hex `0xa`).

#### Step 16 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x5555559307dc
0x5555559307dc:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x5555559307d0     93824996280272         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555559307dc
0x5555559307dc:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x5555559307d0`. It calculates `r10+0xc` and gets `0x5555559307dc`. `cmp` compares the memory at `[r10+Place.type]`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559307dc`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 17 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x5555559307d0     93824996280272         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is yes, so `al` becomes 1.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x5555559307d0     93824996280272         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `1` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
* rbx 0x1                1                      r10 0x5555559307d0     93824996280272         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `0`. `eax` holds `1`. The processor calculates 0 + 1 = 1 and puts the result into `ebx`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0xa                10                     ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x5555559307d0`. The processor calculates 0x5555559307d0 + 20 = 0x5555559307e4 and puts the result into `r10`.
- **Registers:**  `r10` was `0x5555559307d0` and is now `0x5555559307e4`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r11` was `0xa` and is now `0x9`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x5555559307f0
0x5555559307f0:    0xd1    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555559307f0
0x5555559307f0:    0xd1    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x5555559307e4`. It calculates `r10+0xc` and gets `0x5555559307f0`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2001 (in hex `0x7d1`), with the number `1`. Secretly it subtracts: 2001 − 1 = 2000. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559307f0`: `d1 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2001 (in hex `0x7d1`).

#### Step 24 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307e4     93824996280292         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x9                9                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x5555559307e4`. The processor calculates 0x5555559307e4 + 20 = 0x5555559307f8 and puts the result into `r10`.
- **Registers:**  `r10` was `0x5555559307e4` and is now `0x5555559307f8`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r11` was `0x9` and is now `0x8`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x555555930804
0x555555930804:    0xd8    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930804
0x555555930804:    0xd8    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x5555559307f8`. It calculates `r10+0xc` and gets `0x555555930804`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2008 (in hex `0x7d8`), with the number `1`. Secretly it subtracts: 2008 − 1 = 2007. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930804`: `d8 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2008 (in hex `0x7d8`).

#### Step 31 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x5555559307f8     93824996280312         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x8                8                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x5555559307f8`. The processor calculates 0x5555559307f8 + 20 = 0x55555593080c and puts the result into `r10`.
- **Registers:**  `r10` was `0x5555559307f8` and is now `0x55555593080c`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r11` was `0x8` and is now `0x7`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x555555930818
0x555555930818:    0xbc    0x0b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930818
0x555555930818:    0xbc    0x0b    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x55555593080c`. It calculates `r10+0xc` and gets `0x555555930818`. `cmp` compares the memory at `[r10+Place.type]`, which holds 3004 (in hex `0xbbc`), with the number `1`. Secretly it subtracts: 3004 − 1 = 3003. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930818`: `bc 0b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3004 (in hex `0xbbc`).

#### Step 38 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593080c     93824996280332         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x7                7                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x55555593080c`. The processor calculates 0x55555593080c + 20 = 0x555555930820 and puts the result into `r10`.
- **Registers:**  `r10` was `0x55555593080c` and is now `0x555555930820`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r11` was `0x7` and is now `0x6`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x55555593082c
0x55555593082c:    0xb9    0x0b    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x55555593082c
0x55555593082c:    0xb9    0x0b    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930820`. It calculates `r10+0xc` and gets `0x55555593082c`. `cmp` compares the memory at `[r10+Place.type]`, which holds 3001 (in hex `0xbb9`), with the number `1`. Secretly it subtracts: 3001 − 1 = 3000. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593082c`: `b9 0b 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3001 (in hex `0xbb9`).

#### Step 45 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930820     93824996280352         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x6                6                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930820`. The processor calculates 0x555555930820 + 20 = 0x555555930834 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930820` and is now `0x555555930834`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r11` was `0x6` and is now `0x5`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x555555930840
0x555555930840:    0xdc    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930840
0x555555930840:    0xdc    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930834`. It calculates `r10+0xc` and gets `0x555555930840`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2012 (in hex `0x7dc`), with the number `1`. Secretly it subtracts: 2012 − 1 = 2011. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930840`: `dc 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2012 (in hex `0x7dc`).

#### Step 52 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930834     93824996280372         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x5                5                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930834`. The processor calculates 0x555555930834 + 20 = 0x555555930848 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930834` and is now `0x555555930848`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r11` was `0x5` and is now `0x4`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x555555930854
0x555555930854:    0xf3    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930854
0x555555930854:    0xf3    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930848`. It calculates `r10+0xc` and gets `0x555555930854`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2035 (in hex `0x7f3`), with the number `1`. Secretly it subtracts: 2035 − 1 = 2034. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930854`: `f3 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2035 (in hex `0x7f3`).

#### Step 59 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930848     93824996280392         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x4                4                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930848`. The processor calculates 0x555555930848 + 20 = 0x55555593085c and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930848` and is now `0x55555593085c`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r11` was `0x4` and is now `0x3`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x555555930868
0x555555930868:    0xf3    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930868
0x555555930868:    0xf3    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x55555593085c`. It calculates `r10+0xc` and gets `0x555555930868`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2035 (in hex `0x7f3`), with the number `1`. Secretly it subtracts: 2035 − 1 = 2034. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930868`: `f3 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2035 (in hex `0x7f3`).

#### Step 66 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x55555593085c     93824996280412         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x3                3                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x55555593085c`. The processor calculates 0x55555593085c + 20 = 0x555555930870 and puts the result into `r10`.
- **Registers:**  `r10` was `0x55555593085c` and is now `0x555555930870`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r11` was `0x3` and is now `0x2`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x55555593087c
0x55555593087c:    0xec    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x55555593087c
0x55555593087c:    0xec    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930870`. It calculates `r10+0xc` and gets `0x55555593087c`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2028 (in hex `0x7ec`), with the number `1`. Secretly it subtracts: 2028 − 1 = 2027. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593087c`: `ec 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2028 (in hex `0x7ec`).

#### Step 73 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930870     93824996280432         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x2                2                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930870`. The processor calculates 0x555555930870 + 20 = 0x555555930884 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930870` and is now `0x555555930884`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r11` was `0x2` and is now `0x1`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c13     <main.main_Thing>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Thing`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c13`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 496, line 79: `cmp dword [r10+Place.type], 1`

*is it the start of the player?*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main.main_Thing>:    cmp    DWORD PTR [r10+0xc],0x1
(gdb) x/4xb 0x555555930890
0x555555930890:    0xec    0x07    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c18     <main.main_Thing+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930890
0x555555930890:    0xec    0x07    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930884`. It calculates `r10+0xc` and gets `0x555555930890`. `cmp` compares the memory at `[r10+Place.type]`, which holds 2028 (in hex `0x7ec`), with the number `1`. Secretly it subtracts: 2028 − 1 = 2027. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c18`. The instruction is 5 bytes long (`41 83 7a 0c 01`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930890`: `ec 07 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2028 (in hex `0x7ec`).

#### Step 80 of 496, line 80: `sete al`

*1 if it is*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Thing+5>:    sete   al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1b     <main.main_Thing+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so `al` becomes 0.
- **Registers:**  `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`0f 94 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 496, line 81: `movzx eax, al`

*make it 32 bits wide*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Thing+8>:    movzx  eax,al
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c1e     <main.main_Thing+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It takes the small number `0` from `al` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`0f b6 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 496, line 82: `add ebx, eax`

*count it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Thing+11>:    add    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930884     93824996280452         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c20     <main.main_Thing+13>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `ebx` held `1`. `eax` holds `0`. The processor calculates 1 + 0 = 1 and puts the result into `ebx`.
- **Registers:**  `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`01 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 496, line 83: `add r10, Place_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Thing+13>:    add    r10,0x14
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                    * r10 0x555555930898     93824996280472         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c24     <main.main_Thing+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930884`. The processor calculates 0x555555930884 + 20 = 0x555555930898 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930884` and is now `0x555555930898`. `rip` was `0x555555562c20` and is now `0x555555562c24`. The instruction is 4 bytes long (`49 83 c2 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 496, line 84: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c24 <main.main_Thing+17>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930898     93824996280472         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480       * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c27     <main.main_Thing+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r11` was `0x1` and is now `0x0`. `rip` was `0x555555562c24` and is now `0x555555562c27`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 496, line 85: `jnz .main_Thing`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main.main_Thing+20>:    jne    0x555555562c13 <main.main_Thing>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930898     93824996280472         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f2f6     93824996274934         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c29     <main.main_Thing+22>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c29`. The instruction is 2 bytes long (`75 ea`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 496, line 86: `lea rdi, [Form_Start]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Thing+22>:    lea    rdi,[rip+0x17f411]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930898     93824996280472         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x555555930884     93824996280452         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2041     93824993861697         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c30     <main.main_Thing+29>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `rdi`. This is the address of `Form_Start`.
- **Registers:**  `rdi` was `0x55555592f2f6` and is now `0x5555556e2041`. `rip` was `0x555555562c29` and is now `0x555555562c30`. The instruction is 7 bytes long (`48 8d 3d 11 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 496, line 87: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Thing+29>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930898     93824996280472         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2041     93824993861697         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c32     <main.main_Thing+31>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `1`. Before, `esi` held `0x55930884`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x555555930884` and is now `0x1`. `rip` was `0x555555562c30` and is now `0x555555562c32`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 496, line 88: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c32 <main.main_Thing+31>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x1                1                      r10 0x555555930898     93824996280472         ss     0x2b               43
  rcx 0x5555559308a0     93824996280480         r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2041     93824993861697         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c34     <main.main_Thing+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c32` and is now `0x555555562c34`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 496, line 89: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c34 <main.main_Thing+33>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x18               24                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
* rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c39     <main.main_Thing+38>   gs_base 0x0                0
* r8  0x18               24                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 24 (in hex `0x18`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x18`. `rcx` was `0x5555559308a0` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe600`. `rdi` was `0x5555556e2041` and is now `0x7fffffffe5d0`. `r8` was `0x0` and is now `0x18`. `r9` was `0x7ffff7c12ac8` and is now `0x0`. `r10` was `0x555555930898` and is now `0x1010`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562c34` and is now `0x555555562c39`. The instruction is 5 bytes long (`e8 47 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 496, line 90: `xor ebx, ebx`

*no exit so far*

```text
(gdb) x/i $rip
=> 0x555555562c39 <main.main_Thing+38>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5555556e2010     93824993861648         es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c3b     <main.main_Thing+40>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `1`.
- **Registers:**  `rbx` was `0x1` and is now `0x0`. `rip` was `0x555555562c39` and is now `0x555555562c3b`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 496, line 91: `xor r12d, r12d`

*nothing strange so far*

```text
(gdb) x/i $rip
=> 0x555555562c3b <main.main_Thing+40>:    xor    r12d,r12d
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c3e     <main.main_Thing+43>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r12d`. Before, it held `0x556e2010`.
- **Registers:**  `r12` was `0x5555556e2010` and is now `0x0`. `rip` was `0x555555562c3b` and is now `0x555555562c3e`. The instruction is 3 bytes long (`45 31 e4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 496, line 92: `mov r10, [Line_List+List.items]`

*begin with the first line*

```text
(gdb) x/i $rip
=> 0x555555562c3e <main.main_Thing+43>:    mov    r10,QWORD PTR [rip+0x182743]        # 0x5555556e5388
(gdb) x/8xb 0x5555556e5388
0x5555556e5388:    0x30    0x01    0x93    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c45     <main.main_Thing+50>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/8xb 0x5555556e5388
0x5555556e5388:    0x30    0x01    0x93    0x55    0x55    0x55    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5388`. It copies 8 bytes from the memory at `[Line_List+List.items]` into `r10`. The number is `0x555555930130`. Before, `r10` held 4112 (in hex `0x1010`). That old number is gone now. The memory at `[Line_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `r10` was `0x1010` and is now `0x555555930130`. `rip` was `0x555555562c3e` and is now `0x555555562c45`. The instruction is 7 bytes long (`4c 8b 15 43 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5388`: `30 01 93 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555930130`.

#### Step 93 of 496, line 93: `mov r11d, [Line_List+List.count]`

*load the number of lines*

```text
(gdb) x/i $rip
=> 0x555555562c45 <main.main_Thing+50>:    mov    r11d,DWORD PTR [rip+0x182744]        # 0x5555556e5390
(gdb) x/4xb 0x5555556e5390
0x5555556e5390:    0x23    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x18               24                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                    * r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c4c     <main.main_Line>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e5390
0x5555556e5390:    0x23    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5390`. It copies 4 bytes from the memory at `[Line_List+List.count]` into `r11d`. The number is 35 (in hex `0x23`). Before, `r11d` held `0xf7c12ac0`. That old number is gone now. The memory at `[Line_List+List.count]` still holds its number, because `mov` only copies. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x7ffff7c12ac0` and is now `0x23`. `rip` was `0x555555562c45` and is now `0x555555562c4c`. The instruction is 7 bytes long (`44 8b 1d 44 27 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5390`: `23 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 35 (in hex `0x23`).

#### Step 94 of 496, line 95: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x555555930144
0x555555930144:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c50     <main.main_Line+4>   gs_base 0x0                0
  r8  0x18               24                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930144
0x555555930144:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930130`. It calculates `r10+0x14` and gets `0x555555930144`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. Before, `eax` held 24 (in hex `0x18`). That old number is gone now. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x18` and is now `0x0`. `rip` was `0x555555562c4c` and is now `0x555555562c50`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930144`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 95 of 496, line 96: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c53     <main.main_Line+7>   gs_base 0x0                0
  r8  0x18               24                   * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c53`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 496, line 97: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Line+7>:    jne    0x555555562c57 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c57     <main.main_Look>    gs_base 0x0                0
  r8  0x18               24                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 496, line 100: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Look>:    lea    r8,[rip+0x17f3cf]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5e     <main.main_Look+7>   gs_base 0x0                0
* r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `r8` was `0x18` and is now `0x5555556e202d`. `rip` was `0x555555562c57` and is now `0x555555562c5e`. The instruction is 7 bytes long (`4c 8d 05 cf f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 496, line 101: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Look+7>:    lea    r9,[rip+0x17f3dc]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x0                0                    * r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c65     <main.main_Compare>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `r9` was `0x0` and is now `0x5555556e2041`. `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`4c 8d 0d dc f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 496, line 103: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c68     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x5555556e202d`. That is the address: `0x5555556e202d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 100 of 496, line 104: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Compare+3>:    je     0x555555562c76 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930130     93824996278576         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c76     <main.main_Next>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c76`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 496, line 110: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                    * r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x23               35                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930130`. The processor calculates 0x555555930130 + 48 = 0x555555930160 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930130` and is now `0x555555930160`. `rip` was `0x555555562c76` and is now `0x555555562c7a`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 496, line 111: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                    * r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held 35 (in hex `0x23`). `dec` subtracts 1, and now it holds 34 (in hex `0x22`).
- **Registers:**  `r11` was `0x23` and is now `0x22`. `rip` was `0x555555562c7a` and is now `0x555555562c7d`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 496, line 112: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+7>:    jne    0x555555562c4c <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c4c     <main.main_Line>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c4c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 496, line 95: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x555555930174
0x555555930174:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c50     <main.main_Line+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930174
0x555555930174:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930160`. It calculates `r10+0x14` and gets `0x555555930174`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c4c` and is now `0x555555562c50`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930174`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 105 of 496, line 96: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c53     <main.main_Line+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c53`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 496, line 97: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Line+7>:    jne    0x555555562c57 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c57     <main.main_Look>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 496, line 100: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Look>:    lea    r8,[rip+0x17f3cf]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5e     <main.main_Look+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5e`. The instruction is 7 bytes long (`4c 8d 05 cf f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 496, line 101: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Look+7>:    lea    r9,[rip+0x17f3dc]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c65     <main.main_Compare>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`4c 8d 0d dc f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 496, line 103: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c68     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x5555556e202d`. That is the address: `0x5555556e202d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 110 of 496, line 104: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Compare+3>:    je     0x555555562c76 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930160     93824996278624         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c76     <main.main_Next>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c76`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 496, line 110: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                    * r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x22               34                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930160`. The processor calculates 0x555555930160 + 48 = 0x555555930190 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930160` and is now `0x555555930190`. `rip` was `0x555555562c76` and is now `0x555555562c7a`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 496, line 111: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                    * r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held 34 (in hex `0x22`). `dec` subtracts 1, and now it holds 33 (in hex `0x21`).
- **Registers:**  `r11` was `0x22` and is now `0x21`. `rip` was `0x555555562c7a` and is now `0x555555562c7d`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 496, line 112: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+7>:    jne    0x555555562c4c <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c4c     <main.main_Line>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c4c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 496, line 95: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x5555559301a4
0x5555559301a4:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c50     <main.main_Line+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555559301a4
0x5555559301a4:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930190`. It calculates `r10+0x14` and gets `0x5555559301a4`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `1`. Before, `eax` held `0`. That old number is gone now. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x0` and is now `0x1`. `rip` was `0x555555562c4c` and is now `0x555555562c50`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559301a4`: `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 115 of 496, line 96: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c53     <main.main_Line+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `eax`, which holds `1`, with the number 11 (in hex `0xb`). Secretly it subtracts: 1 − 11 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c53`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 496, line 97: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Line+7>:    jne    0x555555562c57 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c57     <main.main_Look>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 496, line 100: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Look>:    lea    r8,[rip+0x17f3cf]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5e     <main.main_Look+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5e`. The instruction is 7 bytes long (`4c 8d 05 cf f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 496, line 101: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Look+7>:    lea    r9,[rip+0x17f3dc]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c65     <main.main_Compare>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`4c 8d 0d dc f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 496, line 103: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c68     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x5555556e202d`. That is the address: `0x5555556e202d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `1`. Secretly it subtracts: 0 − 1 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 120 of 496, line 104: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Compare+3>:    je     0x555555562c76 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c6a     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c6a`. The instruction is 2 bytes long (`74 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 121 of 496, line 105: `add r8, 4`

*go to the next action*

```text
(gdb) x/i $rip
=> 0x555555562c6a <main.main_Compare+5>:    add    r8,0x4
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c6e     <main.main_Compare+…   gs_base 0x0                0
* r8  0x5555556e2031     93824993861681       * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r8` held `0x5555556e202d`. The processor calculates 0x5555556e202d + 4 = 0x5555556e2031 and puts the result into `r8`.
- **Registers:**  `r8` was `0x5555556e202d` and is now `0x5555556e2031`. `rip` was `0x555555562c6a` and is now `0x555555562c6e`. The instruction is 4 bytes long (`49 83 c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** `AF=1` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 496, line 106: `cmp r8, r9`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555562c6e <main.main_Compare+9>:    cmp    r8,r9
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c71     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681       * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `r8`, which holds `0x5555556e2031`, with `r9`, which holds `0x5555556e2041`. Secretly it subtracts: 0x5555556e2031 − 0x5555556e2041 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c6e` and is now `0x555555562c71`. The instruction is 3 bytes long (`4d 39 c8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 123 of 496, line 107: `jb .main_Compare`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c71 <main.main_Compare+12>:    jb     0x555555562c65 <main.main_Compare>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c65     <main.main_Compare>   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681         eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Compare`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c71` and is now `0x555555562c65`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 496, line 103: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c68     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e2031
0x5555556e2031:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x5555556e2031`. That is the address: `0x5555556e2031`. That is the place that we call `Known+4`. `cmp` compares the memory at `[r8]`, which holds `1`, with `eax`, which holds `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2031` (`Known+4`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 125 of 496, line 104: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Compare+3>:    je     0x555555562c76 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930190     93824996278672         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c76     <main.main_Next>    gs_base 0x0                0
  r8  0x5555556e2031     93824993861681         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c76`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 496, line 110: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                    * r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x21               33                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+4>   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x555555930190`. The processor calculates 0x555555930190 + 48 = 0x5555559301c0 and puts the result into `r10`.
- **Registers:**  `r10` was `0x555555930190` and is now `0x5555559301c0`. `rip` was `0x555555562c76` and is now `0x555555562c7a`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 496, line 111: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                    * r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held 33 (in hex `0x21`). `dec` subtracts 1, and now it holds 32 (in hex `0x20`).
- **Registers:**  `r11` was `0x21` and is now `0x20`. `rip` was `0x555555562c7a` and is now `0x555555562c7d`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 496, line 112: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+7>:    jne    0x555555562c4c <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c4c     <main.main_Line>    gs_base 0x0                0
  r8  0x5555556e2031     93824993861681         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c4c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 129 of 496, line 95: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x5555559301d4
0x5555559301d4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c50     <main.main_Line+4>   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555559301d4
0x5555559301d4:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x5555559301c0`. It calculates `r10+0x14` and gets `0x5555559301d4`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. Before, `eax` held `1`. That old number is gone now. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c4c` and is now `0x555555562c50`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559301d4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 130 of 496, line 96: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c53     <main.main_Line+7>   gs_base 0x0                0
  r8  0x5555556e2031     93824993861681       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c53`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 131 of 496, line 97: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Line+7>:    jne    0x555555562c57 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c57     <main.main_Look>    gs_base 0x0                0
  r8  0x5555556e2031     93824993861681         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 496, line 100: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Look>:    lea    r8,[rip+0x17f3cf]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5e     <main.main_Look+7>   gs_base 0x0                0
* r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `r8` was `0x5555556e2031` and is now `0x5555556e202d`. `rip` was `0x555555562c57` and is now `0x555555562c5e`. The instruction is 7 bytes long (`4c 8d 05 cf f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 496, line 101: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Look+7>:    lea    r9,[rip+0x17f3dc]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c65     <main.main_Compare>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`4c 8d 0d dc f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 496, line 103: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c68     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x5555556e202d`. That is the address: `0x5555556e202d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 135 of 496, line 104: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Compare+3>:    je     0x555555562c76 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301c0     93824996278720         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c76     <main.main_Next>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c76`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 136 of 496, line 110: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                    * r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x5555559301c0`. The processor calculates 0x5555559301c0 + 48 = 0x5555559301f0 and puts the result into `r10`.
- **Registers:**  `r10` was `0x5555559301c0` and is now `0x5555559301f0`. `rip` was `0x555555562c76` and is now `0x555555562c7a`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 496, line 111: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                    * r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held 32 (in hex `0x20`). `dec` subtracts 1, and now it holds 31 (in hex `0x1f`).
- **Registers:**  `r11` was `0x20` and is now `0x1f`. `rip` was `0x555555562c7a` and is now `0x555555562c7d`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 138 of 496, line 112: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+7>:    jne    0x555555562c4c <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c4c     <main.main_Line>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c4c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 139 of 496, line 95: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x555555930204
0x555555930204:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c50     <main.main_Line+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930204
0x555555930204:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x5555559301f0`. It calculates `r10+0x14` and gets `0x555555930204`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c4c` and is now `0x555555562c50`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930204`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 140 of 496, line 96: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c53     <main.main_Line+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c53`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** `AF=1` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 141 of 496, line 97: `jne .main_Look`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c53 <main.main_Line+7>:    jne    0x555555562c57 <main.main_Look>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c57     <main.main_Look>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Look`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c53` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 142 of 496, line 100: `lea r8, [Known]`

*begin with the first action*

```text
(gdb) x/i $rip
=> 0x555555562c57 <main.main_Look>:    lea    r8,[rip+0x17f3cf]        # 0x5555556e202d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c5e     <main.main_Look+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e202d` goes into `r8`. This is the address of `Known`.
- **Registers:**  `rip` was `0x555555562c57` and is now `0x555555562c5e`. The instruction is 7 bytes long (`4c 8d 05 cf f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 143 of 496, line 101: `lea r9, [Known_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x555555562c5e <main.main_Look+7>:    lea    r9,[rip+0x17f3dc]        # 0x5555556e2041
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c65     <main.main_Compare>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2041` goes into `r9`. This is the address of `Form_Start`.
- **Registers:**  `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`4c 8d 0d dc f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 144 of 496, line 103: `cmp [r8], eax`

*is it this one?*

```text
(gdb) x/i $rip
=> 0x555555562c65 <main.main_Compare>:    cmp    DWORD PTR [r8],eax
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c68     <main.main_Compare+…   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x5555556e202d
0x5555556e202d:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r8` holds `0x5555556e202d`. That is the address: `0x5555556e202d`. That is the place that we call `Known`. `cmp` compares the memory at `[r8]`, which holds `0`, with `eax`, which holds `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c65` and is now `0x555555562c68`. The instruction is 3 bytes long (`41 39 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202d` (`Known`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 145 of 496, line 104: `je .main_Next`

*branch if it is*

```text
(gdb) x/i $rip
=> 0x555555562c68 <main.main_Compare+3>:    je     0x555555562c76 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x5555559301f0     93824996278768         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c76     <main.main_Next>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555562c68` and is now `0x555555562c76`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 146 of 496, line 110: `add r10, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main.main_Next>:    add    r10,0x30
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                    * r10 0x555555930220     93824996278816         ss     0x2b               43
  rcx 0x0                0                      r11 0x1f               31                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7a     <main.main_Next+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r10` held `0x5555559301f0`. The processor calculates 0x5555559301f0 + 48 = 0x555555930220 and puts the result into `r10`.
- **Registers:**  `r10` was `0x5555559301f0` and is now `0x555555930220`. `rip` was `0x555555562c76` and is now `0x555555562c7a`. The instruction is 4 bytes long (`49 83 c2 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 147 of 496, line 111: `dec r11d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c7a <main.main_Next+4>:    dec    r11d
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930220     93824996278816         ss     0x2b               43
  rcx 0x0                0                    * r11 0x1e               30                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c7d     <main.main_Next+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `r11d` held 31 (in hex `0x1f`). `dec` subtracts 1, and now it holds 30 (in hex `0x1e`).
- **Registers:**  `r11` was `0x1f` and is now `0x1e`. `rip` was `0x555555562c7a` and is now `0x555555562c7d`. The instruction is 3 bytes long (`41 ff cb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 148 of 496, line 112: `jnz .main_Line`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main.main_Next+7>:    jne    0x555555562c4c <main.main_Line>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930220     93824996278816         ss     0x2b               43
  rcx 0x0                0                      r11 0x1e               30                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c4c     <main.main_Line>    gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Line`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c4c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 149 of 496, line 95: `mov eax, [r10+Line.action]`

*load its action*

```text
(gdb) x/i $rip
=> 0x555555562c4c <main.main_Line>:    mov    eax,DWORD PTR [r10+0x14]
(gdb) x/4xb 0x555555930234
0x555555930234:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930220     93824996278816         ss     0x2b               43
  rcx 0x0                0                      r11 0x1e               30                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c50     <main.main_Line+4>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
(gdb) x/4xb 0x555555930234
0x555555930234:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555930220`. It calculates `r10+0x14` and gets `0x555555930234`. It copies 4 bytes from the memory at `[r10+Line.action]` into `eax`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r10+Line.action]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c4c` and is now `0x555555562c50`. The instruction is 4 bytes long (`41 8b 42 14`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555930234`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 150 of 496, line 96: `cmp eax, 11`

*is it the exit?*

```text
(gdb) x/i $rip
=> 0x555555562c50 <main.main_Line+4>:    cmp    eax,0xb
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x5555556e2041     93824993861697         cs     0x33               51
  rbx 0x0                0                      r10 0x555555930220     93824996278816         ss     0x2b               43
  rcx 0x0                0                      r11 0x1e               30                     ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe600     140737488348672        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5d0     140737488348624        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c53     <main.main_Line+7>   gs_base 0x0                0
  r8  0x5555556e202d     93824993861677       * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x00007fffffffe8f8
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562bd0
```

- **What:** `cmp` compares `eax`, which holds `0`, with the number 11 (in hex `0xb`). Secretly it subtracts: 0 − 11 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c50` and is now `0x555555562c53`. The instruction is 3 bytes long (`83 f8 0b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 150 of the 496 steps of `check`.** You find all of them in the extra book [73-testmap.pdf](../textbook/steps/73-testmap.pdf).

---

## More Programs

The extra book [73-testmap.pdf](../textbook/steps/73-testmap.pdf) shows the steps of the other programs of this chapter, too: `fair` (501), `known` (566), `size` (254).

[Back to Week 104](WEEK104.md)
