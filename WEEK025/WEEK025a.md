# Week 25a: Every Line and Every Step in GDB

This is the second notebook of [Week 25](WEEK025.md), *Reading and Writing Memory: Sizes, Alignment and Choosing a Place*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `health.asm`: the source code

```nasm
;
; FILE: health.asm
;
; DESCRIPTION:
; Keeps the health of a player in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

DAMAGE                        equ 35                            ; what one hit costs

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Health:
  dd        100                                                 ; health at the start
Text:
  db        "health %d  hits %d", 10, 0                         ; line for both numbers

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Hits:
  resd      1                                                   ; number of hits, 0 at the start

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads, changes and stores numbers in memory.
;
; @details The first hit goes through a register, the second one works in memory directly.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_First:
  mov       eax, [Health]                                       ; load the health
  sub       eax, DAMAGE                                         ; subtract the damage
  mov       [Health], eax                                       ; store the new health
  add       dword [Hits], 1                                     ; count the hit
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Health]                                       ; load the health
  mov       edx, [Hits]                                         ; load the hits
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Second:
  sub       dword [Health], DAMAGE                              ; subtract in memory
  inc       dword [Hits]                                        ; count the hit
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, [Health]                                       ; load the health
  mov       edx, [Hits]                                         ; load the hits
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
| 18       | `DAMAGE equ 35`                                           | It gives a number a name: `DAMAGE` means `35` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Health:`                                                 | A name for the memory that follows. In the code, `Health` is the address of its first byte, and `[Health]` is what lies there. |
| 26       | `dd 100`                                                  | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "health %d hits %d", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 35       | `Hits:`                                                   | A name for the memory that follows. In the code, `Hits` is the address of its first byte, and `[Hits]` is what lies there. |
| 36       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 42       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                                                   | The function `main` begins here. What it does: Loads, changes and stores numbers in memory. |
| 53       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 55       | `.main_First:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_First`. |
| 56       | `mov eax, [Health]`                                       | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 57       | `sub eax, DAMAGE`                                         | It subtracts the number `DAMAGE` (that is 35) from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 58       | `mov [Health], eax`                                       | It copies the number in `eax` into the memory at the place that is called `Health` (4 bytes). The old number there is gone. No flag changes. |
| 59       | `add dword [Hits], 1`                                     | It adds the number 1 to the memory at the place that is called `Hits` (4 bytes). The sum stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 60       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `mov esi, [Health]`                                       | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 62       | `mov edx, [Hits]`                                         | It goes to the memory at the place that is called `Hits`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `.main_Second:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Second`. |
| 66       | `sub dword [Health], DAMAGE`                              | It subtracts the number `DAMAGE` (that is 35) from the memory at the place that is called `Health` (4 bytes). The difference stays in that memory. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 67       | `inc dword [Hits]`                                        | It adds 1 to the memory at the place that is called `Hits` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 68       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov esi, [Health]`                                       | It goes to the memory at the place that is called `Health`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 70       | `mov edx, [Hits]`                                         | It goes to the memory at the place that is called `Hits`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `health` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK025
$ nasm -f elf64 health.asm
$ gcc health.o -o health
$ gdb -q ./health
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 25 health
```

#### Step 1 of 20, line 54: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555144     <main.main_First>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x64    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 20, line 56: `mov eax, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_First>:    mov    eax,DWORD PTR [rip+0x2ec6]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514a     <main.main_First+6>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x64    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x64    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Health`. It copies 4 bytes from the memory at `[Health]` into `eax`. The number is 100 (in hex `0x64`). Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x64`. `rip` was `0x555555555144` and is now `0x55555555514a`. The instruction is 6 bytes long (`8b 05 c6 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Health`): `64 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 100 (in hex `0x64`).

#### Step 3 of 20, line 57: `sub eax, DAMAGE`

*subtract the damage*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_First+6>:    sub    eax,0x23
(gdb) stepi
(gdb) info registers
* rax 0x41               65                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514d     <main.main_First+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x64    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 100 (in hex `0x64`). The processor calculates 100 − 35 = 65 and puts the result into `eax`.
- **Registers:**  `rax` was `0x64` and is now `0x41`. `rip` was `0x55555555514a` and is now `0x55555555514d`. The instruction is 3 bytes long (`83 e8 23`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 20, line 58: `mov [Health], eax`

*store the new health*

```text
(gdb) x/i $rip
=> 0x55555555514d <main.main_First+9>:    mov    DWORD PTR [rip+0x2ebd],eax        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x64    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555153     <main.main_First+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Health`. It copies 4 bytes from `eax` into the memory at `[Health]`. The number is 65 (in hex `0x41`). Before, the memory at `[Health]` held 100 (in hex `0x64`). That old number is gone now. `eax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555514d` and is now `0x555555555153`. The instruction is 6 bytes long (`89 05 bd 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Health`) were `64 00 00 00` and are now `41 00 00 00`. The lowest byte stands first. As a number that is 65 (in hex `0x41`).

#### Step 5 of 20, line 59: `add dword [Hits], 1`

*count the hit*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_First+15>:    add    DWORD PTR [rip+0x2ed2],0x1        # 0x55555555802c
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515a     <main.main_First+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x01    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555802c`. That is the place that we call `Text+24`. The memory at `[Hits]` held `0`. The processor calculates 0 + 1 = 1 and puts the result into the memory at `[Hits]`.
- **Registers:**  `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`83 05 d2 2e 00 00 01`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555555802c` (`Text+24`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 6 of 20, line 60: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_First+22>:    lea    rdi,[rip+0x2eb3]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main.main_First+29>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558014`. `rip` was `0x55555555515a` and is now `0x555555555161`. The instruction is 7 bytes long (`48 8d 3d b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 20, line 61: `mov esi, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555555161 <main.main_First+29>:    mov    esi,DWORD PTR [rip+0x2ea9]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_First+35>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Health`. It copies 4 bytes from the memory at `[Health]` into `esi`. The number is 65 (in hex `0x41`). Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x41`. `rip` was `0x555555555161` and is now `0x555555555167`. The instruction is 6 bytes long (`8b 35 a9 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Health`): `41 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 65 (in hex `0x41`).

#### Step 8 of 20, line 62: `mov edx, [Hits]`

*load the hits*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_First+35>:    mov    edx,DWORD PTR [rip+0x2ebf]        # 0x55555555802c
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x41               65                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516d     <main.main_First+41>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x01    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555802c`. That is the place that we call `Text+24`. It copies 4 bytes from the memory at `[Hits]` into `edx`. The number is `1`. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. The memory at `[Hits]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x1`. `rip` was `0x555555555167` and is now `0x55555555516d`. The instruction is 6 bytes long (`8b 15 bf 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555802c` (`Text+24`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 9 of 20, line 63: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516d <main.main_First+41>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x41               65                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main.main_First+43>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 65 (in hex `0x41`).
- **Registers:**  `rax` was `0x41` and is now `0x0`. `rip` was `0x55555555516d` and is now `0x55555555516f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 20, line 64: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_First+43>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555174
(gdb) continue
(gdb) info registers
* rax 0x12               18                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Second>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x12`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x41` and is now `0x1`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 20, line 66: `sub dword [Health], DAMAGE`

*subtract in memory*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Second>:    sub    DWORD PTR [rip+0x2e95],0x23        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x41    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Second+7>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Health`. The memory at `[Health]` held 65 (in hex `0x41`). The processor calculates 65 − 35 = 30 and puts the result into the memory at `[Health]`.
- **Registers:**  `rip` was `0x555555555174` and is now `0x55555555517b`. The instruction is 7 bytes long (`83 2d 95 2e 00 00 23`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Health`) were `41 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 12 of 20, line 67: `inc dword [Hits]`

*count the hit*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Second+7>:    inc    DWORD PTR [rip+0x2eab]        # 0x55555555802c
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555181     <main.main_Second+1…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x02    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555802c`. That is the place that we call `Text+24`. The memory at `[Hits]` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rip` was `0x55555555517b` and is now `0x555555555181`. The instruction is 6 bytes long (`ff 05 ab 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555555802c` (`Text+24`) were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 13 of 20, line 68: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Second+13>:    lea    rdi,[rip+0x2e8c]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555188     <main.main_Second+2…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`48 8d 3d 8c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 20, line 69: `mov esi, [Health]`

*load the health*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Second+20>:    mov    esi,DWORD PTR [rip+0x2e82]        # 0x555555558010
(gdb) x/4xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518e     <main.main_Second+2…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Health`. It copies 4 bytes from the memory at `[Health]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `1`. That old number is gone now. The memory at `[Health]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x1` and is now `0x1e`. `rip` was `0x555555555188` and is now `0x55555555518e`. The instruction is 6 bytes long (`8b 35 82 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Health`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 15 of 20, line 70: `mov edx, [Hits]`

*load the hits*

```text
(gdb) x/i $rip
=> 0x55555555518e <main.main_Second+26>:    mov    edx,DWORD PTR [rip+0x2e98]        # 0x55555555802c
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555194     <main.main_Second+3…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555802c
0x55555555802c:    0x02    0x00    0x00    0x00
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555802c`. That is the place that we call `Text+24`. It copies 4 bytes from the memory at `[Hits]` into `edx`. The number is `2`. Before, `edx` held `0`. That old number is gone now. The memory at `[Hits]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x55555555518e` and is now `0x555555555194`. The instruction is 6 bytes long (`8b 15 98 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555802c` (`Text+24`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 16 of 20, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555194 <main.main_Second+32>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555196     <main.main_Second+3…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 20, line 72: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Second+34>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x55555555519b
(gdb) continue
(gdb) info registers
* rax 0x12               18                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519b     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x12`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x1e` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555196` and is now `0x55555555519b`. The instruction is 5 bytes long (`e8 95 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 20, line 74: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555519b <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x55555555519b` and is now `0x55555555519d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 20, line 75: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551a1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 20 of 20, line 76: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main.main_Pop_Registers+6>:    ret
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
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0xfe14b792f6dc070f
(gdb) x/24xb 0x555555558010
0x555555558010:    0x1e    0x00    0x00    0x00    0x68    0x65    0x61    0x6c
0x555555558018:    0x74    0x68    0x20    0x25    0x64    0x20    0x20    0x68
0x555555558020:    0x69    0x74    0x73    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551a1` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [19-data.pdf](../textbook/steps/19-data.pdf) shows the steps of the other programs of this chapter, too: `broken` (4), `fixed` (5), `gaps` (3), `order` (5), `player` (9), `swap` (6), `trace` (9).

[Back to Week 25](WEEK025.md)
