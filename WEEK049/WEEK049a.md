# Week 49a: Every Line and Every Step in GDB

This is the second notebook of [Week 49](WEEK049.md), *Structs: Offsets, Padding and Data That Knows What to Do*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `offsets.asm`: the source code

```nasm
;
; FILE: offsets.asm
;
; DESCRIPTION:
; Names for the parts of a struct.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Robot:
  dd        4, 7, 50, 2                                         ; column, row, health, speed
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for the robot
Text_Size:
  db        "size %d", 10, 0                                    ; line for the size

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Reads three parts of one enemy.
;
; @details rbx is the address of the enemy.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Robot]                                        ; load address of the enemy
  mov       esi, [rbx+Enemy.x]                                  ; load the column
  mov       edx, [rbx+Enemy.y]                                  ; load the row
  mov       ecx, [rbx+Enemy.health]                             ; load the health
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Size]                                    ; load address of the line
  mov       esi, Enemy_size                                     ; load the size of one enemy
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Enemy`                                             | It begins the plan of a thing with several fields, called `Enemy`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.x:`                                                     | A name for this place inside the data.                       |
| 20       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 21       | `.y:`                                                     | A name for this place inside the data.                       |
| 22       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 23       | `.health:`                                                | A name for this place inside the data.                       |
| 24       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 25       | `.speed:`                                                 | A name for this place inside the data.                       |
| 26       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                                                | The plan ends here. NASM now also knows `Enemy_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Robot:`                                                  | A name for the memory that follows. In the code, `Robot` is the address of its first byte, and `[Robot]` is what lies there. |
| 35       | `dd 4, 7, 50, 2`                                          | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 36       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 37       | `db "x %d y %d health %d", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `Text_Size:`                                              | A name for the memory that follows. In the code, `Text_Size` is the address of its first byte, and `[Text_Size]` is what lies there. |
| 39       | `db "size %d", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Reads three parts of one enemy. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `lea rbx, [Robot]`                                        | It works out the address of `Robot` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `mov esi, [rbx+Enemy.x]`                                  | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.x`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 60       | `mov edx, [rbx+Enemy.y]`                                  | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.y`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 61       | `mov ecx, [rbx+Enemy.health]`                             | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.health`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 62       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `lea rdi, [Text_Size]`                                    | It works out the address of `Text_Size` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov esi, Enemy_size`                                     | It puts the number `Enemy_size` (the bytes of one whole `Enemy`) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 67       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 72       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 78       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `offsets` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK049
$ nasm -f elf64 offsets.asm
$ gcc offsets.o -o offsets
$ gdb -q ./offsets
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 49 offsets
```

#### Step 1 of 15, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 15, line 58: `lea rbx, [Robot]`

*load address of the enemy*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    lea    rbx,[rip+0x2ec8]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555148     <main+8>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Robot`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555141` and is now `0x555555555148`. The instruction is 7 bytes long (`48 8d 1d c8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 15, line 59: `mov esi, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x555555555148 <main+8>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514a     <main+10>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Robot`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `esi`. The number is `4`. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x4`. `rip` was `0x555555555148` and is now `0x55555555514a`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Robot`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 4 of 15, line 60: `mov edx, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x55555555514a <main+10>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514d     <main+13>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558014
0x555555558014:    0x07    0x00    0x00    0x00
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x4` and gets `0x555555558014`. That is the place that we call `Robot+4`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `edx`. The number is `7`. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x7`. `rip` was `0x55555555514a` and is now `0x55555555514d`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Robot+4`): `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 5 of 15, line 61: `mov ecx, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x55555555514d <main+13>:    mov    ecx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x32               50                     r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555150     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x8` and gets `0x555555558018`. That is the place that we call `Robot+8`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `ecx`. The number is 50 (in hex `0x32`). Before, `ecx` held `0x55557dc0`. That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x32`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`8b 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Robot+8`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 6 of 15, line 62: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <main+16>:    lea    rdi,[rip+0x2ec9]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main+23>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558020`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d c9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 15, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555157 <main+23>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555159     <main+25>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 15, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555159 <main+25>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main+30>           gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x32` and is now `0x0`. `rdx` was `0x7` and is now `0x0`. `rsi` was `0x4` and is now `0x3`. `rdi` was `0x555555558020` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555159` and is now `0x55555555515e`. The instruction is 5 bytes long (`e8 d2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 15, line 65: `lea rdi, [Text_Size]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515e <main+30>:    lea    rdi,[rip+0x2ed2]        # 0x555555558037
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main+37>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558037` goes into `rdi`. This is the address of `Text_Size`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558037`. `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`48 8d 3d d2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 15, line 66: `mov esi, Enemy_size`

*load the size of one enemy*

```text
(gdb) x/i $rip
=> 0x555555555165 <main+37>:    mov    esi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516a     <main+42>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `esi`. That fills 4 bytes. Before, `esi` held `3`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x3` and is now `0x10`. `rip` was `0x555555555165` and is now `0x55555555516a`. The instruction is 5 bytes long (`be 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 15, line 67: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516a <main+42>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main+44>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x55555555516a` and is now `0x55555555516c`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 15, line 68: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516c <main+44>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555171
(gdb) continue
(gdb) info registers
* rax 0x8                8                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `8`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x8`. `rsi` was `0x10` and is now `0x7fffffffe801`. `rdi` was `0x555555558037` and is now `0x7fffffffe7d0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516c` and is now `0x555555555171`. The instruction is 5 bytes long (`e8 bf fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 13 of 15, line 70: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `8`.
- **Registers:**  `rax` was `0x8` and is now `0x0`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 15, line 71: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555174     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555173` and is now `0x555555555174`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 15 of 15, line 72: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x10226451e69e38cc
(gdb) x/48xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00    0x07    0x00    0x00    0x00
0x555555558018:    0x32    0x00    0x00    0x00    0x02    0x00    0x00    0x00
0x555555558020:    0x78    0x20    0x25    0x64    0x20    0x20    0x79    0x20
0x555555558028:    0x25    0x64    0x20    0x20    0x68    0x65    0x61    0x6c
0x555555558030:    0x74    0x68    0x20    0x25    0x64    0x0a    0x00    0x73
0x555555558038:    0x69    0x7a    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555174` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `enemies.asm`: the source code

```nasm
;
; FILE: enemies.asm
;
; DESCRIPTION:
; Three enemies in one list.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Enemy                                                     ; one enemy
.x:
  resd      1                                                   ; column
.y:
  resd      1                                                   ; row
.health:
  resd      1                                                   ; points until it is defeated
.speed:
  resd      1                                                   ; places that it moves in one step
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Enemies:
  dd        4, 7, 50, 2                                         ; enemy 0: x, y, health, speed
  dd        9, 3, 20, 1                                         ; enemy 1
  dd        1, 5, 80, 3                                         ; enemy 2
Enemies_End:
Text:
  db        "x %d  y %d  health %d", 10, 0                      ; line for one enemy

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Subtracts damage from one enemy.
;
; @details It gets an address, so it works for every enemy.
;
; @param   rdi  address of the enemy
; @param   esi  the damage
; @retval  eax  the health that is left
;
Hurt:
.Hurt_Calculate:
  mov       eax, [rdi+Enemy.health]                             ; load the health
  sub       eax, esi                                            ; subtract the damage
  jns       .Hurt_Store                                         ; branch if it is not below 0
  xor       eax, eax                                            ; stop at 0
.Hurt_Store:
  mov       [rdi+Enemy.health], eax                             ; store the new health
  ret                                                           ; return to caller

;
; @brief   Shows all enemies.
;
; @details rbx goes from one enemy to the next. Its size is the step.
;
; @param   None
; @retval  None
;
Show_Enemies:
.Show_Enemies_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Enemies]                                      ; load address of the first enemy
.Show_Enemies_Next:
  mov       esi, [rbx+Enemy.x]                                  ; load the column
  mov       edx, [rbx+Enemy.y]                                  ; load the row
  mov       ecx, [rbx+Enemy.health]                             ; load the health
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show one enemy
  add       rbx, Enemy_size                                     ; go to the next enemy
  lea       rax, [Enemies_End]                                  ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .Show_Enemies_Next                                  ; repeat for all
.Show_Enemies_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Hurts enemy 1 and shows all.
;
; @details The address is the start plus the number times the size.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Enemies+1*Enemy_size]                         ; load address of enemy 1
  mov       esi, 35                                             ; load the damage
  call      Hurt                                                ; hurt it
  call      Show_Enemies                                        ; show all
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Enemy`                                             | It begins the plan of a thing with several fields, called `Enemy`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.x:`                                                     | A name for this place inside the data.                       |
| 20       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 21       | `.y:`                                                     | A name for this place inside the data.                       |
| 22       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 23       | `.health:`                                                | A name for this place inside the data.                       |
| 24       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 25       | `.speed:`                                                 | A name for this place inside the data.                       |
| 26       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 27       | `endstruc`                                                | The plan ends here. NASM now also knows `Enemy_size`, the number of bytes of one whole thing. |
| 33       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 34       | `Enemies:`                                                | A name for the memory that follows. In the code, `Enemies` is the address of its first byte, and `[Enemies]` is what lies there. |
| 35       | `dd 4, 7, 50, 2`                                          | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 36       | `dd 9, 3, 20, 1`                                          | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 37       | `dd 1, 5, 80, 3`                                          | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 38       | `Enemies_End:`                                            | A name for the memory that follows. In the code, `Enemies_End` is the address of its first byte, and `[Enemies_End]` is what lies there. |
| 39       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 40       | `db "x %d y %d health %d", 10, 0`                         | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 46       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `Hurt:`                                                   | The function `Hurt` begins here. What it does: Subtracts damage from one enemy. |
| 58       | `.Hurt_Calculate:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hurt_Calculate`. |
| 59       | `mov eax, [rdi+Enemy.health]`                             | It goes to the memory at the address in `rdi` plus the distance of the field `Enemy.health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 60       | `sub eax, esi`                                            | It subtracts the number in `esi` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 61       | `jns .Hurt_Store`                                         | It asks: was the result 0 or more? The flags know it: yes means SF is 0. If yes, the program goes on at `.Hurt_Store`. If no, it simply goes on with the next line. |
| 62       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `.Hurt_Store:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Hurt_Store`. |
| 64       | `mov [rdi+Enemy.health], eax`                             | It copies the number in `eax` into the memory at the address in `rdi` plus the distance of the field `Enemy.health` (4 bytes). The old number there is gone. No flag changes. |
| 65       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 75       | `Show_Enemies:`                                           | The function `Show_Enemies` begins here. What it does: Shows all enemies. |
| 76       | `.Show_Enemies_Push_Registers:`                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Enemies_Push_Registers`. |
| 77       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 78       | `lea rbx, [Enemies]`                                      | It works out the address of `Enemies` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `.Show_Enemies_Next:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Enemies_Next`. |
| 80       | `mov esi, [rbx+Enemy.x]`                                  | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.x`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 81       | `mov edx, [rbx+Enemy.y]`                                  | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.y`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 82       | `mov ecx, [rbx+Enemy.health]`                             | It goes to the memory at the address in `rbx` plus the distance of the field `Enemy.health`, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 83       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 84       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 85       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 86       | `add rbx, Enemy_size`                                     | It adds the number `Enemy_size` (the bytes of one whole `Enemy`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 87       | `lea rax, [Enemies_End]`                                  | It works out the address of `Enemies_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 89       | `jb .Show_Enemies_Next`                                   | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.Show_Enemies_Next`. If no, it simply goes on with the next line. |
| 90       | `.Show_Enemies_Pop_Registers:`                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Enemies_Pop_Registers`. |
| 91       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 92       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 102      | `main:`                                                   | The function `main` begins here. What it does: Hurts enemy 1 and shows all. |
| 103      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 104      | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 105      | `lea rdi, [Enemies+1*Enemy_size]`                         | It works out the address of `Enemies` plus `1*Enemy_size` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 106      | `mov esi, 35`                                             | It puts the number 35 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 107      | `call Hurt`                                               | It calls the function `Hurt`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Hurt`. When `Hurt` is done, its `ret` comes back to the next line. What `Hurt` does: Subtracts damage from one enemy. |
| 108      | `call Show_Enemies`                                       | It calls the function `Show_Enemies`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Enemies`. When `Show_Enemies` is done, its `ret` comes back to the next line. What `Show_Enemies` does: Shows all enemies. |
| 109      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 110      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 111      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 112      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 118      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `enemies` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK049
$ nasm -f elf64 enemies.asm
$ gcc enemies.o -o enemies
$ gdb -q ./enemies
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555517d in main ()
(gdb) x/i $rip
=> 0x55555555517d <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 49 enemies
```

#### Step 1 of 48, line 104: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555517d <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555517d` and is now `0x555555555181`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 48, line 105: `lea rdi, [Enemies+1*Enemy_size]`

*load address of enemy 1*

```text
(gdb) x/i $rip
=> 0x555555555181 <main+4>:    lea    rdi,[rip+0x2e98]        # 0x555555558020
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558020` goes into `rdi`. This is the address of `Enemies+16`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558020`. `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`48 8d 3d 98 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 48, line 106: `mov esi, 35`

*load the damage*

```text
(gdb) x/i $rip
=> 0x555555555188 <main+11>:    mov    esi,0x23
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518d     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It puts the number 35 (in hex `0x23`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x23`. `rip` was `0x555555555188` and is now `0x55555555518d`. The instruction is 5 bytes long (`be 23 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 48, line 107: `call Hurt`

*hurt it*

```text
(gdb) x/i $rip
=> 0x55555555518d <main+16>:    call   0x555555555140 <Hurt.Hurt_Calculate>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Hurt.Hurt_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555192    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555192`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Hurt`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555518d` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `92 51 55 55 55 55 00 00`. As a number that is `0x555555555192`.

#### Step 5 of 48, line 59: `mov eax, [rdi+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555555140 <Hurt.Hurt_Calculate>:    mov    eax,DWORD PTR [rdi+0x8]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x14               20                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555143     <Hurt.Hurt_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555192    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558020`. It calculates `rdi+0x8` and gets `0x555555558028`. That is the place that we call `Enemies+24`. It copies 4 bytes from the memory at `[rdi+Enemy.health]` into `eax`. The number is 20 (in hex `0x14`). Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rdi+Enemy.health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x14`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8b 47 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Enemies+24`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 6 of 48, line 60: `sub eax, esi`

*subtract the damage*

```text
(gdb) x/i $rip
=> 0x555555555143 <Hurt.Hurt_Calculate+3>:    sub    eax,esi
(gdb) stepi
(gdb) info registers
* rax 0xfffffff1         4294967281             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Hurt.Hurt_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555192    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
```

- **What:** `eax` held 20 (in hex `0x14`). `esi` holds 35 (in hex `0x23`). The processor calculates 20 − 35 = -15 and puts the result into `eax`.
- **Registers:**  `rax` was `0x14` and is now `0xfffffff1`. `rip` was `0x555555555143` and is now `0x555555555145`. The instruction is 2 bytes long (`29 f0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 48, line 61: `jns .Hurt_Store`

*branch if it is not below 0*

```text
(gdb) x/i $rip
=> 0x555555555145 <Hurt.Hurt_Calculate+5>:    jns    0x555555555149 <Hurt.Hurt_Store>
(gdb) stepi
(gdb) info registers
  rax 0xfffffff1         4294967281             r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555147     <Hurt.Hurt_Calculat…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555192    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
```

- **What:** It asks the flags: is it true that the result was not below 0? That is so when SF is 0. Right now `SF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555147`. The instruction is 2 bytes long (`79 02`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 48, line 62: `xor eax, eax`

*stop at 0*

```text
(gdb) x/i $rip
=> 0x555555555147 <Hurt.Hurt_Calculate+7>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Hurt.Hurt_Store>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555192    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xfffffff1` (with a sign that is -15).
- **Registers:**  `rax` was `0xfffffff1` and is now `0x0`. `rip` was `0x555555555147` and is now `0x555555555149`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 48, line 64: `mov [rdi+Enemy.health], eax`

*store the new health*

```text
(gdb) x/i $rip
=> 0x555555555149 <Hurt.Hurt_Store>:    mov    DWORD PTR [rdi+0x8],eax
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514c     <Hurt.Hurt_Store+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555192    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
(gdb) x/4xb 0x555555558028
0x555555558028:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558020`. It calculates `rdi+0x8` and gets `0x555555558028`. That is the place that we call `Enemies+24`. It copies 4 bytes from `eax` into the memory at `[rdi+Enemy.health]`. The number is `0`. Before, the memory at `[rdi+Enemy.health]` held 20 (in hex `0x14`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`89 47 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558028` (`Enemies+24`) were `14 00 00 00` and are now `00 00 00 00`. The lowest byte stands first. As a number that is `0`.

#### Step 10 of 48, line 65: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555514c <Hurt.Hurt_Store+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555192     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555192`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555514c` and is now `0x555555555192`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `92 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 11 of 48, line 108: `call Show_Enemies`

*show all*

```text
(gdb) x/i $rip
=> 0x555555555192 <main+21>:    call   0x55555555514d <Show_Enemies.Show_Enemies_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514d     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555197    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555197`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Enemies`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555192` and is now `0x55555555514d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `97 51 55 55 55 55 00 00`. As a number that is `0x555555555197`.

#### Step 12 of 48, line 77: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555514d <Show_Enemies.Show_Enemies_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514e     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x55555555514d` and is now `0x55555555514e`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 13 of 48, line 78: `lea rbx, [Enemies]`

*load address of the first enemy*

```text
(gdb) x/i $rip
=> 0x55555555514e <Show_Enemies.Show_Enemies_Push_Registers+1>:    lea    rbx,[rip+0x2ebb]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x23               35                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555155     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Enemies`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x55555555514e` and is now `0x555555555155`. The instruction is 7 bytes long (`48 8d 1d bb 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 48, line 80: `mov esi, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_Enemies.Show_Enemies_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555157     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558010
0x555555558010:    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Enemies`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `esi`. The number is `4`. Before, `esi` held 35 (in hex `0x23`). That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x23` and is now `0x4`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Enemies`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 15 of 48, line 81: `mov edx, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x555555555157 <Show_Enemies.Show_Enemies_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x07    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515a     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558014
0x555555558014:    0x07    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x4` and gets `0x555555558014`. That is the place that we call `Enemies+4`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `edx`. The number is `7`. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x7`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Enemies+4`): `07 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `7`.

#### Step 16 of 48, line 82: `mov ecx, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show_Enemies.Show_Enemies_Next+5>:    mov    ecx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x32               50                     r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515d     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558018
0x555555558018:    0x32    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x8` and gets `0x555555558018`. That is the place that we call `Enemies+8`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `ecx`. The number is 50 (in hex `0x32`). Before, `ecx` held `0x55557dc0`. That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x32`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`8b 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Enemies+8`): `32 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 50 (in hex `0x32`).

#### Step 17 of 48, line 83: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Enemies.Show_Enemies_Next+8>:    lea    rdi,[rip+0x2edc]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555164     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558020` and is now `0x555555558040`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 3d dc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 48, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555164 <Show_Enemies.Show_Enemies_Next+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x32               50                     r11 0x203              515                    ds     0x0                0
  rdx 0x7                7                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555166     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555164` and is now `0x555555555166`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 48, line 85: `call printf wrt ..plt`

*show one enemy*

```text
(gdb) x/i $rip
=> 0x555555555166 <Show_Enemies.Show_Enemies_Next+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516b     <Show_Enemies.Show_…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x32` and is now `0x0`. `rdx` was `0x7` and is now `0x0`. `rsi` was `0x4` and is now `0x3`. `rdi` was `0x555555558040` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555166` and is now `0x55555555516b`. The instruction is 5 bytes long (`e8 c5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 48, line 86: `add rbx, Enemy_size`

*go to the next enemy*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Enemies.Show_Enemies_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516f     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `rbx` held `0x555555558010`. The processor calculates 0x555555558010 + 16 = 0x555555558020 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x555555558020`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 48, line 87: `lea rax, [Enemies_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x55555555516f <Show_Enemies.Show_Enemies_Next+26>:    lea    rax,[rip+0x2eca]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x14` and is now `0x555555558040`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 05 ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 48, line 88: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_Enemies.Show_Enemies_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558020`, with `rax`, which holds `0x555555558040`. Secretly it subtracts: 0x555555558020 − 0x555555558040 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 48, line 89: `jb .Show_Enemies_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Enemies.Show_Enemies_Next+36>:    jb     0x555555555155 <Show_Enemies.Show_Enemies_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555155     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Enemies_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 48, line 80: `mov esi, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_Enemies.Show_Enemies_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x09    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x9                9                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555157     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558020
0x555555558020:    0x09    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. That is the address: `0x555555558020`. That is the place that we call `Enemies+16`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `esi`. The number is `9`. Before, `esi` held `3`. That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x3` and is now `0x9`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Enemies+16`): `09 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `9`.

#### Step 25 of 48, line 81: `mov edx, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x555555555157 <Show_Enemies.Show_Enemies_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558024
0x555555558024:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x9                9                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515a     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558024
0x555555558024:    0x03    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. It calculates `rbx+0x4` and gets `0x555555558024`. That is the place that we call `Enemies+20`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `edx`. The number is `3`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x3`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558024` (`Enemies+20`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 26 of 48, line 82: `mov ecx, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show_Enemies.Show_Enemies_Next+5>:    mov    ecx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x9                9                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515d     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558028
0x555555558028:    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. It calculates `rbx+0x8` and gets `0x555555558028`. That is the place that we call `Enemies+24`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `ecx`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`8b 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Enemies+24`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 27 of 48, line 83: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Enemies.Show_Enemies_Next+8>:    lea    rdi,[rip+0x2edc]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x9                9                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555164     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558040`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 3d dc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 48, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555164 <Show_Enemies.Show_Enemies_Next+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x3                3                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x9                9                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555166     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558040`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x0`. `rip` was `0x555555555164` and is now `0x555555555166`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 48, line 85: `call printf wrt ..plt`

*show one enemy*

```text
(gdb) x/i $rip
=> 0x555555555166 <Show_Enemies.Show_Enemies_Next+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516b     <Show_Enemies.Show_…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rdx` was `0x3` and is now `0x0`. `rsi` was `0x9` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558040` and is now `0x7fffffffe7c0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555166` and is now `0x55555555516b`. The instruction is 5 bytes long (`e8 c5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 48, line 86: `add rbx, Enemy_size`

*go to the next enemy*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Enemies.Show_Enemies_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516f     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `rbx` held `0x555555558020`. The processor calculates 0x555555558020 + 16 = 0x555555558030 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558020` and is now `0x555555558030`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 48, line 87: `lea rax, [Enemies_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x55555555516f <Show_Enemies.Show_Enemies_Next+26>:    lea    rax,[rip+0x2eca]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x13` and is now `0x555555558040`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 05 ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 48, line 88: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_Enemies.Show_Enemies_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558030`, with `rax`, which holds `0x555555558040`. Secretly it subtracts: 0x555555558030 − 0x555555558040 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 48, line 89: `jb .Show_Enemies_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Enemies.Show_Enemies_Next+36>:    jb     0x555555555155 <Show_Enemies.Show_Enemies_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555155     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Show_Enemies_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555179` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 48, line 80: `mov esi, [rbx+Enemy.x]`

*load the column*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_Enemies.Show_Enemies_Next>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555558030
0x555555558030:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555157     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558030
0x555555558030:    0x01    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Enemies+32`. It copies 4 bytes from the memory at `[rbx+Enemy.x]` into `esi`. The number is `1`. Before, `esi` held `0xffffe7f1` (with a sign that is -6159). That old number is gone now. The memory at `[rbx+Enemy.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7f1` and is now `0x1`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Enemies+32`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 35 of 48, line 81: `mov edx, [rbx+Enemy.y]`

*load the row*

```text
(gdb) x/i $rip
=> 0x555555555157 <Show_Enemies.Show_Enemies_Next+2>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555558034
0x555555558034:    0x05    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515a     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558034
0x555555558034:    0x05    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x4` and gets `0x555555558034`. That is the place that we call `Enemies+36`. It copies 4 bytes from the memory at `[rbx+Enemy.y]` into `edx`. The number is `5`. Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+Enemy.y]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x5`. `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558034` (`Enemies+36`): `05 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `5`.

#### Step 36 of 48, line 82: `mov ecx, [rbx+Enemy.health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x55555555515a <Show_Enemies.Show_Enemies_Next+5>:    mov    ecx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558038
0x555555558038:    0x50    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
* rcx 0x50               80                     r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515d     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
(gdb) x/4xb 0x555555558038
0x555555558038:    0x50    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x8` and gets `0x555555558038`. That is the place that we call `Enemies+40`. It copies 4 bytes from the memory at `[rbx+Enemy.health]` into `ecx`. The number is 80 (in hex `0x50`). Before, `ecx` held `0`. That old number is gone now. The memory at `[rbx+Enemy.health]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x50`. `rip` was `0x55555555515a` and is now `0x55555555515d`. The instruction is 3 bytes long (`8b 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Enemies+40`): `50 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 80 (in hex `0x50`).

#### Step 37 of 48, line 83: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515d <Show_Enemies.Show_Enemies_Next+8>:    lea    rdi,[rip+0x2edc]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                     r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555164     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x555555558040`. `rip` was `0x55555555515d` and is now `0x555555555164`. The instruction is 7 bytes long (`48 8d 3d dc 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 48, line 84: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555164 <Show_Enemies.Show_Enemies_Next+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x50               80                     r11 0x0                0                      ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555166     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558040`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x0`. `rip` was `0x555555555164` and is now `0x555555555166`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 48, line 85: `call printf wrt ..plt`

*show one enemy*

```text
(gdb) x/i $rip
=> 0x555555555166 <Show_Enemies.Show_Enemies_Next+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516b     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x50` and is now `0x0`. `rdx` was `0x5` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe7f1`. `rdi` was `0x555555558040` and is now `0x7fffffffe7c0`. `rip` was `0x555555555166` and is now `0x55555555516b`. The instruction is 5 bytes long (`e8 c5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 48, line 86: `add rbx, Enemy_size`

*go to the next enemy*

```text
(gdb) x/i $rip
=> 0x55555555516b <Show_Enemies.Show_Enemies_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516f     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `rbx` held `0x555555558030`. The processor calculates 0x555555558030 + 16 = 0x555555558040 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558030` and is now `0x555555558040`. `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 48, line 87: `lea rax, [Enemies_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x55555555516f <Show_Enemies.Show_Enemies_Next+26>:    lea    rax,[rip+0x2eca]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555176     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x14` and is now `0x555555558040`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 05 ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 48, line 88: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x555555555176 <Show_Enemies.Show_Enemies_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555179     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558040`, with `rax`, which holds `0x555555558040`. Secretly it subtracts: 0x555555558040 − 0x555555558040 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555176` and is now `0x555555555179`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 48, line 89: `jb .Show_Enemies_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555179 <Show_Enemies.Show_Enemies_Next+36>:    jb     0x555555555155 <Show_Enemies.Show_Enemies_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517b     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x0000555555555197
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`72 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 48, line 91: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555517b <Show_Enemies.Show_Enemies_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555517c     <Show_Enemies.Show_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555197    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbx` was `0x555555558040` and is now `0x0`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x55555555517b` and is now `0x55555555517c`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 45 of 48, line 92: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555517c <Show_Enemies.Show_Enemies_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555197     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555197`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555517c` and is now `0x555555555197`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `97 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 46 of 48, line 110: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555199     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558040`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x0`. `rip` was `0x555555555197` and is now `0x555555555199`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 48, line 111: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555517d    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555199` and is now `0x55555555519d`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 48 of 48, line 112: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7f1     140737488349169        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555517d
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x03e89c77b6527231
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555519d` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `padding.asm`: the source code

```nasm
;
; FILE: padding.asm
;
; DESCRIPTION:
; The same parts in two orders.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Loose                                                     ; parts in a bad order
.kind:
  resb      1                                                   ; a small number
  alignb    8                                                   ; 7 empty bytes
.name:
  resq      1                                                   ; address of its name
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 7 empty bytes
endstruc

struc Tight                                                     ; the same parts in a good order
.name:
  resq      1                                                   ; address of its name
.kind:
  resb      1                                                   ; a small number
.open:
  resb      1                                                   ; 1 or 0
  alignb    8                                                   ; 6 empty bytes
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "loose %d, tight %d", 10, 0                         ; line for both sizes

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the size of two structs.
;
; @details Only the order of the parts is different.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       esi, Loose_size                                     ; load the first size
  mov       edx, Tight_size                                     ; load the second size
  lea       rdi, [Text]                                         ; load address of the line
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Loose`                                             | It begins the plan of a thing with several fields, called `Loose`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.kind:`                                                  | A name for this place inside the data.                       |
| 20       | `resb 1`                                                  | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 21       | `alignb 8`                                                | It leaves bytes empty until the address is divisible by 8.   |
| 22       | `.name:`                                                  | A name for this place inside the data.                       |
| 23       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 24       | `.open:`                                                  | A name for this place inside the data.                       |
| 25       | `resb 1`                                                  | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 26       | `alignb 8`                                                | It leaves bytes empty until the address is divisible by 8.   |
| 27       | `endstruc`                                                | The plan ends here. NASM now also knows `Loose_size`, the number of bytes of one whole thing. |
| 29       | `struc Tight`                                             | It begins the plan of a thing with several fields, called `Tight`. It makes no bytes. NASM only counts the distances of the fields. |
| 30       | `.name:`                                                  | A name for this place inside the data.                       |
| 31       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 32       | `.kind:`                                                  | A name for this place inside the data.                       |
| 33       | `resb 1`                                                  | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 34       | `.open:`                                                  | A name for this place inside the data.                       |
| 35       | `resb 1`                                                  | It reserves room in memory: 1 byte. It is 0 when the program starts. |
| 36       | `alignb 8`                                                | It leaves bytes empty until the address is divisible by 8.   |
| 37       | `endstruc`                                                | The plan ends here. NASM now also knows `Tight_size`, the number of bytes of one whole thing. |
| 43       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 44       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 45       | `db "loose %d, tight %d", 10, 0`                          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 51       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 61       | `main:`                                                   | The function `main` begins here. What it does: Shows the size of two structs. |
| 62       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 63       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 64       | `mov esi, Loose_size`                                     | It puts the number `Loose_size` (the bytes of one whole `Loose`) into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 65       | `mov edx, Tight_size`                                     | It puts the number `Tight_size` (the bytes of one whole `Tight`) into `edx`. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 66       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 68       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 69       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 72       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 78       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `padding` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK049
$ nasm -f elf64 padding.asm
$ gcc padding.o -o padding
$ gdb -q ./padding
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 49 padding
```

#### Step 1 of 9, line 63: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555144     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 9, line 64: `mov esi, Loose_size`

*load the first size*

```text
(gdb) x/i $rip
=> 0x555555555144 <main+4>:    mov    esi,0x18
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555149     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 24 (in hex `0x18`) into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x18`. `rip` was `0x555555555144` and is now `0x555555555149`. The instruction is 5 bytes long (`be 18 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 9, line 65: `mov edx, Tight_size`

*load the second size*

```text
(gdb) x/i $rip
=> 0x555555555149 <main+9>:    mov    edx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x10               16                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edx`. That fills 4 bytes. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x10`. `rip` was `0x555555555149` and is now `0x55555555514e`. The instruction is 5 bytes long (`ba 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 9, line 66: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555514e <main+14>:    lea    rdi,[rip+0x2ebb]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555155     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555514e` and is now `0x555555555155`. The instruction is 7 bytes long (`48 8d 3d bb 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 9, line 67: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555155 <main+21>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x10               16                     r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x18               24                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main+23>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 9, line 68: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555157 <main+23>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555515c
(gdb) continue
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x10` and is now `0x0`. `rsi` was `0x18` and is now `0x2`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555157` and is now `0x55555555515c`. The instruction is 5 bytes long (`e8 d4 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 9, line 70: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 19 (in hex `0x13`).
- **Registers:**  `rax` was `0x13` and is now `0x0`. `rip` was `0x55555555515c` and is now `0x55555555515e`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 9, line 71: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555162     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555140    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555515e` and is now `0x555555555162`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 9 of 9, line 72: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0xe8d26f29981e9411
(gdb) x/20xb 0x555555558010
0x555555558010:    0x6c    0x6f    0x6f    0x73    0x65    0x20    0x25    0x64
0x555555558018:    0x2c    0x20    0x74    0x69    0x67    0x68    0x74    0x20
0x555555558020:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555162` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `think.asm`: the source code

```nasm
;
; FILE: think.asm
;
; DESCRIPTION:
; Every thing has a function of its own.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

struc Thing                                                     ; something that lives
.think:
  resq      1                                                   ; address of its function
.x:
  resd      1                                                   ; column
.speed:
  resd      1                                                   ; places that it moves
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Things:
  dq        Walk                                                ; thing 0 walks
  dd        10, 3                                               ; column and speed
  dq        Sleep_On                                            ; thing 1 sleeps
  dd        20, 5                                               ; column and speed
  dq        Walk                                                ; thing 2 walks back
  dd        30, -4                                              ; column and speed
Things_End:
Text:
  db        "x %d", 10, 0                                       ; line for one thing

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Moves a thing by its speed.
;
; @details A speed below zero goes to the left.
;
; @param   rdi  address of the thing
; @retval  None
;
Walk:
.Walk_Move:
  mov       eax, [rdi+Thing.speed]                              ; load the speed
  add       [rdi+Thing.x], eax                                  ; move it
  ret                                                           ; return to caller

;
; @brief   Does nothing at all.
;
; @details A thing that sleeps needs a function, too.
;
; @param   rdi  address of the thing
; @retval  None
;
Sleep_On:
.Sleep_On_Done:
  ret                                                           ; return to caller

;
; @brief   Lets all things think once.
;
; @details It does not know what they do.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  lea       rbx, [Things]                                       ; load address of the first thing
.main_Next:
  mov       rdi, rbx                                            ; load address of the thing
  call      [rbx+Thing.think]                                   ; let it think
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [rbx+Thing.x]                                  ; load its column
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rbx, Thing_size                                     ; go to the next thing
  lea       rax, [Things_End]                                   ; load address behind the last one
  cmp       rbx, rax                                            ; compare both addresses
  jb        .main_Next                                          ; repeat for all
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `struc Thing`                                             | It begins the plan of a thing with several fields, called `Thing`. It makes no bytes. NASM only counts the distances of the fields. |
| 19       | `.think:`                                                 | A name for this place inside the data.                       |
| 20       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 21       | `.x:`                                                     | A name for this place inside the data.                       |
| 22       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 23       | `.speed:`                                                 | A name for this place inside the data.                       |
| 24       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 25       | `endstruc`                                                | The plan ends here. NASM now also knows `Thing_size`, the number of bytes of one whole thing. |
| 31       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 32       | `Things:`                                                 | A name for the memory that follows. In the code, `Things` is the address of its first byte, and `[Things]` is what lies there. |
| 33       | `dq Walk`                                                 | It writes a number into memory. `dq` means 8 bytes for each number. |
| 34       | `dd 10, 3`                                                | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 35       | `dq Sleep_On`                                             | It writes a number into memory. `dq` means 8 bytes for each number. |
| 36       | `dd 20, 5`                                                | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 37       | `dq Walk`                                                 | It writes a number into memory. `dq` means 8 bytes for each number. |
| 38       | `dd 30, -4`                                               | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 39       | `Things_End:`                                             | A name for the memory that follows. In the code, `Things_End` is the address of its first byte, and `[Things_End]` is what lies there. |
| 40       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 41       | `db "x %d", 10, 0`                                        | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 47       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 57       | `Walk:`                                                   | The function `Walk` begins here. What it does: Moves a thing by its speed. |
| 58       | `.Walk_Move:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Walk_Move`. |
| 59       | `mov eax, [rdi+Thing.speed]`                              | It goes to the memory at the address in `rdi` plus the distance of the field `Thing.speed`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 60       | `add [rdi+Thing.x], eax`                                  | It adds the number in `eax` to the memory at the address in `rdi` plus the distance of the field `Thing.x` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 61       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 71       | `Sleep_On:`                                               | The function `Sleep_On` begins here. What it does: Does nothing at all. |
| 72       | `.Sleep_On_Done:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Sleep_On_Done`. |
| 73       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 83       | `main:`                                                   | The function `main` begins here. What it does: Lets all things think once. |
| 84       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 85       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 86       | `lea rbx, [Things]`                                       | It works out the address of `Things` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 87       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 88       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 89       | `call [rbx+Thing.think]`                                  | It calls the function whose address stands in memory at the address in `rbx` plus the distance of the field `Thing.think`. |
| 90       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 91       | `mov esi, [rbx+Thing.x]`                                  | It goes to the memory at the address in `rbx` plus the distance of the field `Thing.x`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 92       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 93       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 94       | `add rbx, Thing_size`                                     | It adds the number `Thing_size` (the bytes of one whole `Thing`) to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 95       | `lea rax, [Things_End]`                                   | It works out the address of `Things_End` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 96       | `cmp rbx, rax`                                            | It compares the number in `rbx` (8 bytes) with the number in `rax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 97       | `jb .main_Next`                                           | It asks: was the first number below the second, without a sign? The flags know it: yes means CF is 1. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 98       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 99       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 100      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 101      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 107      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `think` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK049
$ nasm -f elf64 think.asm
$ gcc think.o -o think
$ gdb -q ./think
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555148 in main ()
(gdb) x/i $rip
=> 0x555555555148 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 49 think
```

#### Step 1 of 42, line 85: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555148 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555149     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555148` and is now `0x555555555149`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 42, line 86: `lea rbx, [Things]`

*load address of the first thing*

```text
(gdb) x/i $rip
=> 0x555555555149 <main+1>:    lea    rbx,[rip+0x2ec0]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Things`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555149` and is now `0x555555555150`. The instruction is 7 bytes long (`48 8d 1d c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 42, line 88: `mov rdi, rbx`

*load address of the thing*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555153     <main.main_Next+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555558010`. Before, `rdi` held `1`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 42, line 89: `call [rbx+Thing.think]`

*let it think*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next+3>:    call   QWORD PTR [rbx]
(gdb) x/8xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <Walk.Walk_Move>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/8xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Things`. It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `[rbx+Thing.think]`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555153` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Things`): `40 51 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555555140`.

#### Step 5 of 42, line 59: `mov eax, [rdi+Thing.speed]`

*load the speed*

```text
(gdb) x/i $rip
=> 0x555555555140 <Walk.Walk_Move>:    mov    eax,DWORD PTR [rdi+0xc]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <Walk.Walk_Move+3>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x03    0x00    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0a    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010`. It calculates `rdi+0xc` and gets `0x55555555801c`. That is the place that we call `Things+12`. It copies 4 bytes from the memory at `[rdi+Thing.speed]` into `eax`. The number is `3`. Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rdi+Thing.speed]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x3`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8b 47 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Things+12`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 6 of 42, line 60: `add [rdi+Thing.x], eax`

*move it*

```text
(gdb) x/i $rip
=> 0x555555555143 <Walk.Walk_Move+3>:    add    DWORD PTR [rdi+0x8],eax
(gdb) x/4xb 0x555555558018
0x555555558018:    0x0a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <Walk.Walk_Move+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/4xb 0x555555558018
0x555555558018:    0x0d    0x00    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010`. It calculates `rdi+0x8` and gets `0x555555558018`. That is the place that we call `Things+8`. The memory at `[rdi+Thing.x]` held 10 (in hex `0xa`). `eax` holds `3`. The processor calculates 10 + 3 = 13 and puts the result into the memory at `[rdi+Thing.x]`.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`01 47 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558018` (`Things+8`) were `0a 00 00 00` and are now `0d 00 00 00`. The lowest byte stands first. As a number that is 13 (in hex `0xd`).

#### Step 7 of 42, line 61: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555146 <Walk.Walk_Move+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555155     <main.main_Next+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555155`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555146` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `55 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 8 of 42, line 90: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Next+5>:    lea    rdi,[rip+0x2ee4]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515c     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558040`. `rip` was `0x555555555155` and is now `0x55555555515c`. The instruction is 7 bytes long (`48 8d 3d e4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 42, line 91: `mov esi, [rbx+Thing.x]`

*load its column*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+12>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x0d    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558018
0x555555558018:    0x0d    0x00    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x8` and gets `0x555555558018`. That is the place that we call `Things+8`. It copies 4 bytes from the memory at `[rbx+Thing.x]` into `esi`. The number is 13 (in hex `0xd`). Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. The memory at `[rbx+Thing.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0xd`. `rip` was `0x55555555515c` and is now `0x55555555515f`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Things+8`): `0d 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 13 (in hex `0xd`).

#### Step 10 of 42, line 92: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main.main_Next+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `3`.
- **Registers:**  `rax` was `0x3` and is now `0x0`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 42, line 93: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Next+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                    * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main.main_Next+22>   gs_base 0x0                0
* r8  0x5                5                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0xd` and is now `0x7fffffffe810`. `rdi` was `0x555555558040` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x5`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`e8 ca fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 42, line 94: `add rbx, Thing_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516a     <main.main_Next+26>   gs_base 0x0                0
  r8  0x5                5                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x555555558010`. The processor calculates 0x555555558010 + 16 = 0x555555558020 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x555555558020`. `rip` was `0x555555555166` and is now `0x55555555516a`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 42, line 95: `lea rax, [Things_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Next+26>:    lea    rax,[rip+0x2ecf]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+33>   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x5` and is now `0x555555558040`. `rip` was `0x55555555516a` and is now `0x555555555171`. The instruction is 7 bytes long (`48 8d 05 cf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 42, line 96: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+36>   gs_base 0x0                0
  r8  0x5                5                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558020`, with `rax`, which holds `0x555555558040`. Secretly it subtracts: 0x555555558020 − 0x555555558040 = -32. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 42, line 97: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+36>:    jb     0x555555555150 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next>    gs_base 0x0                0
  r8  0x5                5                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 42, line 88: `mov rdi, rbx`

*load address of the thing*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555153     <main.main_Next+3>   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555558020`. Before, `rdi` held `0x7fffffffe7e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558020`. `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 42, line 89: `call [rbx+Thing.think]`

*let it think*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next+3>:    call   QWORD PTR [rbx]
(gdb) x/8xb 0x555555558020
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555147     <Sleep_On.Sleep_On_…   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/8xb 0x555555558020
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. That is the address: `0x555555558020`. That is the place that we call `Things+16`. It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `[rbx+Thing.think]`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555153` and is now `0x555555555147`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Things+16`): `47 51 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555555147`.

#### Step 18 of 42, line 73: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555147 <Sleep_On.Sleep_On_Done>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558020     93824992247840         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555155     <main.main_Next+5>   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555155`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555147` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `55 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 19 of 42, line 90: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Next+5>:    lea    rdi,[rip+0x2ee4]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515c     <main.main_Next+12>   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558020` and is now `0x555555558040`. `rip` was `0x555555555155` and is now `0x55555555515c`. The instruction is 7 bytes long (`48 8d 3d e4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 42, line 91: `mov esi, [rbx+Thing.x]`

*load its column*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+12>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x5                5                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558028
0x555555558028:    0x14    0x00    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558020`. It calculates `rbx+0x8` and gets `0x555555558028`. That is the place that we call `Things+24`. It copies 4 bytes from the memory at `[rbx+Thing.x]` into `esi`. The number is 20 (in hex `0x14`). Before, `esi` held `0xffffe810` (with a sign that is -6128). That old number is gone now. The memory at `[rbx+Thing.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0x14`. `rip` was `0x55555555515c` and is now `0x55555555515f`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Things+24`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 21 of 42, line 92: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x14               20                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main.main_Next+17>   gs_base 0x0                0
  r8  0x5                5                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558040`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x0`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 42, line 93: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Next+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558020     93824992247840       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main.main_Next+22>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rsi` was `0x14` and is now `0x7fffffffe811`. `rdi` was `0x555555558040` and is now `0x7fffffffe7e0`. `r8` was `0x5` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`e8 ca fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 42, line 94: `add rbx, Thing_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516a     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x555555558020`. The processor calculates 0x555555558020 + 16 = 0x555555558030 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558020` and is now `0x555555558030`. `rip` was `0x555555555166` and is now `0x55555555516a`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 42, line 95: `lea rax, [Things_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Next+26>:    lea    rax,[rip+0x2ecf]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x5` and is now `0x555555558040`. `rip` was `0x55555555516a` and is now `0x555555555171`. The instruction is 7 bytes long (`48 8d 05 cf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 42, line 96: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+36>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558030`, with `rax`, which holds `0x555555558040`. Secretly it subtracts: 0x555555558030 − 0x555555558040 = -16. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 42, line 97: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+36>:    jb     0x555555555150 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 1. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 42, line 88: `mov rdi, rbx`

*load address of the thing*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555153     <main.main_Next+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555558030`. Before, `rdi` held `0x7fffffffe7e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555150` and is now `0x555555555153`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 42, line 89: `call [rbx+Thing.think]`

*let it think*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next+3>:    call   QWORD PTR [rbx]
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555140     <Walk.Walk_Move>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/8xb 0x555555558030
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. That is the address: `0x555555558030`. That is the place that we call `Things+32`. It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `[rbx+Thing.think]`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555153` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558030` (`Things+32`): `40 51 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555555140`.

#### Step 29 of 42, line 59: `mov eax, [rdi+Thing.speed]`

*load the speed*

```text
(gdb) x/i $rip
=> 0x555555555140 <Walk.Walk_Move>:    mov    eax,DWORD PTR [rdi+0xc]
(gdb) x/4xb 0x55555555803c
0x55555555803c:    0xfc    0xff    0xff    0xff
(gdb) stepi
(gdb) info registers
* rax 0xfffffffc         4294967292             r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <Walk.Walk_Move+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/4xb 0x55555555803c
0x55555555803c:    0xfc    0xff    0xff    0xff
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1e    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558030`. It calculates `rdi+0xc` and gets `0x55555555803c`. That is the place that we call `Things+44`. It copies 4 bytes from the memory at `[rdi+Thing.speed]` into `eax`. The number is `0xfffffffc` (with a sign that is -4). Before, `eax` held `0x55558040`. That old number is gone now. The memory at `[rdi+Thing.speed]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558040` and is now `0xfffffffc`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`8b 47 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803c` (`Things+44`): `fc ff ff ff`. The lowest byte stands first. Reading does not change them. As a number that is `0xfffffffc` (with a sign that is -4).

#### Step 30 of 42, line 60: `add [rdi+Thing.x], eax`

*move it*

```text
(gdb) x/i $rip
=> 0x555555555143 <Walk.Walk_Move+3>:    add    DWORD PTR [rdi+0x8],eax
(gdb) x/4xb 0x555555558038
0x555555558038:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555146     <Walk.Walk_Move+6>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555155    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
(gdb) x/4xb 0x555555558038
0x555555558038:    0x1a    0x00    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558030`. It calculates `rdi+0x8` and gets `0x555555558038`. That is the place that we call `Things+40`. The memory at `[rdi+Thing.x]` held 30 (in hex `0x1e`). `eax` holds `0xfffffffc` (with a sign that is -4). The processor calculates 30 + -4 = 26 and puts the result into the memory at `[rdi+Thing.x]`.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555146`. The instruction is 3 bytes long (`01 47 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** **`AF=1`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558038` (`Things+40`) were `1e 00 00 00` and are now `1a 00 00 00`. The lowest byte stands first. As a number that is 26 (in hex `0x1a`).

#### Step 31 of 42, line 61: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555146 <Walk.Walk_Move+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555155     <main.main_Next+5>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555155`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555146` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `55 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 32 of 42, line 90: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Next+5>:    lea    rdi,[rip+0x2ee4]        # 0x555555558040
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515c     <main.main_Next+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558030` and is now `0x555555558040`. `rip` was `0x555555555155` and is now `0x55555555515c`. The instruction is 7 bytes long (`48 8d 3d e4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 42, line 91: `mov esi, [rbx+Thing.x]`

*load its column*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+12>:    mov    esi,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555558038
0x555555558038:    0x1a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0xfffffffc         4294967292             r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1a               26                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515f     <main.main_Next+15>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10213            [ CF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558038
0x555555558038:    0x1a    0x00    0x00    0x00
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558030`. It calculates `rbx+0x8` and gets `0x555555558038`. That is the place that we call `Things+40`. It copies 4 bytes from the memory at `[rbx+Thing.x]` into `esi`. The number is 26 (in hex `0x1a`). Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. The memory at `[rbx+Thing.x]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x1a`. `rip` was `0x55555555515c` and is now `0x55555555515f`. The instruction is 3 bytes long (`8b 73 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558038` (`Things+40`): `1a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 26 (in hex `0x1a`).

#### Step 34 of 42, line 92: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Next+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1a               26                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558040     93824992247872         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main.main_Next+17>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xfffffffc` (with a sign that is -4).
- **Registers:**  `rax` was `0xfffffffc` and is now `0x0`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 42, line 93: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_Next+17>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x5                5                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558030     93824992247856         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `5`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x5`. `rsi` was `0x1a` and is now `0x7fffffffe811`. `rdi` was `0x555555558040` and is now `0x7fffffffe7e0`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`e8 ca fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 42, line 94: `add rbx, Thing_size`

*go to the next thing*

```text
(gdb) x/i $rip
=> 0x555555555166 <main.main_Next+22>:    add    rbx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x5                5                      r9  0x0                0                      cs     0x33               51
* rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516a     <main.main_Next+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rbx` held `0x555555558030`. The processor calculates 0x555555558030 + 16 = 0x555555558040 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558030` and is now `0x555555558040`. `rip` was `0x555555555166` and is now `0x55555555516a`. The instruction is 4 bytes long (`48 83 c3 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 42, line 95: `lea rax, [Things_End]`

*load address behind the last one*

```text
(gdb) x/i $rip
=> 0x55555555516a <main.main_Next+26>:    lea    rax,[rip+0x2ecf]        # 0x555555558040
(gdb) stepi
(gdb) info registers
* rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main.main_Next+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558040` goes into `rax`. This is the address of `Text`.
- **Registers:**  `rax` was `0x5` and is now `0x555555558040`. `rip` was `0x55555555516a` and is now `0x555555555171`. The instruction is 7 bytes long (`48 8d 05 cf 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 42, line 96: `cmp rbx, rax`

*compare both addresses*

```text
(gdb) x/i $rip
=> 0x555555555171 <main.main_Next+33>:    cmp    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+36>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rbx`, which holds `0x555555558040`, with `rax`, which holds `0x555555558040`. Secretly it subtracts: 0x555555558040 − 0x555555558040 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`48 39 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 42, line 97: `jb .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+36>:    jb     0x555555555150 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558040     93824992247872         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555176     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. Right now `CF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555174` and is now `0x555555555176`. The instruction is 2 bytes long (`72 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 42, line 99: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555176 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558040     93824992247872         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555178     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558040`.
- **Registers:**  `rax` was `0x555555558040` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 42, line 100: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555179     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555148    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x555555558040` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555178` and is now `0x555555555179`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 42, line 101: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555148
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x410dfa91c1c83de9
(gdb) x/54xb 0x555555558010
0x555555558010:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558018:    0x0d    0x00    0x00    0x00    0x03    0x00    0x00    0x00
0x555555558020:    0x47    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558028:    0x14    0x00    0x00    0x00    0x05    0x00    0x00    0x00
0x555555558030:    0x40    0x51    0x55    0x55    0x55    0x55    0x00    0x00
0x555555558038:    0x1a    0x00    0x00    0x00    0xfc    0xff    0xff    0xff
0x555555558040:    0x78    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555179` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [36-structs.pdf](../textbook/steps/36-structs.pdf) shows the steps of the other programs of this chapter, too: `broken` (10), `fixed` (10), `gaps` (23), `move` (58), `nearest` (73), `order` (10), `team` (35).

[Back to Week 49](WEEK049.md)
