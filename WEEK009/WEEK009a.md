# Week 9a: Every Line and Every Step in GDB

This is the second notebook of [Week 9](WEEK009.md), *Memory: Addresses, Bytes and Little-Endian Order*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `bytes.asm`: the source code

```nasm
;
; FILE: bytes.asm
;
; DESCRIPTION:
; Shows in which order the bytes of a number lie in memory.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

BYTES                         equ 4                             ; bytes in the number

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Number:
  dd        0x12345678                                          ; a number with four bytes
Text:
  db        "Number + %d holds %02X", 10, 0                     ; line for one byte

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows four bytes of memory.
;
; @details rbx counts from byte 0 to byte 3.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  xor       ebx, ebx                                            ; begin with byte 0
.main_Next:
  lea       rax, [Number]                                       ; load address of the number
  movzx     edx, byte [rax+rbx]                                 ; load one byte
  mov       esi, ebx                                            ; load its place
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show both
  inc       ebx                                                 ; go to the next byte
  cmp       ebx, BYTES                                          ; compare with the end
  jne       .main_Next                                          ; repeat for all bytes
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
| 18       | `BYTES equ 4`                                             | It gives a number a name: `BYTES` means `4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Number:`                                                 | A name for the memory that follows. In the code, `Number` is the address of its first byte, and `[Number]` is what lies there. |
| 26       | `dd 0x12345678`                                           | It writes a number into memory. `dd` means 4 bytes for each number. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "Number + %d holds %02X", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Shows four bytes of memory. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 47       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 48       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 49       | `lea rax, [Number]`                                       | It works out the address of `Number` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 50       | `movzx edx, byte [rax+rbx]`                               | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 51       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 52       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 53       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 54       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 55       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 56       | `cmp ebx, BYTES`                                          | It compares the number in `ebx` (4 bytes) with the number `BYTES` (that is 4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 57       | `jne .main_Next`                                          | It asks: were the two numbers different? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 58       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 59       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 60       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 61       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `bytes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK009
$ nasm -f elf64 bytes.asm
$ gcc bytes.o -o bytes
$ gdb -q ./bytes
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 9 bytes
```

#### Step 1 of 41, line 46: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555141     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 41, line 47: `xor ebx, ebx`

*begin with byte 0*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555143     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 41, line 49: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x555555555143 <main.main_Next>:    lea    rax,[rip+0x2ec6]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558010`. `rip` was `0x555555555143` and is now `0x55555555514a`. The instruction is 7 bytes long (`48 8d 05 c6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 41, line 50: `movzx edx, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Next+7>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x78
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x78               120                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+11>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558010
0x555555558010:    0x78
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x555555558010`. That is the place that we call `Number`. It takes the small number 120 (in hex `0x78`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 120 (in hex `0x78`).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x78`. `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Number`): `78`. The lowest byte stands first. Reading does not change them.

#### Step 5 of 41, line 51: `mov esi, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+11>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x78               120                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+13>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 41, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+13>:    lea    rdi,[rip+0x2ebd]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x78               120                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555157     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558014`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 41, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x78               120                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555159     <main.main_Next+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 41, line 54: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515e     <main.main_Next+27>   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x78` and is now `0x0`. `rsi` was `0x0` and is now `0x3`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555159` and is now `0x55555555515e`. The instruction is 5 bytes long (`e8 d2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 41, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main.main_Next+29>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 41, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+29>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555163     <main.main_Next+32>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 41, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+32>:    jne    0x555555555143 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555143     <main.main_Next>    gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555143`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 41, line 49: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x555555555143 <main.main_Next>:    lea    rax,[rip+0x2ec6]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514a     <main.main_Next+7>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x14` and is now `0x555555558010`. `rip` was `0x555555555143` and is now `0x55555555514a`. The instruction is 7 bytes long (`48 8d 05 c6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 41, line 50: `movzx edx, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Next+7>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x56
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x56               86                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+11>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558011
0x555555558011:    0x56
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `1`. It calculates `rax+rbx` and gets `0x555555558011`. That is the place that we call `Number+1`. It takes the small number 86 (in hex `0x56`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 86 (in hex `0x56`).
- **Registers:**  `rdx` was `0x0` and is now `0x56`. `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Number+1`): `56`. The lowest byte stands first. Reading does not change them.

#### Step 14 of 41, line 51: `mov esi, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+11>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x56               86                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+13>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `1`. Before, `esi` held `3`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x3` and is now `0x1`. `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 41, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+13>:    lea    rdi,[rip+0x2ebd]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x56               86                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555157     <main.main_Next+20>   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 41, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x56               86                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555159     <main.main_Next+22>   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 41, line 54: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515e     <main.main_Next+27>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x56` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `r8` was `0xa` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555159` and is now `0x55555555515e`. The instruction is 5 bytes long (`e8 d2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 18 of 41, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 41, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+29>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555163     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `4`. Secretly it subtracts: 2 − 4 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 41, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+32>:    jne    0x555555555143 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555143     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555143`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 41, line 49: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x555555555143 <main.main_Next>:    lea    rax,[rip+0x2ec6]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x14` and is now `0x555555558010`. `rip` was `0x555555555143` and is now `0x55555555514a`. The instruction is 7 bytes long (`48 8d 05 c6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 41, line 50: `movzx edx, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Next+7>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x34
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x34               52                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558012
0x555555558012:    0x34
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x555555558012`. That is the place that we call `Number+2`. It takes the small number 52 (in hex `0x34`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 52 (in hex `0x34`).
- **Registers:**  `rdx` was `0x0` and is now `0x34`. `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Number+2`): `34`. The lowest byte stands first. Reading does not change them.

#### Step 23 of 41, line 51: `mov esi, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+11>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `2`. Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x2`. `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 41, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+13>:    lea    rdi,[rip+0x2ebd]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555157     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 41, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x34               52                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555159     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 41, line 54: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515e     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x34` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `rip` was `0x555555555159` and is now `0x55555555515e`. The instruction is 5 bytes long (`e8 d2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 41, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 41, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+29>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555163     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 41, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+32>:    jne    0x555555555143 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555143     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555143`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 41, line 49: `lea rax, [Number]`

*load address of the number*

```text
(gdb) x/i $rip
=> 0x555555555143 <main.main_Next>:    lea    rax,[rip+0x2ec6]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Number`.
- **Registers:**  `rax` was `0x14` and is now `0x555555558010`. `rip` was `0x555555555143` and is now `0x55555555514a`. The instruction is 7 bytes long (`48 8d 05 c6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 41, line 50: `movzx edx, byte [rax+rbx]`

*load one byte*

```text
(gdb) x/i $rip
=> 0x55555555514a <main.main_Next+7>:    movzx  edx,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x12
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x12               18                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514e     <main.main_Next+11>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558013
0x555555558013:    0x12
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `3`. It calculates `rax+rbx` and gets `0x555555558013`. That is the place that we call `Number+3`. It takes the small number 18 (in hex `0x12`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 18 (in hex `0x12`).
- **Registers:**  `rdx` was `0x0` and is now `0x12`. `rip` was `0x55555555514a` and is now `0x55555555514e`. The instruction is 4 bytes long (`0f b6 14 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Number+3`): `12`. The lowest byte stands first. Reading does not change them.

#### Step 32 of 41, line 51: `mov esi, ebx`

*load its place*

```text
(gdb) x/i $rip
=> 0x55555555514e <main.main_Next+11>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x12               18                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555150     <main.main_Next+13>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `3`. Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x3`. `rip` was `0x55555555514e` and is now `0x555555555150`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 41, line 52: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555150 <main.main_Next+13>:    lea    rdi,[rip+0x2ebd]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x12               18                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555157     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558014`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 41, line 53: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x12               18                     r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558014     93824992247828         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555159     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x555555555157` and is now `0x555555555159`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 41, line 54: `call printf wrt ..plt`

*show both*

```text
(gdb) x/i $rip
=> 0x555555555159 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515e     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0x12` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe811`. `rdi` was `0x555555558014` and is now `0x7fffffffe7e0`. `rip` was `0x555555555159` and is now `0x55555555515e`. The instruction is 5 bytes long (`e8 d2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 36 of 41, line 55: `inc ebx`

*go to the next byte*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555160     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x55555555515e` and is now `0x555555555160`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 41, line 56: `cmp ebx, BYTES`

*compare with the end*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next+29>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555163     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `4`. Secretly it subtracts: 4 − 4 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555163`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 41, line 57: `jne .main_Next`

*repeat for all bytes*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+32>:    jne    0x555555555143 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x14               20                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 1. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`75 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 41, line 59: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x555555555165` and is now `0x555555555167`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 41, line 60: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555168     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x4` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555167` and is now `0x555555555168`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 41 of 41, line 61: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Pop_Registers+3>:    ret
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
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x49d129b197e32f37
(gdb) x/28xb 0x555555558010
0x555555558010:    0x78    0x56    0x34    0x12    0x4e    0x75    0x6d    0x62
0x555555558018:    0x65    0x72    0x20    0x2b    0x20    0x25    0x64    0x20
0x555555558020:    0x68    0x6f    0x6c    0x64    0x73    0x20    0x25    0x30
0x555555558028:    0x32    0x58    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555168` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

[Back to Week 9](WEEK009.md)
