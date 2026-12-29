# Week 77a: Every Line and Every Step in GDB

This is the second notebook of [Week 77](WEEK077.md), *The WAD File: Header, Lumps and Directory*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `all.asm`: the source code

```nasm
;
; FILE: all.asm
;
; DESCRIPTION:
; Loads three WAD files and finds two maps with the same name.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Find_Lump                                                ; finds a lump by its name
extern Lump_Count                                               ; number of lumps in the table
extern Lumps                                                    ; table with all lumps
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Base:
  db        "../wads/freedoom2.wad", 0                          ; colors, things and sounds
File_Pictures:
  db        "../wads/otex.wad", 0                               ; pictures for walls and floors
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Count:
  db        "lumps so far: %d", 10, 0                           ; line after each file
Form_Map:
  db        "MAP01 is entry %d", 10, 0                          ; line for the map
  align     8                                                   ; begin at a multiple of 8
Map_Name:
  dq        "MAP01"                                             ; the name as one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows that the file loaded last wins.
;
; @details Freedoom has a MAP01, too, and the book has another one.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [File_Base]                                    ; load the name of the file
  call      Add_Wad                                             ; colors, things and sounds
  lea       rdi, [Form_Count]                                   ; load address of the line
  mov       esi, [Lump_Count]                                   ; load the number of lumps
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       esi, eax                                            ; load it
  lea       rdi, [Form_Map]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [File_Pictures]                                ; load the name of the file
  call      Add_Wad                                             ; pictures for walls and floors
  lea       rdi, [Form_Count]                                   ; load address of the line
  mov       esi, [Lump_Count]                                   ; load the number of lumps
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       esi, eax                                            ; load it
  lea       rdi, [Form_Map]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; the map
  lea       rdi, [Form_Count]                                   ; load address of the line
  mov       esi, [Lump_Count]                                   ; load the number of lumps
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, [Map_Name]                                     ; load the name of the map
  call      Find_Lump                                           ; where is it now?
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       r10, [Lumps]                                        ; load address of the table
  sub       rax, r10                                            ; bytes before the entry
  xor       edx, edx                                            ; div needs edx
  mov       r10d, Lump_size                                     ; load the size of an entry
  div       r10                                                 ; now it is the number of the entry
  mov       esi, eax                                            ; load it
  lea       rdi, [Form_Map]                                     ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 17       | `extern Find_Lump`                                        | `Find_Lump` is not in this file. The linker finds it in another file. |
| 18       | `extern Lump_Count`                                       | `Lump_Count` is not in this file. The linker finds it in a library. |
| 19       | `extern Lumps`                                            | `Lumps` is not in this file. The linker finds it in a library. |
| 20       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 22       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 28       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 29       | `File_Base:`                                              | A name for the memory that follows. In the code, `File_Base` is the address of its first byte, and `[File_Base]` is what lies there. |
| 30       | `db "../wads/freedoom2.wad", 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `File_Pictures:`                                          | A name for the memory that follows. In the code, `File_Pictures` is the address of its first byte, and `[File_Pictures]` is what lies there. |
| 32       | `db "../wads/otex.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 34       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `Form_Count:`                                             | A name for the memory that follows. In the code, `Form_Count` is the address of its first byte, and `[Form_Count]` is what lies there. |
| 36       | `db "lumps so far: %d", 10, 0`                            | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `Form_Map:`                                               | A name for the memory that follows. In the code, `Form_Map` is the address of its first byte, and `[Form_Map]` is what lies there. |
| 38       | `db "MAP01 is entry %d", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `align 8`                                                 | It leaves bytes empty until the address is divisible by 8.   |
| 40       | `Map_Name:`                                               | A name for the memory that follows. In the code, `Map_Name` is the address of its first byte, and `[Map_Name]` is what lies there. |
| 41       | `dq "MAP01"`                                              | It writes 1 group of up to 8 letters into memory. One `dq` has room for 8 letters. What is left over becomes 0. |
| 47       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `main:`                                                   | The function `main` begins here. What it does: Shows that the file loaded last wins. |
| 58       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 59       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 60       | `lea rdi, [File_Base]`                                    | It works out the address of `File_Base` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 62       | `lea rdi, [Form_Count]`                                   | It works out the address of `Form_Count` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `mov esi, [Lump_Count]`                                   | It goes to the memory at the place that is called `Lump_Count`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 64       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 65       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 66       | `mov rdi, [Map_Name]`                                     | It goes to the memory at the place that is called `Map_Name`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 67       | `call Find_Lump`                                          | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 68       | `test rax, rax`                                           | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 69       | `jz .main_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 70       | `lea r10, [Lumps]`                                        | It works out the address of `Lumps` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `sub rax, r10`                                            | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 72       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 73       | `mov r10d, Lump_size`                                     | It puts the number `Lump_size` (the bytes of one whole `Lump`) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 74       | `div r10`                                                 | It divides the number in `rdx` and `rax` together by the number in `r10`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 75       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 76       | `lea rdi, [Form_Map]`                                     | It works out the address of `Form_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 79       | `lea rdi, [File_Pictures]`                                | It works out the address of `File_Pictures` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 80       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 81       | `lea rdi, [Form_Count]`                                   | It works out the address of `Form_Count` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `mov esi, [Lump_Count]`                                   | It goes to the memory at the place that is called `Lump_Count`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 83       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 84       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 85       | `mov rdi, [Map_Name]`                                     | It goes to the memory at the place that is called `Map_Name`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 86       | `call Find_Lump`                                          | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 87       | `test rax, rax`                                           | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 88       | `jz .main_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 89       | `lea r10, [Lumps]`                                        | It works out the address of `Lumps` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 90       | `sub rax, r10`                                            | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 91       | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 92       | `mov r10d, Lump_size`                                     | It puts the number `Lump_size` (the bytes of one whole `Lump`) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 93       | `div r10`                                                 | It divides the number in `rdx` and `rax` together by the number in `r10`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 94       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 95       | `lea rdi, [Form_Map]`                                     | It works out the address of `Form_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 97       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 98       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 99       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 100      | `lea rdi, [Form_Count]`                                   | It works out the address of `Form_Count` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 101      | `mov esi, [Lump_Count]`                                   | It goes to the memory at the place that is called `Lump_Count`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 102      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 103      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 104      | `mov rdi, [Map_Name]`                                     | It goes to the memory at the place that is called `Map_Name`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 105      | `call Find_Lump`                                          | It calls the function `Find_Lump`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Find_Lump`. When `Find_Lump` is done, its `ret` comes back to the next line. What `Find_Lump` does: Finds a lump by its name. |
| 106      | `test rax, rax`                                           | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 107      | `jz .main_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 108      | `lea r10, [Lumps]`                                        | It works out the address of `Lumps` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 109      | `sub rax, r10`                                            | It subtracts the number in `r10` from `rax` (8 bytes). The difference stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 110      | `xor edx, edx`                                            | It compares `edx` with itself, bit by bit. Equal bits give 0, so `edx` becomes 0. This is the short way to write 0 into a register. Writing to `edx` sets the upper half of `rdx` to 0. ZF becomes 1. |
| 111      | `mov r10d, Lump_size`                                     | It puts the number `Lump_size` (the bytes of one whole `Lump`) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 112      | `div r10`                                                 | It divides the number in `rdx` and `rax` together by the number in `r10`. The quotient goes into `rax`, and what is left over goes into `rdx`. The flags mean nothing afterwards. |
| 113      | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 114      | `lea rdi, [Form_Map]`                                     | It works out the address of `Form_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 115      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 116      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 117      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 118      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 119      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 120      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 126      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `all` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK077
$ ../engine/build.sh all
Built: all
$ gdb -q ./all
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
$ ./step.sh 77 all
```

#### Step 1 of 61, line 59: `sub rsp, 8`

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

#### Step 2 of 61, line 60: `lea rdi, [File_Base]`

*load the name of the file*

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

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `File_Base`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd4` and is now `0x555555562bdb`. The instruction is 7 bytes long (`48 8d 3d 35 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 61, line 61: `call Add_Wad`

*colors, things and sounds*

```text
(gdb) x/i $rip
=> 0x555555562bdb <main+11>:    call   0x555555566159 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x55555592e        22906493230          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff79ff431     140737347843121        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be0     <main+16>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x1`. `rcx` was `0x5555556e0d58` and is now `0x55555592e`. `rdx` was `0x7fffffffe918` and is now `0xf`. `rsi` was `0x7fffffffe908` and is now `0x55555592e280`. `rdi` was `0x5555556e2010` and is now `0x7ffff79ff431`. `r8` was `0x7ffff7c12680` and is now `0x1e0`. `r9` was `0x7ffff7c13fa0` and is now `0x3a074a73a48cab27`. `r11` was `0x7ffff7aa6ee0` and is now `0x0`. `rip` was `0x555555562bdb` and is now `0x555555562be0`. The instruction is 5 bytes long (`e8 79 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 61, line 62: `lea rdi, [Form_Count]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562be0 <main+16>:    lea    rdi,[rip+0x17f461]        # 0x5555556e2048
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562be7     <main+23>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2048` goes into `rdi`. This is the address of `Form_Count`.
- **Registers:**  `rdi` was `0x7ffff79ff431` and is now `0x5555556e2048`. `rip` was `0x555555562be0` and is now `0x555555562be7`. The instruction is 7 bytes long (`48 8d 3d 61 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 61, line 63: `mov esi, [Lump_Count]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x555555562be7 <main+23>:    mov    esi,DWORD PTR [rip+0x39a793]        # 0x5555558fd380
(gdb) x/4xb 0x5555558fd380
0x5555558fd380:    0x1a    0x0e    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0xe1a              3610                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bed     <main+29>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558fd380
0x5555558fd380:    0x1a    0x0e    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558fd380`. It copies 4 bytes from the memory at `[Lump_Count]` into `esi`. The number is 3610 (in hex `0xe1a`). Before, `esi` held `0x5592e280`. That old number is gone now. The memory at `[Lump_Count]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555592e280` and is now `0xe1a`. `rip` was `0x555555562be7` and is now `0x555555562bed`. The instruction is 6 bytes long (`8b 35 93 a7 39 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558fd380`: `1a 0e 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3610 (in hex `0xe1a`).

#### Step 6 of 61, line 64: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562bed <main+29>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0xe1a              3610                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562bed` and is now `0x555555562bef`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 61, line 65: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bf4     <main+36>           gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x55555592e` and is now `0x0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0xe1a` and is now `0x2`. `rdi` was `0x5555556e2048` and is now `0x7fffffffe5f0`. `r8` was `0x1e0` and is now `0xa`. `r9` was `0x3a074a73a48cab27` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562bef` and is now `0x555555562bf4`. The instruction is 5 bytes long (`e8 8c 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 61, line 66: `mov rdi, [Map_Name]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <main+36>:    mov    rdi,QWORD PTR [rip+0x17f475]        # 0x5555556e2070
(gdb) x/8xb 0x5555556e2070
0x5555556e2070:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562bfb     <main+43>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2070
0x5555556e2070:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2070`. That is the place that we call `Map_Name`. It copies 8 bytes from the memory at `[Map_Name]` into `rdi`. The number is `0x313050414d`. Before, `rdi` held `0x7fffffffe5f0`. That old number is gone now. The memory at `[Map_Name]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe5f0` and is now `0x313050414d`. `rip` was `0x555555562bf4` and is now `0x555555562bfb`. The instruction is 7 bytes long (`48 8b 3d 75 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2070` (`Map_Name`): `4d 41 50 30 31 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x313050414d`.

#### Step 9 of 61, line 67: `call Find_Lump`

*where is it now?*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main+43>:    call   0x555555566241 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x0                0                    * r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c00     <main+48>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555589d380`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x55555589d380`. `r10` was `0x1010` and is now `0xe1a`. `r11` was `0x7ffff7c12ac0` and is now `0x55555589d380`. `rip` was `0x555555562bfb` and is now `0x555555562c00`. The instruction is 5 bytes long (`e8 41 36 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 61, line 68: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main+48>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c03     <main+51>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `rax`, which holds `0x55555589d380`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c00` and is now `0x555555562c03`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 61, line 69: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main+51>:    je     0x555555562cda <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0xe1a              3610                   ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c09     <main+57>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c09`. The instruction is 6 bytes long (`0f 84 d1 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 61, line 70: `lea r10, [Lumps]`

*load address of the table*

```text
(gdb) x/i $rip
=> 0x555555562c09 <main+57>:    lea    r10,[rip+0x33a770]        # 0x55555589d380
(gdb) stepi
(gdb) info registers
  rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c10     <main+64>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555589d380` goes into `r10`.
- **Registers:**  `r10` was `0xe1a` and is now `0x55555589d380`. `rip` was `0x555555562c09` and is now `0x555555562c10`. The instruction is 7 bytes long (`4c 8d 15 70 a7 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 61, line 71: `sub rax, r10`

*bytes before the entry*

```text
(gdb) x/i $rip
=> 0x555555562c10 <main+64>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c13     <main+67>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `rax` held `0x55555589d380`. `r10` holds `0x55555589d380`. The processor calculates 0x55555589d380 − 0x55555589d380 = 0 and puts the result into `rax`.
- **Registers:**  `rax` was `0x55555589d380` and is now `0x0`. `rip` was `0x555555562c10` and is now `0x555555562c13`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 61, line 72: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x555555562c13 <main+67>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c15     <main+69>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c13` and is now `0x555555562c15`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 61, line 73: `mov r10d, Lump_size`

*load the size of an entry*

```text
(gdb) x/i $rip
=> 0x555555562c15 <main+69>:    mov    r10d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1b     <main+75>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It puts the number 24 (in hex `0x18`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5589d380`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x55555589d380` and is now `0x18`. `rip` was `0x555555562c15` and is now `0x555555562c1b`. The instruction is 6 bytes long (`41 ba 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 61, line 74: `div r10`

*now it is the number of the entry*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main+75>:    div    r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c1e     <main+78>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 0. It is divided by `r10`, which is 24. Division gives two results: 0 : 24 = 0, remainder 0. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1e`. The instruction is 3 bytes long (`49 f7 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 61, line 75: `mov esi, eax`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main+78>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c20     <main+80>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0`. Before, `esi` held `2`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 61, line 76: `lea rdi, [Form_Map]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main+80>:    lea    rdi,[rip+0x17f433]        # 0x5555556e205a
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e205a     93824993861722         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c27     <main+87>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e205a` goes into `rdi`. This is the address of `Form_Map`.
- **Registers:**  `rdi` was `0x313050414d` and is now `0x5555556e205a`. `rip` was `0x555555562c20` and is now `0x555555562c27`. The instruction is 7 bytes long (`48 8d 3d 33 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 61, line 77: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c27 <main+87>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e205a     93824993861722         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c29     <main+89>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c27` and is now `0x555555562c29`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 61, line 78: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main+89>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c2e     <main+94>           gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x11`. `rsi` was `0x0` and is now `0x7fffffffe621`. `rdi` was `0x5555556e205a` and is now `0x7fffffffe5f0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x18` and is now `0x1`. `r11` was `0x55555589d380` and is now `0x0`. `rip` was `0x555555562c29` and is now `0x555555562c2e`. The instruction is 5 bytes long (`e8 52 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 61, line 79: `lea rdi, [File_Pictures]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main+94>:    lea    rdi,[rip+0x17f3f1]        # 0x5555556e2026
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2026     93824993861670         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c35     <main+101>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2026` goes into `rdi`. This is the address of `File_Pictures`.
- **Registers:**  `rdi` was `0x7fffffffe5f0` and is now `0x5555556e2026`. `rip` was `0x555555562c2e` and is now `0x555555562c35`. The instruction is 7 bytes long (`48 8d 3d f1 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 61, line 80: `call Add_Wad`

*pictures for walls and floors*

```text
(gdb) x/i $rip
=> 0x555555562c35 <main+101>:    call   0x555555566159 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                    * r10 0x0                0                      ss     0x2b               43
* rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff5e8a8e4     140737319053540        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c3a     <main+106>          gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x11` and is now `0x1`. `rcx` was `0x0` and is now `0x55555592e`. `rdx` was `0x0` and is now `0xf`. `rsi` was `0x7fffffffe621` and is now `0x55555592e280`. `rdi` was `0x5555556e2026` and is now `0x7ffff5e8a8e4`. `r8` was `0x0` and is now `0x1e0`. `r9` was `0x0` and is now `0x3a074a73a48cab27`. `r10` was `0x1` and is now `0x0`. `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`e8 1f 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 61, line 81: `lea rdi, [Form_Count]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c3a <main+106>:    lea    rdi,[rip+0x17f407]        # 0x5555556e2048
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c41     <main+113>          gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2048` goes into `rdi`. This is the address of `Form_Count`.
- **Registers:**  `rdi` was `0x7ffff5e8a8e4` and is now `0x5555556e2048`. `rip` was `0x555555562c3a` and is now `0x555555562c41`. The instruction is 7 bytes long (`48 8d 3d 07 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 61, line 82: `mov esi, [Lump_Count]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x555555562c41 <main+113>:    mov    esi,DWORD PTR [rip+0x39a739]        # 0x5555558fd380
(gdb) x/4xb 0x5555558fd380
0x5555558fd380:    0x0a    0x23    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x230a             8970                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c47     <main+119>          gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558fd380
0x5555558fd380:    0x0a    0x23    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558fd380`. It copies 4 bytes from the memory at `[Lump_Count]` into `esi`. The number is 8970 (in hex `0x230a`). Before, `esi` held `0x5592e280`. That old number is gone now. The memory at `[Lump_Count]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555592e280` and is now `0x230a`. `rip` was `0x555555562c41` and is now `0x555555562c47`. The instruction is 6 bytes long (`8b 35 39 a7 39 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558fd380`: `0a 23 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8970 (in hex `0x230a`).

#### Step 25 of 61, line 83: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c47 <main+119>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x230a             8970                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c49     <main+121>          gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c47` and is now `0x555555562c49`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 61, line 84: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c49 <main+121>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c4e     <main+126>          gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x55555592e` and is now `0x0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x230a` and is now `0x7fffffffe621`. `rdi` was `0x5555556e2048` and is now `0x7fffffffe5f0`. `r8` was `0x1e0` and is now `0x0`. `r9` was `0x3a074a73a48cab27` and is now `0x0`. `r10` was `0x0` and is now `0x1`. `rip` was `0x555555562c49` and is now `0x555555562c4e`. The instruction is 5 bytes long (`e8 32 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 61, line 85: `mov rdi, [Map_Name]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562c4e <main+126>:    mov    rdi,QWORD PTR [rip+0x17f41b]        # 0x5555556e2070
(gdb) x/8xb 0x5555556e2070
0x5555556e2070:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c55     <main+133>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2070
0x5555556e2070:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2070`. That is the place that we call `Map_Name`. It copies 8 bytes from the memory at `[Map_Name]` into `rdi`. The number is `0x313050414d`. Before, `rdi` held `0x7fffffffe5f0`. That old number is gone now. The memory at `[Map_Name]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe5f0` and is now `0x313050414d`. `rip` was `0x555555562c4e` and is now `0x555555562c55`. The instruction is 7 bytes long (`48 8b 3d 1b f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2070` (`Map_Name`): `4d 41 50 30 31 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x313050414d`.

#### Step 28 of 61, line 86: `call Find_Lump`

*where is it now?*

```text
(gdb) x/i $rip
=> 0x555555562c55 <main+133>:    call   0x555555566241 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x230a             8970                   ss     0x2b               43
  rcx 0x0                0                    * r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5a     <main+138>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555589d380`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x55555589d380`. `r10` was `0x1` and is now `0x230a`. `r11` was `0x0` and is now `0x55555589d380`. `rip` was `0x555555562c55` and is now `0x555555562c5a`. The instruction is 5 bytes long (`e8 e7 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 61, line 87: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x555555562c5a <main+138>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x230a             8970                   ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5d     <main+141>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `rax`, which holds `0x55555589d380`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562c5a` and is now `0x555555562c5d`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 61, line 88: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562c5d <main+141>:    je     0x555555562cda <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x230a             8970                   ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c5f     <main+143>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c5d` and is now `0x555555562c5f`. The instruction is 2 bytes long (`74 7b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 61, line 89: `lea r10, [Lumps]`

*load address of the table*

```text
(gdb) x/i $rip
=> 0x555555562c5f <main+143>:    lea    r10,[rip+0x33a71a]        # 0x55555589d380
(gdb) stepi
(gdb) info registers
  rax 0x55555589d380     93824995677056         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c66     <main+150>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555589d380` goes into `r10`.
- **Registers:**  `r10` was `0x230a` and is now `0x55555589d380`. `rip` was `0x555555562c5f` and is now `0x555555562c66`. The instruction is 7 bytes long (`4c 8d 15 1a a7 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 61, line 90: `sub rax, r10`

*bytes before the entry*

```text
(gdb) x/i $rip
=> 0x555555562c66 <main+150>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c69     <main+153>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `rax` held `0x55555589d380`. `r10` holds `0x55555589d380`. The processor calculates 0x55555589d380 − 0x55555589d380 = 0 and puts the result into `rax`.
- **Registers:**  `rax` was `0x55555589d380` and is now `0x0`. `rip` was `0x555555562c66` and is now `0x555555562c69`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 61, line 91: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x555555562c69 <main+153>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c6b     <main+155>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c69` and is now `0x555555562c6b`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 61, line 92: `mov r10d, Lump_size`

*load the size of an entry*

```text
(gdb) x/i $rip
=> 0x555555562c6b <main+155>:    mov    r10d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c71     <main+161>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It puts the number 24 (in hex `0x18`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5589d380`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x55555589d380` and is now `0x18`. `rip` was `0x555555562c6b` and is now `0x555555562c71`. The instruction is 6 bytes long (`41 ba 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 61, line 93: `div r10`

*now it is the number of the entry*

```text
(gdb) x/i $rip
=> 0x555555562c71 <main+161>:    div    r10
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c74     <main+164>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 0. It is divided by `r10`, which is 24. Division gives two results: 0 : 24 = 0, remainder 0. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rip` was `0x555555562c71` and is now `0x555555562c74`. The instruction is 3 bytes long (`49 f7 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 61, line 94: `mov esi, eax`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562c74 <main+164>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c76     <main+166>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is `0`. Before, `esi` held `0xffffe621` (with a sign that is -6623). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe621` and is now `0x0`. `rip` was `0x555555562c74` and is now `0x555555562c76`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 61, line 95: `lea rdi, [Form_Map]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c76 <main+166>:    lea    rdi,[rip+0x17f3dd]        # 0x5555556e205a
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e205a     93824993861722         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c7d     <main+173>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e205a` goes into `rdi`. This is the address of `Form_Map`.
- **Registers:**  `rdi` was `0x313050414d` and is now `0x5555556e205a`. `rip` was `0x555555562c76` and is now `0x555555562c7d`. The instruction is 7 bytes long (`48 8d 3d dd f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 61, line 96: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c7d <main+173>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e205a     93824993861722         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c7f     <main+175>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562c7d` and is now `0x555555562c7f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 61, line 97: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c7f <main+175>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c84     <main+180>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 17 (in hex `0x11`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x11`. `rsi` was `0x0` and is now `0x7fffffffe621`. `rdi` was `0x5555556e205a` and is now `0x7fffffffe5f0`. `r10` was `0x18` and is now `0x1`. `r11` was `0x55555589d380` and is now `0x0`. `rip` was `0x555555562c7f` and is now `0x555555562c84`. The instruction is 5 bytes long (`e8 fc 93 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 61, line 98: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c84 <main+180>:    lea    rdi,[rip+0x17f3ac]        # 0x5555556e2037
(gdb) stepi
(gdb) info registers
  rax 0x11               17                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2037     93824993861687         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c8b     <main+187>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2037` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x7fffffffe5f0` and is now `0x5555556e2037`. `rip` was `0x555555562c84` and is now `0x555555562c8b`. The instruction is 7 bytes long (`48 8d 3d ac f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 61, line 99: `call Add_Wad`

*the map*

```text
(gdb) x/i $rip
=> 0x555555562c8b <main+187>:    call   0x555555566159 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x555555932438     93824996287544         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c90     <main+192>          gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x11` and is now `0x1`. `rcx` was `0x0` and is now `0x55555592e`. `rdx` was `0x0` and is now `0xf`. `rsi` was `0x7fffffffe621` and is now `0x55555592e280`. `rdi` was `0x5555556e2037` and is now `0x555555932438`. `r8` was `0x0` and is now `0x1e0`. `r9` was `0x0` and is now `0x3a074a73a48cab27`. `r10` was `0x1` and is now `0x5000000000000000`. `rip` was `0x555555562c8b` and is now `0x555555562c90`. The instruction is 5 bytes long (`e8 c9 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 61, line 100: `lea rdi, [Form_Count]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c90 <main+192>:    lea    rdi,[rip+0x17f3b1]        # 0x5555556e2048
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c97     <main+199>          gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2048` goes into `rdi`. This is the address of `Form_Count`.
- **Registers:**  `rdi` was `0x555555932438` and is now `0x5555556e2048`. `rip` was `0x555555562c90` and is now `0x555555562c97`. The instruction is 7 bytes long (`48 8d 3d b1 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 61, line 101: `mov esi, [Lump_Count]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x555555562c97 <main+199>:    mov    esi,DWORD PTR [rip+0x39a6e3]        # 0x5555558fd380
(gdb) x/4xb 0x5555558fd380
0x5555558fd380:    0x15    0x23    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x2315             8981                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9d     <main+205>          gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/4xb 0x5555558fd380
0x5555558fd380:    0x15    0x23    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555558fd380`. It copies 4 bytes from the memory at `[Lump_Count]` into `esi`. The number is 8981 (in hex `0x2315`). Before, `esi` held `0x5592e280`. That old number is gone now. The memory at `[Lump_Count]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x55555592e280` and is now `0x2315`. `rip` was `0x555555562c97` and is now `0x555555562c9d`. The instruction is 6 bytes long (`8b 35 e3 a6 39 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555558fd380`: `15 23 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 8981 (in hex `0x2315`).

#### Step 44 of 61, line 102: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c9d <main+205>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x3a074a73a48cab27 4181392639579171623    cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x2315             8981                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2048     93824993861704         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562c9f     <main+207>          gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c9d` and is now `0x555555562c9f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 61, line 103: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562c9f <main+207>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ca4     <main+212>          gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x55555592e` and is now `0x0`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x2315` and is now `0x7fffffffe621`. `rdi` was `0x5555556e2048` and is now `0x7fffffffe5f0`. `r8` was `0x1e0` and is now `0x0`. `r9` was `0x3a074a73a48cab27` and is now `0x0`. `r10` was `0x5000000000000000` and is now `0x1`. `rip` was `0x555555562c9f` and is now `0x555555562ca4`. The instruction is 5 bytes long (`e8 dc 93 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 46 of 61, line 104: `mov rdi, [Map_Name]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562ca4 <main+212>:    mov    rdi,QWORD PTR [rip+0x17f3c5]        # 0x5555556e2070
(gdb) x/8xb 0x5555556e2070
0x5555556e2070:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cab     <main+219>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
(gdb) x/8xb 0x5555556e2070
0x5555556e2070:    0x4d    0x41    0x50    0x30    0x31    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2070`. That is the place that we call `Map_Name`. It copies 8 bytes from the memory at `[Map_Name]` into `rdi`. The number is `0x313050414d`. Before, `rdi` held `0x7fffffffe5f0`. That old number is gone now. The memory at `[Map_Name]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe5f0` and is now `0x313050414d`. `rip` was `0x555555562ca4` and is now `0x555555562cab`. The instruction is 7 bytes long (`48 8b 3d c5 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2070` (`Map_Name`): `4d 41 50 30 31 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x313050414d`.

#### Step 47 of 61, line 105: `call Find_Lump`

*where is it now?*

```text
(gdb) x/i $rip
=> 0x555555562cab <main+219>:    call   0x555555566241 <Find_Lump>
(gdb) nexti
(gdb) info registers
* rax 0x5555558d1c70     93824995892336         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x2315             8981                   ss     0x2b               43
  rcx 0x0                0                    * r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb0     <main+224>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `Find_Lump`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x5555558d1c70`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x13` and is now `0x5555558d1c70`. `r10` was `0x1` and is now `0x2315`. `r11` was `0x0` and is now `0x55555589d380`. `rip` was `0x555555562cab` and is now `0x555555562cb0`. The instruction is 5 bytes long (`e8 91 35 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 61, line 106: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x555555562cb0 <main+224>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x5555558d1c70     93824995892336         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2315             8981                   ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb3     <main+227>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `test` looks at `rax`, which holds `0x5555558d1c70`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cb0` and is now `0x555555562cb3`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 61, line 107: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562cb3 <main+227>:    je     0x555555562cda <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x5555558d1c70     93824995892336         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x2315             8981                   ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cb5     <main+229>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562cb3` and is now `0x555555562cb5`. The instruction is 2 bytes long (`74 25`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 61, line 108: `lea r10, [Lumps]`

*load address of the table*

```text
(gdb) x/i $rip
=> 0x555555562cb5 <main+229>:    lea    r10,[rip+0x33a6c4]        # 0x55555589d380
(gdb) stepi
(gdb) info registers
  rax 0x5555558d1c70     93824995892336         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cbc     <main+236>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555589d380` goes into `r10`.
- **Registers:**  `r10` was `0x2315` and is now `0x55555589d380`. `rip` was `0x555555562cb5` and is now `0x555555562cbc`. The instruction is 7 bytes long (`4c 8d 15 c4 a6 33 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 61, line 109: `sub rax, r10`

*bytes before the entry*

```text
(gdb) x/i $rip
=> 0x555555562cbc <main+236>:    sub    rax,r10
(gdb) stepi
(gdb) info registers
* rax 0x348f0            215280                 r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cbf     <main+239>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `rax` held `0x5555558d1c70`. `r10` holds `0x55555589d380`. The processor calculates 0x5555558d1c70 − 0x55555589d380 = 215280 and puts the result into `rax`.
- **Registers:**  `rax` was `0x5555558d1c70` and is now `0x348f0`. `rip` was `0x555555562cbc` and is now `0x555555562cbf`. The instruction is 3 bytes long (`4c 29 d0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 61, line 110: `xor edx, edx`

*div needs edx*

```text
(gdb) x/i $rip
=> 0x555555562cbf <main+239>:    xor    edx,edx
(gdb) stepi
(gdb) info registers
  rax 0x348f0            215280                 r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x55555589d380     93824995677056         ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cc1     <main+241>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `edx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555562cbf` and is now `0x555555562cc1`. The instruction is 2 bytes long (`31 d2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 61, line 111: `mov r10d, Lump_size`

*load the size of an entry*

```text
(gdb) x/i $rip
=> 0x555555562cc1 <main+241>:    mov    r10d,0x18
(gdb) stepi
(gdb) info registers
  rax 0x348f0            215280                 r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cc7     <main+247>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It puts the number 24 (in hex `0x18`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0x5589d380`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x55555589d380` and is now `0x18`. `rip` was `0x555555562cc1` and is now `0x555555562cc7`. The instruction is 6 bytes long (`41 ba 18 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 61, line 112: `div r10`

*now it is the number of the entry*

```text
(gdb) x/i $rip
=> 0x555555562cc7 <main+247>:    div    r10
(gdb) stepi
(gdb) info registers
* rax 0x230a             8970                   r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cca     <main+250>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** The number to divide stands in `rdx` and `rax` together. That is 215280. It is divided by `r10`, which is 24. Division gives two results: 215280 : 24 = 8970, remainder 0. The result goes into `rax` and the remainder into `rdx`.
- **Registers:**  `rax` was `0x348f0` and is now `0x230a`. `rip` was `0x555555562cc7` and is now `0x555555562cca`. The instruction is 3 bytes long (`49 f7 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** After a division the flags have no meaning. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 61, line 113: `mov esi, eax`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562cca <main+250>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x230a             8970                   r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x230a             8970                   r13 0x1                1                      fs     0x0                0
  rdi 0x313050414d       211263963469           r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562ccc     <main+252>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is 8970 (in hex `0x230a`). Before, `esi` held `0xffffe621` (with a sign that is -6623). That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe621` and is now `0x230a`. `rip` was `0x555555562cca` and is now `0x555555562ccc`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 61, line 114: `lea rdi, [Form_Map]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562ccc <main+252>:    lea    rdi,[rip+0x17f387]        # 0x5555556e205a
(gdb) stepi
(gdb) info registers
  rax 0x230a             8970                   r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x230a             8970                   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e205a     93824993861722         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cd3     <main+259>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e205a` goes into `rdi`. This is the address of `Form_Map`.
- **Registers:**  `rdi` was `0x313050414d` and is now `0x5555556e205a`. `rip` was `0x555555562ccc` and is now `0x555555562cd3`. The instruction is 7 bytes long (`48 8d 3d 87 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 61, line 115: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562cd3 <main+259>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x18               24                     ss     0x2b               43
  rcx 0x0                0                      r11 0x55555589d380     93824995677056         ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x230a             8970                   r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e205a     93824993861722         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cd5     <main+261>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 8970 (in hex `0x230a`).
- **Registers:**  `rax` was `0x230a` and is now `0x0`. `rip` was `0x555555562cd3` and is now `0x555555562cd5`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 61, line 116: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555562cd5 <main+261>:    call   0x55555555c080 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562cda
(gdb) continue
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
* rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cda     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rsi` was `0x230a` and is now `0x7fffffffe621`. `rdi` was `0x5555556e205a` and is now `0x7fffffffe5f0`. `r10` was `0x18` and is now `0x1`. `r11` was `0x55555589d380` and is now `0x0`. `rip` was `0x555555562cd5` and is now `0x555555562cda`. The instruction is 5 bytes long (`e8 a6 93 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 61, line 118: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562cda <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7d0     0x7fffffffe7d0       * rip    0x555555562cdc     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x555555562cda` and is now `0x555555562cdc`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 61, line 119: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562cdc <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7d8     0x7fffffffe7d8       * rip    0x555555562ce0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7d8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7e8:    0x00007fffffffe908    0x00000001ffffe918
0x7fffffffe7f8:    0x0000555555562bd0    0x00007fffffffe830
0x7fffffffe808:    0x00007ffff7ab3eff    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe7d0`. The processor calculates 0x7fffffffe7d0 + 8 = 0x7fffffffe7d8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe7d0` and is now `0x7fffffffe7d8`. `rip` was `0x555555562cdc` and is now `0x555555562ce0`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 61 of 61, line 120: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562ce0 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe908     140737488349448        es     0x0                0
  rsi 0x7fffffffe621     140737488348705        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe5f0     140737488348656        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe880     0x7fffffffe880         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7e0     0x7fffffffe7e0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7e0:    0x0000000000000001    0x00007fffffffe908
0x7fffffffe7f0:    0x00000001ffffe918    0x0000555555562bd0
0x7fffffffe800:    0x00007fffffffe830    0x00007ffff7ab3eff
0x7fffffffe810:    0x0000000000000000    0x9fce1b79cf6c16c3
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe7d8` and is now `0x7fffffffe7e0`. `rip` was `0x555555562ce0` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe7d8`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `header.asm`: the source code

```nasm
;
; FILE: header.asm
;
; DESCRIPTION:
; Reads the header and the directory of a WAD file.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Load_File                                                ; loads a whole file into memory
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Form_Head:
  db        "%.4s with %d lumps, directory at %d", 10, 0        ; first line
Form_Lump:
  db        "%-8.8s  place %5d  size %5d", 10, 0                ; one line for each lump

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows what is in a WAD file.
;
; @details It works with the bytes of the file, without any table.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Load_File                                           ; load all bytes
  test      rax, rax                                            ; is it there?
  jz        .main_Pop_Registers                                 ; branch if not
  mov       rbx, rax                                            ; keep the address
  mov       r12d, [rbx+4]                                       ; load the number of lumps
  mov       r13d, [rbx+8]                                       ; load the place of the directory
  lea       rdi, [Form_Head]                                    ; load address of the line
  mov       rsi, rbx                                            ; the first four letters
  mov       edx, r12d                                           ; load the number
  mov       ecx, r13d                                           ; load the place
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the header
  add       r13, rbx                                            ; address of the first entry
.main_Next:
  lea       rdi, [Form_Lump]                                    ; load address of the line
  lea       rsi, [r13+8]                                        ; load address of the name
  mov       edx, [r13]                                          ; load the place of the lump
  mov       ecx, [r13+4]                                        ; load its size
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the lump
  add       r13, 16                                             ; go to the next entry
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
.main_Pop_Registers:
  xor       eax, eax                                            ; load 0, all is well
  pop       r13                                                 ; pop r13 from the stack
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
| 16       | `extern Load_File`                                        | `Load_File` is not in this file. The linker finds it in another file. |
| 17       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 27       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 28       | `Form_Head:`                                              | A name for the memory that follows. In the code, `Form_Head` is the address of its first byte, and `[Form_Head]` is what lies there. |
| 29       | `db "%.4s with %d lumps, directory at %d", 10, 0`         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `Form_Lump:`                                              | A name for the memory that follows. In the code, `Form_Lump` is the address of its first byte, and `[Form_Lump]` is what lies there. |
| 31       | `db "%-8.8s place %5d size %5d", 10, 0`                   | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                                   | The function `main` begins here. What it does: Shows what is in a WAD file. |
| 48       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `call Load_File`                                          | It calls the function `Load_File`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_File`. When `Load_File` is done, its `ret` comes back to the next line. What `Load_File` does: Loads a whole file into memory. |
| 54       | `test rax, rax`                                           | It looks at `rax` without changing it. ZF becomes 1 if `rax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 55       | `jz .main_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 56       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 57       | `mov r12d, [rbx+4]`                                       | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 58       | `mov r13d, [rbx+8]`                                       | It goes to the memory at the address in `rbx` plus 8, reads 4 bytes and copies them into `r13d`. The memory keeps its number. The old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 59       | `lea rdi, [Form_Head]`                                    | It works out the address of `Form_Head` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `mov rsi, rbx`                                            | It copies the number in `rbx` into `rsi`. `rbx` keeps its number, the old number in `rsi` is gone. No flag changes. |
| 61       | `mov edx, r12d`                                           | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 62       | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `add r13, rbx`                                            | It adds the number in `rbx` to `r13` (8 bytes). The sum stays in `r13`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 66       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 67       | `lea rdi, [Form_Lump]`                                    | It works out the address of `Form_Lump` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `lea rsi, [r13+8]`                                        | It works out the address in `r13` plus 8 and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov edx, [r13]`                                          | It goes to the memory at the address in `r13`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 70       | `mov ecx, [r13+4]`                                        | It goes to the memory at the address in `r13` plus 4, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `add r13, 16`                                             | It adds the number 16 to `r13` (8 bytes). The sum stays in `r13`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 74       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 75       | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 76       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 77       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 78       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 79       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 80       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 81       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 87       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `header` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK077
$ ../engine/build.sh header
Built: header
$ gdb -q ./header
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
$ ./step.sh 77 header
```

#### Step 1 of 121, line 49: `push rbx`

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

#### Step 2 of 121, line 50: `push r12`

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

#### Step 3 of 121, line 51: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bd5     <main+5>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe868` becomes `0x7fffffffe860`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe868` and is now `0x7fffffffe860`. `rip` was `0x555555562bd3` and is now `0x555555562bd5`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe860`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 121, line 52: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bd5 <main+5>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9b8     140737488349624        r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x7fffffffe9a8     140737488349608        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bdc     <main+12>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd5` and is now `0x555555562bdc`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 121, line 53: `call Load_File`

*load all bytes*

```text
(gdb) x/i $rip
=> 0x555555562bdc <main+12>:    call   0x555555565ff0 <Load_File>
(gdb) nexti
(gdb) info registers
* rax 0x55555592f290     93824996274832       * r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x0                0                    * r10 0x1e1              481                    ss     0x2b               43
* rcx 0x55555592e        22906493230          * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe9a8     140737488349608        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x55555592e0a0     93824996270240         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be1     <main+17>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `Load_File`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x55555592f290`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x55555592f290`. `rcx` was `0x5555556e0d58` and is now `0x55555592e`. `rdx` was `0x7fffffffe9b8` and is now `0xf`. `rsi` was `0x7fffffffe9a8` and is now `0x55555592e280`. `rdi` was `0x5555556e2010` and is now `0x55555592e0a0`. `r8` was `0x7ffff7c12680` and is now `0x1e0`. `r9` was `0x7ffff7c13fa0` and is now `0x635141dfcacf2bb7`. `r10` was `0x0` and is now `0x1e1`. `r11` was `0x7ffff7aa6ee0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562bdc` and is now `0x555555562be1`. The instruction is 5 bytes long (`e8 0f 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 121, line 54: `test rax, rax`

*is it there?*

```text
(gdb) x/i $rip
=> 0x555555562be1 <main+17>:    test   rax,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x0                0                      r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592e0a0     93824996270240         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be4     <main+20>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `test` looks at `rax`, which holds `0x55555592f290`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562be1` and is now `0x555555562be4`. The instruction is 3 bytes long (`48 85 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 121, line 55: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562be4 <main+20>:    je     0x555555562c2e <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x0                0                      r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592e0a0     93824996270240         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be6     <main+22>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562be6`. The instruction is 2 bytes long (`74 48`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 121, line 56: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555562be6 <main+22>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
* rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9a8     140737488349608        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592e0a0     93824996270240         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562be9     <main+25>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x55555592f290`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x55555592f290`. `rip` was `0x555555562be6` and is now `0x555555562be9`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 121, line 57: `mov r12d, [rbx+4]`

*load the number of lumps*

```text
(gdb) x/i $rip
=> 0x555555562be9 <main+25>:    mov    r12d,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x55555592f294
0x55555592f294:    0x0b    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                   * r12 0xb                11                     es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592e0a0     93824996270240         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bed     <main+29>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592f294
0x55555592f294:    0x0b    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555592f290`. It calculates `rbx+0x4` and gets `0x55555592f294`. It copies 4 bytes from the memory at `[rbx+4]` into `r12d`. The number is 11 (in hex `0xb`). Before, `r12d` held `0xffffe9a8` (with a sign that is -5720). That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe9a8` and is now `0xb`. `rip` was `0x555555562be9` and is now `0x555555562bed`. The instruction is 4 bytes long (`44 8b 63 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592f294`: `0b 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 11 (in hex `0xb`).

#### Step 10 of 121, line 58: `mov r13d, [rbx+8]`

*load the place of the directory*

```text
(gdb) x/i $rip
=> 0x555555562bed <main+29>:    mov    r13d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555592f298
0x55555592f298:    0xe8    0x1d    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                     r12 0xb                11                     es     0x0                0
  rsi 0x55555592e280     93824996270720       * r13 0x1de8             7656                   fs     0x0                0
  rdi 0x55555592e0a0     93824996270240         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf1     <main+33>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555592f298
0x55555592f298:    0xe8    0x1d    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x55555592f290`. It calculates `rbx+0x8` and gets `0x55555592f298`. It copies 4 bytes from the memory at `[rbx+8]` into `r13d`. The number is 7656 (in hex `0x1de8`). Before, `r13d` held `1`. That old number is gone now. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x1de8`. `rip` was `0x555555562bed` and is now `0x555555562bf1`. The instruction is 4 bytes long (`44 8b 6b 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555592f298`: `e8 1d 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 7656 (in hex `0x1de8`).

#### Step 11 of 121, line 59: `lea rdi, [Form_Head]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main+33>:    lea    rdi,[rip+0x17f429]        # 0x5555556e2021
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                     r12 0xb                11                     es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1de8             7656                   fs     0x0                0
* rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bf8     <main+40>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2021` goes into `rdi`. This is the address of `Form_Head`.
- **Registers:**  `rdi` was `0x55555592e0a0` and is now `0x5555556e2021`. `rip` was `0x555555562bf1` and is now `0x555555562bf8`. The instruction is 7 bytes long (`48 8d 3d 29 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 121, line 60: `mov rsi, rbx`

*the first four letters*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <main+40>:    mov    rsi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xf                15                     r12 0xb                11                     es     0x0                0
* rsi 0x55555592f290     93824996274832         r13 0x1de8             7656                   fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bfb     <main+43>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 8 bytes from `rbx` into `rsi`. The number is `0x55555592f290`. Before, `rsi` held `0x55555592e280`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rsi` was `0x55555592e280` and is now `0x55555592f290`. `rip` was `0x555555562bf8` and is now `0x555555562bfb`. The instruction is 3 bytes long (`48 89 de`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 121, line 61: `mov edx, r12d`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555562bfb <main+43>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0xb                11                     r12 0xb                11                     es     0x0                0
  rsi 0x55555592f290     93824996274832         r13 0x1de8             7656                   fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562bfe     <main+46>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is 11 (in hex `0xb`). Before, `edx` held 15 (in hex `0xf`). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0xf` and is now `0xb`. `rip` was `0x555555562bfb` and is now `0x555555562bfe`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 121, line 62: `mov ecx, r13d`

*load the place*

```text
(gdb) x/i $rip
=> 0x555555562bfe <main+46>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x55555592f290     93824996274832         r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
* rcx 0x1de8             7656                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xb                11                     r12 0xb                11                     es     0x0                0
  rsi 0x55555592f290     93824996274832         r13 0x1de8             7656                   fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c01     <main+49>           gs_base 0x0                0
  r8  0x1e0              480                    eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is 7656 (in hex `0x1de8`). Before, `ecx` held `0x5555592e`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x55555592e` and is now `0x1de8`. `rip` was `0x555555562bfe` and is now `0x555555562c01`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 121, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c01 <main+49>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x635141dfcacf2bb7 7156573712304516023    cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1e1              481                    ss     0x2b               43
  rcx 0x1de8             7656                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xb                11                     r12 0xb                11                     es     0x0                0
  rsi 0x55555592f290     93824996274832         r13 0x1de8             7656                   fs     0x0                0
  rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c03     <main+51>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x5592f290`.
- **Registers:**  `rax` was `0x55555592f290` and is now `0x0`. `rip` was `0x555555562c01` and is now `0x555555562c03`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 121, line 64: `call printf wrt ..plt`

*show the header*

```text
(gdb) x/i $rip
=> 0x555555562c03 <main+51>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x26               38                   * r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0xb                11                     es     0x0                0
* rsi 0x7fffffffe6b0     140737488348848        r13 0x1de8             7656                   fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c08     <main+56>           gs_base 0x0                0
* r8  0x26               38                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x1de8` and is now `0x0`. `rdx` was `0xb` and is now `0x0`. `rsi` was `0x55555592f290` and is now `0x7fffffffe6b0`. `rdi` was `0x5555556e2021` and is now `0x7fffffffe680`. `r8` was `0x1e0` and is now `0x26`. `r9` was `0x635141dfcacf2bb7` and is now `0x0`. `r10` was `0x1e1` and is now `0x1010`. `rip` was `0x555555562c03` and is now `0x555555562c08`. The instruction is 5 bytes long (`e8 78 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 121, line 65: `add r13, rbx`

*address of the first entry*

```text
(gdb) x/i $rip
=> 0x555555562c08 <main+56>:    add    r13,rbx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848      * r13 0x555555931078     93824996282488         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held 7656 (in hex `0x1de8`). `rbx` holds `0x55555592f290`. The processor calculates 7656 + 0x55555592f290 = 0x555555931078 and puts the result into `r13`.
- **Registers:**  `r13` was `0x1de8` and is now `0x555555931078`. `rip` was `0x555555562c08` and is now `0x555555562c0b`. The instruction is 3 bytes long (`49 01 dd`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
  rsi 0x7fffffffe6b0     140737488348848        r13 0x555555931078     93824996282488         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
* rsi 0x555555931080     93824996282496         r13 0x555555931078     93824996282488         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x555555931078`. The result `0x555555931080` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b0` and is now `0x555555931080`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x555555931078
0x555555931078:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0xc                12                     r12 0xb                11                     es     0x0                0
  rsi 0x555555931080     93824996282496         r13 0x555555931078     93824996282488         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x555555931078
0x555555931078:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931078`. It calculates `r13+0x0` and gets `0x555555931078`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 12 (in hex `0xc`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555931078`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 21 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x55555593107c
0x55555593107c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xc                12                     r12 0xb                11                     es     0x0                0
  rsi 0x555555931080     93824996282496         r13 0x555555931078     93824996282488         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555593107c
0x55555593107c:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931078`. It calculates `r13+0x4` and gets `0x55555593107c`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593107c`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 22 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0xc                12                     r12 0xb                11                     es     0x0                0
  rsi 0x555555931080     93824996282496         r13 0x555555931078     93824996282488         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xb                11                     es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931078     93824996282488         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rdx` was `0xc` and is now `0x0`. `rsi` was `0x555555931080` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `r8` was `0x26` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7c12ac0` and is now `0x0`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xb                11                     es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x555555931078`. The processor calculates 0x555555931078 + 16 = 0x555555931088 and puts the result into `r13`.
- **Registers:**  `r13` was `0x555555931078` and is now `0x555555931088`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held 11 (in hex `0xb`). `dec` subtracts 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `r12` was `0xb` and is now `0xa`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931088     93824996282504         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
* rsi 0x555555931090     93824996282512         r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x555555931088`. The result `0x555555931090` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x555555931090`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x555555931088
0x555555931088:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xc                12                     r12 0xa                10                     es     0x0                0
  rsi 0x555555931090     93824996282512         r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x555555931088
0x555555931088:    0x0c    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931088`. It calculates `r13+0x0` and gets `0x555555931088`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 12 (in hex `0xc`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555931088`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 30 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x55555593108c
0x55555593108c:    0xd2    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0xd2               210                    r11 0x0                0                      ds     0x0                0
  rdx 0xc                12                     r12 0xa                10                     es     0x0                0
  rsi 0x555555931090     93824996282512         r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555593108c
0x55555593108c:    0xd2    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931088`. It calculates `r13+0x4` and gets `0x55555593108c`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 210 (in hex `0xd2`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xd2`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593108c`: `d2 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 210 (in hex `0xd2`).

#### Step 31 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0xd2               210                    r11 0x0                0                      ds     0x0                0
  rdx 0xc                12                     r12 0xa                10                     es     0x0                0
  rsi 0x555555931090     93824996282512         r13 0x555555931088     93824996282504         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0xa                10                     es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931088     93824996282504         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0xd2` and is now `0x0`. `rdx` was `0xc` and is now `0x0`. `rsi` was `0x555555931090` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xa                10                     es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x555555931088`. The processor calculates 0x555555931088 + 16 = 0x555555931098 and puts the result into `r13`.
- **Registers:**  `r13` was `0x555555931088` and is now `0x555555931098`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held 10 (in hex `0xa`). `dec` subtracts 1, and now it holds `9`.
- **Registers:**  `r12` was `0xa` and is now `0x9`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931098     93824996282520         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
* rsi 0x5555559310a0     93824996282528         r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x555555931098`. The result `0x5555559310a0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x5555559310a0`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x555555931098
0x555555931098:    0xde    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xde               222                    r12 0x9                9                      es     0x0                0
  rsi 0x5555559310a0     93824996282528         r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x555555931098
0x555555931098:    0xde    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931098`. It calculates `r13+0x0` and gets `0x555555931098`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 222 (in hex `0xde`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xde`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555931098`: `de 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 222 (in hex `0xde`).

#### Step 39 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x55555593109c
0x55555593109c:    0x1a    0x04    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x41a              1050                   r11 0x0                0                      ds     0x0                0
  rdx 0xde               222                    r12 0x9                9                      es     0x0                0
  rsi 0x5555559310a0     93824996282528         r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555593109c
0x55555593109c:    0x1a    0x04    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931098`. It calculates `r13+0x4` and gets `0x55555593109c`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 1050 (in hex `0x41a`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x41a`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593109c`: `1a 04 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1050 (in hex `0x41a`).

#### Step 40 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x41a              1050                   r11 0x0                0                      ds     0x0                0
  rdx 0xde               222                    r12 0x9                9                      es     0x0                0
  rsi 0x5555559310a0     93824996282528         r13 0x555555931098     93824996282520         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x9                9                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931098     93824996282520         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x41a` and is now `0x0`. `rdx` was `0xde` and is now `0x0`. `rsi` was `0x5555559310a0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 42 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x9                9                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x555555931098`. The processor calculates 0x555555931098 + 16 = 0x5555559310a8 and puts the result into `r13`.
- **Registers:**  `r13` was `0x555555931098` and is now `0x5555559310a8`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `9`. `dec` subtracts 1, and now it holds `8`.
- **Registers:**  `r12` was `0x9` and is now `0x8`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310a8     93824996282536         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
* rsi 0x5555559310b0     93824996282544         r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x5555559310a8`. The result `0x5555559310b0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x5555559310b0`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x5555559310a8
0x5555559310a8:    0xf8    0x04    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x4f8              1272                   r12 0x8                8                      es     0x0                0
  rsi 0x5555559310b0     93824996282544         r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310a8
0x5555559310a8:    0xf8    0x04    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310a8`. It calculates `r13+0x0` and gets `0x5555559310a8`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 1272 (in hex `0x4f8`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4f8`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310a8`: `f8 04 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1272 (in hex `0x4f8`).

#### Step 48 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x5555559310ac
0x5555559310ac:    0x42    0x09    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x942              2370                   r11 0x0                0                      ds     0x0                0
  rdx 0x4f8              1272                   r12 0x8                8                      es     0x0                0
  rsi 0x5555559310b0     93824996282544         r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310ac
0x5555559310ac:    0x42    0x09    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310a8`. It calculates `r13+0x4` and gets `0x5555559310ac`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 2370 (in hex `0x942`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x942`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310ac`: `42 09 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 2370 (in hex `0x942`).

#### Step 49 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x942              2370                   r11 0x0                0                      ds     0x0                0
  rdx 0x4f8              1272                   r12 0x8                8                      es     0x0                0
  rsi 0x5555559310b0     93824996282544         r13 0x5555559310a8     93824996282536         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x8                8                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310a8     93824996282536         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x942` and is now `0x0`. `rdx` was `0x4f8` and is now `0x0`. `rsi` was `0x5555559310b0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x8                8                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x5555559310a8`. The processor calculates 0x5555559310a8 + 16 = 0x5555559310b8 and puts the result into `r13`.
- **Registers:**  `r13` was `0x5555559310a8` and is now `0x5555559310b8`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `8`. `dec` subtracts 1, and now it holds `7`.
- **Registers:**  `r12` was `0x8` and is now `0x7`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310b8     93824996282552         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
* rsi 0x5555559310c0     93824996282560         r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x5555559310b8`. The result `0x5555559310c0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x5555559310c0`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x5555559310b8
0x5555559310b8:    0x3a    0x0e    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xe3a              3642                   r12 0x7                7                      es     0x0                0
  rsi 0x5555559310c0     93824996282560         r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310b8
0x5555559310b8:    0x3a    0x0e    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310b8`. It calculates `r13+0x0` and gets `0x5555559310b8`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 3642 (in hex `0xe3a`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xe3a`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310b8`: `3a 0e 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3642 (in hex `0xe3a`).

#### Step 57 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x5555559310bc
0x5555559310bc:    0x3c    0x01    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x13c              316                    r11 0x0                0                      ds     0x0                0
  rdx 0xe3a              3642                   r12 0x7                7                      es     0x0                0
  rsi 0x5555559310c0     93824996282560         r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310bc
0x5555559310bc:    0x3c    0x01    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310b8`. It calculates `r13+0x4` and gets `0x5555559310bc`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 316 (in hex `0x13c`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x13c`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310bc`: `3c 01 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 316 (in hex `0x13c`).

#### Step 58 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x13c              316                    r11 0x0                0                      ds     0x0                0
  rdx 0xe3a              3642                   r12 0x7                7                      es     0x0                0
  rsi 0x5555559310c0     93824996282560         r13 0x5555559310b8     93824996282552         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7                7                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310b8     93824996282552         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x13c` and is now `0x0`. `rdx` was `0xe3a` and is now `0x0`. `rsi` was `0x5555559310c0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 60 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7                7                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x5555559310b8`. The processor calculates 0x5555559310b8 + 16 = 0x5555559310c8 and puts the result into `r13`.
- **Registers:**  `r13` was `0x5555559310b8` and is now `0x5555559310c8`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `7`. `dec` subtracts 1, and now it holds `6`.
- **Registers:**  `r12` was `0x7` and is now `0x6`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310c8     93824996282568         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x5555559310d0     93824996282576         r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x5555559310c8`. The result `0x5555559310d0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x5555559310d0`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x5555559310c8
0x5555559310c8:    0x76    0x0f    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xf76              3958                   r12 0x6                6                      es     0x0                0
  rsi 0x5555559310d0     93824996282576         r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310c8
0x5555559310c8:    0x76    0x0f    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310c8`. It calculates `r13+0x0` and gets `0x5555559310c8`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 3958 (in hex `0xf76`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xf76`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310c8`: `76 0f 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 3958 (in hex `0xf76`).

#### Step 66 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x5555559310cc
0x5555559310cc:    0x7c    0x05    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x57c              1404                   r11 0x0                0                      ds     0x0                0
  rdx 0xf76              3958                   r12 0x6                6                      es     0x0                0
  rsi 0x5555559310d0     93824996282576         r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310cc
0x5555559310cc:    0x7c    0x05    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310c8`. It calculates `r13+0x4` and gets `0x5555559310cc`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 1404 (in hex `0x57c`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x57c`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310cc`: `7c 05 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 1404 (in hex `0x57c`).

#### Step 67 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x57c              1404                   r11 0x0                0                      ds     0x0                0
  rdx 0xf76              3958                   r12 0x6                6                      es     0x0                0
  rsi 0x5555559310d0     93824996282576         r13 0x5555559310c8     93824996282568         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x6                6                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310c8     93824996282568         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x57c` and is now `0x0`. `rdx` was `0xf76` and is now `0x0`. `rsi` was `0x5555559310d0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 69 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x6                6                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x5555559310c8`. The processor calculates 0x5555559310c8 + 16 = 0x5555559310d8 and puts the result into `r13`.
- **Registers:**  `r13` was `0x5555559310c8` and is now `0x5555559310d8`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `6`. `dec` subtracts 1, and now it holds `5`.
- **Registers:**  `r12` was `0x6` and is now `0x5`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310d8     93824996282584         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x5555559310e0     93824996282592         r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x5555559310d8`. The result `0x5555559310e0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x5555559310e0`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x5555559310d8
0x5555559310d8:    0xf2    0x14    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x14f2             5362                   r12 0x5                5                      es     0x0                0
  rsi 0x5555559310e0     93824996282592         r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310d8
0x5555559310d8:    0xf2    0x14    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310d8`. It calculates `r13+0x0` and gets `0x5555559310d8`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 5362 (in hex `0x14f2`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x14f2`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310d8`: `f2 14 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 5362 (in hex `0x14f2`).

#### Step 75 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x5555559310dc
0x5555559310dc:    0x88    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x88               136                    r11 0x0                0                      ds     0x0                0
  rdx 0x14f2             5362                   r12 0x5                5                      es     0x0                0
  rsi 0x5555559310e0     93824996282592         r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310dc
0x5555559310dc:    0x88    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310d8`. It calculates `r13+0x4` and gets `0x5555559310dc`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 136 (in hex `0x88`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x88`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310dc`: `88 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 136 (in hex `0x88`).

#### Step 76 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x88               136                    r11 0x0                0                      ds     0x0                0
  rdx 0x14f2             5362                   r12 0x5                5                      es     0x0                0
  rsi 0x5555559310e0     93824996282592         r13 0x5555559310d8     93824996282584         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310d8     93824996282584         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x88` and is now `0x0`. `rdx` was `0x14f2` and is now `0x0`. `rsi` was `0x5555559310e0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x5555559310d8`. The processor calculates 0x5555559310d8 + 16 = 0x5555559310e8 and puts the result into `r13`.
- **Registers:**  `r13` was `0x5555559310d8` and is now `0x5555559310e8`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310e8     93824996282600         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x5555559310f0     93824996282608         r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x5555559310e8`. The result `0x5555559310f0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x5555559310f0`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x5555559310e8
0x5555559310e8:    0x7a    0x15    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x157a             5498                   r12 0x4                4                      es     0x0                0
  rsi 0x5555559310f0     93824996282608         r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310e8
0x5555559310e8:    0x7a    0x15    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310e8`. It calculates `r13+0x0` and gets `0x5555559310e8`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 5498 (in hex `0x157a`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x157a`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310e8`: `7a 15 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 5498 (in hex `0x157a`).

#### Step 84 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x5555559310ec
0x5555559310ec:    0x9c    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x39c              924                    r11 0x0                0                      ds     0x0                0
  rdx 0x157a             5498                   r12 0x4                4                      es     0x0                0
  rsi 0x5555559310f0     93824996282608         r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310ec
0x5555559310ec:    0x9c    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310e8`. It calculates `r13+0x4` and gets `0x5555559310ec`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 924 (in hex `0x39c`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x39c`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310ec`: `9c 03 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 924 (in hex `0x39c`).

#### Step 85 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x39c              924                    r11 0x0                0                      ds     0x0                0
  rdx 0x157a             5498                   r12 0x4                4                      es     0x0                0
  rsi 0x5555559310f0     93824996282608         r13 0x5555559310e8     93824996282600         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310e8     93824996282600         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x39c` and is now `0x0`. `rdx` was `0x157a` and is now `0x0`. `rsi` was `0x5555559310f0` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 87 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x5555559310e8`. The processor calculates 0x5555559310e8 + 16 = 0x5555559310f8 and puts the result into `r13`.
- **Registers:**  `r13` was `0x5555559310e8` and is now `0x5555559310f8`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310f8     93824996282616         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x555555931100     93824996282624         r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x5555559310f8`. The result `0x555555931100` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x555555931100`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x5555559310f8
0x5555559310f8:    0x16    0x19    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1916             6422                   r12 0x3                3                      es     0x0                0
  rsi 0x555555931100     93824996282624         r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310f8
0x5555559310f8:    0x16    0x19    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310f8`. It calculates `r13+0x0` and gets `0x5555559310f8`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 6422 (in hex `0x1916`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1916`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310f8`: `16 19 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6422 (in hex `0x1916`).

#### Step 93 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x5555559310fc
0x5555559310fc:    0xa0    0x01    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x1a0              416                    r11 0x0                0                      ds     0x0                0
  rdx 0x1916             6422                   r12 0x3                3                      es     0x0                0
  rsi 0x555555931100     93824996282624         r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x5555559310fc
0x5555559310fc:    0xa0    0x01    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x5555559310f8`. It calculates `r13+0x4` and gets `0x5555559310fc`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 416 (in hex `0x1a0`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1a0`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555559310fc`: `a0 01 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 416 (in hex `0x1a0`).

#### Step 94 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x1a0              416                    r11 0x0                0                      ds     0x0                0
  rdx 0x1916             6422                   r12 0x3                3                      es     0x0                0
  rsi 0x555555931100     93824996282624         r13 0x5555559310f8     93824996282616         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x5555559310f8     93824996282616         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x1a0` and is now `0x0`. `rdx` was `0x1916` and is now `0x0`. `rsi` was `0x555555931100` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 96 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x5555559310f8`. The processor calculates 0x5555559310f8 + 16 = 0x555555931108 and puts the result into `r13`.
- **Registers:**  `r13` was `0x5555559310f8` and is now `0x555555931108`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 97 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 99 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931108     93824996282632         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x555555931110     93824996282640         r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x555555931108`. The result `0x555555931110` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x555555931110`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x555555931108
0x555555931108:    0xb6    0x1a    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1ab6             6838                   r12 0x2                2                      es     0x0                0
  rsi 0x555555931110     93824996282640         r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x555555931108
0x555555931108:    0xb6    0x1a    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931108`. It calculates `r13+0x0` and gets `0x555555931108`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 6838 (in hex `0x1ab6`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1ab6`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555931108`: `b6 1a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6838 (in hex `0x1ab6`).

#### Step 102 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x55555593110c
0x55555593110c:    0x20    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x20               32                     r11 0x0                0                      ds     0x0                0
  rdx 0x1ab6             6838                   r12 0x2                2                      es     0x0                0
  rsi 0x555555931110     93824996282640         r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555593110c
0x55555593110c:    0x20    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931108`. It calculates `r13+0x4` and gets `0x55555593110c`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 32 (in hex `0x20`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x20`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593110c`: `20 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 32 (in hex `0x20`).

#### Step 103 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x20               32                     r11 0x0                0                      ds     0x0                0
  rdx 0x1ab6             6838                   r12 0x2                2                      es     0x0                0
  rsi 0x555555931110     93824996282640         r13 0x555555931108     93824996282632         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931108     93824996282632         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x20` and is now `0x0`. `rdx` was `0x1ab6` and is now `0x0`. `rsi` was `0x555555931110` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 105 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x555555931108`. The processor calculates 0x555555931108 + 16 = 0x555555931118 and puts the result into `r13`.
- **Registers:**  `r13` was `0x555555931108` and is now `0x555555931118`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 107 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c0b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c0b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 121, line 67: `lea rdi, [Form_Lump]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c0b <main.main_Next>:    lea    rdi,[rip+0x17f434]        # 0x5555556e2046
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931118     93824996282648         fs     0x0                0
* rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c12     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2046` goes into `rdi`. This is the address of `Form_Lump`.
- **Registers:**  `rdi` was `0x7fffffffe680` and is now `0x5555556e2046`. `rip` was `0x555555562c0b` and is now `0x555555562c12`. The instruction is 7 bytes long (`48 8d 3d 34 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 121, line 68: `lea rsi, [r13+8]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c12 <main.main_Next+7>:    lea    rsi,[r13+0x8]
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x555555931120     93824996282656         r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c16     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r13` holds `0x555555931118`. The result `0x555555931120` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6b1` and is now `0x555555931120`. `rip` was `0x555555562c12` and is now `0x555555562c16`. The instruction is 4 bytes long (`49 8d 75 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 121, line 69: `mov edx, [r13]`

*load the place of the lump*

```text
(gdb) x/i $rip
=> 0x555555562c16 <main.main_Next+11>:    mov    edx,DWORD PTR [r13+0x0]
(gdb) x/4xb 0x555555931118
0x555555931118:    0xd6    0x1a    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x1ad6             6870                   r12 0x1                1                      es     0x0                0
  rsi 0x555555931120     93824996282656         r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1a     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x555555931118
0x555555931118:    0xd6    0x1a    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931118`. It calculates `r13+0x0` and gets `0x555555931118`. It copies 4 bytes from the memory at `[r13]` into `edx`. The number is 6870 (in hex `0x1ad6`). Before, `edx` held `0`. That old number is gone now. The memory at `[r13]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x1ad6`. `rip` was `0x555555562c16` and is now `0x555555562c1a`. The instruction is 4 bytes long (`41 8b 55 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555931118`: `d6 1a 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 6870 (in hex `0x1ad6`).

#### Step 111 of 121, line 70: `mov ecx, [r13+4]`

*load its size*

```text
(gdb) x/i $rip
=> 0x555555562c1a <main.main_Next+15>:    mov    ecx,DWORD PTR [r13+0x4]
(gdb) x/4xb 0x55555593111c
0x55555593111c:    0x12    0x03    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x312              786                    r11 0x0                0                      ds     0x0                0
  rdx 0x1ad6             6870                   r12 0x1                1                      es     0x0                0
  rsi 0x555555931120     93824996282656         r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c1e     <main.main_Next+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
(gdb) x/4xb 0x55555593111c
0x55555593111c:    0x12    0x03    0x00    0x00
```

- **What:** First the processor works out the address. `r13` holds `0x555555931118`. It calculates `r13+0x4` and gets `0x55555593111c`. It copies 4 bytes from the memory at `[r13+4]` into `ecx`. The number is 786 (in hex `0x312`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r13+4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x312`. `rip` was `0x555555562c1a` and is now `0x555555562c1e`. The instruction is 4 bytes long (`41 8b 4d 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555593111c`: `12 03 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 786 (in hex `0x312`).

#### Step 112 of 121, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c1e <main.main_Next+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x312              786                    r11 0x0                0                      ds     0x0                0
  rdx 0x1ad6             6870                   r12 0x1                1                      es     0x0                0
  rsi 0x555555931120     93824996282656         r13 0x555555931118     93824996282648         fs     0x0                0
  rdi 0x5555556e2046     93824993861702         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c20     <main.main_Next+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c1e` and is now `0x555555562c20`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 113 of 121, line 72: `call printf wrt ..plt`

*show the lump*

```text
(gdb) x/i $rip
=> 0x555555562c20 <main.main_Next+21>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931118     93824996282648         fs     0x0                0
* rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c25     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 34 (in hex `0x22`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x22`. `rcx` was `0x312` and is now `0x0`. `rdx` was `0x1ad6` and is now `0x0`. `rsi` was `0x555555931120` and is now `0x7fffffffe6b1`. `rdi` was `0x5555556e2046` and is now `0x7fffffffe680`. `rip` was `0x555555562c20` and is now `0x555555562c25`. The instruction is 5 bytes long (`e8 5b 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 114 of 121, line 73: `add r13, 16`

*go to the next entry*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Next+26>:    add    r13,0x10
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x555555931128     93824996282664         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c29     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r13` held `0x555555931118`. The processor calculates 0x555555931118 + 16 = 0x555555931128 and puts the result into `r13`.
- **Registers:**  `r13` was `0x555555931118` and is now `0x555555931128`. `rip` was `0x555555562c25` and is now `0x555555562c29`. The instruction is 4 bytes long (`49 83 c5 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 115 of 121, line 74: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c29 <main.main_Next+30>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931128     93824996282664         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2c     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555562c29` and is now `0x555555562c2c`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 121, line 75: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c2c <main.main_Next+33>:    jne    0x555555562c0b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x22               34                     r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931128     93824996282664         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c2e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c2c` and is now `0x555555562c2e`. The instruction is 2 bytes long (`75 dd`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 121, line 77: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c2e <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849        r13 0x555555931128     93824996282664         fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe860     0x7fffffffe860       * rip    0x555555562c30     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe860:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe870:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe880:    0x0000000000000001    0x00007fffffffe9a8
0x7fffffffe890:    0x00000001ffffe9b8    0x0000555555562bd0
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 34 (in hex `0x22`).
- **Registers:**  `rax` was `0x22` and is now `0x0`. `rip` was `0x555555562c2e` and is now `0x555555562c30`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 121, line 78: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c30 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x55555592f290     93824996274832         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6b1     140737488348849      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe680     140737488348800        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe920     0x7fffffffe920         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe868     0x7fffffffe868       * rip    0x555555562c32     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe868:    0x00007fffffffe9a8    0x0000000000000000
0x7fffffffe878:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe888:    0x00007fffffffe9a8    0x00000001ffffe9b8
0x7fffffffe898:    0x0000555555562bd0    0x00007fffffffe8d0
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe860` becomes `0x7fffffffe868`.
- **Registers:**  `rsp` was `0x7fffffffe860` and is now `0x7fffffffe868`. `r13` was `0x555555931128` and is now `0x1`. `rip` was `0x555555562c30` and is now `0x555555562c32`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe860`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

**This page shows the steps 1 to 118 of the 121 steps of `header`.** You find all of them in the extra book [54-wad.pdf](../textbook/steps/54-wad.pdf).

---

## More Programs

The extra book [54-wad.pdf](../textbook/steps/54-wad.pdf) shows the steps of the other programs of this chapter, too: `broken` (16), `fixed` (21), `kinds` (97), `largest` (34), `make` (30).

[Back to Week 77](WEEK077.md)
