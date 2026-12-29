# Week 78a: Every Line and Every Step in GDB

This is the second notebook of [Week 78](WEEK078.md), *The Map: Vertexes, Linedefs, Sidedefs, Sectors and Things*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `lists.asm`: the source code

```nasm
;
; FILE: lists.asm
;
; DESCRIPTION:
; Counts what is on a map.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Load_Map                                                 ; loads all lists of a map
extern printf                                                   ; writes text on the screen
extern Vertex_List                                              ; all corners of the map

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
  db        "%-8.8s %4d", 10, 0                                 ; name and number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows how long each list of the map is.
;
; @details The five lists lie one behind the other.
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
  test      eax, eax                                            ; did it work?
  jz        .main_Pop_Registers                                 ; branch if not
  lea       rbx, [Vertex_List]                                  ; begin with the first list
  mov       r12d, 5                                             ; there are five lists
.main_Next:
  lea       rdi, [Form]                                         ; load address of the line
  lea       rsi, [rbx+List.name]                                ; load address of the name
  mov       edx, [rbx+List.count]                               ; load the number of entries
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show the line
  add       rbx, List_size                                      ; go to the next list
  dec       r12d                                                ; one less to do
  jnz       .main_Next                                          ; repeat for all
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
| 17       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 18       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 19       | `extern Vertex_List`                                      | `Vertex_List` is not in this file. The linker finds it in a library. |
| 21       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 27       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 28       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 29       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 30       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 31       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 32       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 33       | `db "%-8.8s %4d", 10, 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 49       | `main:`                                                   | The function `main` begins here. What it does: Shows how long each list of the map is. |
| 50       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 51       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 53       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 54       | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 56       | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 58       | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 59       | `jz .main_Pop_Registers`                                  | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 60       | `lea rbx, [Vertex_List]`                                  | It works out the address of `Vertex_List` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov r12d, 5`                                             | It puts the number 5 into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 62       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 63       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `lea rsi, [rbx+List.name]`                                | It works out the address in `rbx` plus the distance of the field `List.name` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `mov edx, [rbx+List.count]`                               | It goes to the memory at the address in `rbx` plus the distance of the field `List.count`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `add rbx, List_size`                                      | It adds the number `List_size` (the bytes of one whole `List`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 69       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 70       | `jnz .main_Next`                                          | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 71       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 72       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 73       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 74       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `lists` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK078
$ ../engine/build.sh lists
Built: lists
$ gdb -q ./lists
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
$ ./step.sh 78 lists
```

#### Step 1 of 56, line 51: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562bd1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe898` becomes `0x7fffffffe890`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe890`. `rip` was `0x555555562bd0` and is now `0x555555562bd1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe890`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 56, line 52: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd1 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x555555562bd3     <main+3>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001ffffe9d8
0x7fffffffe8b8:    0x0000555555562bd0    0x00007fffffffe8f0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe890` becomes `0x7fffffffe888`. Then the number `0x7fffffffe9c8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe890` and is now `0x7fffffffe888`. `rip` was `0x555555562bd1` and is now `0x555555562bd3`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe888`, holds `c8 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe9c8`.

#### Step 3 of 56, line 53: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562bd3 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bd7     <main+7>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe888`. The processor calculates 0x7fffffffe888 − 8 = 0x7fffffffe880 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe880`. `rip` was `0x555555562bd3` and is now `0x555555562bd7`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 56, line 54: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562bd7 <main+7>:    lea    rdi,[rip+0x17f432]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe9d8     140737488349656        r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe9c8     140737488349640        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bde     <main+14>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562bd7` and is now `0x555555562bde`. The instruction is 7 bytes long (`48 8d 3d 32 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 56, line 55: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562bde <main+14>:    call   0x555555566099 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x566fa588004a953b 6228378813215708475    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x55555592e        22906493230          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x555555931128     93824996282664         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562be3     <main+19>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `Add_Wad`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0x1`. `rcx` was `0x5555556e0d58` and is now `0x55555592e`. `rdx` was `0x7fffffffe9d8` and is now `0xf`. `rsi` was `0x7fffffffe9c8` and is now `0x55555592e280`. `rdi` was `0x5555556e2010` and is now `0x555555931128`. `r8` was `0x7ffff7c12680` and is now `0x1e0`. `r9` was `0x7ffff7c13fa0` and is now `0x566fa588004a953b`. `r10` was `0x0` and is now `0x5000000000000000`. `r11` was `0x7ffff7aa6ee0` and is now `0x0`. `rip` was `0x555555562bde` and is now `0x555555562be3`. The instruction is 5 bytes long (`e8 b6 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 56, line 56: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562be3 <main+19>:    lea    rdi,[rip+0x17f437]        # 0x5555556e2021
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x566fa588004a953b 6228378813215708475    cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x55555592e        22906493230            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x55555592e280     93824996270720         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2021     93824993861665         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bea     <main+26>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2021` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x555555931128` and is now `0x5555556e2021`. `rip` was `0x555555562be3` and is now `0x555555562bea`. The instruction is 7 bytes long (`48 8d 3d 37 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 56, line 57: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562bea <main+26>:    call   0x55555556461b <Load_Map>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0x1b0              432                    ss     0x2b               43
* rcx 0x540              1344                 * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
* rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
* rdi 0x55555592f364     93824996275044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bef     <main+31>           gs_base 0x0                0
* r8  0x800              2048                 * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x55555592e` and is now `0x540`. `rdx` was `0xf` and is now `0x0`. `rsi` was `0x55555592e280` and is now `0x55555592ed30`. `rdi` was `0x5555556e2021` and is now `0x55555592f364`. `r8` was `0x1e0` and is now `0x800`. `r9` was `0x566fa588004a953b` and is now `0x7ffff7c12ac8`. `r10` was `0x5000000000000000` and is now `0x1b0`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562bea` and is now `0x555555562bef`. The instruction is 5 bytes long (`e8 2c 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 56, line 58: `test eax, eax`

*did it work?*

```text
(gdb) x/i $rip
=> 0x555555562bef <main+31>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f364     93824996275044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bf1     <main+33>           gs_base 0x0                0
  r8  0x800              2048                 * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562bef` and is now `0x555555562bf1`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 56, line 59: `jz .main_Pop_Registers`

*branch if not*

```text
(gdb) x/i $rip
=> 0x555555562bf1 <main+33>:    je     0x555555562c1d <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                      r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f364     93824996275044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bf3     <main+35>           gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562bf1` and is now `0x555555562bf3`. The instruction is 2 bytes long (`74 2a`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 56, line 60: `lea rbx, [Vertex_List]`

*begin with the first list*

```text
(gdb) x/i $rip
=> 0x555555562bf3 <main+35>:    lea    rbx,[rip+0x182696]        # 0x5555556e5290
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
* rbx 0x5555556e5290     93824993874576         r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f364     93824996275044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562bfa     <main+42>           gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e5290` goes into `rbx`.
- **Registers:**  `rbx` was `0x0` and is now `0x5555556e5290`. `rip` was `0x555555562bf3` and is now `0x555555562bfa`. The instruction is 7 bytes long (`48 8d 1d 96 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 56, line 61: `mov r12d, 5`

*there are five lists*

```text
(gdb) x/i $rip
=> 0x555555562bfa <main+42>:    mov    r12d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e5290     93824993874576         r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                    * r12 0x5                5                      es     0x0                0
  rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
  rdi 0x55555592f364     93824996275044         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c00     <main.main_Next>    gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe9c8` (with a sign that is -5688). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe9c8` and is now `0x5`. `rip` was `0x555555562bfa` and is now `0x555555562c00`. The instruction is 6 bytes long (`41 bc 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 56, line 63: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next>:    lea    rdi,[rip+0x17f420]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e5290     93824993874576         r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x55555592ed30     93824996273456         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c07     <main.main_Next+7>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x55555592f364` and is now `0x5555556e2027`. `rip` was `0x555555562c00` and is now `0x555555562c07`. The instruction is 7 bytes long (`48 8d 3d 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 56, line 64: `lea rsi, [rbx+List.name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Next+7>:    lea    rsi,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e5290     93824993874576         r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x5555556e5290     93824993874576         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0a     <main.main_Next+10>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e5290`. The result `0x5555556e5290` goes into `rsi`.
- **Registers:**  `rsi` was `0x55555592ed30` and is now `0x5555556e5290`. `rip` was `0x555555562c07` and is now `0x555555562c0a`. The instruction is 3 bytes long (`48 8d 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 56, line 65: `mov edx, [rbx+List.count]`

*load the number of entries*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Next+10>:    mov    edx,DWORD PTR [rbx+0x18]
(gdb) x/4xb 0x5555556e52a8
0x5555556e52a8:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e5290     93824993874576         r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x4f               79                     r12 0x5                5                      es     0x0                0
  rsi 0x5555556e5290     93824993874576         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x800              2048                   eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e52a8
0x5555556e52a8:    0x4f    0x00    0x00    0x00
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e5290`. It calculates `rbx+0x18` and gets `0x5555556e52a8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `edx`. The number is 79 (in hex `0x4f`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4f`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`8b 53 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e52a8`: `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 15 of 56, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x5555556e5290     93824993874576         r10 0x1b0              432                    ss     0x2b               43
  rcx 0x540              1344                   r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x4f               79                     r12 0x5                5                      es     0x0                0
  rsi 0x5555556e5290     93824993874576         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x800              2048                 * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 56, line 67: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+15>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5290     93824993874576       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c14     <main.main_Next+20>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rcx` was `0x540` and is now `0x0`. `rdx` was `0x4f` and is now `0x0`. `rsi` was `0x5555556e5290` and is now `0x5`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe6a0`. `r8` was `0x800` and is now `0xa`. `r9` was `0x7ffff7c12ac8` and is now `0x0`. `r10` was `0x1b0` and is now `0x1010`. `rip` was `0x555555562c0f` and is now `0x555555562c14`. The instruction is 5 bytes long (`e8 6c 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 56, line 68: `add rbx, List_size`

*go to the next list*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+20>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c18     <main.main_Next+24>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e5290`. The processor calculates 0x5555556e5290 + 40 = 0x5555556e52b8 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e5290` and is now `0x5555556e52b8`. `rip` was `0x555555562c14` and is now `0x555555562c18`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 56, line 69: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Next+24>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                    * r12 0x4                4                      es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1b     <main.main_Next+27>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 56, line 70: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+27>:    jne    0x555555562c00 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c00     <main.main_Next>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c00`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 56, line 63: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next>:    lea    rdi,[rip+0x17f420]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c07     <main.main_Next+7>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6a0` and is now `0x5555556e2027`. `rip` was `0x555555562c00` and is now `0x555555562c07`. The instruction is 7 bytes long (`48 8d 3d 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 56, line 64: `lea rsi, [rbx+List.name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Next+7>:    lea    rsi,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x5555556e52b8     93824993874616         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0a     <main.main_Next+10>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e52b8`. The result `0x5555556e52b8` goes into `rsi`.
- **Registers:**  `rsi` was `0x5` and is now `0x5555556e52b8`. `rip` was `0x555555562c07` and is now `0x555555562c0a`. The instruction is 3 bytes long (`48 8d 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 56, line 65: `mov edx, [rbx+List.count]`

*load the number of entries*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Next+10>:    mov    edx,DWORD PTR [rbx+0x18]
(gdb) x/4xb 0x5555556e52d0
0x5555556e52d0:    0x10    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x10               16                     r12 0x4                4                      es     0x0                0
  rsi 0x5555556e52b8     93824993874616         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0d     <main.main_Next+13>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e52d0
0x5555556e52d0:    0x10    0x00    0x00    0x00
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e52b8`. It calculates `rbx+0x18` and gets `0x5555556e52d0`. It copies 4 bytes from the memory at `[rbx+List.count]` into `edx`. The number is 16 (in hex `0x10`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x10`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`8b 53 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e52d0`: `10 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 16 (in hex `0x10`).

#### Step 23 of 56, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
  rdx 0x10               16                     r12 0x4                4                      es     0x0                0
  rsi 0x5555556e52b8     93824993874616         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0f     <main.main_Next+15>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 56, line 67: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+15>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52b8     93824993874616       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c14     <main.main_Next+20>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rdx` was `0x10` and is now `0x0`. `rsi` was `0x5555556e52b8` and is now `0x7fffffffe6d1`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe6a0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7c12ac0` and is now `0x0`. `rip` was `0x555555562c0f` and is now `0x555555562c14`. The instruction is 5 bytes long (`e8 6c 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 56, line 68: `add rbx, List_size`

*go to the next list*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+20>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c18     <main.main_Next+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e52b8`. The processor calculates 0x5555556e52b8 + 40 = 0x5555556e52e0 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e52b8` and is now `0x5555556e52e0`. `rip` was `0x555555562c14` and is now `0x555555562c18`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 56, line 69: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Next+24>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 56, line 70: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+27>:    jne    0x555555562c00 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c00     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c00`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 56, line 63: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next>:    lea    rdi,[rip+0x17f420]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c07     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6a0` and is now `0x5555556e2027`. `rip` was `0x555555562c00` and is now `0x555555562c07`. The instruction is 7 bytes long (`48 8d 3d 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 56, line 64: `lea rsi, [rbx+List.name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Next+7>:    lea    rsi,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x5555556e52e0     93824993874656         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0a     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e52e0`. The result `0x5555556e52e0` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6d1` and is now `0x5555556e52e0`. `rip` was `0x555555562c07` and is now `0x555555562c0a`. The instruction is 3 bytes long (`48 8d 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 56, line 65: `mov edx, [rbx+List.count]`

*load the number of entries*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Next+10>:    mov    edx,DWORD PTR [rbx+0x18]
(gdb) x/4xb 0x5555556e52f8
0x5555556e52f8:    0x4f    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x4f               79                     r12 0x3                3                      es     0x0                0
  rsi 0x5555556e52e0     93824993874656         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e52f8
0x5555556e52f8:    0x4f    0x00    0x00    0x00
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e52e0`. It calculates `rbx+0x18` and gets `0x5555556e52f8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `edx`. The number is 79 (in hex `0x4f`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4f`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`8b 53 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e52f8`: `4f 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 79 (in hex `0x4f`).

#### Step 31 of 56, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x4f               79                     r12 0x3                3                      es     0x0                0
  rsi 0x5555556e52e0     93824993874656         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 56, line 67: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+15>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e52e0     93824993874656         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c14     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rdx` was `0x4f` and is now `0x0`. `rsi` was `0x5555556e52e0` and is now `0x7fffffffe6d1`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe6a0`. `rip` was `0x555555562c0f` and is now `0x555555562c14`. The instruction is 5 bytes long (`e8 6c 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 33 of 56, line 68: `add rbx, List_size`

*go to the next list*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+20>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c18     <main.main_Next+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e52e0`. The processor calculates 0x5555556e52e0 + 40 = 0x5555556e5308 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e52e0` and is now `0x5555556e5308`. `rip` was `0x555555562c14` and is now `0x555555562c18`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 56, line 69: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Next+24>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `r12d` held `3`. `dec` subtracts 1, and now it holds `2`.
- **Registers:**  `r12` was `0x3` and is now `0x2`. `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 56, line 70: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+27>:    jne    0x555555562c00 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c00     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c00`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 56, line 63: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next>:    lea    rdi,[rip+0x17f420]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c07     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6a0` and is now `0x5555556e2027`. `rip` was `0x555555562c00` and is now `0x555555562c07`. The instruction is 7 bytes long (`48 8d 3d 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 56, line 64: `lea rsi, [rbx+List.name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Next+7>:    lea    rsi,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x5555556e5308     93824993874696         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0a     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e5308`. The result `0x5555556e5308` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6d1` and is now `0x5555556e5308`. `rip` was `0x555555562c07` and is now `0x555555562c0a`. The instruction is 3 bytes long (`48 8d 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 56, line 65: `mov edx, [rbx+List.count]`

*load the number of entries*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Next+10>:    mov    edx,DWORD PTR [rbx+0x18]
(gdb) x/4xb 0x5555556e5320
0x5555556e5320:    0x4b    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x4b               75                     r12 0x2                2                      es     0x0                0
  rsi 0x5555556e5308     93824993874696         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e5320
0x5555556e5320:    0x4b    0x00    0x00    0x00
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e5308`. It calculates `rbx+0x18` and gets `0x5555556e5320`. It copies 4 bytes from the memory at `[rbx+List.count]` into `edx`. The number is 75 (in hex `0x4b`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x4b`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`8b 53 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5320`: `4b 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 75 (in hex `0x4b`).

#### Step 39 of 56, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x4b               75                     r12 0x2                2                      es     0x0                0
  rsi 0x5555556e5308     93824993874696         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 56, line 67: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+15>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5308     93824993874696         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c14     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rdx` was `0x4b` and is now `0x0`. `rsi` was `0x5555556e5308` and is now `0x7fffffffe6d1`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe6a0`. `rip` was `0x555555562c0f` and is now `0x555555562c14`. The instruction is 5 bytes long (`e8 6c 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 56, line 68: `add rbx, List_size`

*go to the next list*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+20>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c18     <main.main_Next+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e5308`. The processor calculates 0x5555556e5308 + 40 = 0x5555556e5330 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e5308` and is now `0x5555556e5330`. `rip` was `0x555555562c14` and is now `0x555555562c18`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 56, line 69: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Next+24>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `r12d` held `2`. `dec` subtracts 1, and now it holds `1`.
- **Registers:**  `r12` was `0x2` and is now `0x1`. `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 56, line 70: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+27>:    jne    0x555555562c00 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c00     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c00`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 56, line 63: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555562c00 <main.main_Next>:    lea    rdi,[rip+0x17f420]        # 0x5555556e2027
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c07     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2027` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe6a0` and is now `0x5555556e2027`. `rip` was `0x555555562c00` and is now `0x555555562c07`. The instruction is 7 bytes long (`48 8d 3d 20 f4 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 56, line 64: `lea rsi, [rbx+List.name]`

*load address of the name*

```text
(gdb) x/i $rip
=> 0x555555562c07 <main.main_Next+7>:    lea    rsi,[rbx]
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x5555556e5330     93824993874736         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0a     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0x5555556e5330`. The result `0x5555556e5330` goes into `rsi`.
- **Registers:**  `rsi` was `0x7fffffffe6d1` and is now `0x5555556e5330`. `rip` was `0x555555562c07` and is now `0x555555562c0a`. The instruction is 3 bytes long (`48 8d 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 56, line 65: `mov edx, [rbx+List.count]`

*load the number of entries*

```text
(gdb) x/i $rip
=> 0x555555562c0a <main.main_Next+10>:    mov    edx,DWORD PTR [rbx+0x18]
(gdb) x/4xb 0x5555556e5348
0x5555556e5348:    0x15    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x15               21                     r12 0x1                1                      es     0x0                0
  rsi 0x5555556e5330     93824993874736         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0d     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/4xb 0x5555556e5348
0x5555556e5348:    0x15    0x00    0x00    0x00
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x5555556e5330`. It calculates `rbx+0x18` and gets `0x5555556e5348`. It copies 4 bytes from the memory at `[rbx+List.count]` into `edx`. The number is 21 (in hex `0x15`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x15`. `rip` was `0x555555562c0a` and is now `0x555555562c0d`. The instruction is 3 bytes long (`8b 53 18`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5348`: `15 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 21 (in hex `0x15`).

#### Step 47 of 56, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555562c0d <main.main_Next+13>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x15               21                     r12 0x1                1                      es     0x0                0
  rsi 0x5555556e5330     93824993874736         r13 0x1                1                      fs     0x0                0
  rdi 0x5555556e2027     93824993861671         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c0f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x555555562c0d` and is now `0x555555562c0f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 56, line 67: `call printf wrt ..plt`

*show the line*

```text
(gdb) x/i $rip
=> 0x555555562c0f <main.main_Next+15>:    call   0x55555555c080 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5330     93824993874736         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x1                1                      es     0x0                0
* rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c14     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 14 (in hex `0xe`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xe`. `rdx` was `0x15` and is now `0x0`. `rsi` was `0x5555556e5330` and is now `0x7fffffffe6d1`. `rdi` was `0x5555556e2027` and is now `0x7fffffffe6a0`. `rip` was `0x555555562c0f` and is now `0x555555562c14`. The instruction is 5 bytes long (`e8 6c 94 ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 49 of 56, line 68: `add rbx, List_size`

*go to the next list*

```text
(gdb) x/i $rip
=> 0x555555562c14 <main.main_Next+20>:    add    rbx,0x28
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
* rbx 0x5555556e5358     93824993874776         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x1                1                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c18     <main.main_Next+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x5555556e5330`. The processor calculates 0x5555556e5330 + 40 = 0x5555556e5358 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555556e5330` and is now `0x5555556e5358`. `rip` was `0x555555562c14` and is now `0x555555562c18`. The instruction is 4 bytes long (`48 83 c3 28`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 56, line 69: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c18 <main.main_Next+24>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5358     93824993874776         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `r12d` held `1`. `dec` subtracts 1, and now it holds `0`.
- **Registers:**  `r12` was `0x1` and is now `0x0`. `rip` was `0x555555562c18` and is now `0x555555562c1b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 56, line 70: `jnz .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c1b <main.main_Next+27>:    jne    0x555555562c00 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0xe                14                     r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5358     93824993874776         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562c1b` and is now `0x555555562c1d`. The instruction is 2 bytes long (`75 e3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 56, line 72: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555562c1d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5358     93824993874776         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe880     0x7fffffffe880       * rip    0x555555562c1f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe880:    0x0000000000020fa1    0x00007fffffffe9c8
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 14 (in hex `0xe`).
- **Registers:**  `rax` was `0xe` and is now `0x0`. `rip` was `0x555555562c1d` and is now `0x555555562c1f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 56, line 73: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555562c1f <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5358     93824993874776         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe888     0x7fffffffe888       * rip    0x555555562c23     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe888:    0x00007fffffffe9c8    0x0000000000000000
0x7fffffffe898:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001ffffe9d8
0x7fffffffe8b8:    0x0000555555562bd0    0x00007fffffffe8f0
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe880`. The processor calculates 0x7fffffffe880 + 8 = 0x7fffffffe888 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe880` and is now `0x7fffffffe888`. `rip` was `0x555555562c1f` and is now `0x555555562c23`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 54 of 56, line 74: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c23 <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5555556e5358     93824993874776         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe890     0x7fffffffe890       * rip    0x555555562c25     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe890:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe9c8`. Then `rsp` becomes 8 larger: `0x7fffffffe888` becomes `0x7fffffffe890`.
- **Registers:**  `rsp` was `0x7fffffffe888` and is now `0x7fffffffe890`. `r12` was `0x0` and is now `0x7fffffffe9c8`. `rip` was `0x555555562c23` and is now `0x555555562c25`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe888`. There stood `c8 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 56, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c25 <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe898     0x7fffffffe898       * rip    0x555555562c26     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe898:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe8a8:    0x00007fffffffe9c8    0x00000001ffffe9d8
0x7fffffffe8b8:    0x0000555555562bd0    0x00007fffffffe8f0
0x7fffffffe8c8:    0x00007ffff7ab3eff    0x0000000000000000
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe890` becomes `0x7fffffffe898`.
- **Registers:**  `rbx` was `0x5555556e5358` and is now `0x0`. `rsp` was `0x7fffffffe890` and is now `0x7fffffffe898`. `rip` was `0x555555562c25` and is now `0x555555562c26`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe890`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 56 of 56, line 76: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555562c26 <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe9c8     140737488349640        es     0x0                0
  rsi 0x7fffffffe6d1     140737488348881        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe6a0     140737488348832        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe940     0x7fffffffe940         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe8a0     0x7fffffffe8a0       * rip    0x7ffff7a2a601     0x7ffff7a2a601      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe8a0:    0x0000000000000001    0x00007fffffffe9c8
0x7fffffffe8b0:    0x00000001ffffe9d8    0x0000555555562bd0
0x7fffffffe8c0:    0x00007fffffffe8f0    0x00007ffff7ab3eff
0x7fffffffe8d0:    0x0000000000000000    0xbd4e58f7f0a0a313
(gdb) x/35xb 0x5555556e2010
0x5555556e2010:    0x2e    0x2e    0x2f    0x77    0x61    0x64    0x73    0x2f
0x5555556e2018:    0x62    0x6f    0x6f    0x6b    0x2e    0x77    0x61    0x64
0x5555556e2020:    0x00    0x4d    0x41    0x50    0x30    0x31    0x00    0x25
0x5555556e2028:    0x2d    0x38    0x2e    0x38    0x73    0x20    0x25    0x34
0x5555556e2030:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7a2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe898` and is now `0x7fffffffe8a0`. `rip` was `0x555555562c26` and is now `0x7ffff7a2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe898`. There stood `01 a6 a2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `above.asm`: the source code

```nasm
;
; FILE: above.asm
;
; DESCRIPTION:
; Draws a map from above.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

%include "engine.inc"                                           ; names and structs of the engine

extern Add_Wad                                                  ; loads a WAD file with all lumps
extern Close_Screen                                             ; closes the window
extern DrawLine                                                 ; draws a line
extern Line_List                                                ; all lines of the map
extern Load_Map                                                 ; loads all lists of a map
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
  db        "Map", 0                                            ; title of the window
File_Map:
  db        "../wads/book.wad", 0                               ; the map of this book
Name_Of_Map:
  db        "MAP01", 0                                          ; name of the map
Left_Edge:
  dd        40.0                                                ; pixels free on the left
Lower_Edge:
  dd        380.0                                               ; here Y is 0
Small:
  dd        0.35                                                ; pixels for one unit of the map

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds a place of the map on the screen.
;
; @details North is up, as in the editor.
;
; @param   xmm0  X on the map
; @param   xmm1  Y on the map
; @retval  eax  X on the screen, r10d Y on the screen
;
Flat_Place:
.Flat_Place_Start:
  mulss     xmm0, [Small]                                       ; make it smaller
  addss     xmm0, [Left_Edge]                                   ; leave some room
  cvtss2si  eax, xmm0                                           ; X as a whole number
  mulss     xmm1, [Small]                                       ; make it smaller
  movss     xmm0, [Lower_Edge]                                  ; load the lower edge
  subss     xmm0, xmm1                                          ; the screen counts down
  cvtss2si  r10d, xmm0                                          ; Y as a whole number
  ret                                                           ; return to caller

;
; @brief   Draws one line of the map from above.
;
; @details A line with only one side is a wall.
;
; @param   rdi  address of the line
; @retval  None
;
Draw_Flat_Line:
.Draw_Flat_Line_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  mov       rbx, rdi                                            ; keep the line
  movss     xmm0, [rbx+Line.x1]                                 ; load X of the start
  movss     xmm1, [rbx+Line.y1]                                 ; load Y of the start
  call      Flat_Place                                          ; where is it on the screen?
  mov       r12d, eax                                           ; keep X
  mov       r13d, r10d                                          ; keep Y
  movss     xmm0, [rbx+Line.x2]                                 ; load X of the end
  movss     xmm1, [rbx+Line.y2]                                 ; load Y of the end
  call      Flat_Place                                          ; where is it on the screen?
  mov       r11d, GREEN                                         ; expect a wall
  mov       r9d, GRAY                                           ; color of an open line
  cmp       qword [rbx+Line.back], 0                            ; is there a room behind it?
  cmovne    r11d, r9d                                           ; if so, one can look through
  mov       edi, r12d                                           ; load X of the start
  mov       esi, r13d                                           ; load Y of the start
  mov       edx, eax                                            ; load X of the end
  mov       ecx, r10d                                           ; load Y of the end
  mov       r8d, r11d                                           ; the color is place 5
  call      DrawLine wrt ..plt                                  ; draw the line
.Draw_Flat_Line_Pop_Registers:
  pop       r13                                                 ; pop r13 from the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Draws every line of the map.
;
; @details The list knows where they are and how many.
;
; @param   None
; @retval  None
;
Draw_All_Lines:
.Draw_All_Lines_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, [Line_List+List.items]                         ; begin with the first line
  mov       r12d, [Line_List+List.count]                        ; load the number of lines
.Draw_All_Lines_Next:
  mov       rdi, rbx                                            ; load the line
  call      Draw_Flat_Line                                      ; draw it
  add       rbx, Line_size                                      ; go to the next line
  dec       r12d                                                ; one less to do
  jnz       .Draw_All_Lines_Next                                ; repeat for all
.Draw_All_Lines_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the map as the editor shows it.
;
; @details Walls are green, open lines are gray.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Title]                                        ; load address of the title
  call      Open_Screen                                         ; open the window
  lea       rdi, [File_Map]                                     ; load the name of the file
  call      Add_Wad                                             ; load it
  lea       rdi, [Name_Of_Map]                                  ; load the name of the map
  call      Load_Map                                            ; load all lists
.main_Next:
  call      Next_Picture                                        ; begin a new picture
  test      eax, eax                                            ; should the window close?
  jz        .main_Close                                         ; branch if it should
  call      Draw_All_Lines                                      ; draw all lines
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
| 18       | `extern DrawLine`                                         | `DrawLine` is not in this file. The linker finds it in a library. |
| 19       | `extern Line_List`                                        | `Line_List` is not in this file. The linker finds it in a library. |
| 20       | `extern Load_Map`                                         | `Load_Map` is not in this file. The linker finds it in another file. |
| 21       | `extern Next_Picture`                                     | `Next_Picture` is not in this file. The linker finds it in another file. |
| 22       | `extern Open_Screen`                                      | `Open_Screen` is not in this file. The linker finds it in another file. |
| 23       | `extern Show_Picture`                                     | `Show_Picture` is not in this file. The linker finds it in another file. |
| 25       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 31       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Title:`                                                  | A name for the memory that follows. In the code, `Title` is the address of its first byte, and `[Title]` is what lies there. |
| 33       | `db "Map", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 34       | `File_Map:`                                               | A name for the memory that follows. In the code, `File_Map` is the address of its first byte, and `[File_Map]` is what lies there. |
| 35       | `db "../wads/book.wad", 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `Name_Of_Map:`                                            | A name for the memory that follows. In the code, `Name_Of_Map` is the address of its first byte, and `[Name_Of_Map]` is what lies there. |
| 37       | `db "MAP01", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 38       | `Left_Edge:`                                              | A name for the memory that follows. In the code, `Left_Edge` is the address of its first byte, and `[Left_Edge]` is what lies there. |
| 39       | `dd 40.0`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 40       | `Lower_Edge:`                                             | A name for the memory that follows. In the code, `Lower_Edge` is the address of its first byte, and `[Lower_Edge]` is what lies there. |
| 41       | `dd 380.0`                                                | It writes a number into memory. `dd` means 4 bytes for each number. |
| 42       | `Small:`                                                  | A name for the memory that follows. In the code, `Small` is the address of its first byte, and `[Small]` is what lies there. |
| 43       | `dd 0.35`                                                 | It writes a number into memory. `dd` means 4 bytes for each number. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `Flat_Place:`                                             | The function `Flat_Place` begins here. What it does: Finds a place of the map on the screen. |
| 61       | `.Flat_Place_Start:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Flat_Place_Start`. |
| 62       | `mulss xmm0, [Small]`                                     | It multiplies `xmm0` by the number in memory at the place that is called `Small`. These are floats. The result stays in `xmm0`. No flag changes. |
| 63       | `addss xmm0, [Left_Edge]`                                 | It adds the number in memory at the place that is called `Left_Edge` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 64       | `cvtss2si eax, xmm0`                                      | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `eax`. No flag changes. |
| 65       | `mulss xmm1, [Small]`                                     | It multiplies `xmm1` by the number in memory at the place that is called `Small`. These are floats. The result stays in `xmm1`. No flag changes. |
| 66       | `movss xmm0, [Lower_Edge]`                                | It reads a float (4 bytes) from the memory at the place that is called `Lower_Edge` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 67       | `subss xmm0, xmm1`                                        | It subtracts the number in `xmm1` from `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 68       | `cvtss2si r10d, xmm0`                                     | It makes a whole number from the float, rounded to the nearest one: it takes the number in `xmm0` and puts the result into `r10d`. No flag changes. |
| 69       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `Draw_Flat_Line:`                                         | The function `Draw_Flat_Line` begins here. What it does: Draws one line of the map from above. |
| 80       | `.Draw_Flat_Line_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Flat_Line_Push_Registers`. |
| 81       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 82       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 83       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 84       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 85       | `movss xmm0, [rbx+Line.x1]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.x1` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 86       | `movss xmm1, [rbx+Line.y1]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.y1` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 87       | `call Flat_Place`                                         | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 88       | `mov r12d, eax`                                           | It copies the number in `eax` into `r12d`. `eax` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 89       | `mov r13d, r10d`                                          | It copies the number in `r10d` into `r13d`. `r10d` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 90       | `movss xmm0, [rbx+Line.x2]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.x2` into `xmm0`. The rest of `xmm0` becomes 0. No flag changes. |
| 91       | `movss xmm1, [rbx+Line.y2]`                               | It reads a float (4 bytes) from the memory at the address in `rbx` plus the distance of the field `Line.y2` into `xmm1`. The rest of `xmm1` becomes 0. No flag changes. |
| 92       | `call Flat_Place`                                         | It calls the function `Flat_Place`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Flat_Place`. When `Flat_Place` is done, its `ret` comes back to the next line. What `Flat_Place` does: Finds a place of the map on the screen. |
| 93       | `mov r11d, GREEN`                                         | It puts the number `GREEN` (that is 0xFF88FF39) into `r11d`. The old number in `r11d` is gone. Writing to `r11d` sets the upper half of `r11` to 0. No flag changes. |
| 94       | `mov r9d, GRAY`                                           | It puts the number `GRAY` (that is 0xFF5A5446) into `r9d`. The old number in `r9d` is gone. Writing to `r9d` sets the upper half of `r9` to 0. No flag changes. |
| 95       | `cmp qword [rbx+Line.back], 0`                            | It compares the number in memory at the address in `rbx` plus the distance of the field `Line.back` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 96       | `cmovne r11d, r9d`                                        | It copies the number in `r9d` into `r11d`, but only if the two numbers were different (ZF is 0). If not, `r11d` keeps its number. There is no jump. No flag changes. |
| 97       | `mov edi, r12d`                                           | It copies the number in `r12d` into `edi`. `r12d` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 98       | `mov esi, r13d`                                           | It copies the number in `r13d` into `esi`. `r13d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 99       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 100      | `mov ecx, r10d`                                           | It copies the number in `r10d` into `ecx`. `r10d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 101      | `mov r8d, r11d`                                           | It copies the number in `r11d` into `r8d`. `r11d` keeps its number, the old number in `r8d` is gone. Writing to `r8d` sets the upper half of `r8` to 0. No flag changes. |
| 102      | `call DrawLine wrt ..plt`                                 | It calls the function `DrawLine`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `DrawLine`. When `DrawLine` is done, its `ret` comes back to the next line. What `DrawLine` does: draws a line. The words `wrt ..plt` let the linker find it in a library. |
| 103      | `.Draw_Flat_Line_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_Flat_Line_Pop_Registers`. |
| 104      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 105      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 106      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 107      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 117      | `Draw_All_Lines:`                                         | The function `Draw_All_Lines` begins here. What it does: Draws every line of the map. |
| 118      | `.Draw_All_Lines_Push_Registers:`                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Push_Registers`. |
| 119      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 120      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 121      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 122      | `mov rbx, [Line_List+List.items]`                         | It goes to the memory at the address of `Line_List` plus the distance of the field `List.items`, reads 8 bytes and copies them into `rbx`. The memory keeps its number. The old number in `rbx` is gone. No flag changes. |
| 123      | `mov r12d, [Line_List+List.count]`                        | It goes to the memory at the address of `Line_List` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r12d`. The memory keeps its number. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 124      | `.Draw_All_Lines_Next:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Next`. |
| 125      | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 126      | `call Draw_Flat_Line`                                     | It calls the function `Draw_Flat_Line`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_Flat_Line`. When `Draw_Flat_Line` is done, its `ret` comes back to the next line. What `Draw_Flat_Line` does: Draws one line of the map from above. |
| 127      | `add rbx, Line_size`                                      | It adds the number `Line_size` (the bytes of one whole `Line`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 128      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 129      | `jnz .Draw_All_Lines_Next`                                | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Draw_All_Lines_Next`. If no, it simply goes on with the next line. |
| 130      | `.Draw_All_Lines_Pop_Registers:`                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Draw_All_Lines_Pop_Registers`. |
| 131      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 132      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 133      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 134      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 144      | `main:`                                                   | The function `main` begins here. What it does: Shows the map as the editor shows it. |
| 145      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 146      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 147      | `lea rdi, [Title]`                                        | It works out the address of `Title` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 148      | `call Open_Screen`                                        | It calls the function `Open_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Open_Screen`. When `Open_Screen` is done, its `ret` comes back to the next line. What `Open_Screen` does: Opens the window. |
| 149      | `lea rdi, [File_Map]`                                     | It works out the address of `File_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 150      | `call Add_Wad`                                            | It calls the function `Add_Wad`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Wad`. When `Add_Wad` is done, its `ret` comes back to the next line. What `Add_Wad` does: Loads a WAD file with all lumps. |
| 151      | `lea rdi, [Name_Of_Map]`                                  | It works out the address of `Name_Of_Map` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 152      | `call Load_Map`                                           | It calls the function `Load_Map`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Load_Map`. When `Load_Map` is done, its `ret` comes back to the next line. What `Load_Map` does: Loads all lists of a map. |
| 153      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 154      | `call Next_Picture`                                       | It calls the function `Next_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Next_Picture`. When `Next_Picture` is done, its `ret` comes back to the next line. What `Next_Picture` does: Begins the next picture. |
| 155      | `test eax, eax`                                           | It looks at `eax` without changing it. ZF becomes 1 if `eax` is 0, and SF becomes 1 if it is below 0. A line after it reads these flags. |
| 156      | `jz .main_Close`                                          | It asks: was the result 0? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Close`. If no, it simply goes on with the next line. |
| 157      | `call Draw_All_Lines`                                     | It calls the function `Draw_All_Lines`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Draw_All_Lines`. When `Draw_All_Lines` is done, its `ret` comes back to the next line. What `Draw_All_Lines` does: Draws every line of the map. |
| 158      | `call Show_Picture`                                       | It calls the function `Show_Picture`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Picture`. When `Show_Picture` is done, its `ret` comes back to the next line. What `Show_Picture` does: Shows the finished picture. |
| 159      | `jmp .main_Next`                                          | It jumps to `.main_Next`, always, without a question. The program goes on there. No flag changes. |
| 160      | `.main_Close:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Close`. |
| 161      | `call Close_Screen`                                       | It calls the function `Close_Screen`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Close_Screen`. When `Close_Screen` is done, its `ret` comes back to the next line. What `Close_Screen` does: Closes the window. |
| 162      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 163      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 164      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 165      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 171      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `above` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK078
$ ../engine/build.sh above
Built: above
$ gdb -q ./above
(gdb) set disassembly-flavor intel
(gdb) set sysroot /nowhere
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555562c85 in main ()
(gdb) x/i $rip
=> 0x555555562c85 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. `set sysroot /nowhere` tells `gdb` to look for the libraries in a folder that does not exist. So it leaves the libraries of the window alone. Without this line, `gdb` on Ubuntu can lose your program when the window closes. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 78 above
```

> **This program asks the world outside.** It asks the window, the keys, the clock or the dice. For the book we used a small test window: it stays hidden, it presses the keys for us, and its clock moves 1/60 of a second for each picture. On your screen a real window opens. It does not move while `gdb` holds the program, and that is normal. Where an answer from outside matters, a blue box gives you one line to type, so that you see the same lines run as in the book. Some numbers, for example addresses and times, can still be different on your computer.

#### Step 1 of 123, line 146: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562c85 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c89     <main+4>            gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held `0x7fffffffe7c8`. The processor calculates 0x7fffffffe7c8 − 8 = 0x7fffffffe7c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7c8` and is now `0x7fffffffe7c0`. `rip` was `0x555555562c85` and is now `0x555555562c89`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 123, line 147: `lea rdi, [Title]`

*load address of the title*

```text
(gdb) x/i $rip
=> 0x555555562c89 <main+4>:    lea    rdi,[rip+0x17f380]        # 0x5555556e2010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7c19de8     140737350049256        r9  0x7ffff7c13fa0     140737350025120        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5555556e0d58     93824993856856         r11 0x7ffff7aa6ee0     140737348529888        ds     0x0                0
  rdx 0x7fffffffe908     140737488349448        r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x7fffffffe8f8     140737488349432        r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2010     93824993861648         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c90     <main+11>           gs_base 0x0                0
  r8  0x7ffff7c12680     140737350018688        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2010` goes into `rdi`. This is the address of `Title`.
- **Registers:**  `rdi` was `0x1` and is now `0x5555556e2010`. `rip` was `0x555555562c89` and is now `0x555555562c90`. The instruction is 7 bytes long (`48 8d 3d 80 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 123, line 148: `call Open_Screen`

*open the window*

```text
(gdb) x/i $rip
=> 0x555555562c90 <main+11>:    call   0x555555564eb0 <Open_Screen>
(gdb) nexti
[New LWP 99675]
[New LWP 99676]
[New LWP 99677]
[New LWP 99678]
[New LWP 99679]
[New LWP 99680]
[New LWP 99681]
[New LWP 99682]
[New LWP 99683]
(gdb) info registers
* rax 0xf893a2eefb32555e -534904783426661026  * r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0xe3830d20         3817016608           * r11 0x202              514                    ds     0x0                0
* rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x3c               60                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c95     <main+16>           gs_base 0x0                0
* r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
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
- **Registers:**  `rax` was `0x7ffff7c19de8` and is now `0xf893a2eefb32555e`. `rcx` was `0x5555556e0d58` and is now `0xe3830d20`. `rdx` was `0x7fffffffe908` and is now `0x71c18690`. `rsi` was `0x7fffffffe8f8` and is now `0xbeeb8da01859f727`. `rdi` was `0x5555556e2010` and is now `0x3c`. `r8` was `0x7ffff7c12680` and is now `0x910a2dedab16071a`. `r9` was `0x7ffff7c13fa0` and is now `0x94d049bb133111eb`. `r11` was `0x7ffff7aa6ee0` and is now `0x202`. `rip` was `0x555555562c90` and is now `0x555555562c95`. The instruction is 5 bytes long (`e8 1b 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 123, line 149: `lea rdi, [File_Map]`

*load the name of the file*

```text
(gdb) x/i $rip
=> 0x555555562c95 <main+16>:    lea    rdi,[rip+0x17f378]        # 0x5555556e2014
(gdb) stepi
(gdb) info registers
  rax 0xf893a2eefb32555e -534904783426661026    r9  0x94d049bb133111eb -7723592293110705685   cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0xe3830d20         3817016608             r11 0x202              514                    ds     0x0                0
  rdx 0x71c18690         1908508304             r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0xbeeb8da01859f727 -4689498868233406681   r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2014     93824993861652         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562c9c     <main+23>           gs_base 0x0                0
  r8  0x910a2dedab16071a -7995527689642047718 * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2014` goes into `rdi`. This is the address of `File_Map`.
- **Registers:**  `rdi` was `0x3c` and is now `0x5555556e2014`. `rip` was `0x555555562c95` and is now `0x555555562c9c`. The instruction is 7 bytes long (`48 8d 3d 78 f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 123, line 150: `call Add_Wad`

*load it*

```text
(gdb) x/i $rip
=> 0x555555562c9c <main+23>:    call   0x555555566139 <Add_Wad>
(gdb) nexti
(gdb) info registers
* rax 0x1                1                    * r9  0x7bbd3f135f7cbb0c 8916352189702388492    cs     0x33               51
  rbx 0x0                0                    * r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
* rcx 0x555557976        22906501494          * r11 0x0                0                      ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x55555796b738     93825030076216         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562ca1     <main+28>           gs_base 0x0                0
* r8  0x1e0              480                  * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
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
- **Registers:**  `rax` was `0xf893a2eefb32555e` and is now `0x1`. `rcx` was `0xe3830d20` and is now `0x555557976`. `rdx` was `0x71c18690` and is now `0xf`. `rsi` was `0xbeeb8da01859f727` and is now `0x55555592f0d0`. `rdi` was `0x5555556e2014` and is now `0x55555796b738`. `r8` was `0x910a2dedab16071a` and is now `0x1e0`. `r9` was `0x94d049bb133111eb` and is now `0x7bbd3f135f7cbb0c`. `r10` was `0x0` and is now `0x5000000000000000`. `r11` was `0x202` and is now `0x0`. `rip` was `0x555555562c9c` and is now `0x555555562ca1`. The instruction is 5 bytes long (`e8 98 34 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 6 of 123, line 151: `lea rdi, [Name_Of_Map]`

*load the name of the map*

```text
(gdb) x/i $rip
=> 0x555555562ca1 <main+28>:    lea    rdi,[rip+0x17f37d]        # 0x5555556e2025
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7bbd3f135f7cbb0c 8916352189702388492    cs     0x33               51
  rbx 0x0                0                      r10 0x5000000000000000 5764607523034234880    ss     0x2b               43
  rcx 0x555557976        22906501494            r11 0x0                0                      ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x55555592f0d0     93824996274384         r13 0x1                1                      fs     0x0                0
* rdi 0x5555556e2025     93824993861669         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562ca8     <main+35>           gs_base 0x0                0
  r8  0x1e0              480                  * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x5555556e2025` goes into `rdi`. This is the address of `Name_Of_Map`.
- **Registers:**  `rdi` was `0x55555796b738` and is now `0x5555556e2025`. `rip` was `0x555555562ca1` and is now `0x555555562ca8`. The instruction is 7 bytes long (`48 8d 3d 7d f3 17 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 123, line 152: `call Load_Map`

*load all lists*

```text
(gdb) x/i $rip
=> 0x555555562ca8 <main+35>:    call   0x5555555646bb <Load_Map>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555562cad
(gdb) continue
(gdb) info registers
  rax 0x1                1                    * r9  0x7ffff7c12ac8     140737350019784        cs     0x33               51
  rbx 0x0                0                    * r10 0xa                10                     ss     0x2b               43
* rcx 0x55555592f0d0     93824996274384       * r11 0x7ffff7c12ac0     140737350019776        ds     0x0                0
* rdx 0x19               25                     r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x555557f6a490     93825036362896         r13 0x1                1                      fs     0x0                0
* rdi 0x555557969974     93825030068596         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cad     <main.main_Next>    gs_base 0x0                0
* r8  0x502010           5251088              * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm6
xmm6           {v8_bfloat16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_double = {0x7ffff7c12ac8, 0x0}, v16_int8 = {0xc8, 0x2a, 0xc1, 0xf7, 0xff, 0x7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x2ac8, 0xf7c1, 0x7fff, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xf7c12ac8, 0x7fff, 0x0, 0x0}, v2_int64 = {0x7ffff7c12ac8, 0x0}, uint128 = 0x7ffff7c12ac8}
```

- **What:** It calls a function that we did not write: `Load_Map`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `1`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rcx` was `0x555557976` and is now `0x55555592f0d0`. `rdx` was `0xf` and is now `0x19`. `rsi` was `0x55555592f0d0` and is now `0x555557f6a490`. `rdi` was `0x5555556e2025` and is now `0x555557969974`. `r8` was `0x1e0` and is now `0x502010`. `r9` was `0x7bbd3f135f7cbb0c` and is now `0x7ffff7c12ac8`. `r10` was `0x5000000000000000` and is now `0xa`. `r11` was `0x0` and is now `0x7ffff7c12ac0`. `rip` was `0x555555562ca8` and is now `0x555555562cad`. The instruction is 5 bytes long (`e8 0e 1a 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 8 of 123, line 154: `call Next_Picture`

*begin a new picture*

```text
(gdb) x/i $rip
=> 0x555555562cad <main.main_Next>:    call   0x555555564ed5 <Next_Picture>
(gdb) nexti
(gdb) info registers
  rax 0x1                1                    * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
* rcx 0x2                2                    * r11 0x1                1                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cb2     <main.main_Next+5>   gs_base 0x0                0
* r8  0x1                1                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v8_half = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_float = {0xffffe640, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_double = {0x7fffffffe640, 0x7ffff4dbe82f}, v16_int8 = {0x40, 0xe6, 0xff, 0xff, 0xff, 0x7f, 0x0, 0x0, 0x2f, 0xe8, 0xdb, 0xf4, 0xff, 0x7f, 0x0, 0x0}, v8_int16 = {0xe640, 0xffff, 0x7fff, 0x0, 0xe82f, 0xf4db, 0x7fff, 0x0}, v4_int32 = {0xffffe640, 0x7fff, 0xf4dbe82f, 0x7fff}, v2_int64 = {0x7fffffffe640, 0x7ffff4dbe82f}, uint128 = 0x7ffff4dbe82f00007fffffffe640}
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
- **Registers:**  `rcx` was `0x55555592f0d0` and is now `0x2`. `rdx` was `0x19` and is now `0x0`. `rsi` was `0x555557f6a490` and is now `0x1`. `rdi` was `0x555557969974` and is now `0x7fffebd4d3ac`. `r8` was `0x502010` and is now `0x1`. `r9` was `0x7ffff7c12ac8` and is now `0x1`. `r10` was `0xa` and is now `0x7fffffffe5e0`. `r11` was `0x7ffff7c12ac0` and is now `0x1`. `rip` was `0x555555562cad` and is now `0x555555562cb2`. The instruction is 5 bytes long (`e8 23 22 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 123, line 155: `test eax, eax`

*should the window close?*

```text
(gdb) x/i $rip
=> 0x555555562cb2 <main.main_Next+5>:    test   eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cb4     <main.main_Next+7>   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `test` looks at `eax`, which holds `1`. It does `and` with itself, throws the result away and keeps only the flags. So the flags tell us if the number is 0 or below 0. The register stays as it is.
- **Registers:**  `rip` was `0x555555562cb2` and is now `0x555555562cb4`. The instruction is 2 bytes long (`85 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 123, line 156: `jz .main_Close`

*branch if it should*

```text
(gdb) x/i $rip
=> 0x555555562cb4 <main.main_Next+7>:    je     0x555555562cc2 <main.main_Close>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7c0     0x7fffffffe7c0       * rip    0x555555562cb6     <main.main_Next+9>   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
0x7fffffffe7f0:    0x00007fffffffe820    0x00007ffff7ab3eff
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555562cb4` and is now `0x555555562cb6`. The instruction is 2 bytes long (`74 0c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 123, line 157: `call Draw_All_Lines`

*draw all lines*

```text
(gdb) x/i $rip
=> 0x555555562cb6 <main.main_Next+9>:    call   0x555555562c57 <Draw_All_Lines.Draw_All_Lines_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b8     0x7fffffffe7b8       * rip    0x555555562c57     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
0x7fffffffe7e8:    0x0000555555562c85    0x00007fffffffe820
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562cbb`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_All_Lines`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7c0` and is now `0x7fffffffe7b8`. `rip` was `0x555555562cb6` and is now `0x555555562c57`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b8`, holds `bb 2c 56 55 55 55 00 00`. As a number that is `0x555555562cbb`.

#### Step 12 of 123, line 119: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c57 <Draw_All_Lines.Draw_All_Lines_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7b0     0x7fffffffe7b0       * rip    0x555555562c58     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
0x7fffffffe7e0:    0x00000001ffffe908    0x0000555555562c85
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7b8` becomes `0x7fffffffe7b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7b8` and is now `0x7fffffffe7b0`. `rip` was `0x555555562c57` and is now `0x555555562c58`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 13 of 123, line 120: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c58 <Draw_All_Lines.Draw_All_Lines_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a8     0x7fffffffe7a8       * rip    0x555555562c5a     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
0x7fffffffe7d8:    0x00007fffffffe8f8    0x00000001ffffe908
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe7b0` becomes `0x7fffffffe7a8`. Then the number `0x7fffffffe8f8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe7b0` and is now `0x7fffffffe7a8`. `rip` was `0x555555562c58` and is now `0x555555562c5a`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe7a8`, holds `f8 e8 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe8f8`.

#### Step 14 of 123, line 121: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555562c5a <Draw_All_Lines.Draw_All_Lines_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c5e     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rsp` held `0x7fffffffe7a8`. The processor calculates 0x7fffffffe7a8 − 8 = 0x7fffffffe7a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe7a8` and is now `0x7fffffffe7a0`. `rip` was `0x555555562c5a` and is now `0x555555562c5e`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 15 of 123, line 122: `mov rbx, [Line_List+List.items]`

*begin with the first line*

```text
(gdb) x/i $rip
=> 0x555555562c5e <Draw_All_Lines.Draw_All_Lines_Push_Registers+7>:    mov    rbx,QWORD PTR [rip+0x1826b3]        # 0x5555556e5318
(gdb) x/8xb 0x5555556e5318
0x5555556e5318:    0xf0    0x85    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
* rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe8f8     140737488349432        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c65     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/8xb 0x5555556e5318
0x5555556e5318:    0xf0    0x85    0x97    0x57    0x55    0x55    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5318`. It copies 8 bytes from the memory at `[Line_List+List.items]` into `rbx`. The number is `0x5555579785f0`. Before, `rbx` held `0`. That old number is gone now. The memory at `[Line_List+List.items]` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x5555579785f0`. `rip` was `0x555555562c5e` and is now `0x555555562c65`. The instruction is 7 bytes long (`48 8b 1d b3 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5318`: `f0 85 97 57 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x5555579785f0`.

#### Step 16 of 123, line 123: `mov r12d, [Line_List+List.count]`

*load the number of lines*

```text
(gdb) x/i $rip
=> 0x555555562c65 <Draw_All_Lines.Draw_All_Lines_Push_Registers+14>:    mov    r12d,DWORD PTR [rip+0x1826b4]        # 0x5555556e5320
(gdb) x/4xb 0x5555556e5320
0x5555556e5320:    0x4b    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffebd4d3ac     140737149981612        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6c     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/4xb 0x5555556e5320
0x5555556e5320:    0x4b    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e5320`. It copies 4 bytes from the memory at `[Line_List+List.count]` into `r12d`. The number is 75 (in hex `0x4b`). Before, `r12d` held `0xffffe8f8` (with a sign that is -5896). That old number is gone now. The memory at `[Line_List+List.count]` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe8f8` and is now `0x4b`. `rip` was `0x555555562c65` and is now `0x555555562c6c`. The instruction is 7 bytes long (`44 8b 25 b4 26 18 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e5320`: `4b 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 75 (in hex `0x4b`).

#### Step 17 of 123, line 125: `mov rdi, rbx`

*load the line*

```text
(gdb) x/i $rip
=> 0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6f     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x5555579785f0`. Before, `rdi` held `0x7fffebd4d3ac`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffebd4d3ac` and is now `0x5555579785f0`. `rip` was `0x555555562c6c` and is now `0x555555562c6f`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 123, line 126: `call Draw_Flat_Line`

*draw it*

```text
(gdb) x/i $rip
=> 0x555555562c6f <Draw_All_Lines.Draw_All_Lines_Next+3>:    call   0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe798     0x7fffffffe798       * rip    0x555555562bfe     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c74`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Flat_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7a0` and is now `0x7fffffffe798`. `rip` was `0x555555562c6f` and is now `0x555555562bfe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe798`, holds `74 2c 56 55 55 55 00 00`. As a number that is `0x555555562c74`.

#### Step 19 of 123, line 81: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bff     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe798` becomes `0x7fffffffe790`. Then the number `0x5555579785f0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe798` and is now `0x7fffffffe790`. `rip` was `0x555555562bfe` and is now `0x555555562bff`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe790`, holds `f0 85 97 57 55 55 00 00`. As a number that is `0x5555579785f0`.

#### Step 20 of 123, line 82: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bff <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe788     0x7fffffffe788       * rip    0x555555562c01     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe790` becomes `0x7fffffffe788`. Then the number 75 (in hex `0x4b`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe790` and is now `0x7fffffffe788`. `rip` was `0x555555562bff` and is now `0x555555562c01`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe788`, holds `4b 00 00 00 00 00 00 00`. As a number that is 75 (in hex `0x4b`).

#### Step 21 of 123, line 83: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c01 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c03     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe788` becomes `0x7fffffffe780`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe788` and is now `0x7fffffffe780`. `rip` was `0x555555562c01` and is now `0x555555562c03`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe780`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 22 of 123, line 84: `mov rbx, rdi`

*keep the line*

```text
(gdb) x/i $rip
=> 0x555555562c03 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c06     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x5555579785f0`. The same number was already there, so nothing looks different, but the copy did happen. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c06`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 123, line 85: `movss xmm0, [rbx+Line.x1]`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x5555579785f0
0x5555579785f0:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c0a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x5555579785f0
0x5555579785f0:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555579785f0`. That is the address: `0x5555579785f0`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x1]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c06` and is now `0x555555562c0a`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555579785f0`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 24 of 123, line 86: `movss xmm1, [rbx+Line.y1]`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c0a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+12>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x5555579785f4
0x5555579785f4:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c0f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x5555579785f4
0x5555579785f4:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555579785f0`. It calculates `rbx+0x4` and gets `0x5555579785f4`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y1]` into `xmm1`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c0a` and is now `0x555555562c0f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555579785f4`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 25 of 123, line 87: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c0f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+17>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c14`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe778`. `rip` was `0x555555562c0f` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe778`, holds `14 2c 56 55 55 55 00 00`. As a number that is `0x555555562c14`.

#### Step 26 of 123, line 62: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 27 of 123, line 63: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 0 + 40 = 40. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 28 of 123, line 64: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
* rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It makes a whole number from the float 40. It rounds to the nearest whole number, and `eax` becomes 40.
- **Registers:**  `rax` was `0x1` and is now `0x28`. `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 123, line 65: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 30 of 123, line 66: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 31 of 123, line 67: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x7fffffffe5e0     140737488348640        ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** It calculates with the lowest float of each register: 380 − 0 = 380. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 123, line 68: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136       * r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** It makes a whole number from the float 380. It rounds to the nearest whole number, and `r10d` becomes 380.
- **Registers:**  `r10` was `0x7fffffffe5e0` and is now `0x17c`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 123, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x4b               75                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c14     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c14`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe778` and is now `0x7fffffffe780`. `rip` was `0x555555562bfd` and is now `0x555555562c14`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe778`. There stood `14 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 123, line 88: `mov r12d, eax`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562c14 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+22>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                    * r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c17     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 40 (in hex `0x28`). Before, `r12d` held 75 (in hex `0x4b`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x4b` and is now `0x28`. `rip` was `0x555555562c14` and is now `0x555555562c17`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 123, line 89: `mov r13d, r10d`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562c17 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+25>:    mov    r13d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                    * r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c1a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r13d`. The number is 380 (in hex `0x17c`). Before, `r13d` held `1`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x17c`. `rip` was `0x555555562c17` and is now `0x555555562c1a`. The instruction is 3 bytes long (`45 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 123, line 90: `movss xmm0, [rbx+Line.x2]`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+28>:    movss  xmm0,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x5555579785f8
0x5555579785f8:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c1f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x5555579785f8
0x5555579785f8:    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555579785f0`. It calculates `rbx+0x8` and gets `0x5555579785f8`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x2]` into `xmm0`. The number is 0. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1f`. The instruction is 5 bytes long (`f3 0f 10 43 08`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555579785f8`: `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a float that is 0.

#### Step 37 of 123, line 91: `movss xmm1, [rbx+Line.y2]`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+33>:    movss  xmm1,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x5555579785fc
0x5555579785fc:    0x00    0x00    0xc0    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c24     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x5555579785fc
0x5555579785fc:    0x00    0x00    0xc0    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43c00000, 0x0, 0x0, 0x0}, v2_double = {0x43c00000, 0x0}, v16_int8 = {0x0, 0x0, 0xc0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43c0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43c00000, 0x0, 0x0, 0x0}, v2_int64 = {0x43c00000, 0x0}, uint128 = 0x43c00000}
```

- **What:** First the processor works out the address. `rbx` holds `0x5555579785f0`. It calculates `rbx+0xc` and gets `0x5555579785fc`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y2]` into `xmm1`. The number is 384. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1f` and is now `0x555555562c24`. The instruction is 5 bytes long (`f3 0f 10 4b 0c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555579785fc`: `00 00 c0 43`. The lowest byte stands first. Reading does not change them. As a float that is 384.

#### Step 38 of 123, line 92: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c24 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+38>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c29`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe778`. `rip` was `0x555555562c24` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe778`, holds `29 2c 56 55 55 55 00 00`. As a number that is `0x555555562c29`.

#### Step 39 of 123, line 62: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 0 × 0.35 = 0. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 40 of 123, line 63: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 0 + 40 = 40. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 41 of 123, line 64: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42200000, 0x0, 0x0, 0x0}, v2_double = {0x42200000, 0x0}, v16_int8 = {0x0, 0x0, 0x20, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4220, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42200000, 0x0, 0x0, 0x0}, v2_int64 = {0x42200000, 0x0}, uint128 = 0x42200000}
```

- **What:** It makes a whole number from the float 40. It rounds to the nearest whole number, and `eax` becomes 40.
- **Registers:**  `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 123, line 65: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43066666, 0x0, 0x0, 0x0}, v2_double = {0x43066666, 0x0}, v16_int8 = {0x66, 0x66, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43066666, 0x0, 0x0, 0x0}, v2_int64 = {0x43066666, 0x0}, uint128 = 0x43066666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 384 × 0.35 = 134.4. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 43 of 123, line 66: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 44 of 123, line 67: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0x17c              380                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4375999a, 0x0, 0x0, 0x0}, v2_double = {0x4375999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x75, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4375999a, 0x0, 0x0, 0x0}, v2_int64 = {0x4375999a, 0x0}, uint128 = 0x4375999a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43066666, 0x0, 0x0, 0x0}, v2_double = {0x43066666, 0x0}, v16_int8 = {0x66, 0x66, 0x6, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4306, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43066666, 0x0, 0x0, 0x0}, v2_int64 = {0x43066666, 0x0}, uint128 = 0x43066666}
```

- **What:** It calculates with the lowest float of each register: 380 − 134.4 = 245.6. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 123, line 68: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136       * r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x4375999a, 0x0, 0x0, 0x0}, v2_double = {0x4375999a, 0x0}, v16_int8 = {0x9a, 0x99, 0x75, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x4375, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x4375999a, 0x0, 0x0, 0x0}, v2_int64 = {0x4375999a, 0x0}, uint128 = 0x4375999a}
```

- **What:** It makes a whole number from the float 245.6. It rounds to the nearest whole number, and `r10d` becomes 246.
- **Registers:**  `r10` was `0x17c` and is now `0xf6`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 123, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0x1                1                      ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c29     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c29`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe778` and is now `0x7fffffffe780`. `rip` was `0x555555562bfd` and is now `0x555555562c29`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe778`. There stood `29 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 47 of 123, line 93: `mov r11d, GREEN`

*expect a wall*

```text
(gdb) x/i $rip
=> 0x555555562c29 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+43>:    mov    r11d,0xff88ff39
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0x1                1                      cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                    * r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c2f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff88ff39` into `r11d`. That fills 4 bytes. Before, `r11d` held `1`. That old number is gone now. `r11d` is the lower half of `r11`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r11` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c29` and is now `0x555555562c2f`. The instruction is 6 bytes long (`41 bb 39 ff 88 ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 123, line 94: `mov r9d, GRAY`

*color of an open line*

```text
(gdb) x/i $rip
=> 0x555555562c2f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+49>:    mov    r9d,0xff5a5446
(gdb) stepi
(gdb) info registers
  rax 0x28               40                   * r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c35     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It puts the number `0xff5a5446` into `r9d`. That fills 4 bytes. Before, `r9d` held `1`. That old number is gone now. `r9d` is the lower half of `r9`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r9` was `0x1` and is now `0xff5a5446`. `rip` was `0x555555562c2f` and is now `0x555555562c35`. The instruction is 6 bytes long (`41 b9 46 54 5a ff`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 123, line 95: `cmp qword [rbx+Line.back], 0`

*is there a room behind it?*

```text
(gdb) x/i $rip
=> 0x555555562c35 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+55>:    cmp    QWORD PTR [rbx+0x28],0x0
(gdb) x/8xb 0x555557978618
0x555557978618:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c3a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/8xb 0x555557978618
0x555557978618:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** First the processor works out the address. `rbx` holds `0x5555579785f0`. It calculates `rbx+0x28` and gets `0x555557978618`. `cmp` compares the memory at `[rbx+Line.back]`, which holds `0`, with the number `0`. Secretly it subtracts: 0 − 0 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555562c35` and is now `0x555555562c3a`. The instruction is 5 bytes long (`48 83 7b 28 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978618`: `00 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 50 of 123, line 96: `cmovne r11d, r9d`

*if so, one can look through*

```text
(gdb) x/i $rip
=> 0x555555562c3a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+60>:    cmovne r11d,r9d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
  rdi 0x5555579785f0     93825030129136         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c3e     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. The answer is no, so it copies nothing and `r11d` keeps `0xff88ff39` (with a sign that is -7798983).
- **Registers:**  `rip` was `0x555555562c3a` and is now `0x555555562c3e`. The instruction is 4 bytes long (`45 0f 45 d9`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 123, line 97: `mov edi, r12d`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c3e <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+64>:    mov    edi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
  rsi 0x1                1                      r13 0x17c              380                    fs     0x0                0
* rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c41     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r12d` into `edi`. The number is 40 (in hex `0x28`). Before, `edi` held `0x579785f0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x5555579785f0` and is now `0x28`. `rip` was `0x555555562c3e` and is now `0x555555562c41`. The instruction is 3 bytes long (`44 89 e7`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 123, line 98: `mov esi, r13d`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c41 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+67>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x0                0                      r12 0x28               40                     es     0x0                0
* rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c44     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 380 (in hex `0x17c`). Before, `esi` held `1`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x17c`. `rip` was `0x555555562c41` and is now `0x555555562c44`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 123, line 99: `mov edx, eax`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c44 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+70>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0x2                2                      r11 0xff88ff39         4287168313             ds     0x0                0
* rdx 0x28               40                     r12 0x28               40                     es     0x0                0
  rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c46     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is 40 (in hex `0x28`). Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x28`. `rip` was `0x555555562c44` and is now `0x555555562c46`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 123, line 100: `mov ecx, r10d`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c46 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+72>:    mov    ecx,r10d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
* rcx 0xf6               246                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x28               40                     r12 0x28               40                     es     0x0                0
  rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c49     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x1                1                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `ecx`. The number is 246 (in hex `0xf6`). Before, `ecx` held `2`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x2` and is now `0xf6`. `rip` was `0x555555562c46` and is now `0x555555562c49`. The instruction is 3 bytes long (`44 89 d1`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 123, line 101: `mov r8d, r11d`

*the color is place 5*

```text
(gdb) x/i $rip
=> 0x555555562c49 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+75>:    mov    r8d,r11d
(gdb) stepi
(gdb) info registers
  rax 0x28               40                     r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0xf6               246                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x28               40                     r12 0x28               40                     es     0x0                0
  rsi 0x17c              380                    r13 0x17c              380                    fs     0x0                0
  rdi 0x28               40                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c4c     <Draw_Flat_Line.Dra…   gs_base 0x0                0
* r8  0xff88ff39         4287168313             eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r11d` into `r8d`. The number is `0xff88ff39` (with a sign that is -7798983). Before, `r8d` held `1`. That old number is gone now. `r11d` still holds its number, because `mov` only copies. `r8d` is the lower half of `r8`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r8` was `0x1` and is now `0xff88ff39`. `rip` was `0x555555562c49` and is now `0x555555562c4c`. The instruction is 3 bytes long (`45 89 d8`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 123, line 102: `call DrawLine wrt ..plt`

*draw the line*

```text
(gdb) x/i $rip
=> 0x555555562c4c <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+78>:    call   0x555555619a60 <DrawLine>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555562c51
(gdb) continue
(gdb) info registers
* rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
* rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
* rdx 0x555555905e88     93824996105864         r12 0x28               40                     es     0x0                0
* rsi 0x555558043410     93825037251600         r13 0x17c              380                    fs     0x0                0
* rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c51     <Draw_Flat_Line.Dra…   gs_base 0x0                0
* r8  0x5555580a4cd0     93825037651152       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004b
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_double = {0xbf7ffcb9, 0x0}, v16_int8 = {0xb9, 0xfc, 0x7f, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0xfcb9, 0xbf7f, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf7ffcb9, 0x0, 0x0, 0x0}, v2_int64 = {0xbf7ffcb9, 0x0}, uint128 = 0xbf7ffcb9}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43760000, 0x0, 0x0, 0x0}, v2_double = {0x43760000, 0x0}, v16_int8 = {0x0, 0x0, 0x76, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4376, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43760000, 0x0, 0x0, 0x0}, v2_int64 = {0x43760000, 0x0}, uint128 = 0x43760000}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xbf800000, 0x0, 0x0, 0x0}, v2_double = {0xbf800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0xbf, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0xbf80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xbf800000, 0x0, 0x0, 0x0}, v2_int64 = {0xbf800000, 0x0}, uint128 = 0xbf800000}
```

- **What:** It calls a function that we did not write: `DrawLine wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x28` and is now `0x555555905e88`. `rcx` was `0xf6` and is now `0xff`. `rdx` was `0x28` and is now `0x555555905e88`. `rsi` was `0x17c` and is now `0x555558043410`. `rdi` was `0x28` and is now `0x555558043410`. `r8` was `0xff88ff39` and is now `0x5555580a4cd0`. `rip` was `0x555555562c4c` and is now `0x555555562c51`. The instruction is 5 bytes long (`e8 0f 6e 0b 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 123, line 104: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c51 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x28               40                     es     0x0                0
  rsi 0x555558043410     93825037251600       * r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe788     0x7fffffffe788       * rip    0x555555562c53     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe788:    0x000000000000004b    0x00005555579785f0
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe780` becomes `0x7fffffffe788`.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe788`. `r13` was `0x17c` and is now `0x1`. `rip` was `0x555555562c51` and is now `0x555555562c53`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe780`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 123, line 105: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c53 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+2>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x4b               75                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562c55     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x00005555579785f0    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: 75 (in hex `0x4b`). Then `rsp` becomes 8 larger: `0x7fffffffe788` becomes `0x7fffffffe790`.
- **Registers:**  `rsp` was `0x7fffffffe788` and is now `0x7fffffffe790`. `r12` was `0x28` and is now `0x4b`. `rip` was `0x555555562c53` and is now `0x555555562c55`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe788`. There stood `4b 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 123, line 106: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555562c55 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+4>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4b               75                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe798     0x7fffffffe798       * rip    0x555555562c56     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0x5555579785f0`. Then `rsp` becomes 8 larger: `0x7fffffffe790` becomes `0x7fffffffe798`.
- **Registers:**  `rsp` was `0x7fffffffe790` and is now `0x7fffffffe798`. `rip` was `0x555555562c55` and is now `0x555555562c56`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe790`. There stood `f0 85 97 57 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 123, line 107: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562c56 <Draw_Flat_Line.Draw_Flat_Line_Pop_Registers+5>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x5555579785f0     93825030129136         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4b               75                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c74     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c74`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe798` and is now `0x7fffffffe7a0`. `rip` was `0x555555562c56` and is now `0x555555562c74`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe798`. There stood `74 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 61 of 123, line 127: `add rbx, Line_size`

*go to the next line*

```text
(gdb) x/i $rip
=> 0x555555562c74 <Draw_All_Lines.Draw_All_Lines_Next+8>:    add    rbx,0x30
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
* rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4b               75                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c78     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `rbx` held `0x5555579785f0`. The processor calculates 0x5555579785f0 + 48 = 0x555557978620 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x5555579785f0` and is now `0x555557978620`. `rip` was `0x555555562c74` and is now `0x555555562c78`. The instruction is 4 bytes long (`48 83 c3 30`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 123, line 128: `dec r12d`

*one less to do*

```text
(gdb) x/i $rip
=> 0x555555562c78 <Draw_All_Lines.Draw_All_Lines_Next+12>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c7b     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** `r12d` held 75 (in hex `0x4b`). `dec` subtracts 1, and now it holds 74 (in hex `0x4a`).
- **Registers:**  `r12` was `0x4b` and is now `0x4a`. `rip` was `0x555555562c78` and is now `0x555555562c7b`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 123, line 129: `jnz .Draw_All_Lines_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555562c7b <Draw_All_Lines.Draw_All_Lines_Next+15>:    jne    0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555558043410     93825037251600         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6c     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Draw_All_Lines_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555562c7b` and is now `0x555555562c6c`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 123, line 125: `mov rdi, rbx`

*load the line*

```text
(gdb) x/i $rip
=> 0x555555562c6c <Draw_All_Lines.Draw_All_Lines_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
* rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe7a0     0x7fffffffe7a0       * rip    0x555555562c6f     <Draw_All_Lines.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
0x7fffffffe7d0:    0x0000000000000001    0x00007fffffffe8f8
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555557978620`. Before, `rdi` held `0x555558043410`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555558043410` and is now `0x555557978620`. `rip` was `0x555555562c6c` and is now `0x555555562c6f`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 123, line 126: `call Draw_Flat_Line`

*draw it*

```text
(gdb) x/i $rip
=> 0x555555562c6f <Draw_All_Lines.Draw_All_Lines_Next+3>:    call   0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe798     0x7fffffffe798       * rip    0x555555562bfe     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
0x7fffffffe7c8:    0x00007ffff7a2a601    0x0000000000000001
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c74`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Draw_Flat_Line`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe7a0` and is now `0x7fffffffe798`. `rip` was `0x555555562c6f` and is now `0x555555562bfe`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe798`, holds `74 2c 56 55 55 55 00 00`. As a number that is `0x555555562c74`.

#### Step 66 of 123, line 81: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bfe <Draw_Flat_Line.Draw_Flat_Line_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe790     0x7fffffffe790       * rip    0x555555562bff     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
0x7fffffffe7c0:    0x0000000000000000    0x00007ffff7a2a601
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe798` becomes `0x7fffffffe790`. Then the number `0x555557978620` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe798` and is now `0x7fffffffe790`. `rip` was `0x555555562bfe` and is now `0x555555562bff`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe790`, holds `20 86 97 57 55 55 00 00`. As a number that is `0x555557978620`.

#### Step 67 of 123, line 82: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562bff <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe788     0x7fffffffe788       * rip    0x555555562c01     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
0x7fffffffe7b8:    0x0000555555562cbb    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe790` becomes `0x7fffffffe788`. Then the number 74 (in hex `0x4a`) is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe790` and is now `0x7fffffffe788`. `rip` was `0x555555562bff` and is now `0x555555562c01`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe788`, holds `4a 00 00 00 00 00 00 00`. As a number that is 74 (in hex `0x4a`).

#### Step 68 of 123, line 83: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555562c01 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c03     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe788` becomes `0x7fffffffe780`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe788` and is now `0x7fffffffe780`. `rip` was `0x555555562c01` and is now `0x555555562c03`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe780`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 69 of 123, line 84: `mov rbx, rdi`

*keep the line*

```text
(gdb) x/i $rip
=> 0x555555562c03 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+5>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c06     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555557978620`. The same number was already there, so nothing looks different, but the copy did happen. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555562c03` and is now `0x555555562c06`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 123, line 85: `movss xmm0, [rbx+Line.x1]`

*load X of the start*

```text
(gdb) x/i $rip
=> 0x555555562c06 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+8>:    movss  xmm0,DWORD PTR [rbx]
(gdb) x/4xb 0x555557978620
0x555557978620:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c0a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x555557978620
0x555557978620:    0x00    0x00    0x40    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978620`. That is the address: `0x555557978620`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x1]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c06` and is now `0x555555562c0a`. The instruction is 4 bytes long (`f3 0f 10 03`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978620`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 71 of 123, line 86: `movss xmm1, [rbx+Line.y1]`

*load Y of the start*

```text
(gdb) x/i $rip
=> 0x555555562c0a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+12>:    movss  xmm1,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555557978624
0x555557978624:    0x00    0x00    0x00    0x43
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c0f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x555557978624
0x555557978624:    0x00    0x00    0x00    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43000000, 0x0, 0x0, 0x0}, v2_double = {0x43000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4300, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43000000, 0x0, 0x0, 0x0}, v2_int64 = {0x43000000, 0x0}, uint128 = 0x43000000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978620`. It calculates `rbx+0x4` and gets `0x555557978624`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y1]` into `xmm1`. The number is 128. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c0a` and is now `0x555555562c0f`. The instruction is 5 bytes long (`f3 0f 10 4b 04`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978624`: `00 00 00 43`. The lowest byte stands first. Reading does not change them. As a float that is 128.

#### Step 72 of 123, line 87: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c0f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+17>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c14`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe778`. `rip` was `0x555555562c0f` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe778`, holds `14 2c 56 55 55 55 00 00`. As a number that is `0x555555562c14`.

#### Step 73 of 123, line 62: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42866666, 0x0, 0x0, 0x0}, v2_double = {0x42866666, 0x0}, v16_int8 = {0x66, 0x66, 0x86, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42866666, 0x0, 0x0, 0x0}, v2_int64 = {0x42866666, 0x0}, uint128 = 0x42866666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 192 × 0.35 = 67.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 74 of 123, line 63: `addss xmm0, [Left_Edge]`

*leave some room*

```text
(gdb) x/i $rip
=> 0x555555562bd8 <Flat_Place.Flat_Place_Start+8>:    addss  xmm0,DWORD PTR [rip+0x17f44b]        # 0x5555556e202b
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x555555905e88     93824996105864         r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202b
0x5555556e202b:    0x00    0x00    0x20    0x42
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202b`. That is the place that we call `Left_Edge`. It calculates with the lowest float of each register: 67.2 + 40 = 107.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd8` and is now `0x555555562be0`. The instruction is 8 bytes long (`f3 0f 58 05 4b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202b` (`Left_Edge`): `00 00 20 42`. The lowest byte stands first. Reading does not change them. As a float that is 40.

#### Step 75 of 123, line 64: `cvtss2si eax, xmm0`

*X as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562be0 <Flat_Place.Flat_Place_Start+16>:    cvtss2si eax,xmm0
(gdb) stepi
(gdb) info registers
* rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562be4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42d66666, 0x0, 0x0, 0x0}, v2_double = {0x42d66666, 0x0}, v16_int8 = {0x66, 0x66, 0xd6, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x42d6, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42d66666, 0x0, 0x0, 0x0}, v2_int64 = {0x42d66666, 0x0}, uint128 = 0x42d66666}
```

- **What:** It makes a whole number from the float 107.2. It rounds to the nearest whole number, and `eax` becomes 107.
- **Registers:**  `rax` was `0x555555905e88` and is now `0x6b`. `rip` was `0x555555562be0` and is now `0x555555562be4`. The instruction is 4 bytes long (`f3 0f 2d c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 123, line 65: `mulss xmm1, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562be4 <Flat_Place.Flat_Place_Start+20>:    mulss  xmm1,DWORD PTR [rip+0x17f447]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bec     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42333333, 0x0, 0x0, 0x0}, v2_double = {0x42333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42333333, 0x0, 0x0, 0x0}, v2_int64 = {0x42333333, 0x0}, uint128 = 0x42333333}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 128 × 0.35 = 44.8. The result goes into the lowest 4 bytes of `xmm1`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562be4` and is now `0x555555562bec`. The instruction is 8 bytes long (`f3 0f 59 0d 47 f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

#### Step 77 of 123, line 66: `movss xmm0, [Lower_Edge]`

*load the lower edge*

```text
(gdb) x/i $rip
=> 0x555555562bec <Flat_Place.Flat_Place_Start+28>:    movss  xmm0,DWORD PTR [rip+0x17f43b]        # 0x5555556e202f
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf4     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e202f
0x5555556e202f:    0x00    0x00    0xbe    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43be0000, 0x0, 0x0, 0x0}, v2_double = {0x43be0000, 0x0}, v16_int8 = {0x0, 0x0, 0xbe, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x43be, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43be0000, 0x0, 0x0, 0x0}, v2_int64 = {0x43be0000, 0x0}, uint128 = 0x43be0000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e202f`. That is the place that we call `Lower_Edge`. It copies one float, 4 bytes, from the memory at `[Lower_Edge]` into `xmm0`. The number is 380. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562bec` and is now `0x555555562bf4`. The instruction is 8 bytes long (`f3 0f 10 05 3b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e202f` (`Lower_Edge`): `00 00 be 43`. The lowest byte stands first. Reading does not change them. As a float that is 380.

#### Step 78 of 123, line 67: `subss xmm0, xmm1`

*the screen counts down*

```text
(gdb) x/i $rip
=> 0x555555562bf4 <Flat_Place.Flat_Place_Start+36>:    subss  xmm0,xmm1
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0xf6               246                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bf8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a7999a, 0x0, 0x0, 0x0}, v2_double = {0x43a7999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xa7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a7999a, 0x0, 0x0, 0x0}, v2_int64 = {0x43a7999a, 0x0}, uint128 = 0x43a7999a}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42333333, 0x0, 0x0, 0x0}, v2_double = {0x42333333, 0x0}, v16_int8 = {0x33, 0x33, 0x33, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x3333, 0x4233, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42333333, 0x0, 0x0, 0x0}, v2_int64 = {0x42333333, 0x0}, uint128 = 0x42333333}
```

- **What:** It calculates with the lowest float of each register: 380 − 44.8 = 335.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bf4` and is now `0x555555562bf8`. The instruction is 4 bytes long (`f3 0f 5c c1`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 123, line 68: `cvtss2si r10d, xmm0`

*Y as a whole number*

```text
(gdb) x/i $rip
=> 0x555555562bf8 <Flat_Place.Flat_Place_Start+40>:    cvtss2si r10d,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184       * r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bfd     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c14    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43a7999a, 0x0, 0x0, 0x0}, v2_double = {0x43a7999a, 0x0}, v16_int8 = {0x9a, 0x99, 0xa7, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x999a, 0x43a7, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43a7999a, 0x0, 0x0, 0x0}, v2_int64 = {0x43a7999a, 0x0}, uint128 = 0x43a7999a}
```

- **What:** It makes a whole number from the float 335.2. It rounds to the nearest whole number, and `r10d` becomes 335.
- **Registers:**  `r10` was `0xf6` and is now `0x14f`. `rip` was `0x555555562bf8` and is now `0x555555562bfd`. The instruction is 5 bytes long (`f3 44 0f 2d d0`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 123, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555562bfd <Flat_Place.Flat_Place_Start+45>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x4a               74                     es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c14     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555562c14`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe778` and is now `0x7fffffffe780`. `rip` was `0x555555562bfd` and is now `0x555555562c14`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe778`. There stood `14 2c 56 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 81 of 123, line 88: `mov r12d, eax`

*keep X*

```text
(gdb) x/i $rip
=> 0x555555562c14 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+22>:    mov    r12d,eax
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864       * r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x1                1                      fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c17     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `eax` into `r12d`. The number is 107 (in hex `0x6b`). Before, `r12d` held 74 (in hex `0x4a`). That old number is gone now. `eax` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x4a` and is now `0x6b`. `rip` was `0x555555562c14` and is now `0x555555562c17`. The instruction is 3 bytes long (`41 89 c4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 123, line 89: `mov r13d, r10d`

*keep Y*

```text
(gdb) x/i $rip
=> 0x555555562c17 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+25>:    mov    r13d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600       * r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c1a     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It copies 4 bytes from `r10d` into `r13d`. The number is 335 (in hex `0x14f`). Before, `r13d` held `1`. That old number is gone now. `r10d` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0x14f`. `rip` was `0x555555562c17` and is now `0x555555562c1a`. The instruction is 3 bytes long (`45 89 d5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 123, line 90: `movss xmm0, [rbx+Line.x2]`

*load X of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1a <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+28>:    movss  xmm0,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555557978628
0x555557978628:    0x00    0x00    0x40    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c1f     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x555557978628
0x555557978628:    0x00    0x00    0x40    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43400000, 0x0, 0x0, 0x0}, v2_double = {0x43400000, 0x0}, v16_int8 = {0x0, 0x0, 0x40, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4340, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43400000, 0x0, 0x0, 0x0}, v2_int64 = {0x43400000, 0x0}, uint128 = 0x43400000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978620`. It calculates `rbx+0x8` and gets `0x555557978628`. It copies one float, 4 bytes, from the memory at `[rbx+Line.x2]` into `xmm0`. The number is 192. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1a` and is now `0x555555562c1f`. The instruction is 5 bytes long (`f3 0f 10 43 08`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555557978628`: `00 00 40 43`. The lowest byte stands first. Reading does not change them. As a float that is 192.

#### Step 84 of 123, line 91: `movss xmm1, [rbx+Line.y2]`

*load Y of the end*

```text
(gdb) x/i $rip
=> 0x555555562c1f <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+33>:    movss  xmm1,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x55555797862c
0x55555797862c:    0x00    0x00    0x80    0x43
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe780     0x7fffffffe780       * rip    0x555555562c24     <Draw_Flat_Line.Dra…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe780:    0x0000000000000001    0x000000000000004a
0x7fffffffe790:    0x0000555557978620    0x0000555555562c74
0x7fffffffe7a0:    0x00007fffffffe870    0x00007fffffffe8f8
0x7fffffffe7b0:    0x0000000000000000    0x0000555555562cbb
(gdb) x/4xb 0x55555797862c
0x55555797862c:    0x00    0x00    0x80    0x43
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x43800000, 0x0, 0x0, 0x0}, v2_double = {0x43800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x43, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4380, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x43800000, 0x0, 0x0, 0x0}, v2_int64 = {0x43800000, 0x0}, uint128 = 0x43800000}
```

- **What:** First the processor works out the address. `rbx` holds `0x555557978620`. It calculates `rbx+0xc` and gets `0x55555797862c`. It copies one float, 4 bytes, from the memory at `[rbx+Line.y2]` into `xmm1`. The number is 256. Because it comes from memory, the other 12 bytes of the register become 0.
- **Registers:**  `rip` was `0x555555562c1f` and is now `0x555555562c24`. The instruction is 5 bytes long (`f3 0f 10 4b 0c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555797862c`: `00 00 80 43`. The lowest byte stands first. Reading does not change them. As a float that is 256.

#### Step 85 of 123, line 92: `call Flat_Place`

*where is it on the screen?*

```text
(gdb) x/i $rip
=> 0x555555562c24 <Draw_Flat_Line.Draw_Flat_Line_Push_Registers+38>:    call   0x555555562bd0 <Flat_Place.Flat_Place_Start>
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
* rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd0     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555562c29`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Flat_Place`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe780` and is now `0x7fffffffe778`. `rip` was `0x555555562c24` and is now `0x555555562bd0`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe778`, holds `29 2c 56 55 55 55 00 00`. As a number that is `0x555555562c29`.

#### Step 86 of 123, line 62: `mulss xmm0, [Small]`

*make it smaller*

```text
(gdb) x/i $rip
=> 0x555555562bd0 <Flat_Place.Flat_Place_Start>:    mulss  xmm0,DWORD PTR [rip+0x17f45b]        # 0x5555556e2033
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) stepi
(gdb) info registers
  rax 0x6b               107                    r9  0xff5a5446         4284109894             cs     0x33               51
  rbx 0x555557978620     93825030129184         r10 0x14f              335                    ss     0x2b               43
  rcx 0xff               255                    r11 0xff88ff39         4287168313             ds     0x0                0
  rdx 0x555555905e88     93824996105864         r12 0x6b               107                    es     0x0                0
  rsi 0x555558043410     93825037251600         r13 0x14f              335                    fs     0x0                0
  rdi 0x555557978620     93825030129184         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe870     0x7fffffffe870         r15 0x5555556e0d58     93824993856856         fs_base 0x7ffff7d00740     140737350993728
  rsp 0x7fffffffe778     0x7fffffffe778       * rip    0x555555562bd8     <Flat_Place.Flat_Pl…   gs_base 0x0                0
  r8  0x5555580a4cd0     93825037651152         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe778:    0x0000555555562c29    0x0000000000000001
0x7fffffffe788:    0x000000000000004a    0x0000555557978620
0x7fffffffe798:    0x0000555555562c74    0x00007fffffffe870
0x7fffffffe7a8:    0x00007fffffffe8f8    0x0000000000000000
(gdb) x/4xb 0x5555556e2033
0x5555556e2033:    0x33    0x33    0xb3    0x3e
(gdb) x/39xb 0x5555556e2010
0x5555556e2010:    0x4d    0x61    0x70    0x00    0x2e    0x2e    0x2f    0x77
0x5555556e2018:    0x61    0x64    0x73    0x2f    0x62    0x6f    0x6f    0x6b
0x5555556e2020:    0x2e    0x77    0x61    0x64    0x00    0x4d    0x41    0x50
0x5555556e2028:    0x30    0x31    0x00    0x00    0x00    0x20    0x42    0x00
0x5555556e2030:    0x00    0xbe    0x43    0x33    0x33    0xb3    0x3e
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x42866666, 0x0, 0x0, 0x0}, v2_double = {0x42866666, 0x0}, v16_int8 = {0x66, 0x66, 0x86, 0x42, 0x0 <repeats 12 times>}, v8_int16 = {0x6666, 0x4286, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x42866666, 0x0, 0x0, 0x0}, v2_int64 = {0x42866666, 0x0}, uint128 = 0x42866666}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x5555556e2033`. That is the place that we call `Small`. It calculates with the lowest float of each register: 192 × 0.35 = 67.2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555562bd0` and is now `0x555555562bd8`. The instruction is 8 bytes long (`f3 0f 59 05 5b f4 17 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x5555556e2033` (`Small`): `33 33 b3 3e`. The lowest byte stands first. Reading does not change them. As a float that is 0.35.

**This page shows the steps 1 to 86 of the 123 steps of `above`.** You find all of them in the extra book [55-map.pdf](../textbook/steps/55-map.pdf).

The other steps follow in [Week 79a](../WEEK079/WEEK079a.md).

---

## More Programs

The extra book [55-map.pdf](../textbook/steps/55-map.pdf) shows the steps of the other programs of this chapter, too: `actions` (129), `broken` (123), `fixed` (123), `rooms` (254), `walker` (216).

[Back to Week 78](WEEK078.md)
