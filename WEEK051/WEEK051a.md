# Week 51a: Every Line and Every Step in GDB

This is the second notebook of [Week 51](WEEK051.md), *The Heap: malloc, free and Four Classic Mistakes*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `room.asm`: the source code

```nasm
;
; FILE: room.asm
;
; DESCRIPTION:
; Asks the heap for a room and gives it back.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%d + %d = %d", 10, 0                               ; line for the numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Uses a room for three numbers.
;
; @details The address is only known while the program runs.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, 12                                             ; load the size in bytes
  call      malloc wrt ..plt                                    ; ask for a room
  cmp       rax, 0                                              ; was there no room?
  je        .main_Pop_Registers                                 ; then stop
  mov       rbx, rax                                            ; keep the address
  mov       dword [rbx], 30                                     ; store the first number
  mov       dword [rbx+4], 12                                   ; store the second number
  mov       dword [rbx+8], 42                                   ; store the sum
  mov       esi, [rbx]                                          ; load the first number
  mov       edx, [rbx+4]                                        ; load the second number
  mov       ecx, [rbx+8]                                        ; load the sum
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, rbx                                            ; load address of the room
  call      free wrt ..plt                                      ; give it back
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
| 14       | `extern free`                                             | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "%d + %d = %d", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 42       | `main:`                                                   | The function `main` begins here. What it does: Uses a room for three numbers. |
| 43       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 44       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 45       | `mov edi, 12`                                             | It puts the number 12 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 46       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. The words `wrt ..plt` let the linker find it in a library. |
| 47       | `cmp rax, 0`                                              | It compares the number in `rax` (8 bytes) with the number 0. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 48       | `je .main_Pop_Registers`                                  | It asks: were both numbers equal? The flags know it: yes means ZF is 1. If yes, the program goes on at `.main_Pop_Registers`. If no, it simply goes on with the next line. |
| 49       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 50       | `mov dword [rbx], 30`                                     | It copies the number 30 into the memory at the address in `rbx` (4 bytes). The old number there is gone. No flag changes. |
| 51       | `mov dword [rbx+4], 12`                                   | It copies the number 12 into the memory at the address in `rbx` plus 4 (4 bytes). The old number there is gone. No flag changes. |
| 52       | `mov dword [rbx+8], 42`                                   | It copies the number 42 into the memory at the address in `rbx` plus 8 (4 bytes). The old number there is gone. No flag changes. |
| 53       | `mov esi, [rbx]`                                          | It goes to the memory at the address in `rbx`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 54       | `mov edx, [rbx+4]`                                        | It goes to the memory at the address in `rbx` plus 4, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 55       | `mov ecx, [rbx+8]`                                        | It goes to the memory at the address in `rbx` plus 8, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 56       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 60       | `call free wrt ..plt`                                     | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. The words `wrt ..plt` let the linker find it in a library. |
| 61       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 62       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 63       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 64       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 70       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `room` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK051
$ nasm -f elf64 room.asm
$ gcc room.o -o room
$ gdb -q ./room
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555160 in main ()
(gdb) x/i $rip
=> 0x555555555160 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 51 room
```

#### Step 1 of 20, line 44: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 20, line 45: `mov edi, 12`

*load the size in bytes*

```text
(gdb) x/i $rip
=> 0x555555555161 <main+1>:    mov    edi,0xc
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0xc                12                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 12 (in hex `0xc`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0xc`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`bf 0c 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 20, line 46: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x555555555166 <main+6>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                    * r10 0x20               32                     ss     0x2b               43
* rcx 0x21               33                   * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main+11>           gs_base 0x0                0
* r8  0x55555557a000     93824992387072       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555559010`. `rcx` was `0x555555557db0` and is now `0x21`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rdi` was `0xc` and is now `0x555555559010`. `r8` was `0x7ffff7e12680` and is now `0x55555557a000`. `r9` was `0x7ffff7e13fa0` and is now `0x7ffff7e12ac8`. `r10` was `0x0` and is now `0x20`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555166` and is now `0x55555555516b`. The instruction is 5 bytes long (`e8 e5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 20, line 47: `cmp rax, 0`

*was there no room?*

```text
(gdb) x/i $rip
=> 0x55555555516b <main+11>:    cmp    rax,0x0
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main+15>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `rax`, which holds `0x555555559010`, with the number `0`. Secretly it subtracts: 0x555555559010 − 0 = 0x555555559010. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555516b` and is now `0x55555555516f`. The instruction is 4 bytes long (`48 83 f8 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 20, line 48: `je .main_Pop_Registers`

*then stop*

```text
(gdb) x/i $rip
=> 0x55555555516f <main+15>:    je     0x5555555551a6 <main.main_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555171     <main+17>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. Right now `ZF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555171`. The instruction is 2 bytes long (`74 35`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 20, line 49: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x555555555171 <main+17>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main+20>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555559010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559010`. `rip` was `0x555555555171` and is now `0x555555555174`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 20, line 50: `mov dword [rbx], 30`

*store the first number*

```text
(gdb) x/i $rip
=> 0x555555555174 <main+20>:    mov    DWORD PTR [rbx],0x1e
(gdb) x/4xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517a     <main+26>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555559010
0x555555559010:    0x1e    0x00    0x00    0x00
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4096`. It puts the number 30 (in hex `0x1e`) into the memory at `[rbx]`. That fills 4 bytes. Before, the memory at `[rbx]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555174` and is now `0x55555555517a`. The instruction is 6 bytes long (`c7 03 1e 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559010` (`Text+4096`) were `00 00 00 00` and are now `1e 00 00 00`. The lowest byte stands first. As a number that is 30 (in hex `0x1e`).

#### Step 8 of 20, line 51: `mov dword [rbx+4], 12`

*store the second number*

```text
(gdb) x/i $rip
=> 0x55555555517a <main+26>:    mov    DWORD PTR [rbx+0x4],0xc
(gdb) x/4xb 0x555555559014
0x555555559014:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555181     <main+33>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555559014
0x555555559014:    0x0c    0x00    0x00    0x00
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. It calculates `rbx+0x4` and gets `0x555555559014`. It puts the number 12 (in hex `0xc`) into the memory at `[rbx+4]`. That fills 4 bytes. Before, the memory at `[rbx+4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x55555555517a` and is now `0x555555555181`. The instruction is 7 bytes long (`c7 43 04 0c 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559014` were `00 00 00 00` and are now `0c 00 00 00`. The lowest byte stands first. As a number that is 12 (in hex `0xc`).

#### Step 9 of 20, line 52: `mov dword [rbx+8], 42`

*store the sum*

```text
(gdb) x/i $rip
=> 0x555555555181 <main+33>:    mov    DWORD PTR [rbx+0x8],0x2a
(gdb) x/4xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555188     <main+40>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555559018
0x555555559018:    0x2a    0x00    0x00    0x00
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. It calculates `rbx+0x8` and gets `0x555555559018`. It puts the number 42 (in hex `0x2a`) into the memory at `[rbx+8]`. That fills 4 bytes. Before, the memory at `[rbx+8]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x555555555181` and is now `0x555555555188`. The instruction is 7 bytes long (`c7 43 08 2a 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559018` were `00 00 00 00` and are now `2a 00 00 00`. The lowest byte stands first. As a number that is 42 (in hex `0x2a`).

#### Step 10 of 20, line 53: `mov esi, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555188 <main+40>:    mov    esi,DWORD PTR [rbx]
(gdb) x/4xb 0x555555559010
0x555555559010:    0x1e    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main+42>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555559010
0x555555559010:    0x1e    0x00    0x00    0x00
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. That is the address: `0x555555559010`. That is the place that we call `Text+4096`. It copies 4 bytes from the memory at `[rbx]` into `esi`. The number is 30 (in hex `0x1e`). Before, `esi` held `0`. That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x0` and is now `0x1e`. `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`8b 33`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559010` (`Text+4096`): `1e 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 30 (in hex `0x1e`).

#### Step 11 of 20, line 54: `mov edx, [rbx+4]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x55555555518a <main+42>:    mov    edx,DWORD PTR [rbx+0x4]
(gdb) x/4xb 0x555555559014
0x555555559014:    0x0c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xc                12                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518d     <main+45>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555559014
0x555555559014:    0x0c    0x00    0x00    0x00
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. It calculates `rbx+0x4` and gets `0x555555559014`. It copies 4 bytes from the memory at `[rbx+4]` into `edx`. The number is 12 (in hex `0xc`). Before, `edx` held `0`. That old number is gone now. The memory at `[rbx+4]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xc`. `rip` was `0x55555555518a` and is now `0x55555555518d`. The instruction is 3 bytes long (`8b 53 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559014`: `0c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 12 (in hex `0xc`).

#### Step 12 of 20, line 55: `mov ecx, [rbx+8]`

*load the sum*

```text
(gdb) x/i $rip
=> 0x55555555518d <main+45>:    mov    ecx,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x555555559018
0x555555559018:    0x2a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
* rcx 0x2a               42                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555190     <main+48>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555559018
0x555555559018:    0x2a    0x00    0x00    0x00
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555559010`. It calculates `rbx+0x8` and gets `0x555555559018`. It copies 4 bytes from the memory at `[rbx+8]` into `ecx`. The number is 42 (in hex `0x2a`). Before, `ecx` held 33 (in hex `0x21`). That old number is gone now. The memory at `[rbx+8]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x21` and is now `0x2a`. `rip` was `0x55555555518d` and is now `0x555555555190`. The instruction is 3 bytes long (`8b 4b 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555559018`: `2a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 42 (in hex `0x2a`).

#### Step 13 of 20, line 56: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555190 <main+48>:    lea    rdi,[rip+0x2e79]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x2a               42                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555197     <main+55>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558010`. `rip` was `0x555555555190` and is now `0x555555555197`. The instruction is 7 bytes long (`48 8d 3d 79 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 20, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555197 <main+55>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x2a               42                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xc                12                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1e               30                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555199     <main+57>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559010`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x555555555197` and is now `0x555555555199`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 20, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555199 <main+57>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519e     <main+62>           gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rcx` was `0x2a` and is now `0x0`. `rdx` was `0xc` and is now `0x0`. `rsi` was `0x1e` and is now `0x4`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x55555557a000` and is now `0xa`. `r9` was `0x7ffff7e12ac8` and is now `0x0`. `r10` was `0x20` and is now `0x1010`. `rip` was `0x555555555199` and is now `0x55555555519e`. The instruction is 5 bytes long (`e8 a2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 20, line 59: `mov rdi, rbx`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x55555555519e <main+62>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a1     <main+65>           gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555559010`. Before, `rdi` held `0x7fffffffe7e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555559010`. `rip` was `0x55555555519e` and is now `0x5555555551a1`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 20, line 60: `call free wrt ..plt`

*give it back*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main+65>:    call   0x555555555030 <free@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551a6
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0xc3bd8c38d54e413e -4342160289990557378   cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x21               33                     ss     0x2b               43
* rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a6     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `free wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rcx` was `0x0` and is now `0x555555559`. `rdx` was `0x0` and is now `0xf`. `rsi` was `0x4` and is now `0x55555555a040`. `r8` was `0xa` and is now `0x20`. `r9` was `0x0` and is now `0xc3bd8c38d54e413e`. `r10` was `0x1010` and is now `0x21`. `rip` was `0x5555555551a1` and is now `0x5555555551a6`. The instruction is 5 bytes long (`e8 8a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 20, line 62: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xc3bd8c38d54e413e -4342160289990557378   cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a8     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551a6` and is now `0x5555555551a8`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 20, line 63: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xc3bd8c38d54e413e -4342160289990557378   cs     0x33               51
* rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551a9     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555160    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x555555559010` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x5555555551a8` and is now `0x5555555551a9`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 20 of 20, line 64: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551a9 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0xc3bd8c38d54e413e -4342160289990557378   cs     0x33               51
  rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x462e35bff3d8ed31
(gdb) x/14xb 0x555555558010
0x555555558010:    0x25    0x64    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558018:    0x3d    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551a9` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `places.asm`: the source code

```nasm
;
; FILE: places.asm
;
; DESCRIPTION:
; Shows where the four kinds of memory lie.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Fixed:
  dd        1                                                   ; a number in .data
Text:
  db        "%-6s %p", 10, 0                                    ; line for one address
Name_Code:
  db        "code", 0                                           ; name of the first kind
Name_Data:
  db        "data", 0                                           ; name of the second kind
Name_Heap:
  db        "heap", 0                                           ; name of the third kind
Name_Stack:
  db        "stack", 0                                          ; name of the last kind

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four addresses.
;
; @details They are different each time, because the system moves them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, 16                                             ; load the size of a small room
  call      malloc wrt ..plt                                    ; ask for it
  mov       rbx, rax                                            ; keep the address
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Code]                                    ; load the name
  lea       rdx, [main]                                         ; load address of this function
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Data]                                    ; load the name
  lea       rdx, [Fixed]                                        ; load address of the number
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Heap]                                    ; load the name
  mov       rdx, rbx                                            ; load address of the room
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text]                                         ; load address of the line
  lea       rsi, [Name_Stack]                                   ; load the name
  mov       rdx, rsp                                            ; load address of the stack
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, rbx                                            ; load address of the room
  call      free wrt ..plt                                      ; give it back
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
| 14       | `extern free`                                             | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 18       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Fixed:`                                                  | A name for the memory that follows. In the code, `Fixed` is the address of its first byte, and `[Fixed]` is what lies there. |
| 26       | `dd 1`                                                    | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "%-6s %p", 10, 0`                                     | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Name_Code:`                                              | A name for the memory that follows. In the code, `Name_Code` is the address of its first byte, and `[Name_Code]` is what lies there. |
| 30       | `db "code", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 31       | `Name_Data:`                                              | A name for the memory that follows. In the code, `Name_Data` is the address of its first byte, and `[Name_Data]` is what lies there. |
| 32       | `db "data", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Name_Heap:`                                              | A name for the memory that follows. In the code, `Name_Heap` is the address of its first byte, and `[Name_Heap]` is what lies there. |
| 34       | `db "heap", 0`                                            | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `Name_Stack:`                                             | A name for the memory that follows. In the code, `Name_Stack` is the address of its first byte, and `[Name_Stack]` is what lies there. |
| 36       | `db "stack", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 42       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 52       | `main:`                                                   | The function `main` begins here. What it does: Shows four addresses. |
| 53       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 54       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 55       | `mov edi, 16`                                             | It puts the number 16 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 56       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. The words `wrt ..plt` let the linker find it in a library. |
| 57       | `mov rbx, rax`                                            | It copies the number in `rax` into `rbx`. `rax` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 58       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 59       | `lea rsi, [Name_Code]`                                    | It works out the address of `Name_Code` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `lea rdx, [main]`                                         | It works out the address of `main` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 61       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 62       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 63       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `lea rsi, [Name_Data]`                                    | It works out the address of `Name_Data` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 65       | `lea rdx, [Fixed]`                                        | It works out the address of `Fixed` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `lea rsi, [Name_Heap]`                                    | It works out the address of `Name_Heap` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `mov rdx, rbx`                                            | It copies the number in `rbx` into `rdx`. `rbx` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 74       | `lea rsi, [Name_Stack]`                                   | It works out the address of `Name_Stack` and puts this address into `rsi`. It only calculates: it does not read the memory. No flag changes. |
| 75       | `mov rdx, rsp`                                            | It copies the number in `rsp` into `rdx`. `rsp` keeps its number, the old number in `rdx` is gone. No flag changes. |
| 76       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 78       | `mov rdi, rbx`                                            | It copies the number in `rbx` into `rdi`. `rbx` keeps its number, the old number in `rdi` is gone. No flag changes. |
| 79       | `call free wrt ..plt`                                     | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. The words `wrt ..plt` let the linker find it in a library. |
| 80       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 81       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 82       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 89       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `places` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK051
$ nasm -f elf64 places.asm
$ gcc places.o -o places
$ gdb -q ./places
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555160 in main ()
(gdb) x/i $rip
=> 0x555555555160 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 51 places
```

#### Step 1 of 29, line 54: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555160 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555160` and is now `0x555555555161`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 29, line 55: `mov edi, 16`

*load the size of a small room*

```text
(gdb) x/i $rip
=> 0x555555555161 <main+1>:    mov    edi,0x10
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db0     93824992247216         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x10               16                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It puts the number 16 (in hex `0x10`) into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x10`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`bf 10 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 29, line 56: `call malloc wrt ..plt`

*ask for it*

```text
(gdb) x/i $rip
=> 0x555555555166 <main+6>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                    * r10 0x20               32                     ss     0x2b               43
* rcx 0x21               33                   * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main+11>           gs_base 0x0                0
* r8  0x55555557a000     93824992387072       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555559010`. `rcx` was `0x555555557db0` and is now `0x21`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rdi` was `0x10` and is now `0x555555559010`. `r8` was `0x7ffff7e12680` and is now `0x55555557a000`. `r9` was `0x7ffff7e13fa0` and is now `0x7ffff7e12ac8`. `r10` was `0x0` and is now `0x20`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555166` and is now `0x55555555516b`. The instruction is 5 bytes long (`e8 e5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 29, line 57: `mov rbx, rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x55555555516b <main+11>:    mov    rbx,rax
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516e     <main+14>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rax` into `rbx`. The number is `0x555555559010`. Before, `rbx` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x0` and is now `0x555555559010`. `rip` was `0x55555555516b` and is now `0x55555555516e`. The instruction is 3 bytes long (`48 89 c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 29, line 58: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516e <main+14>:    lea    rdi,[rip+0x2e9f]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555175     <main+21>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558014`. `rip` was `0x55555555516e` and is now `0x555555555175`. The instruction is 7 bytes long (`48 8d 3d 9f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 29, line 59: `lea rsi, [Name_Code]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555555175 <main+21>:    lea    rsi,[rip+0x2ea1]        # 0x55555555801d
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555801d     93824992247837         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main+28>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801d` goes into `rsi`. This is the address of `Name_Code`.
- **Registers:**  `rsi` was `0x0` and is now `0x55555555801d`. `rip` was `0x555555555175` and is now `0x55555555517c`. The instruction is 7 bytes long (`48 8d 35 a1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 29, line 60: `lea rdx, [main]`

*load address of this function*

```text
(gdb) x/i $rip
=> 0x55555555517c <main+28>:    lea    rdx,[rip+0xffffffffffffffdd]        # 0x555555555160 <main>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x555555555160     93824992235872         r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555801d     93824992247837         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555183     <main+35>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555555160` goes into `rdx`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555555160`. `rip` was `0x55555555517c` and is now `0x555555555183`. The instruction is 7 bytes long (`48 8d 15 dd ff ff ff`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 29, line 61: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555183 <main+35>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555555160     93824992235872         r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555801d     93824992247837         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main+37>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559010`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 29, line 62: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555185 <main+37>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main+42>           gs_base 0x0                0
* r8  0x16               22                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rcx` was `0x21` and is now `0x0`. `rdx` was `0x555555555160` and is now `0x0`. `rsi` was `0x55555555801d` and is now `0x7fffffffe810`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0x55555557a000` and is now `0x16`. `r9` was `0x7ffff7e12ac8` and is now `0x0`. `r10` was `0x20` and is now `0x1010`. `rip` was `0x555555555185` and is now `0x55555555518a`. The instruction is 5 bytes long (`e8 b6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 10 of 29, line 63: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518a <main+42>:    lea    rdi,[rip+0x2e83]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555191     <main+49>           gs_base 0x0                0
  r8  0x16               22                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x55555555518a` and is now `0x555555555191`. The instruction is 7 bytes long (`48 8d 3d 83 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 29, line 64: `lea rsi, [Name_Data]`

*load the name*

```text
(gdb) x/i $rip
=> 0x555555555191 <main+49>:    lea    rsi,[rip+0x2e8a]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555198     <main+56>           gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rsi`. This is the address of `Name_Data`.
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0x555555558022`. `rip` was `0x555555555191` and is now `0x555555555198`. The instruction is 7 bytes long (`48 8d 35 8a 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 29, line 65: `lea rdx, [Fixed]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x555555555198 <main+56>:    lea    rdx,[rip+0x2e71]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x555555558010     93824992247824         r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519f     <main+63>           gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdx`. This is the address of `Fixed`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555198` and is now `0x55555555519f`. The instruction is 7 bytes long (`48 8d 15 71 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 29, line 66: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555519f <main+63>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555558010     93824992247824         r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558022     93824992247842         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a1     <main+65>           gs_base 0x0                0
  r8  0x16               22                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 29, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main+65>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551a6     <main+70>           gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rdx` was `0x555555558010` and is now `0x0`. `rsi` was `0x555555558022` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0x16` and is now `0x0`. `r10` was `0x1010` and is now `0xffffffff`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551a1` and is now `0x5555555551a6`. The instruction is 5 bytes long (`e8 9a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 29, line 68: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main+70>:    lea    rdi,[rip+0x2e67]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ad     <main+77>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x5555555551a6` and is now `0x5555555551ad`. The instruction is 7 bytes long (`48 8d 3d 67 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 29, line 69: `lea rsi, [Name_Heap]`

*load the name*

```text
(gdb) x/i $rip
=> 0x5555555551ad <main+77>:    lea    rsi,[rip+0x2e73]        # 0x555555558027
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x555555558027     93824992247847         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b4     <main+84>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558027` goes into `rsi`. This is the address of `Name_Heap`.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x555555558027`. `rip` was `0x5555555551ad` and is now `0x5555555551b4`. The instruction is 7 bytes long (`48 8d 35 73 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 29, line 70: `mov rdx, rbx`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x5555555551b4 <main+84>:    mov    rdx,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x555555559010     93824992251920         r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558027     93824992247847         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b7     <main+87>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdx`. The number is `0x555555559010`. Before, `rdx` held `0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x555555559010`. `rip` was `0x5555555551b4` and is now `0x5555555551b7`. The instruction is 3 bytes long (`48 89 da`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 29, line 71: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main+87>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555559010     93824992251920         r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x555555558027     93824992247847         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b9     <main+89>           gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 29, line 72: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main+89>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551be     <main+94>           gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rdx` was `0x555555559010` and is now `0x0`. `rsi` was `0x555555558027` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `rip` was `0x5555555551b9` and is now `0x5555555551be`. The instruction is 5 bytes long (`e8 82 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 20 of 29, line 73: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551be <main+94>:    lea    rdi,[rip+0x2e4f]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c5     <main+101>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x5555555551be` and is now `0x5555555551c5`. The instruction is 7 bytes long (`48 8d 3d 4f 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 29, line 74: `lea rsi, [Name_Stack]`

*load the name*

```text
(gdb) x/i $rip
=> 0x5555555551c5 <main+101>:    lea    rsi,[rip+0x2e60]        # 0x55555555802c
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555802c     93824992247852         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551cc     <main+108>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802c` goes into `rsi`. This is the address of `Name_Stack`.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x55555555802c`. `rip` was `0x5555555551c5` and is now `0x5555555551cc`. The instruction is 7 bytes long (`48 8d 35 60 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 29, line 75: `mov rdx, rsp`

*load address of the stack*

```text
(gdb) x/i $rip
=> 0x5555555551cc <main+108>:    mov    rdx,rsp
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x7fffffffe9c0     140737488349632        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555802c     93824992247852         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551cf     <main+111>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rsp` into `rdx`. The number is `0x7fffffffe9c0`. Before, `rdx` held `0`. That old number is gone now. `rsp` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551cc` and is now `0x5555555551cf`. The instruction is 3 bytes long (`48 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 29, line 76: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551cf <main+111>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x7fffffffe9c0     140737488349632        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555802c     93824992247852         r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d1     <main+113>          gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 22 (in hex `0x16`).
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rip` was `0x5555555551cf` and is now `0x5555555551d1`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 29, line 77: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main+113>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d6     <main+118>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 22 (in hex `0x16`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x16`. `rdx` was `0x7fffffffe9c0` and is now `0x0`. `rsi` was `0x55555555802c` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `rip` was `0x5555555551d1` and is now `0x5555555551d6`. The instruction is 5 bytes long (`e8 6a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 25 of 29, line 78: `mov rdi, rbx`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main+118>:    mov    rdi,rbx
(gdb) stepi
(gdb) info registers
  rax 0x16               22                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0xffffffff         4294967295             ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d9     <main+121>          gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It copies 8 bytes from `rbx` into `rdi`. The number is `0x555555559010`. Before, `rdi` held `0x7fffffffe7e0`. That old number is gone now. `rbx` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555559010`. `rip` was `0x5555555551d6` and is now `0x5555555551d9`. The instruction is 3 bytes long (`48 89 df`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 29, line 79: `call free wrt ..plt`

*give it back*

```text
(gdb) x/i $rip
=> 0x5555555551d9 <main+121>:    call   0x555555555030 <free@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x5555555551de
(gdb) continue
(gdb) info registers
* rax 0x0                0                    * r9  0x874a62be1fc86a93 -8698031161596155245   cs     0x33               51
  rbx 0x555555559010     93824992251920       * r10 0x21               33                     ss     0x2b               43
* rcx 0x555555559        22906492249          * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551de     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It calls a function that we did not write: `free wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, it brings no answer. The number in `rax` is only left over. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x16` and is now `0x0`. `rcx` was `0x0` and is now `0x555555559`. `rdx` was `0x0` and is now `0xf`. `rsi` was `0x7fffffffe811` and is now `0x55555555a040`. `r8` was `0x0` and is now `0x20`. `r9` was `0x0` and is now `0x874a62be1fc86a93`. `r10` was `0xffffffff` and is now `0x21`. `r11` was `0x0` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551d9` and is now `0x5555555551de`. The instruction is 5 bytes long (`e8 52 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 29, line 81: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551de <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x874a62be1fc86a93 -8698031161596155245   cs     0x33               51
  rbx 0x555555559010     93824992251920         r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e0     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0`.
- **Registers:**  `rip` was `0x5555555551de` and is now `0x5555555551e0`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 29, line 82: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x874a62be1fc86a93 -8698031161596155245   cs     0x33               51
* rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x5555555551e1     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555160    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x555555559010` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x5555555551e0` and is now `0x5555555551e1`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 29 of 29, line 83: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551e1 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x874a62be1fc86a93 -8698031161596155245   cs     0x33               51
  rbx 0x0                0                      r10 0x21               33                     ss     0x2b               43
  rcx 0x555555559        22906492249            r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xf                15                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555a040     93824992256064         r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db0     93824992247216         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555160
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x4cc0aeafdb1f1ccf
(gdb) x/34xb 0x555555558010
0x555555558010:    0x01    0x00    0x00    0x00    0x25    0x2d    0x36    0x73
0x555555558018:    0x20    0x25    0x70    0x0a    0x00    0x63    0x6f    0x64
0x555555558020:    0x65    0x00    0x64    0x61    0x74    0x61    0x00    0x68
0x555555558028:    0x65    0x61    0x70    0x00    0x73    0x74    0x61    0x63
0x555555558030:    0x6b    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x5555555551e1` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `grow.asm`: the source code

```nasm
;
; FILE: grow.asm
;
; DESCRIPTION:
; A list that grows while the program runs.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern free                                                     ; gives room back to the heap
extern malloc                                                   ; gives room on the heap
extern printf                                                   ; writes text on the screen
extern realloc                                                  ; changes the size of a room

global main                                                     ; let the linker see main

struc List                                                      ; a list that can grow
.numbers:
  resq      1                                                   ; address of the room
.count:
  resd      1                                                   ; how many numbers are in it
.places:
  resd      1                                                   ; how many would fit
endstruc

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "count %2d, places %2d", 10, 0                      ; line for the list
Text_Last:
  db        "last number %d", 10, 0                             ; line for the last number
Numbers:
  dq        0                                                   ; room, comes later
  dd        0, 2                                                ; no number yet, two places

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Puts a number at the end of a list.
;
; @details If the room is full, it asks for one with twice as many places.
;
; @param   rdi  address of the list
; @param   esi  the number
; @retval  None
;
Append:
.Append_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       rbx, rdi                                            ; keep address of the list
  mov       r12d, esi                                           ; keep the number
  mov       eax, [rbx+List.count]                               ; load the count
  cmp       eax, [rbx+List.places]                              ; is the room full?
  jl        .Append_Store                                       ; no, there is a free place
.Append_Grow:
  shl       dword [rbx+List.places], 1                          ; twice as many places
  mov       rdi, [rbx+List.numbers]                             ; load the old room
  mov       esi, [rbx+List.places]                              ; load the places
  shl       rsi, 2                                              ; 4 bytes for each place
  call      realloc wrt ..plt                                   ; ask for a larger room
  mov       [rbx+List.numbers], rax                             ; keep the new address
.Append_Store:
  mov       rax, [rbx+List.numbers]                             ; load address of the room
  mov       r10d, [rbx+List.count]                              ; load the count
  mov       [rax+r10*4], r12d                                   ; store the number
  inc       dword [rbx+List.count]                              ; count it
.Append_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Puts ten numbers into the list.
;
; @details The room has 2, 4, 8 and at last 16 places.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       edi, 2*4                                            ; load the size of two places
  call      malloc wrt ..plt                                    ; ask for a room
  mov       [Numbers+List.numbers], rax                         ; keep the address
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  lea       rdi, [Numbers]                                      ; load address of the list
  imul      esi, ebx, 100                                       ; make a number
  call      Append                                              ; put it at the end
  mov       esi, [Numbers+List.count]                           ; load the count
  mov       edx, [Numbers+List.places]                          ; load the places
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next number
  cmp       ebx, 10                                             ; compare with the last one
  jle       .main_Next                                          ; repeat for all
.main_Last:
  mov       rax, [Numbers+List.numbers]                         ; load address of the room
  lea       rdi, [Text_Last]                                    ; load address of the line
  mov       esi, [rax+9*4]                                      ; load number 9
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  mov       rdi, [Numbers+List.numbers]                         ; load address of the room
  call      free wrt ..plt                                      ; give it back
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
| 14       | `extern free`                                             | `free` is not in this file. The linker finds it in a library. |
| 15       | `extern malloc`                                           | `malloc` is not in this file. The linker finds it in a library. |
| 16       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `extern realloc`                                          | `realloc` is not in this file. The linker finds it in a library. |
| 19       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 21       | `struc List`                                              | It begins the plan of a thing with several fields, called `List`. It makes no bytes. NASM only counts the distances of the fields. |
| 22       | `.numbers:`                                               | A name for this place inside the data.                       |
| 23       | `resq 1`                                                  | It reserves room in memory: 8 bytes. It is 0 when the program starts. |
| 24       | `.count:`                                                 | A name for this place inside the data.                       |
| 25       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 26       | `.places:`                                                | A name for this place inside the data.                       |
| 27       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 28       | `endstruc`                                                | The plan ends here. NASM now also knows `List_size`, the number of bytes of one whole thing. |
| 34       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 35       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 36       | `db "count %2d, places %2d", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 37       | `Text_Last:`                                              | A name for the memory that follows. In the code, `Text_Last` is the address of its first byte, and `[Text_Last]` is what lies there. |
| 38       | `db "last number %d", 10, 0`                              | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 40       | `dq 0`                                                    | It writes a number into memory. `dq` means 8 bytes for each number. |
| 41       | `dd 0, 2`                                                 | It writes 2 numbers into memory. `dd` means 4 bytes for each number. |
| 47       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 58       | `Append:`                                                 | The function `Append` begins here. What it does: Puts a number at the end of a list. |
| 59       | `.Append_Push_Registers:`                                 | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Push_Registers`. |
| 60       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 61       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 62       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 63       | `mov rbx, rdi`                                            | It copies the number in `rdi` into `rbx`. `rdi` keeps its number, the old number in `rbx` is gone. No flag changes. |
| 64       | `mov r12d, esi`                                           | It copies the number in `esi` into `r12d`. `esi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 65       | `mov eax, [rbx+List.count]`                               | It goes to the memory at the address in `rbx` plus the distance of the field `List.count`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 66       | `cmp eax, [rbx+List.places]`                              | It compares the number in `eax` (4 bytes) with the number in memory at the address in `rbx` plus the distance of the field `List.places`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 67       | `jl .Append_Store`                                        | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Append_Store`. If no, it simply goes on with the next line. |
| 68       | `.Append_Grow:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Grow`. |
| 69       | `shl dword [rbx+List.places], 1`                          | It moves all bits of the memory at the address in `rbx` plus the distance of the field `List.places` 1 place to the left. Zeros come in at the right. That is the same as multiplying by 2. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 70       | `mov rdi, [rbx+List.numbers]`                             | It goes to the memory at the address in `rbx` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 71       | `mov esi, [rbx+List.places]`                              | It goes to the memory at the address in `rbx` plus the distance of the field `List.places`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 72       | `shl rsi, 2`                                              | It moves all bits of `rsi` 2 places to the left. Zeros come in at the right. That is the same as multiplying by 4. CF gets the last bit that fell out, ZF becomes 1 if the result is 0, and SF if it is below 0. |
| 73       | `call realloc wrt ..plt`                                  | It calls the function `realloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `realloc`. When `realloc` is done, its `ret` comes back to the next line. What `realloc` does: changes the size of a room. The words `wrt ..plt` let the linker find it in a library. |
| 74       | `mov [rbx+List.numbers], rax`                             | It copies the number in `rax` into the memory at the address in `rbx` plus the distance of the field `List.numbers` (8 bytes). The old number there is gone. No flag changes. |
| 75       | `.Append_Store:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Store`. |
| 76       | `mov rax, [rbx+List.numbers]`                             | It goes to the memory at the address in `rbx` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 77       | `mov r10d, [rbx+List.count]`                              | It goes to the memory at the address in `rbx` plus the distance of the field `List.count`, reads 4 bytes and copies them into `r10d`. The memory keeps its number. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 78       | `mov [rax+r10*4], r12d`                                   | It copies the number in `r12d` into the memory at the address in `rax` plus `r10` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 79       | `inc dword [rbx+List.count]`                              | It adds 1 to the memory at the address in `rbx` plus the distance of the field `List.count` (4 bytes). It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 80       | `.Append_Pop_Registers:`                                  | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Append_Pop_Registers`. |
| 81       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 82       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 83       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 94       | `main:`                                                   | The function `main` begins here. What it does: Puts ten numbers into the list. |
| 95       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 96       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 97       | `mov edi, 2*4`                                            | It puts the number `2*4` into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 98       | `call malloc wrt ..plt`                                   | It calls the function `malloc`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `malloc`. When `malloc` is done, its `ret` comes back to the next line. What `malloc` does: gives room on the heap. The words `wrt ..plt` let the linker find it in a library. |
| 99       | `mov [Numbers+List.numbers], rax`                         | It copies the number in `rax` into the memory at the address of `Numbers` plus the distance of the field `List.numbers` (8 bytes). The old number there is gone. No flag changes. |
| 100      | `mov ebx, 1`                                              | It puts the number 1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 101      | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 102      | `lea rdi, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 103      | `imul esi, ebx, 100`                                      | It multiplies the number in `ebx` by 100 and puts the product into `esi`. Writing to `esi` sets the upper half of `rsi` to 0. CF and OF become 1 if the product does not fit. |
| 104      | `call Append`                                             | It calls the function `Append`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Append`. When `Append` is done, its `ret` comes back to the next line. What `Append` does: Puts a number at the end of a list. |
| 105      | `mov esi, [Numbers+List.count]`                           | It goes to the memory at the address of `Numbers` plus the distance of the field `List.count`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 106      | `mov edx, [Numbers+List.places]`                          | It goes to the memory at the address of `Numbers` plus the distance of the field `List.places`, reads 4 bytes and copies them into `edx`. The memory keeps its number. The old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 107      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 109      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 110      | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 111      | `cmp ebx, 10`                                             | It compares the number in `ebx` (4 bytes) with the number 10. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 112      | `jle .main_Next`                                          | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 113      | `.main_Last:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Last`. |
| 114      | `mov rax, [Numbers+List.numbers]`                         | It goes to the memory at the address of `Numbers` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rax`. The memory keeps its number. The old number in `rax` is gone. No flag changes. |
| 115      | `lea rdi, [Text_Last]`                                    | It works out the address of `Text_Last` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 116      | `mov esi, [rax+9*4]`                                      | It goes to the memory at the address in `rax` plus `9*4`, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 117      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 118      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 119      | `mov rdi, [Numbers+List.numbers]`                         | It goes to the memory at the address of `Numbers` plus the distance of the field `List.numbers`, reads 8 bytes and copies them into `rdi`. The memory keeps its number. The old number in `rdi` is gone. No flag changes. |
| 120      | `call free wrt ..plt`                                     | It calls the function `free`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `free`. When `free` is done, its `ret` comes back to the next line. What `free` does: gives room back to the heap. The words `wrt ..plt` let the linker find it in a library. |
| 121      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 122      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 123      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 124      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 130      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `grow` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK051
$ nasm -f elf64 grow.asm
$ gcc grow.o -o grow
$ gdb -q ./grow
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x00005555555551b0 in main ()
(gdb) x/i $rip
=> 0x5555555551b0 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 51 grow
```

#### Step 1 of 303, line 96: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b1     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551b0` and is now `0x5555555551b1`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 303, line 97: `mov edi, 2*4`

*load the size of two places*

```text
(gdb) x/i $rip
=> 0x5555555551b1 <main+1>:    mov    edi,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557da8     93824992247208         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x8                8                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551b6     <main+6>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It puts the number `8` into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x8`. `rip` was `0x5555555551b1` and is now `0x5555555551b6`. The instruction is 5 bytes long (`bf 08 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 303, line 98: `call malloc wrt ..plt`

*ask for a room*

```text
(gdb) x/i $rip
=> 0x5555555551b6 <main+6>:    call   0x555555555050 <malloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                    * r10 0x20               32                     ss     0x2b               43
* rcx 0x21               33                   * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551bb     <main+11>           gs_base 0x0                0
* r8  0x55555557a000     93824992387072       * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x00
0x555555558038:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `malloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555559010`. `rcx` was `0x555555557da8` and is now `0x21`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rdi` was `0x8` and is now `0x555555559010`. `r8` was `0x7ffff7e12680` and is now `0x55555557a000`. `r9` was `0x7ffff7e13fa0` and is now `0x7ffff7e12ac8`. `r10` was `0x0` and is now `0x20`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x5555555551b6` and is now `0x5555555551bb`. The instruction is 5 bytes long (`e8 95 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 4 of 303, line 99: `mov [Numbers+List.numbers], rax`

*keep the address*

```text
(gdb) x/i $rip
=> 0x5555555551bb <main+11>:    mov    QWORD PTR [rip+0x2e75],rax        # 0x555555558037
(gdb) x/8xb 0x555555558037
0x555555558037:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x0                0                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c2     <main+18>           gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558037`. That is the place that we call `Numbers`. It copies 8 bytes from `rax` into the memory at `[Numbers+List.numbers]`. The number is `0x555555559010`. Before, the memory at `[Numbers+List.numbers]` held `0`. That old number is gone now. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551bb` and is now `0x5555555551c2`. The instruction is 7 bytes long (`48 89 05 75 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558037` (`Numbers`) were `00 00 00 00 00 00 00 00` and are now `10 90 55 55 55 55 00 00`. The lowest byte stands first. As a number that is `0x555555559010`.

#### Step 5 of 303, line 100: `mov ebx, 1`

*begin with 1*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main+18>:    mov    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c7     <main.main_Next>    gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It puts the number `1` into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`bb 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 303, line 102: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Next>:    lea    rdi,[rip+0x2e69]        # 0x555555558037
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ce     <main.main_Next+7>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558037` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558037`. `rip` was `0x5555555551c7` and is now `0x5555555551ce`. The instruction is 7 bytes long (`48 8d 3d 69 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 303, line 103: `imul esi, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Next+7>:    imul   esi,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d1     <main.main_Next+10>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 1 × 100 = 100. The result goes into `esi`.
- **Registers:**  `rsi` was `0x0` and is now `0x64`. `rip` was `0x5555555551ce` and is now `0x5555555551d1`. The instruction is 3 bytes long (`6b f3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 303, line 104: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main.main_Next+10>:    call   0x555555555170 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551d1` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `d6 51 55 55 55 55 00 00`. As a number that is `0x5555555551d6`.

#### Step 9 of 303, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 10 of 303, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555173     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000001
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 11 of 303, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <Append.Append_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555177     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 12 of 303, line 63: `mov rbx, rdi`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x555555555177 <Append.Append_Push_Registers+7>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x555555558037     93824992247863         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558037`. Before, `rbx` held `1`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x1` and is now `0x555555558037`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 303, line 64: `mov r12d, esi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x55555555517a <Append.Append_Push_Registers+10>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is 100 (in hex `0x64`). Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x64`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 303, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555517d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `0`. Before, `eax` held `0x55559010`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 15 of 303, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x555555555180 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <Append.Append_Push…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0xc` and gets `0x555555558043`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `0`, with the memory at `[rbx+List.places]`, which holds `2`. Secretly it subtracts: 0 − 2 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 16 of 303, line 67: `jl .Append_Store`

*no, there is a free place*

```text
(gdb) x/i $rip
=> 0x555555555183 <Append.Append_Push_Registers+19>:    jl     0x55555555519a <Append.Append_Store>
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Append_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555183` and is now `0x55555555519a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 303, line 76: `mov rax, [rbx+List.numbers]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x55555555519a <Append.Append_Store>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x20               32                     ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519d     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. That is the address: `0x555555558037`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rax`. The number is `0x555555559010`. Before, `rax` held `0`. That old number is gone now. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x0` and is now `0x555555559010`. `rip` was `0x55555555519a` and is now `0x55555555519d`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558037` (`Numbers`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 18 of 303, line 77: `mov r10d, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555519d <Append.Append_Store+3>:    mov    r10d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863       * r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x00    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `r10d`. The number is `0`. Before, `r10d` held 32 (in hex `0x20`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x20` and is now `0x0`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`44 8b 53 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0`.

#### Step 19 of 303, line 78: `mov [rax+r10*4], r12d`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Append.Append_Store+7>:    mov    DWORD PTR [rax+r10*4],r12d
(gdb) x/4xb 0x555555559010
0x555555559010:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a5     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559010
0x555555559010:    0x64    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x00
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010` and `r10` holds `0`. It calculates `rax+r10*4` and gets `0x555555559010`. That is the place that we call `Numbers+4057`. It copies 4 bytes from `r12d` into the memory at `[rax+r10*4]`. The number is 100 (in hex `0x64`). Before, the memory at `[rax+r10*4]` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`46 89 24 90`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559010` (`Numbers+4057`) were `00 00 00 00` and are now `64 00 00 00`. The lowest byte stands first. As a number that is 100 (in hex `0x64`).

#### Step 20 of 303, line 79: `inc dword [rbx+List.count]`

*count it*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Append.Append_Store+11>:    inc    DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. The memory at `[rbx+List.count]` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`ff 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555555803f` (`Numbers+8`) were `00 00 00 00` and are now `01 00 00 00`. The lowest byte stands first. As a number that is `1`.

#### Step 21 of 303, line 81: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Append.Append_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x64               100                    es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000001
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 22 of 303, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Append.Append_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x64` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 303, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Append.Append_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555558037` and is now `0x1`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 303, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Append.Append_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x64               100                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d6     <main.main_Next+15>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x5555555551d6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `d6 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 303, line 105: `mov esi, [Numbers+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+15>:    mov    esi,DWORD PTR [rip+0x2e63]        # 0x55555555803f
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551dc     <main.main_Next+21>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[Numbers+List.count]` into `esi`. The number is `1`. Before, `esi` held 100 (in hex `0x64`). That old number is gone now. The memory at `[Numbers+List.count]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x64` and is now `0x1`. `rip` was `0x5555555551d6` and is now `0x5555555551dc`. The instruction is 6 bytes long (`8b 35 63 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 26 of 303, line 106: `mov edx, [Numbers+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main.main_Next+21>:    mov    edx,DWORD PTR [rip+0x2e61]        # 0x555555558043
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e2     <main.main_Next+27>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558043`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[Numbers+List.places]` into `edx`. The number is `2`. Before, `edx` held `0`. That old number is gone now. The memory at `[Numbers+List.places]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x5555555551dc` and is now `0x5555555551e2`. The instruction is 6 bytes long (`8b 15 61 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 27 of 303, line 107: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main.main_Next+27>:    lea    rdi,[rip+0x2e27]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e9     <main.main_Next+34>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558037` and is now `0x555555558010`. `rip` was `0x5555555551e2` and is now `0x5555555551e9`. The instruction is 7 bytes long (`48 8d 3d 27 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 303, line 108: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551e9 <main.main_Next+34>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e12ac8     140737352116936        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x21               33                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551eb     <main.main_Next+36>   gs_base 0x0                0
  r8  0x55555557a000     93824992387072       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559010`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x5555555551e9` and is now `0x5555555551eb`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 303, line 109: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551eb <main.main_Next+36>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f0     <main.main_Next+41>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x21` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x1` and is now `0x3`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x55555557a000` and is now `0xa`. `r9` was `0x7ffff7e12ac8` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `rip` was `0x5555555551eb` and is now `0x5555555551f0`. The instruction is 5 bytes long (`e8 50 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 303, line 110: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <main.main_Next+41>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f2     <main.main_Next+43>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x5555555551f0` and is now `0x5555555551f2`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 303, line 111: `cmp ebx, 10`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x5555555551f2 <main.main_Next+43>:    cmp    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f5     <main.main_Next+46>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 10 (in hex `0xa`). Secretly it subtracts: 2 − 10 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551f2` and is now `0x5555555551f5`. The instruction is 3 bytes long (`83 fb 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 303, line 112: `jle .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main.main_Next+46>:    jle    0x5555555551c7 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c7     <main.main_Next>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551f5` and is now `0x5555555551c7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 303, line 102: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Next>:    lea    rdi,[rip+0x2e69]        # 0x555555558037
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ce     <main.main_Next+7>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558037` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558037`. `rip` was `0x5555555551c7` and is now `0x5555555551ce`. The instruction is 7 bytes long (`48 8d 3d 69 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 303, line 103: `imul esi, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Next+7>:    imul   esi,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d1     <main.main_Next+10>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 2 × 100 = 200. The result goes into `esi`.
- **Registers:**  `rsi` was `0x3` and is now `0xc8`. `rip` was `0x5555555551ce` and is now `0x5555555551d1`. The instruction is 3 bytes long (`6b f3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 303, line 104: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main.main_Next+10>:    call   0x555555555170 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551d1` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `d6 51 55 55 55 55 00 00`. As a number that is `0x5555555551d6`.

#### Step 36 of 303, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 37 of 303, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555173     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000002
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 38 of 303, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <Append.Append_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555177     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 39 of 303, line 63: `mov rbx, rdi`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x555555555177 <Append.Append_Push_Registers+7>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558037     93824992247863         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558037`. Before, `rbx` held `2`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x2` and is now `0x555555558037`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 303, line 64: `mov r12d, esi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x55555555517a <Append.Append_Push_Registers+10>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is 200 (in hex `0xc8`). Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0xc8`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 303, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555517d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `1`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x1`. `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 42 of 303, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x555555555180 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <Append.Append_Push…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0xc` and gets `0x555555558043`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `1`, with the memory at `[rbx+List.places]`, which holds `2`. Secretly it subtracts: 1 − 2 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 43 of 303, line 67: `jl .Append_Store`

*no, there is a free place*

```text
(gdb) x/i $rip
=> 0x555555555183 <Append.Append_Push_Registers+19>:    jl     0x55555555519a <Append.Append_Store>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Append.Append_Stor…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Append_Store`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555183` and is now `0x55555555519a`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 303, line 76: `mov rax, [rbx+List.numbers]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x55555555519a <Append.Append_Store>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519d     <Append.Append_Stor…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. That is the address: `0x555555558037`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rax`. The number is `0x555555559010`. Before, `rax` held `1`. That old number is gone now. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rax` was `0x1` and is now `0x555555559010`. `rip` was `0x55555555519a` and is now `0x55555555519d`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558037` (`Numbers`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 45 of 303, line 77: `mov r10d, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555519d <Append.Append_Store+3>:    mov    r10d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Append.Append_Stor…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `r10d`. The number is `1`. Before, `r10d` held 4112 (in hex `0x1010`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x1010` and is now `0x1`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`44 8b 53 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `01 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `1`.

#### Step 46 of 303, line 78: `mov [rax+r10*4], r12d`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Append.Append_Store+7>:    mov    DWORD PTR [rax+r10*4],r12d
(gdb) x/4xb 0x555555559014
0x555555559014:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a5     <Append.Append_Stor…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559014
0x555555559014:    0xc8    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x01
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010` and `r10` holds `1`. It calculates `rax+r10*4` and gets `0x555555559014`. That is the place that we call `Numbers+4061`. It copies 4 bytes from `r12d` into the memory at `[rax+r10*4]`. The number is 200 (in hex `0xc8`). Before, the memory at `[rax+r10*4]` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`46 89 24 90`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559014` (`Numbers+4061`) were `00 00 00 00` and are now `c8 00 00 00`. The lowest byte stands first. As a number that is 200 (in hex `0xc8`).

#### Step 47 of 303, line 79: `inc dword [rbx+List.count]`

*count it*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Append.Append_Store+11>:    inc    DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x01    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. The memory at `[rbx+List.count]` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`ff 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 1. `inc` never touches it. Now: `CF=1` **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555555803f` (`Numbers+8`) were `01 00 00 00` and are now `02 00 00 00`. The lowest byte stands first. As a number that is `2`.

#### Step 48 of 303, line 81: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Append.Append_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000002
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 49 of 303, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Append.Append_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000002    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0xc8` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 50 of 303, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Append.Append_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555558037` and is now `0x2`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 51 of 303, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Append.Append_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xc8               200                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d6     <main.main_Next+15>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x5555555551d6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `d6 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 52 of 303, line 105: `mov esi, [Numbers+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+15>:    mov    esi,DWORD PTR [rip+0x2e63]        # 0x55555555803f
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551dc     <main.main_Next+21>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[Numbers+List.count]` into `esi`. The number is `2`. Before, `esi` held 200 (in hex `0xc8`). That old number is gone now. The memory at `[Numbers+List.count]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0xc8` and is now `0x2`. `rip` was `0x5555555551d6` and is now `0x5555555551dc`. The instruction is 6 bytes long (`8b 35 63 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 53 of 303, line 106: `mov edx, [Numbers+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main.main_Next+21>:    mov    edx,DWORD PTR [rip+0x2e61]        # 0x555555558043
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e2     <main.main_Next+27>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558043`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[Numbers+List.places]` into `edx`. The number is `2`. Before, `edx` held `0`. That old number is gone now. The memory at `[Numbers+List.places]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x5555555551dc` and is now `0x5555555551e2`. The instruction is 6 bytes long (`8b 15 61 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 54 of 303, line 107: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main.main_Next+27>:    lea    rdi,[rip+0x2e27]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e9     <main.main_Next+34>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558037` and is now `0x555555558010`. `rip` was `0x5555555551e2` and is now `0x5555555551e9`. The instruction is 7 bytes long (`48 8d 3d 27 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 303, line 108: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551e9 <main.main_Next+34>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551eb     <main.main_Next+36>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559010`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x5555555551e9` and is now `0x5555555551eb`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 303, line 109: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551eb <main.main_Next+36>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f0     <main.main_Next+41>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe811`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0xa` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551eb` and is now `0x5555555551f0`. The instruction is 5 bytes long (`e8 50 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 57 of 303, line 110: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <main.main_Next+41>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f2     <main.main_Next+43>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x5555555551f0` and is now `0x5555555551f2`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 303, line 111: `cmp ebx, 10`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x5555555551f2 <main.main_Next+43>:    cmp    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f5     <main.main_Next+46>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number 10 (in hex `0xa`). Secretly it subtracts: 3 − 10 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551f2` and is now `0x5555555551f5`. The instruction is 3 bytes long (`83 fb 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 303, line 112: `jle .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main.main_Next+46>:    jle    0x5555555551c7 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c7     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551f5` and is now `0x5555555551c7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 303, line 102: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Next>:    lea    rdi,[rip+0x2e69]        # 0x555555558037
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ce     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558037` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558037`. `rip` was `0x5555555551c7` and is now `0x5555555551ce`. The instruction is 7 bytes long (`48 8d 3d 69 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 303, line 103: `imul esi, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Next+7>:    imul   esi,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d1     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 3 × 100 = 300. The result goes into `esi`.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x12c`. `rip` was `0x5555555551ce` and is now `0x5555555551d1`. The instruction is 3 bytes long (`6b f3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 303, line 104: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main.main_Next+10>:    call   0x555555555170 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551d1` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `d6 51 55 55 55 55 00 00`. As a number that is `0x5555555551d6`.

#### Step 63 of 303, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 64 of 303, line 61: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555171 <Append.Append_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555173     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000003
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 65 of 303, line 62: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555173 <Append.Append_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555177     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 66 of 303, line 63: `mov rbx, rdi`

*keep address of the list*

```text
(gdb) x/i $rip
=> 0x555555555177 <Append.Append_Push_Registers+7>:    mov    rbx,rdi
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517a     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 8 bytes from `rdi` into `rbx`. The number is `0x555555558037`. Before, `rbx` held `3`. That old number is gone now. `rdi` still holds its number, because `mov` only copies.
- **Registers:**  `rbx` was `0x3` and is now `0x555555558037`. `rip` was `0x555555555177` and is now `0x55555555517a`. The instruction is 3 bytes long (`48 89 fb`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 303, line 64: `mov r12d, esi`

*keep the number*

```text
(gdb) x/i $rip
=> 0x55555555517a <Append.Append_Push_Registers+10>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x12c              300                    es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555517d     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is 300 (in hex `0x12c`). Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x12c`. `rip` was `0x55555555517a` and is now `0x55555555517d`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 303, line 65: `mov eax, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555517d <Append.Append_Push_Registers+13>:    mov    eax,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555180     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `eax`. The number is `2`. Before, `eax` held 20 (in hex `0x14`). That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x14` and is now `0x2`. `rip` was `0x55555555517d` and is now `0x555555555180`. The instruction is 3 bytes long (`8b 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 69 of 303, line 66: `cmp eax, [rbx+List.places]`

*is the room full?*

```text
(gdb) x/i $rip
=> 0x555555555180 <Append.Append_Push_Registers+16>:    cmp    eax,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555183     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0xc` and gets `0x555555558043`. That is the place that we call `Numbers+12`. `cmp` compares `eax`, which holds `2`, with the memory at `[rbx+List.places]`, which holds `2`. Secretly it subtracts: 2 − 2 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555180` and is now `0x555555555183`. The instruction is 3 bytes long (`3b 43 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 70 of 303, line 67: `jl .Append_Store`

*no, there is a free place*

```text
(gdb) x/i $rip
=> 0x555555555183 <Append.Append_Push_Registers+19>:    jl     0x55555555519a <Append.Append_Store>
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555185     <Append.Append_Grow>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x02    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555183` and is now `0x555555555185`. The instruction is 2 bytes long (`7c 15`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 303, line 69: `shl dword [rbx+List.places], 1`

*twice as many places*

```text
(gdb) x/i $rip
=> 0x555555555185 <Append.Append_Grow>:    shl    DWORD PTR [rbx+0xc],1
(gdb) x/4xb 0x555555558043
0x555555558043:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555188     <Append.Append_Grow…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558043
0x555555558043:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0xc` and gets `0x555555558043`. That is the place that we call `Numbers+12`. It moves all bits of the memory at `[rbx+List.places]` 1 place to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0010 before = 20000 0000 0000 0000 0000 0000 0000 0100 after = 4`
- **Registers:**  `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`d1 63 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558043` (`Numbers+12`) were `02 00 00 00` and are now `04 00 00 00`. The lowest byte stands first. As a number that is `4`.

#### Step 72 of 303, line 70: `mov rdi, [rbx+List.numbers]`

*load the old room*

```text
(gdb) x/i $rip
=> 0x555555555188 <Append.Append_Grow+3>:    mov    rdi,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
  rsi 0x12c              300                    r13 0x1                1                      fs     0x0                0
* rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518b     <Append.Append_Grow…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. That is the address: `0x555555558037`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rdi`. The number is `0x555555559010`. Before, `rdi` held `0x555555558037`. That old number is gone now. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rdi` was `0x555555558037` and is now `0x555555559010`. `rip` was `0x555555555188` and is now `0x55555555518b`. The instruction is 3 bytes long (`48 8b 3b`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558037` (`Numbers`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 73 of 303, line 71: `mov esi, [rbx+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x55555555518b <Append.Append_Grow+6>:    mov    esi,DWORD PTR [rbx+0xc]
(gdb) x/4xb 0x555555558043
0x555555558043:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555518e     <Append.Append_Grow…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555558043
0x555555558043:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0xc` and gets `0x555555558043`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[rbx+List.places]` into `esi`. The number is `4`. Before, `esi` held 300 (in hex `0x12c`). That old number is gone now. The memory at `[rbx+List.places]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x12c` and is now `0x4`. `rip` was `0x55555555518b` and is now `0x55555555518e`. The instruction is 3 bytes long (`8b 73 0c`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 74 of 303, line 72: `shl rsi, 2`

*4 bytes for each place*

```text
(gdb) x/i $rip
=> 0x55555555518e <Append.Append_Grow+9>:    shl    rsi,0x2
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x12c              300                    es     0x0                0
* rsi 0x10               16                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555192     <Append.Append_Grow…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It moves all bits of `rsi` 2 places to the left. Zeros come in at the right side. Every place to the left doubles the number. `0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0100 before = 40000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0000 0001 0000 after = 16`
- **Registers:**  `rsi` was `0x4` and is now `0x10`. `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`48 c1 e6 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because the last bit that fell out was 0. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 303, line 73: `call realloc wrt ..plt`

*ask for a larger room*

```text
(gdb) x/i $rip
=> 0x555555555192 <Append.Append_Grow+13>:    call   0x555555555060 <realloc@plt>
(gdb) nexti
(gdb) info registers
* rax 0x555555559010     93824992251920       * r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863       * r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x0                0                    * r11 0x20               32                     ds     0x0                0
* rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555197     <Append.Append_Grow…   gs_base 0x0                0
* r8  0x555555559010     93824992251920       * eflags 0x202              [ IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `realloc wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `0x555555559010`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x555555559010`. `rdx` was `0x0` and is now `0x8`. `rsi` was `0x10` and is now `0x0`. `r8` was `0x0` and is now `0x555555559010`. `r9` was `0x0` and is now `0x10`. `r10` was `0x1` and is now `0x555555559010`. `r11` was `0x0` and is now `0x20`. `rip` was `0x555555555192` and is now `0x555555555197`. The instruction is 5 bytes long (`e8 c9 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 303, line 74: `mov [rbx+List.numbers], rax`

*keep the new address*

```text
(gdb) x/i $rip
=> 0x555555555197 <Append.Append_Grow+18>:    mov    QWORD PTR [rbx],rax
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519a     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x555555559010     93824992251920       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. That is the address: `0x555555558037`. That is the place that we call `Numbers`. It copies 8 bytes from `rax` into the memory at `[rbx+List.numbers]`. The number is `0x555555559010`. The same number was already there, so nothing looks different, but the copy did happen. `rax` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x555555555197` and is now `0x55555555519a`. The instruction is 3 bytes long (`48 89 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558037` (`Numbers`): `10 90 55 55 55 55 00 00`. The same bytes stood there before, so nothing looks different.

#### Step 77 of 303, line 76: `mov rax, [rbx+List.numbers]`

*load address of the room*

```text
(gdb) x/i $rip
=> 0x55555555519a <Append.Append_Store>:    mov    rax,QWORD PTR [rbx]
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x555555559010     93824992251920         ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555519d     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/8xb 0x555555558037
0x555555558037:    0x10    0x90    0x55    0x55    0x55    0x55    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. That is the address: `0x555555558037`. That is the place that we call `Numbers`. It copies 8 bytes from the memory at `[rbx+List.numbers]` into `rax`. The number is `0x555555559010`. The same number was already there, so nothing looks different, but the copy did happen. The memory at `[rbx+List.numbers]` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x55555555519a` and is now `0x55555555519d`. The instruction is 3 bytes long (`48 8b 03`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558037` (`Numbers`): `10 90 55 55 55 55 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `0x555555559010`.

#### Step 78 of 303, line 77: `mov r10d, [rbx+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555519d <Append.Append_Store+3>:    mov    r10d,DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863       * r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a1     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[rbx+List.count]` into `r10d`. The number is `2`. Before, `r10d` held `0x55559010`. That old number is gone now. The memory at `[rbx+List.count]` still holds its number, because `mov` only copies. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x555555559010` and is now `0x2`. `rip` was `0x55555555519d` and is now `0x5555555551a1`. The instruction is 4 bytes long (`44 8b 53 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `02 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `2`.

#### Step 79 of 303, line 78: `mov [rax+r10*4], r12d`

*store the number*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <Append.Append_Store+7>:    mov    DWORD PTR [rax+r10*4],r12d
(gdb) x/4xb 0x555555559018
0x555555559018:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a5     <Append.Append_Stor…   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x555555559018
0x555555559018:    0x2c    0x01    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x02
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555559010` and `r10` holds `2`. It calculates `rax+r10*4` and gets `0x555555559018`. That is the place that we call `Numbers+4065`. It copies 4 bytes from `r12d` into the memory at `[rax+r10*4]`. The number is 300 (in hex `0x12c`). Before, the memory at `[rax+r10*4]` held `0`. That old number is gone now. `r12d` still holds its number, because `mov` only copies.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a5`. The instruction is 4 bytes long (`46 89 24 90`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555559018` (`Numbers+4065`) were `00 00 00 00` and are now `2c 01 00 00`. The lowest byte stands first. As a number that is 300 (in hex `0x12c`).

#### Step 80 of 303, line 79: `inc dword [rbx+List.count]`

*count it*

```text
(gdb) x/i $rip
=> 0x5555555551a5 <Append.Append_Store+11>:    inc    DWORD PTR [rbx+0x8]
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x02    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x5555555551a8     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x555555559010     93824992251920       * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x03    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558037`. It calculates `rbx+0x8` and gets `0x55555555803f`. That is the place that we call `Numbers+8`. The memory at `[rbx+List.count]` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rip` was `0x5555555551a5` and is now `0x5555555551a8`. The instruction is 3 bytes long (`ff 43 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x55555555803f` (`Numbers+8`) were `02 00 00 00` and are now `03 00 00 00`. The lowest byte stands first. As a number that is `3`.

#### Step 81 of 303, line 81: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <Append.Append_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x12c              300                    es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x5555555551ac     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x555555559010     93824992251920       * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000003
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x5555555551ac`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 82 of 303, line 82: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ac <Append.Append_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x555555558037     93824992247863         r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ae     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000003    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x12c` and is now `0x7fffffffeaf8`. `rip` was `0x5555555551ac` and is now `0x5555555551ae`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 83 of 303, line 83: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x5555555551ae <Append.Append_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
* rbx 0x3                3                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551af     <Append.Append_Pop_…   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x555555558037` and is now `0x3`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551ae` and is now `0x5555555551af`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 84 of 303, line 84: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x5555555551af <Append.Append_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x3                3                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d6     <main.main_Next+15>   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551d6`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551af` and is now `0x5555555551d6`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `d6 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 85 of 303, line 105: `mov esi, [Numbers+List.count]`

*load the count*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Next+15>:    mov    esi,DWORD PTR [rip+0x2e63]        # 0x55555555803f
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x03    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x3                3                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x8                8                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551dc     <main.main_Next+21>   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555803f
0x55555555803f:    0x03    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x55555555803f`. That is the place that we call `Numbers+8`. It copies 4 bytes from the memory at `[Numbers+List.count]` into `esi`. The number is `3`. Before, `esi` held `0`. That old number is gone now. The memory at `[Numbers+List.count]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x0` and is now `0x3`. `rip` was `0x5555555551d6` and is now `0x5555555551dc`. The instruction is 6 bytes long (`8b 35 63 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555803f` (`Numbers+8`): `03 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `3`.

#### Step 86 of 303, line 106: `mov edx, [Numbers+List.places]`

*load the places*

```text
(gdb) x/i $rip
=> 0x5555555551dc <main.main_Next+21>:    mov    edx,DWORD PTR [rip+0x2e61]        # 0x555555558043
(gdb) x/4xb 0x555555558043
0x555555558043:    0x04    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x3                3                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
* rdx 0x4                4                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555559010     93824992251920         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e2     <main.main_Next+27>   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558043
0x555555558043:    0x04    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558043`. That is the place that we call `Numbers+12`. It copies 4 bytes from the memory at `[Numbers+List.places]` into `edx`. The number is `4`. Before, `edx` held `8`. That old number is gone now. The memory at `[Numbers+List.places]` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x8` and is now `0x4`. `rip` was `0x5555555551dc` and is now `0x5555555551e2`. The instruction is 6 bytes long (`8b 15 61 2e 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558043` (`Numbers+12`): `04 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is `4`.

#### Step 87 of 303, line 107: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main.main_Next+27>:    lea    rdi,[rip+0x2e27]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x555555559010     93824992251920         r9  0x10               16                     cs     0x33               51
  rbx 0x3                3                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551e9     <main.main_Next+34>   gs_base 0x0                0
  r8  0x555555559010     93824992251920         eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555559010` and is now `0x555555558010`. `rip` was `0x5555555551e2` and is now `0x5555555551e9`. The instruction is 7 bytes long (`48 8d 3d 27 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 303, line 108: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551e9 <main.main_Next+34>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x10               16                     cs     0x33               51
  rbx 0x3                3                      r10 0x2                2                      ss     0x2b               43
  rcx 0x0                0                      r11 0x20               32                     ds     0x0                0
  rdx 0x4                4                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551eb     <main.main_Next+36>   gs_base 0x0                0
  r8  0x555555559010     93824992251920       * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55559010`.
- **Registers:**  `rax` was `0x555555559010` and is now `0x0`. `rip` was `0x5555555551e9` and is now `0x5555555551eb`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 303, line 109: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551eb <main.main_Next+36>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f0     <main.main_Next+41>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe811`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x555555559010` and is now `0x0`. `r9` was `0x10` and is now `0x0`. `r10` was `0x2` and is now `0x1`. `r11` was `0x20` and is now `0x0`. `rip` was `0x5555555551eb` and is now `0x5555555551f0`. The instruction is 5 bytes long (`e8 50 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 90 of 303, line 110: `inc ebx`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <main.main_Next+41>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f2     <main.main_Next+43>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x5555555551f0` and is now `0x5555555551f2`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 303, line 111: `cmp ebx, 10`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x5555555551f2 <main.main_Next+43>:    cmp    ebx,0xa
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551f5     <main.main_Next+46>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 10 (in hex `0xa`). Secretly it subtracts: 4 − 10 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551f2` and is now `0x5555555551f5`. The instruction is 3 bytes long (`83 fb 0a`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 303, line 112: `jle .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551f5 <main.main_Next+46>:    jle    0x5555555551c7 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551c7     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551f5` and is now `0x5555555551c7`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 303, line 102: `lea rdi, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Next>:    lea    rdi,[rip+0x2e69]        # 0x555555558037
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551ce     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558037` goes into `rdi`. This is the address of `Numbers`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558037`. `rip` was `0x5555555551c7` and is now `0x5555555551ce`. The instruction is 7 bytes long (`48 8d 3d 69 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 303, line 103: `imul esi, ebx, 100`

*make a number*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Next+7>:    imul   esi,ebx,0x64
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x5555555551d1     <main.main_Next+10>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It multiplies with a sign: 4 × 100 = 400. The result goes into `esi`.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x190`. `rip` was `0x5555555551ce` and is now `0x5555555551d1`. The instruction is 3 bytes long (`6b f3 64`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: **`CF=0`** `PF=1` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 303, line 104: `call Append`

*put it at the end*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main.main_Next+10>:    call   0x555555555170 <Append.Append_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555170     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551d6    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x00005555555551b0    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551d6`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Append`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551d1` and is now `0x555555555170`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `d6 51 55 55 55 55 00 00`. As a number that is `0x5555555551d6`.

#### Step 96 of 303, line 60: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555170 <Append.Append_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x190              400                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558037     93824992247863         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557da8     93824992247208         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555171     <Append.Append_Push…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000004    0x00005555555551d6
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x00005555555551b0
(gdb) x/55xb 0x555555558010
0x555555558010:    0x63    0x6f    0x75    0x6e    0x74    0x20    0x25    0x32
0x555555558018:    0x64    0x2c    0x20    0x70    0x6c    0x61    0x63    0x65
0x555555558020:    0x73    0x20    0x25    0x32    0x64    0x0a    0x00    0x6c
0x555555558028:    0x61    0x73    0x74    0x20    0x6e    0x75    0x6d    0x62
0x555555558030:    0x65    0x72    0x20    0x25    0x64    0x0a    0x00    0x10
0x555555558038:    0x90    0x55    0x55    0x55    0x55    0x00    0x00    0x03
0x555555558040:    0x00    0x00    0x00    0x04    0x00    0x00    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555170` and is now `0x555555555171`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

**This page shows the steps 1 to 96 of the 303 steps of `grow`.** You find all of them in the extra book [38-heap.pdf](../textbook/steps/38-heap.pdf).

---

## More Programs

The extra book [38-heap.pdf](../textbook/steps/38-heap.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `bullets` (235), `copy_text` (130), `fixed` (14), `order` (14), `table` (255).

[Back to Week 51](WEEK051.md)
