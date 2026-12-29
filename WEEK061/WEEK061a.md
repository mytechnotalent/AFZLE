# Week 61a: Every Line and Every Step in GDB

This is the second notebook of [Week 61](WEEK061.md), *SSE: Four Numbers at Once and Alignment*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `four.asm`: the source code

```nasm
;
; FILE: four.asm
;
; DESCRIPTION:
; Adds four pairs of numbers with one instruction.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
  align     16                                                  ; begin at a multiple of 16
Left:
  dd        1.0, 2.0, 3.0, 4.0                                  ; four numbers
Right:
  dd        10.0, 20.0, 30.0, 40.0                              ; four more
Form:
  db        "%.0f ", 0                                          ; one number

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Sum:
  resd      4                                                   ; room for four results

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds and shows the four results.
;
; @details One register holds four floats with 32 bits each.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  movaps    xmm0, [Left]                                        ; load four numbers at once
  addps     xmm0, [Right]                                       ; add four numbers at once
  movaps    [Sum], xmm0                                         ; store four numbers at once
  xor       ebx, ebx                                            ; begin with number 0
.main_Next:
  lea       rax, [Sum]                                          ; load address of the results
  cvtss2sd  xmm0, dword [rax+rbx*4]                             ; load one result
  lea       rdi, [Form]                                         ; load address of the line
  mov       eax, 1                                              ; 1 number with a point follows
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 4                                              ; compare with the count
  jl        .main_Next                                          ; repeat for all
  mov       edi, 10                                             ; load the letter
  call      putchar wrt ..plt                                   ; end the line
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
| 15       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 23       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 24       | `align 16`                                                | It leaves bytes empty until the address is divisible by 16.  |
| 25       | `Left:`                                                   | A name for the memory that follows. In the code, `Left` is the address of its first byte, and `[Left]` is what lies there. |
| 26       | `dd 1.0, 2.0, 3.0, 4.0`                                   | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 27       | `Right:`                                                  | A name for the memory that follows. In the code, `Right` is the address of its first byte, and `[Right]` is what lies there. |
| 28       | `dd 10.0, 20.0, 30.0, 40.0`                               | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 29       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 30       | `db "%.0f ", 0`                                           | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 36       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 37       | `alignb 16`                                               | It leaves bytes empty until the address is divisible by 16.  |
| 38       | `Sum:`                                                    | A name for the memory that follows. In the code, `Sum` is the address of its first byte, and `[Sum]` is what lies there. |
| 39       | `resd 4`                                                  | It reserves room in memory: `4` times 4 bytes. It is 0 when the program starts. |
| 45       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 55       | `main:`                                                   | The function `main` begins here. What it does: Adds and shows the four results. |
| 56       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 57       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 58       | `movaps xmm0, [Left]`                                     | It copies four floats (16 bytes) from the memory at the place that is called `Left` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 59       | `addps xmm0, [Right]`                                     | It adds the number in memory at the place that is called `Right` to `xmm0`. These are four pairs of floats at once. The result stays in `xmm0`. No flag changes. |
| 60       | `movaps [Sum], xmm0`                                      | It copies four floats (16 bytes) from `xmm0` into the memory at the place that is called `Sum`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 61       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 62       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 63       | `lea rax, [Sum]`                                          | It works out the address of `Sum` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `cvtss2sd xmm0, dword [rax+rbx*4]`                        | It makes a double from the float: it takes the number in memory at the address in `rax` plus `rbx` times 4 and puts the result into `xmm0`. No flag changes. |
| 65       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov eax, 1`                                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 67       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 68       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 69       | `cmp ebx, 4`                                              | It compares the number in `ebx` (4 bytes) with the number 4. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 70       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 71       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 72       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 73       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 74       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 75       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 82       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `four` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK061
$ nasm -f elf64 four.asm
$ gcc four.o -o four
$ gdb -q ./four
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555150 in main ()
(gdb) x/i $rip
=> 0x555555555150 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 61 four
```

#### Step 1 of 42, line 57: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555150 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555151     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555150` and is now `0x555555555151`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 42, line 58: `movaps xmm0, [Left]`

*load four numbers at once*

```text
(gdb) x/i $rip
=> 0x555555555151 <main+1>:    movaps xmm0,XMMWORD PTR [rip+0x2eb8]        # 0x555555558010
(gdb) x/16xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555158     <main+8>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/16xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x4000, 0x0, 0x4040, 0x0, 0x4080}, v8_half = {0x0, 0x3f80, 0x0, 0x4000, 0x0, 0x4040, 0x0, 0x4080}, v4_float = {0x3f800000, 0x40000000, 0x40400000, 0x40800000}, v2_double = {0x400000003f800000, 0x4080000040400000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x40, 0x40, 0x0, 0x0, 0x80, 0x40}, v8_int16 = {0x0, 0x3f80, 0x0, 0x4000, 0x0, 0x4040, 0x0, 0x4080}, v4_int32 = {0x3f800000, 0x40000000, 0x40400000, 0x40800000}, v2_int64 = {0x400000003f800000, 0x4080000040400000}, uint128 = 0x4080000040400000400000003f800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Left`. It copies 16 bytes at once from the memory at `[Left]` into `xmm0`. These are four floats: ` 1 2 3 4` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555158`. The instruction is 7 bytes long (`0f 28 05 b8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Left`): `00 00 80 3f 00 00 00 40 00 00 40 40 00 00 80 40`. The lowest byte stands first. Reading does not change them.

#### Step 3 of 42, line 59: `addps xmm0, [Right]`

*add four numbers at once*

```text
(gdb) x/i $rip
=> 0x555555555158 <main+8>:    addps  xmm0,XMMWORD PTR [rip+0x2ec1]        # 0x555555558020
(gdb) x/16xb 0x555555558020
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515f     <main+15>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/16xb 0x555555558020
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v8_half = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_float = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_double = {0x41b0000041300000, 0x4230000042040000}, v16_int8 = {0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0xb0, 0x41, 0x0, 0x0, 0x4, 0x42, 0x0, 0x0, 0x30, 0x42}, v8_int16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_int32 = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_int64 = {0x41b0000041300000, 0x4230000042040000}, uint128 = 0x423000004204000041b0000041300000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558020`. That is the place that we call `Right`. It works on four floats at once. Read each column from top to bottom: ` 1 2 3 4 first 10 20 30 40 second 11 22 33 44 result`
- **Registers:**  `rip` was `0x555555555158` and is now `0x55555555515f`. The instruction is 7 bytes long (`0f 58 05 c1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Right`): `00 00 20 41 00 00 a0 41 00 00 f0 41 00 00 20 42`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 42, line 60: `movaps [Sum], xmm0`

*store four numbers at once*

```text
(gdb) x/i $rip
=> 0x55555555515f <main+15>:    movaps XMMWORD PTR [rip+0x2eea],xmm0        # 0x555555558050
(gdb) x/16xb 0x555555558050
0x555555558050:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
0x555555558058:    0x00    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555166     <main+22>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/16xb 0x555555558050
0x555555558050:    0x00    0x00    0x30    0x41    0x00    0x00    0xb0    0x41
0x555555558058:    0x00    0x00    0x04    0x42    0x00    0x00    0x30    0x42
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v8_half = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_float = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_double = {0x41b0000041300000, 0x4230000042040000}, v16_int8 = {0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0xb0, 0x41, 0x0, 0x0, 0x4, 0x42, 0x0, 0x0, 0x30, 0x42}, v8_int16 = {0x0, 0x4130, 0x0, 0x41b0, 0x0, 0x4204, 0x0, 0x4230}, v4_int32 = {0x41300000, 0x41b00000, 0x42040000, 0x42300000}, v2_int64 = {0x41b0000041300000, 0x4230000042040000}, uint128 = 0x423000004204000041b0000041300000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Form+32`. It copies 16 bytes at once from `xmm0` into the memory at `[Sum]`. These are four floats: ` 11 22 33 44` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x55555555515f` and is now `0x555555555166`. The instruction is 7 bytes long (`0f 29 05 ea 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558050` (`Form+32`) were `00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00` and are now `00 00 30 41 00 00 b0 41 00 00 04 42 00 00 30 42`. The lowest byte stands first.

#### Step 5 of 42, line 61: `xor ebx, ebx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x555555555166 <main+22>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555168     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555168`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 42, line 63: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Next>:    lea    rax,[rip+0x2ee1]        # 0x555555558050
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558050`. `rip` was `0x555555555168` and is now `0x55555555516f`. The instruction is 7 bytes long (`48 8d 05 e1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 42, line 64: `cvtss2sd xmm0, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+7>:    cvtss2sd xmm0,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x30    0x41
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558050
0x555555558050:    0x00    0x00    0x30    0x41
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4026, 0x0, 0x4204, 0x0, 0x4230}, v8_half = {0x0, 0x0, 0x0, 0x4026, 0x0, 0x4204, 0x0, 0x4230}, v4_float = {0x0, 0x40260000, 0x42040000, 0x42300000}, v2_double = {0x4026000000000000, 0x4230000042040000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x26, 0x40, 0x0, 0x0, 0x4, 0x42, 0x0, 0x0, 0x30, 0x42}, v8_int16 = {0x0, 0x0, 0x0, 0x4026, 0x0, 0x4204, 0x0, 0x4230}, v4_int32 = {0x0, 0x40260000, 0x42040000, 0x42300000}, v2_int64 = {0x4026000000000000, 0x4230000042040000}, uint128 = 0x42300000420400004026000000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050` and `rbx` holds `0`. It calculates `rax+rbx*4` and gets `0x555555558050`. That is the place that we call `Form+32`. It makes a double (8 bytes) from the float 11. The result is 11. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`f3 0f 5a 04 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Form+32`): `00 00 30 41`. The lowest byte stands first. Reading does not change them. As a float that is 11.

#### Step 8 of 42, line 65: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+12>:    lea    rdi,[rip+0x2eb5]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558030`. `rip` was `0x555555555174` and is now `0x55555555517b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 42, line 66: `mov eax, 1`

*1 number with a point follows*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+19>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main.main_Next+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x55558050`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558050` and is now `0x1`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 42, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Next+24>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+29>   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x9010, 0x5555, 0x5555, 0x0, 0x9010, 0x5555, 0x5555, 0x0}, v8_half = {0x9010, 0x5555, 0x5555, 0x0, 0x9010, 0x5555, 0x5555, 0x0}, v4_float = {0x55559010, 0x5555, 0x55559010, 0x5555}, v2_double = {0x555555559010, 0x555555559010}, v16_int8 = {0x10, 0x90, 0x55, 0x55, 0x55, 0x55, 0x0, 0x0, 0x10, 0x90, 0x55, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x9010, 0x5555, 0x5555, 0x0, 0x9010, 0x5555, 0x5555, 0x0}, v4_int32 = {0x55559010, 0x5555, 0x55559010, 0x5555}, v2_int64 = {0x555555559010, 0x555555559010}, uint128 = 0x5555555590100000555555559010}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x7fffffffeaf8` and is now `0x7fffffffe810`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x3`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 bb fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 42, line 68: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555187     <main.main_Next+31>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 42, line 69: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main.main_Next+34>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `4`. Secretly it subtracts: 1 − 4 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 42, line 70: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Next+34>:    jl     0x555555555168 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555168     <main.main_Next>    gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555168`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 42, line 63: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Next>:    lea    rax,[rip+0x2ee1]        # 0x555555558050
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0x3` and is now `0x555555558050`. `rip` was `0x555555555168` and is now `0x55555555516f`. The instruction is 7 bytes long (`48 8d 05 e1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 42, line 64: `cvtss2sd xmm0, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+7>:    cvtss2sd xmm0,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558054
0x555555558054:    0x00    0x00    0xb0    0x41
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+12>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558054
0x555555558054:    0x00    0x00    0xb0    0x41
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4036, 0x9010, 0x5555, 0x5555, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4036, 0x9010, 0x5555, 0x5555, 0x0}, v4_float = {0x0, 0x40360000, 0x55559010, 0x5555}, v2_double = {0x4036000000000000, 0x555555559010}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x36, 0x40, 0x10, 0x90, 0x55, 0x55, 0x55, 0x55, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4036, 0x9010, 0x5555, 0x5555, 0x0}, v4_int32 = {0x0, 0x40360000, 0x55559010, 0x5555}, v2_int64 = {0x4036000000000000, 0x555555559010}, uint128 = 0x5555555590104036000000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050` and `rbx` holds `1`. It calculates `rax+rbx*4` and gets `0x555555558054`. That is the place that we call `Form+36`. It makes a double (8 bytes) from the float 22. The result is 22. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`f3 0f 5a 04 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558054` (`Form+36`): `00 00 b0 41`. The lowest byte stands first. Reading does not change them. As a float that is 22.

#### Step 16 of 42, line 65: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+12>:    lea    rdi,[rip+0x2eb5]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555174` and is now `0x55555555517b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 42, line 66: `mov eax, 1`

*1 number with a point follows*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+19>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main.main_Next+24>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x55558050`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558050` and is now `0x1`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 42, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Next+24>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x1                1                      cs     0x33               51
  rbx 0x1                1                    * r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+29>   gs_base 0x0                0
* r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rsi` was `0x7fffffffe810` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `r8` was `0x3` and is now `0x30`. `r9` was `0x0` and is now `0x1`. `r10` was `0x1010` and is now `0x0`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 bb fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 42, line 68: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
* rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555187     <main.main_Next+31>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 42, line 69: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `4`. Secretly it subtracts: 2 − 4 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 42, line 70: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Next+34>:    jl     0x555555555168 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555168     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555168`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 42, line 63: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Next>:    lea    rax,[rip+0x2ee1]        # 0x555555558050
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0x3` and is now `0x555555558050`. `rip` was `0x555555555168` and is now `0x55555555516f`. The instruction is 7 bytes long (`48 8d 05 e1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 42, line 64: `cvtss2sd xmm0, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+7>:    cvtss2sd xmm0,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x555555558058
0x555555558058:    0x00    0x00    0x04    0x42
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x555555558058
0x555555558058:    0x00    0x00    0x04    0x42
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x8000, 0x4040, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x0, 0x0, 0x8000, 0x4040, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x0, 0x40408000, 0x25252525, 0x25252525}, v2_double = {0x4040800000000000, 0x2525252525252525}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x40, 0x40, 0x25, 0x25, 0x25, 0x25, 0x25, 0x25, 0x25, 0x25}, v8_int16 = {0x0, 0x0, 0x8000, 0x4040, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x0, 0x40408000, 0x25252525, 0x25252525}, v2_int64 = {0x4040800000000000, 0x2525252525252525}, uint128 = 0x25252525252525254040800000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050` and `rbx` holds `2`. It calculates `rax+rbx*4` and gets `0x555555558058`. That is the place that we call `Form+40`. It makes a double (8 bytes) from the float 33. The result is 33. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`f3 0f 5a 04 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558058` (`Form+40`): `00 00 04 42`. The lowest byte stands first. Reading does not change them. As a float that is 33.

#### Step 24 of 42, line 65: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+12>:    lea    rdi,[rip+0x2eb5]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555174` and is now `0x55555555517b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 42, line 66: `mov eax, 1`

*1 number with a point follows*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+19>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main.main_Next+24>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x55558050`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558050` and is now `0x1`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 42, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Next+24>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x2                2                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 bb fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 42, line 68: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
* rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555187     <main.main_Next+31>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 42, line 69: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `4`. Secretly it subtracts: 3 − 4 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 42, line 70: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Next+34>:    jl     0x555555555168 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555168     <main.main_Next>    gs_base 0x0                0
  r8  0x30               48                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x555555555168`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 42, line 63: `lea rax, [Sum]`

*load address of the results*

```text
(gdb) x/i $rip
=> 0x555555555168 <main.main_Next>:    lea    rax,[rip+0x2ee1]        # 0x555555558050
(gdb) stepi
(gdb) info registers
* rax 0x555555558050     93824992247888         r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516f     <main.main_Next+7>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558050` goes into `rax`. This is the address of `Form+32`.
- **Registers:**  `rax` was `0x3` and is now `0x555555558050`. `rip` was `0x555555555168` and is now `0x55555555516f`. The instruction is 7 bytes long (`48 8d 05 e1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 42, line 64: `cvtss2sd xmm0, dword [rax+rbx*4]`

*load one result*

```text
(gdb) x/i $rip
=> 0x55555555516f <main.main_Next+7>:    cvtss2sd xmm0,DWORD PTR [rax+rbx*4]
(gdb) x/4xb 0x55555555805c
0x55555555805c:    0x00    0x00    0x30    0x42
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Next+12>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/4xb 0x55555555805c
0x55555555805c:    0x00    0x00    0x30    0x42
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4046, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x0, 0x0, 0x0, 0x4046, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x0, 0x40460000, 0x25252525, 0x25252525}, v2_double = {0x4046000000000000, 0x2525252525252525}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x46, 0x40, 0x25, 0x25, 0x25, 0x25, 0x25, 0x25, 0x25, 0x25}, v8_int16 = {0x0, 0x0, 0x0, 0x4046, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x0, 0x40460000, 0x25252525, 0x25252525}, v2_int64 = {0x4046000000000000, 0x2525252525252525}, uint128 = 0x25252525252525254046000000000000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558050` and `rbx` holds `3`. It calculates `rax+rbx*4` and gets `0x55555555805c`. That is the place that we call `Form+44`. It makes a double (8 bytes) from the float 44. The result is 44. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555516f` and is now `0x555555555174`. The instruction is 5 bytes long (`f3 0f 5a 04 98`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555805c` (`Form+44`): `00 00 30 42`. The lowest byte stands first. Reading does not change them. As a float that is 44.

#### Step 32 of 42, line 65: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+12>:    lea    rdi,[rip+0x2eb5]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558050     93824992247888         r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517b     <main.main_Next+19>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555174` and is now `0x55555555517b`. The instruction is 7 bytes long (`48 8d 3d b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 42, line 66: `mov eax, 1`

*1 number with a point follows*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+19>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main.main_Next+24>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0x55558050`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x555555558050` and is now `0x1`. `rip` was `0x55555555517b` and is now `0x555555555180`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 42, line 67: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Next+24>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555185     <main.main_Next+29>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x1` and is now `0x3`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x555555555180` and is now `0x555555555185`. The instruction is 5 bytes long (`e8 bb fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 42, line 68: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Next+29>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
* rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555187     <main.main_Next+31>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x555555555185` and is now `0x555555555187`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 42, line 69: `cmp ebx, 4`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555187 <main.main_Next+31>:    cmp    ebx,0x4
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518a     <main.main_Next+34>   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `4`. Secretly it subtracts: 4 − 4 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555187` and is now `0x55555555518a`. The instruction is 3 bytes long (`83 fb 04`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 42, line 70: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Next+34>:    jl     0x555555555168 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518c     <main.main_Next+36>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555518a` and is now `0x55555555518c`. The instruction is 2 bytes long (`7c dc`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 42, line 71: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Next+36>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555191     <main.main_Next+41>   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7e0` (with a sign that is -6176). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0xa`. `rip` was `0x55555555518c` and is now `0x555555555191`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 42, line 72: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Next+41>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555196
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555196     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x3` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe811` and is now `0x55555555901d`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x555555555191` and is now `0x555555555196`. The instruction is 5 bytes long (`e8 9a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 40 of 42, line 74: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x4                4                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555198     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 42, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555199     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555150    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x4` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 42 of 42, line 76: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555199 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555901d     93824992251933         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x30               48                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x69b5c4e44dba44d3
(gdb) x/38xb 0x555555558010
0x555555558010:    0x00    0x00    0x80    0x3f    0x00    0x00    0x00    0x40
0x555555558018:    0x00    0x00    0x40    0x40    0x00    0x00    0x80    0x40
0x555555558020:    0x00    0x00    0x20    0x41    0x00    0x00    0xa0    0x41
0x555555558028:    0x00    0x00    0xf0    0x41    0x00    0x00    0x20    0x42
0x555555558030:    0x25    0x2e    0x30    0x66    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555199` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `race.asm`: the source code

```nasm
;
; FILE: race.asm
;
; DESCRIPTION:
; Adds a million numbers in two ways and measures.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern clock                                                    ; gives the time that was used
extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

COUNT                         equ 1024*1024                     ; how many numbers
ROUNDS                        equ 200                           ; how often

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "one by one %.0f, four at once %.0f", 10, 0         ; both sums
Text_Time:
  db        "clock ticks: %d and %d", 10, 0                     ; both times

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
  alignb    16                                                  ; begin at a multiple of 16
Numbers:
  resd      COUNT                                               ; a million numbers
Sum_1:
  resd      1                                                   ; first sum
Sum_2:
  resd      1                                                   ; second sum

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds all numbers one by one.
;
; @details Each addition waits for the one before.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Single:
.Add_Single_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; nothing is added yet
  mov       r10d, COUNT                                         ; load the count
.Add_Single_Next:
  addss     xmm0, [rax]                                         ; add one number
  add       rax, 4                                              ; go to the next one
  dec       r10d                                                ; one number less
  jnz       .Add_Single_Next                                    ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Adds always four numbers at once.
;
; @details At the end the four sums become one.
;
; @param   None
; @retval  xmm0  the sum
;
Add_Four:
.Add_Four_Start:
  lea       rax, [Numbers]                                      ; load address of the list
  xorps     xmm0, xmm0                                          ; four sums, all 0
  mov       r10d, COUNT/4                                       ; load the count of the groups
.Add_Four_Next:
  addps     xmm0, [rax]                                         ; add four numbers
  add       rax, 16                                             ; go to the next group
  dec       r10d                                                ; one group less
  jnz       .Add_Four_Next                                      ; repeat for all
.Add_Four_Collect:
  haddps    xmm0, xmm0                                          ; four sums become two
  haddps    xmm0, xmm0                                          ; two sums become one
  ret                                                           ; return to caller

;
; @brief   Compares both ways 200 times.
;
; @details The time is different on every computer, so only the sums are tested.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rax, [Numbers]                                      ; load address of the list
  xor       ecx, ecx                                            ; begin with number 0
.main_Fill:
  mov       dword [rax+rcx*4], __?float32?__(1.0)               ; store 1.0
  inc       ecx                                                 ; go to the next one
  cmp       ecx, COUNT                                          ; compare with the count
  jl        .main_Fill                                          ; repeat for all
.main_Single:
  call      clock wrt ..plt                                     ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Single_Round:
  call      Add_Single                                          ; one by one
  dec       r12d                                                ; one round less
  jnz       .main_Single_Round                                  ; repeat for all
  movss     [Sum_1], xmm0                                       ; keep the sum
  call      clock wrt ..plt                                     ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       r13d, eax                                           ; keep it
.main_Four:
  call      clock wrt ..plt                                     ; read the clock
  mov       ebx, eax                                            ; keep it
  mov       r12d, ROUNDS                                        ; load the rounds
.main_Four_Round:
  call      Add_Four                                            ; four at once
  dec       r12d                                                ; one round less
  jnz       .main_Four_Round                                    ; repeat for all
  movss     [Sum_2], xmm0                                       ; keep the sum
  call      clock wrt ..plt                                     ; read the clock
  sub       eax, ebx                                            ; the time that has passed
  mov       ebx, eax                                            ; keep it
.main_Show:
  cvtss2sd  xmm0, [Sum_1]                                       ; load the first sum
  cvtss2sd  xmm1, [Sum_2]                                       ; load the second sum
  lea       rdi, [Text]                                         ; load address of the line
  mov       eax, 2                                              ; 2 numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Time]                                    ; load address of the line
  mov       esi, r13d                                           ; load the first time
  mov       edx, ebx                                            ; load the second time
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 14       | `extern clock`                                            | `clock` is not in this file. The linker finds it in a library. |
| 15       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `COUNT equ 1024*1024`                                     | It gives a number a name: `COUNT` means `1024*1024` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 20       | `ROUNDS equ 200`                                          | It gives a number a name: `ROUNDS` means `200` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 26       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 27       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 28       | `db "one by one %.0f, four at once %.0f", 10, 0`          | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `Text_Time:`                                              | A name for the memory that follows. In the code, `Text_Time` is the address of its first byte, and `[Text_Time]` is what lies there. |
| 30       | `db "clock ticks: %d and %d", 10, 0`                      | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 36       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 37       | `alignb 16`                                               | It leaves bytes empty until the address is divisible by 16.  |
| 38       | `Numbers:`                                                | A name for the memory that follows. In the code, `Numbers` is the address of its first byte, and `[Numbers]` is what lies there. |
| 39       | `resd COUNT`                                              | It reserves room in memory: `COUNT` times 4 bytes. It is 0 when the program starts. |
| 40       | `Sum_1:`                                                  | A name for the memory that follows. In the code, `Sum_1` is the address of its first byte, and `[Sum_1]` is what lies there. |
| 41       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 42       | `Sum_2:`                                                  | A name for the memory that follows. In the code, `Sum_2` is the address of its first byte, and `[Sum_2]` is what lies there. |
| 43       | `resd 1`                                                  | It reserves room in memory: 4 bytes. It is 0 when the program starts. |
| 49       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 59       | `Add_Single:`                                             | The function `Add_Single` begins here. What it does: Adds all numbers one by one. |
| 60       | `.Add_Single_Start:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Single_Start`. |
| 61       | `lea rax, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `xorps xmm0, xmm0`                                        | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 63       | `mov r10d, COUNT`                                         | It puts the number `COUNT` (that is 1024\*1024) into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 64       | `.Add_Single_Next:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Single_Next`. |
| 65       | `addss xmm0, [rax]`                                       | It adds the number in memory at the address in `rax` to `xmm0`. These are floats. The result stays in `xmm0`. No flag changes. |
| 66       | `add rax, 4`                                              | It adds the number 4 to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 67       | `dec r10d`                                                | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 68       | `jnz .Add_Single_Next`                                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Add_Single_Next`. If no, it simply goes on with the next line. |
| 69       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 79       | `Add_Four:`                                               | The function `Add_Four` begins here. What it does: Adds always four numbers at once. |
| 80       | `.Add_Four_Start:`                                        | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Four_Start`. |
| 81       | `lea rax, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 82       | `xorps xmm0, xmm0`                                        | It compares `xmm0` with itself, bit by bit. Equal bits give 0, so all of `xmm0` becomes 0. That is 0.0 as a float. No flag changes. |
| 83       | `mov r10d, COUNT/4`                                       | It puts the number `COUNT/4` into `r10d`. The old number in `r10d` is gone. Writing to `r10d` sets the upper half of `r10` to 0. No flag changes. |
| 84       | `.Add_Four_Next:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Four_Next`. |
| 85       | `addps xmm0, [rax]`                                       | It adds the number in memory at the address in `rax` to `xmm0`. These are four pairs of floats at once. The result stays in `xmm0`. No flag changes. |
| 86       | `add rax, 16`                                             | It adds the number 16 to `rax` (8 bytes). The sum stays in `rax`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 87       | `dec r10d`                                                | It subtracts 1 from `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 88       | `jnz .Add_Four_Next`                                      | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.Add_Four_Next`. If no, it simply goes on with the next line. |
| 89       | `.Add_Four_Collect:`                                      | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Add_Four_Collect`. |
| 90       | `haddps xmm0, xmm0`                                       | It adds neighbors: the floats of `xmm0` in pairs, and the floats of `xmm0` in pairs. The four sums stay in `xmm0`. No flag changes. |
| 91       | `haddps xmm0, xmm0`                                       | It adds neighbors: the floats of `xmm0` in pairs, and the floats of `xmm0` in pairs. The four sums stay in `xmm0`. No flag changes. |
| 92       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 102      | `main:`                                                   | The function `main` begins here. What it does: Compares both ways 200 times. |
| 103      | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 104      | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 105      | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 106      | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 107      | `lea rax, [Numbers]`                                      | It works out the address of `Numbers` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 108      | `xor ecx, ecx`                                            | It compares `ecx` with itself, bit by bit. Equal bits give 0, so `ecx` becomes 0. This is the short way to write 0 into a register. Writing to `ecx` sets the upper half of `rcx` to 0. ZF becomes 1. |
| 109      | `.main_Fill:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Fill`. |
| 110      | `mov dword [rax+rcx*4], __?float32?__(1.0)`               | It copies the number `__?float32?__(1.0)` into the memory at the address in `rax` plus `rcx` times 4 (4 bytes). The old number there is gone. No flag changes. |
| 111      | `inc ecx`                                                 | It adds 1 to `ecx` (4 bytes). Writing to `ecx` sets the upper half of `rcx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 112      | `cmp ecx, COUNT`                                          | It compares the number in `ecx` (4 bytes) with the number `COUNT` (that is 1024\*1024). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 113      | `jl .main_Fill`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Fill`. If no, it simply goes on with the next line. |
| 114      | `.main_Single:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Single`. |
| 115      | `call clock wrt ..plt`                                    | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. The words `wrt ..plt` let the linker find it in a library. |
| 116      | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 117      | `mov r12d, ROUNDS`                                        | It puts the number `ROUNDS` (that is 200) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 118      | `.main_Single_Round:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Single_Round`. |
| 119      | `call Add_Single`                                         | It calls the function `Add_Single`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Single`. When `Add_Single` is done, its `ret` comes back to the next line. What `Add_Single` does: Adds all numbers one by one. |
| 120      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 121      | `jnz .main_Single_Round`                                  | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Single_Round`. If no, it simply goes on with the next line. |
| 122      | `movss [Sum_1], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Sum_1`. No flag changes. |
| 123      | `call clock wrt ..plt`                                    | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. The words `wrt ..plt` let the linker find it in a library. |
| 124      | `sub eax, ebx`                                            | It subtracts the number in `ebx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 125      | `mov r13d, eax`                                           | It copies the number in `eax` into `r13d`. `eax` keeps its number, the old number in `r13d` is gone. Writing to `r13d` sets the upper half of `r13` to 0. No flag changes. |
| 126      | `.main_Four:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Four`. |
| 127      | `call clock wrt ..plt`                                    | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. The words `wrt ..plt` let the linker find it in a library. |
| 128      | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 129      | `mov r12d, ROUNDS`                                        | It puts the number `ROUNDS` (that is 200) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 130      | `.main_Four_Round:`                                       | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Four_Round`. |
| 131      | `call Add_Four`                                           | It calls the function `Add_Four`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Add_Four`. When `Add_Four` is done, its `ret` comes back to the next line. What `Add_Four` does: Adds always four numbers at once. |
| 132      | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 133      | `jnz .main_Four_Round`                                    | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Four_Round`. If no, it simply goes on with the next line. |
| 134      | `movss [Sum_2], xmm0`                                     | It copies the float (4 bytes) in `xmm0` into the memory at the place that is called `Sum_2`. No flag changes. |
| 135      | `call clock wrt ..plt`                                    | It calls the function `clock`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `clock`. When `clock` is done, its `ret` comes back to the next line. What `clock` does: gives the time that was used. The words `wrt ..plt` let the linker find it in a library. |
| 136      | `sub eax, ebx`                                            | It subtracts the number in `ebx` from `eax` (4 bytes). The difference stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 137      | `mov ebx, eax`                                            | It copies the number in `eax` into `ebx`. `eax` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 138      | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 139      | `cvtss2sd xmm0, [Sum_1]`                                  | It makes a double from the float: it takes the number in memory at the place that is called `Sum_1` and puts the result into `xmm0`. No flag changes. |
| 140      | `cvtss2sd xmm1, [Sum_2]`                                  | It makes a double from the float: it takes the number in memory at the place that is called `Sum_2` and puts the result into `xmm1`. No flag changes. |
| 141      | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 142      | `mov eax, 2`                                              | It puts the number 2 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 143      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 144      | `lea rdi, [Text_Time]`                                    | It works out the address of `Text_Time` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 145      | `mov esi, r13d`                                           | It copies the number in `r13d` into `esi`. `r13d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 146      | `mov edx, ebx`                                            | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 147      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 148      | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 149      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 150      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 151      | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 152      | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 153      | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 154      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 160      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `race` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK061
$ nasm -f elf64 race.asm
$ gcc race.o -o race
$ gdb -q ./race
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555193 in main ()
(gdb) x/i $rip
=> 0x555555555193 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 61 race
```

#### Step 1 of 82, line 104: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555193 <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x555555555194     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe870:    0x00007fffffffe8b0    0x00007ffff7fe2d46
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe848` becomes `0x7fffffffe840`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe840`. `rip` was `0x555555555193` and is now `0x555555555194`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe840`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 82, line 105: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555194 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x555555555196     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
0x7fffffffe868:    0x0000555555555193    0x00007fffffffe8b0
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe840` becomes `0x7fffffffe838`. Then the number `0x7fffffffe978` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe840` and is now `0x7fffffffe838`. `rip` was `0x555555555194` and is now `0x555555555196`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe838`, holds `78 e9 ff ff ff 7f 00 00`. As a number that is `0x7fffffffe978`.

#### Step 3 of 82, line 106: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555198     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe838` becomes `0x7fffffffe830`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe830`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe830`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 82, line 107: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555198 <main+5>:    lea    rax,[rip+0x2ec1]        # 0x555555558060
(gdb) stepi
(gdb) info registers
* rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555519f     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558060` goes into `rax`. This is the address of `Text_Time+44`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558060`. `rip` was `0x555555555198` and is now `0x55555555519f`. The instruction is 7 bytes long (`48 8d 05 c1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 82, line 108: `xor ecx, ecx`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x55555555519f <main+12>:    xor    ecx,ecx
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551a1     <main.main_Fill>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ecx`. Before, it held `0x55557db8`.
- **Registers:**  `rcx` was `0x555555557db8` and is now `0x0`. `rip` was `0x55555555519f` and is now `0x5555555551a1`. The instruction is 2 bytes long (`31 c9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 82, line 110: `mov dword [rax+rcx*4], __?float32?__(1.0)`

*store 1.0*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main.main_Fill>:    mov    DWORD PTR [rax+rcx*4],0x3f800000
(gdb) x/4xb 0x555555558060
0x555555558060:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551a8     <main.main_Fill+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/4xb 0x555555558060
0x555555558060:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558060` and `rcx` holds `0`. It calculates `rax+rcx*4` and gets `0x555555558060`. That is the place that we call `Text_Time+44`. It puts the number `0x3f800000` into the memory at `[rax+rcx*4]`. That fills 4 bytes. Before, the memory at `[rax+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`c7 04 88 00 00 80 3f`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558060` (`Text_Time+44`) were `00 00 00 00` and are now `00 00 80 3f`. The lowest byte stands first. As a number that is `0x3f800000`.

#### Step 7 of 82, line 111: `inc ecx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main.main_Fill+7>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551aa     <main.main_Fill+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x5555555551a8` and is now `0x5555555551aa`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 82, line 112: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main.main_Fill+9>:    cmp    ecx,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551b0     <main.main_Fill+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `1`, with the number 1048576 (in hex `0x100000`). Secretly it subtracts: 1 − 1048576 = -1048575. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551aa` and is now `0x5555555551b0`. The instruction is 6 bytes long (`81 f9 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 82, line 113: `jl .main_Fill`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main.main_Fill+15>:    jl     0x5555555551a1 <main.main_Fill>
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551a1     <main.main_Fill>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fill`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551b0` and is now `0x5555555551a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 82, line 110: `mov dword [rax+rcx*4], __?float32?__(1.0)`

*store 1.0*

```text
(gdb) x/i $rip
=> 0x5555555551a1 <main.main_Fill>:    mov    DWORD PTR [rax+rcx*4],0x3f800000
(gdb) x/4xb 0x555555558064
0x555555558064:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x1                1                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551a8     <main.main_Fill+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/4xb 0x555555558064
0x555555558064:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558060` and `rcx` holds `1`. It calculates `rax+rcx*4` and gets `0x555555558064`. That is the place that we call `Text_Time+48`. It puts the number `0x3f800000` into the memory at `[rax+rcx*4]`. That fills 4 bytes. Before, the memory at `[rax+rcx*4]` held `0`. That old number is gone now.
- **Registers:**  `rip` was `0x5555555551a1` and is now `0x5555555551a8`. The instruction is 7 bytes long (`c7 04 88 00 00 80 3f`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558064` (`Text_Time+48`) were `00 00 00 00` and are now `00 00 80 3f`. The lowest byte stands first. As a number that is `0x3f800000`.

#### Step 11 of 82, line 111: `inc ecx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main.main_Fill+7>:    inc    ecx
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551aa     <main.main_Fill+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `ecx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rcx` was `0x1` and is now `0x2`. `rip` was `0x5555555551a8` and is now `0x5555555551aa`. The instruction is 2 bytes long (`ff c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 82, line 112: `cmp ecx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x5555555551aa <main.main_Fill+9>:    cmp    ecx,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551b0     <main.main_Fill+15>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ecx`, which holds `2`, with the number 1048576 (in hex `0x100000`). Secretly it subtracts: 2 − 1048576 = -1048574. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x5555555551aa` and is now `0x5555555551b0`. The instruction is 6 bytes long (`81 f9 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 82, line 113: `jl .main_Fill`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551b0 <main.main_Fill+15>:    jl     0x5555555551a1 <main.main_Fill>
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x2                2                      r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffe988     140737488349576        r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe978     140737488349560        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551a1     <main.main_Fill>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Fill`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551b0` and is now `0x5555555551a1`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+31
(gdb) continue
```

#### Step 14 of 82, line 115: `call clock wrt ..plt`

*read the clock*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Single>:    call   0x555555555030 <clock@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20f548           2159944              * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
* rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
* rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551b7     <main.main_Single+5>   gs_base 0x0                0
* r8  0x0                0                      eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 2159944 (in hex `0x20f548`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555558060` and is now `0x20f548`. `rcx` was `0x100000` and is now `0x0`. `rdx` was `0x7fffffffe988` and is now `0x0`. `rsi` was `0x7fffffffe978` and is now `0x1e8480`. `rdi` was `0x1` and is now `0x0`. `r8` was `0x7ffff7e12680` and is now `0x0`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r11` was `0x203` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b7`. The instruction is 5 bytes long (`e8 79 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 15 of 82, line 116: `mov ebx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x5555555551b7 <main.main_Single+5>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x20f548           2159944                r9  0x0                0                      cs     0x33               51
* rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551b9     <main.main_Single+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 2159944 (in hex `0x20f548`). Before, `ebx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x20f548`. `rip` was `0x5555555551b7` and is now `0x5555555551b9`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 82, line 117: `mov r12d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Single+7>:    mov    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x20f548           2159944                r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551bf     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 200 (in hex `0xc8`) into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffe978` (with a sign that is -5768). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffe978` and is now `0xc8`. `rip` was `0x5555555551b9` and is now `0x5555555551bf`. The instruction is 6 bytes long (`41 bc c8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 82, line 119: `call Add_Single`

*one by one*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Single_Round>:    call   0x555555555150 <Add_Single.Add_Single_Start>
(gdb) stepi
(gdb) info registers
  rax 0x20f548           2159944                r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555150     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Single`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x5555555551bf` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `c4 51 55 55 55 55 00 00`. As a number that is `0x5555555551c4`.

#### Step 18 of 82, line 61: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555150 <Add_Single.Add_Single_Start>:    lea    rax,[rip+0x2f09]        # 0x555555558060
(gdb) stepi
(gdb) info registers
* rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555157     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558060` goes into `rax`. This is the address of `Text_Time+44`.
- **Registers:**  `rax` was `0x20f548` and is now `0x555555558060`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 05 09 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 82, line 62: `xorps xmm0, xmm0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x555555555157 <Add_Single.Add_Single_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555515a     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 82, line 63: `mov r10d, COUNT`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555515a <Add_Single.Add_Single_Start+10>:    mov    r10d,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944              * r10 0x100000           1048576                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555160     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1048576 (in hex `0x100000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x100000`. `rip` was `0x55555555515a` and is now `0x555555555160`. The instruction is 6 bytes long (`41 ba 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 82, line 65: `addss xmm0, [rax]`

*add one number*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Single.Add_Single_Next>:    addss  xmm0,DWORD PTR [rax]
(gdb) x/4xb 0x555555558060
0x555555558060:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x100000           1048576                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555164     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/4xb 0x555555558060
0x555555558060:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x3f800000, 0x0, 0x0, 0x0}, v2_double = {0x3f800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x3f80, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x3f800000, 0x0, 0x0, 0x0}, v2_int64 = {0x3f800000, 0x0}, uint128 = 0x3f800000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558060`. That is the address: `0x555555558060`. That is the place that we call `Text_Time+44`. It calculates with the lowest float of each register: 0 + 1 = 1. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`f3 0f 58 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558060` (`Text_Time+44`): `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 22 of 82, line 66: `add rax, 4`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555164 <Add_Single.Add_Single_Next+4>:    add    rax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x555555558064     93824992247908         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x100000           1048576                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555168     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x555555558060`. The processor calculates 0x555555558060 + 4 = 0x555555558064 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558060` and is now `0x555555558064`. `rip` was `0x555555555164` and is now `0x555555555168`. The instruction is 4 bytes long (`48 83 c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 82, line 67: `dec r10d`

*one number less*

```text
(gdb) x/i $rip
=> 0x555555555168 <Add_Single.Add_Single_Next+8>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x555555558064     93824992247908         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944              * r10 0xfffff            1048575                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555516b     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1048576 (in hex `0x100000`). `dec` subtracts 1, and now it holds 1048575 (in hex `0xfffff`).
- **Registers:**  `r10` was `0x100000` and is now `0xfffff`. `rip` was `0x555555555168` and is now `0x55555555516b`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 82, line 68: `jnz .Add_Single_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555516b <Add_Single.Add_Single_Next+11>:    jne    0x555555555160 <Add_Single.Add_Single_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558064     93824992247908         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0xfffff            1048575                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555160     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Single_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555516b` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 82, line 65: `addss xmm0, [rax]`

*add one number*

```text
(gdb) x/i $rip
=> 0x555555555160 <Add_Single.Add_Single_Next>:    addss  xmm0,DWORD PTR [rax]
(gdb) x/4xb 0x555555558064
0x555555558064:    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x555555558064     93824992247908         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0xfffff            1048575                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555164     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/4xb 0x555555558064
0x555555558064:    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x40000000, 0x0, 0x0, 0x0}, v2_double = {0x40000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4000, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x40000000, 0x0, 0x0, 0x0}, v2_int64 = {0x40000000, 0x0}, uint128 = 0x40000000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558064`. That is the address: `0x555555558064`. That is the place that we call `Text_Time+48`. It calculates with the lowest float of each register: 1 + 1 = 2. The result goes into the lowest 4 bytes of `xmm0`. The other 12 bytes stay as they were.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555164`. The instruction is 4 bytes long (`f3 0f 58 00`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558064` (`Text_Time+48`): `00 00 80 3f`. The lowest byte stands first. Reading does not change them. As a float that is 1.

#### Step 26 of 82, line 66: `add rax, 4`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555164 <Add_Single.Add_Single_Next+4>:    add    rax,0x4
(gdb) stepi
(gdb) info registers
* rax 0x555555558068     93824992247912         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0xfffff            1048575                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555168     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x555555558064`. The processor calculates 0x555555558064 + 4 = 0x555555558068 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558064` and is now `0x555555558068`. `rip` was `0x555555555164` and is now `0x555555555168`. The instruction is 4 bytes long (`48 83 c0 04`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 82, line 67: `dec r10d`

*one number less*

```text
(gdb) x/i $rip
=> 0x555555555168 <Add_Single.Add_Single_Next+8>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x555555558068     93824992247912         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944              * r10 0xffffe            1048574                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555516b     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 1048575 (in hex `0xfffff`). `dec` subtracts 1, and now it holds 1048574 (in hex `0xffffe`).
- **Registers:**  `r10` was `0xfffff` and is now `0xffffe`. `rip` was `0x555555555168` and is now `0x55555555516b`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 82, line 68: `jnz .Add_Single_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x55555555516b <Add_Single.Add_Single_Next+11>:    jne    0x555555555160 <Add_Single.Add_Single_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558068     93824992247912         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0xffffe            1048574                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555160     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Single_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555516b` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-38
(gdb) continue
```

#### Step 29 of 82, line 69: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555516d <Add_Single.Add_Single_Next+13>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551c4     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551c4`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x55555555516d` and is now `0x5555555551c4`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `c4 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 30 of 82, line 120: `dec r12d`

*one round less*

```text
(gdb) x/i $rip
=> 0x5555555551c4 <main.main_Single_Round+5>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc7               199                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551c7     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held 200 (in hex `0xc8`). `dec` subtracts 1, and now it holds 199 (in hex `0xc7`).
- **Registers:**  `r12` was `0xc8` and is now `0xc7`. `rip` was `0x5555555551c4` and is now `0x5555555551c7`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 82, line 121: `jnz .main_Single_Round`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Single_Round+8>:    jne    0x5555555551bf <main.main_Single_Round>
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551bf     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Single_Round`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551c7` and is now `0x5555555551bf`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 82, line 119: `call Add_Single`

*one by one*

```text
(gdb) x/i $rip
=> 0x5555555551bf <main.main_Single_Round>:    call   0x555555555150 <Add_Single.Add_Single_Start>
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555150     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551c4`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Single`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x5555555551bf` and is now `0x555555555150`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `c4 51 55 55 55 55 00 00`. As a number that is `0x5555555551c4`.

#### Step 33 of 82, line 61: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555150 <Add_Single.Add_Single_Start>:    lea    rax,[rip+0x2f09]        # 0x555555558060
(gdb) stepi
(gdb) info registers
* rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555157     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558060` goes into `rax`. This is the address of `Text_Time+44`.
- **Registers:**  `rax` was `0x555555958060` and is now `0x555555558060`. `rip` was `0x555555555150` and is now `0x555555555157`. The instruction is 7 bytes long (`48 8d 05 09 2f 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 82, line 62: `xorps xmm0, xmm0`

*nothing is added yet*

```text
(gdb) x/i $rip
=> 0x555555555157 <Add_Single.Add_Single_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555515a     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515a`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 82, line 63: `mov r10d, COUNT`

*load the count*

```text
(gdb) x/i $rip
=> 0x55555555515a <Add_Single.Add_Single_Start+10>:    mov    r10d,0x100000
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944              * r10 0x100000           1048576                ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555160     <Add_Single.Add_Sin…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551c4    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 1048576 (in hex `0x100000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x100000`. `rip` was `0x55555555515a` and is now `0x555555555160`. The instruction is 6 bytes long (`41 ba 00 00 10 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+54
(gdb) continue
```

#### Step 36 of 82, line 122: `movss [Sum_1], xmm0`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x5555555551c9 <main.main_Single_Round+10>:    movss  DWORD PTR [rip+0x402e8f],xmm0        # 0x555555958060
(gdb) x/4xb 0x555555958060
0x555555958060:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x1e8480           2000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551d1     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/4xb 0x555555958060
0x555555958060:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4980, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x4980, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x49800000, 0x0, 0x0, 0x0}, v2_double = {0x49800000, 0x0}, v16_int8 = {0x0, 0x0, 0x80, 0x49, 0x0 <repeats 12 times>}, v8_int16 = {0x0, 0x4980, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x49800000, 0x0, 0x0, 0x0}, v2_int64 = {0x49800000, 0x0}, uint128 = 0x49800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555958060`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Sum_1]`. The number is 1048576.
- **Registers:**  `rip` was `0x5555555551c9` and is now `0x5555555551d1`. The instruction is 8 bytes long (`f3 0f 11 05 8f 2e 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555958060` were `00 00 00 00` and are now `00 00 80 49`. The lowest byte stands first. As a float that is 1048576.

#### Step 37 of 82, line 123: `call clock wrt ..plt`

*read the clock*

```text
(gdb) x/i $rip
=> 0x5555555551d1 <main.main_Single_Round+18>:    call   0x555555555030 <clock@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3038ba           3160250                r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x2dc6c0           3000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551d6     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 3160250 (in hex `0x3038ba`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555958060` and is now `0x3038ba`. `rsi` was `0x1e8480` and is now `0x2dc6c0`. `rip` was `0x5555555551d1` and is now `0x5555555551d6`. The instruction is 5 bytes long (`e8 5a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 82, line 124: `sub eax, ebx`

*the time that has passed*

```text
(gdb) x/i $rip
=> 0x5555555551d6 <main.main_Single_Round+23>:    sub    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0xf4372            1000306                r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0x1                1                      fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551d8     <main.main_Single_R…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 3160250 (in hex `0x3038ba`). `ebx` holds 2159944 (in hex `0x20f548`). The processor calculates 3160250 − 2159944 = 1000306 and puts the result into `eax`.
- **Registers:**  `rax` was `0x3038ba` and is now `0xf4372`. `rip` was `0x5555555551d6` and is now `0x5555555551d8`. The instruction is 2 bytes long (`29 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 82, line 125: `mov r13d, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x5555555551d8 <main.main_Single_Round+25>:    mov    r13d,eax
(gdb) stepi
(gdb) info registers
  rax 0xf4372            1000306                r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000              * r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551db     <main.main_Four>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `r13d`. The number is 1000306 (in hex `0xf4372`). Before, `r13d` held `1`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `r13d` is the lower half of `r13`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r13` was `0x1` and is now `0xf4372`. `rip` was `0x5555555551d8` and is now `0x5555555551db`. The instruction is 3 bytes long (`41 89 c5`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 82, line 127: `call clock wrt ..plt`

*read the clock*

```text
(gdb) x/i $rip
=> 0x5555555551db <main.main_Four>:    call   0x555555555030 <clock@plt>
(gdb) nexti
(gdb) info registers
* rax 0x304229           3162665                r9  0x0                0                      cs     0x33               51
  rbx 0x20f548           2159944                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551e0     <main.main_Four+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 3162665 (in hex `0x304229`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0xf4372` and is now `0x304229`. `rip` was `0x5555555551db` and is now `0x5555555551e0`. The instruction is 5 bytes long (`e8 50 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 41 of 82, line 128: `mov ebx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x5555555551e0 <main.main_Four+5>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x304229           3162665                r9  0x0                0                      cs     0x33               51
* rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551e2     <main.main_Four+7>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 3162665 (in hex `0x304229`). Before, `ebx` held `0x20f548`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x20f548` and is now `0x304229`. `rip` was `0x5555555551e0` and is now `0x5555555551e2`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 82, line 129: `mov r12d, ROUNDS`

*load the rounds*

```text
(gdb) x/i $rip
=> 0x5555555551e2 <main.main_Four+7>:    mov    r12d,0xc8
(gdb) stepi
(gdb) info registers
  rax 0x304229           3162665                r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551e8     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 200 (in hex `0xc8`) into `r12d`. That fills 4 bytes. Before, `r12d` held `0`. That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0xc8`. `rip` was `0x5555555551e2` and is now `0x5555555551e8`. The instruction is 6 bytes long (`41 bc c8 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 82, line 131: `call Add_Four`

*four at once*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main.main_Four_Round>:    call   0x55555555516e <Add_Four.Add_Four_Start>
(gdb) stepi
(gdb) info registers
  rax 0x304229           3162665                r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555516e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ed`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Four`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x5555555551e8` and is now `0x55555555516e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `ed 51 55 55 55 55 00 00`. As a number that is `0x5555555551ed`.

#### Step 44 of 82, line 81: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555516e <Add_Four.Add_Four_Start>:    lea    rax,[rip+0x2eeb]        # 0x555555558060
(gdb) stepi
(gdb) info registers
* rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555175     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558060` goes into `rax`. This is the address of `Text_Time+44`.
- **Registers:**  `rax` was `0x304229` and is now `0x555555558060`. `rip` was `0x55555555516e` and is now `0x555555555175`. The instruction is 7 bytes long (`48 8d 05 eb 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 82, line 82: `xorps xmm0, xmm0`

*four sums, all 0*

```text
(gdb) x/i $rip
=> 0x555555555175 <Add_Four.Add_Four_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555178     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x555555555175` and is now `0x555555555178`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 82, line 83: `mov r10d, COUNT/4`

*load the count of the groups*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Four.Add_Four_Start+10>:    mov    r10d,0x40000
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665              * r10 0x40000            262144                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555517e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 262144 (in hex `0x40000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x40000`. `rip` was `0x555555555178` and is now `0x55555555517e`. The instruction is 6 bytes long (`41 ba 00 00 04 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 82, line 85: `addps xmm0, [rax]`

*add four numbers*

```text
(gdb) x/i $rip
=> 0x55555555517e <Add_Four.Add_Four_Next>:    addps  xmm0,XMMWORD PTR [rax]
(gdb) x/16xb 0x555555558060
0x555555558060:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x555555558068:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x40000            262144                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555181     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/16xb 0x555555558060
0x555555558060:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x555555558068:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v8_half = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_float = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_double = {0x3f8000003f800000, 0x3f8000003f800000}, v16_int8 = {0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f, 0x0, 0x0, 0x80, 0x3f}, v8_int16 = {0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80, 0x0, 0x3f80}, v4_int32 = {0x3f800000, 0x3f800000, 0x3f800000, 0x3f800000}, v2_int64 = {0x3f8000003f800000, 0x3f8000003f800000}, uint128 = 0x3f8000003f8000003f8000003f800000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558060`. That is the address: `0x555555558060`. That is the place that we call `Text_Time+44`. It works on four floats at once. Read each column from top to bottom: ` 0 0 0 0 first 1 1 1 1 second 1 1 1 1 result`
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f 58 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558060` (`Text_Time+44`): `00 00 80 3f 00 00 80 3f 00 00 80 3f 00 00 80 3f`. The lowest byte stands first. Reading does not change them.

#### Step 48 of 82, line 86: `add rax, 16`

*go to the next group*

```text
(gdb) x/i $rip
=> 0x555555555181 <Add_Four.Add_Four_Next+3>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x40000            262144                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555185     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x555555558060`. The processor calculates 0x555555558060 + 16 = 0x555555558070 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558060` and is now `0x555555558070`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 82, line 87: `dec r10d`

*one group less*

```text
(gdb) x/i $rip
=> 0x555555555185 <Add_Four.Add_Four_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665              * r10 0x3ffff            262143                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555188     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 262144 (in hex `0x40000`). `dec` subtracts 1, and now it holds 262143 (in hex `0x3ffff`).
- **Registers:**  `r10` was `0x40000` and is now `0x3ffff`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=1`** **`AF=1`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 82, line 88: `jnz .Add_Four_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Four.Add_Four_Next+10>:    jne    0x55555555517e <Add_Four.Add_Four_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x3ffff            262143                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555517e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Four_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555517e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 82, line 85: `addps xmm0, [rax]`

*add four numbers*

```text
(gdb) x/i $rip
=> 0x55555555517e <Add_Four.Add_Four_Next>:    addps  xmm0,XMMWORD PTR [rax]
(gdb) x/16xb 0x555555558070
0x555555558070:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x555555558078:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) stepi
(gdb) info registers
  rax 0x555555558070     93824992247920         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x3ffff            262143                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555181     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10216            [ PF AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/16xb 0x555555558070
0x555555558070:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
0x555555558078:    0x00    0x00    0x80    0x3f    0x00    0x00    0x80    0x3f
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000}, v8_half = {0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000}, v4_float = {0x40000000, 0x40000000, 0x40000000, 0x40000000}, v2_double = {0x4000000040000000, 0x4000000040000000}, v16_int8 = {0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0, 0x0, 0x40}, v8_int16 = {0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000, 0x0, 0x4000}, v4_int32 = {0x40000000, 0x40000000, 0x40000000, 0x40000000}, v2_int64 = {0x4000000040000000, 0x4000000040000000}, uint128 = 0x40000000400000004000000040000000}
```

- **What:** First the processor works out the address. `rax` holds `0x555555558070`. That is the address: `0x555555558070`. That is the place that we call `Text_Time+60`. It works on four floats at once. Read each column from top to bottom: ` 1 1 1 1 first 1 1 1 1 second 2 2 2 2 result`
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f 58 00`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=1` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558070` (`Text_Time+60`): `00 00 80 3f 00 00 80 3f 00 00 80 3f 00 00 80 3f`. The lowest byte stands first. Reading does not change them.

#### Step 52 of 82, line 86: `add rax, 16`

*go to the next group*

```text
(gdb) x/i $rip
=> 0x555555555181 <Add_Four.Add_Four_Next+3>:    add    rax,0x10
(gdb) stepi
(gdb) info registers
* rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x3ffff            262143                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555185     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `rax` held `0x555555558070`. The processor calculates 0x555555558070 + 16 = 0x555555558080 and puts the result into `rax`.
- **Registers:**  `rax` was `0x555555558070` and is now `0x555555558080`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`48 83 c0 10`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** **`AF=0`** `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 82, line 87: `dec r10d`

*one group less*

```text
(gdb) x/i $rip
=> 0x555555555185 <Add_Four.Add_Four_Next+7>:    dec    r10d
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665              * r10 0x3fffe            262142                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555188     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held 262143 (in hex `0x3ffff`). `dec` subtracts 1, and now it holds 262142 (in hex `0x3fffe`).
- **Registers:**  `r10` was `0x3ffff` and is now `0x3fffe`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`41 ff ca`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 82, line 88: `jnz .Add_Four_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555188 <Add_Four.Add_Four_Next+10>:    jne    0x55555555517e <Add_Four.Add_Four_Next>
(gdb) stepi
(gdb) info registers
  rax 0x555555558080     93824992247936         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x3fffe            262142                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555517e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Add_Four_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555188` and is now `0x55555555517e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main-9
(gdb) continue
```

#### Step 55 of 82, line 90: `haddps xmm0, xmm0`

*four sums become two*

```text
(gdb) x/i $rip
=> 0x55555555518a <Add_Four.Add_Four_Collect>:    haddps xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555518e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900}, v8_half = {0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900}, v4_float = {0x49000000, 0x49000000, 0x49000000, 0x49000000}, v2_double = {0x4900000049000000, 0x4900000049000000}, v16_int8 = {0x0, 0x0, 0x0, 0x49, 0x0, 0x0, 0x0, 0x49, 0x0, 0x0, 0x0, 0x49, 0x0, 0x0, 0x0, 0x49}, v8_int16 = {0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900, 0x0, 0x4900}, v4_int32 = {0x49000000, 0x49000000, 0x49000000, 0x49000000}, v2_int64 = {0x4900000049000000, 0x4900000049000000}, uint128 = 0x49000000490000004900000049000000}
```

- **What:** It works on four floats at once. Read each column from top to bottom: ` 262144 262144 262144 262144 first 262144 262144 262144 262144 second 524288 524288 524288 524288 result`
- **Registers:**  `rip` was `0x55555555518a` and is now `0x55555555518e`. The instruction is 4 bytes long (`f2 0f 7c c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 82, line 91: `haddps xmm0, xmm0`

*two sums become one*

```text
(gdb) x/i $rip
=> 0x55555555518e <Add_Four.Add_Four_Collect+4>:    haddps xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555192     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v8_half = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_float = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_double = {0x4980000049800000, 0x4980000049800000}, v16_int8 = {0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49}, v8_int16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_int32 = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_int64 = {0x4980000049800000, 0x4980000049800000}, uint128 = 0x49800000498000004980000049800000}
```

- **What:** It works on four floats at once. Read each column from top to bottom: ` 524288 524288 524288 524288 first 524288 524288 524288 524288 second 1048576 1048576 1048576 1048576 result`
- **Registers:**  `rip` was `0x55555555518e` and is now `0x555555555192`. The instruction is 4 bytes long (`f2 0f 7c c0`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 82, line 92: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555192 <Add_Four.Add_Four_Collect+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc8               200                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551ed     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ed`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe828` and is now `0x7fffffffe830`. `rip` was `0x555555555192` and is now `0x5555555551ed`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe828`. There stood `ed 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 82, line 132: `dec r12d`

*one round less*

```text
(gdb) x/i $rip
=> 0x5555555551ed <main.main_Four_Round+5>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0xc7               199                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551f0     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `r12d` held 200 (in hex `0xc8`). `dec` subtracts 1, and now it holds 199 (in hex `0xc7`).
- **Registers:**  `r12` was `0xc8` and is now `0xc7`. `rip` was `0x5555555551ed` and is now `0x5555555551f0`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 82, line 133: `jnz .main_Four_Round`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x5555555551f0 <main.main_Four_Round+8>:    jne    0x5555555551e8 <main.main_Four_Round>
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551e8     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Four_Round`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551f0` and is now `0x5555555551e8`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 82, line 131: `call Add_Four`

*four at once*

```text
(gdb) x/i $rip
=> 0x5555555551e8 <main.main_Four_Round>:    call   0x55555555516e <Add_Four.Add_Four_Start>
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555516e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ed`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Add_Four`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe828`. `rip` was `0x5555555551e8` and is now `0x55555555516e`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe828`, holds `ed 51 55 55 55 55 00 00`. As a number that is `0x5555555551ed`.

#### Step 61 of 82, line 81: `lea rax, [Numbers]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555516e <Add_Four.Add_Four_Start>:    lea    rax,[rip+0x2eeb]        # 0x555555558060
(gdb) stepi
(gdb) info registers
* rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555175     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558060` goes into `rax`. This is the address of `Text_Time+44`.
- **Registers:**  `rax` was `0x555555958060` and is now `0x555555558060`. `rip` was `0x55555555516e` and is now `0x555555555175`. The instruction is 7 bytes long (`48 8d 05 eb 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 82, line 82: `xorps xmm0, xmm0`

*four sums, all 0*

```text
(gdb) x/i $rip
=> 0x555555555175 <Add_Four.Add_Four_Start+7>:    xorps  xmm0,xmm0
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x555555555178     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
```

- **What:** A register `xor` itself is always 0. So all four floats in `xmm0` are 0 now.
- **Registers:**  `rip` was `0x555555555175` and is now `0x555555555178`. The instruction is 3 bytes long (`0f 57 c0`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 82, line 83: `mov r10d, COUNT/4`

*load the count of the groups*

```text
(gdb) x/i $rip
=> 0x555555555178 <Add_Four.Add_Four_Start+10>:    mov    r10d,0x40000
(gdb) stepi
(gdb) info registers
  rax 0x555555558060     93824992247904         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665              * r10 0x40000            262144                 ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0xc7               199                    es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe828     0x7fffffffe828       * rip    0x55555555517e     <Add_Four.Add_Four_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe828:    0x00005555555551ed    0x0000000000000001
0x7fffffffe838:    0x00007fffffffe978    0x0000000000000000
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number 262144 (in hex `0x40000`) into `r10d`. That fills 4 bytes. Before, `r10d` held `0`. That old number is gone now. `r10d` is the lower half of `r10`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r10` was `0x0` and is now `0x40000`. `rip` was `0x555555555178` and is now `0x55555555517e`. The instruction is 6 bytes long (`41 ba 00 00 04 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**Let it run.** The program would now repeat lines that you know. So we let it run by itself, up to the next new line. `tbreak` is a breakpoint that works only once:

```bash
(gdb) tbreak *main+95
(gdb) continue
```

#### Step 64 of 82, line 134: `movss [Sum_2], xmm0`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x5555555551f2 <main.main_Four_Round+10>:    movss  DWORD PTR [rip+0x402e6a],xmm0        # 0x555555958064
(gdb) x/4xb 0x555555958064
0x555555958064:    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x555555958060     93824996442208         r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551fa     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/4xb 0x555555958064
0x555555958064:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v8_half = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_float = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_double = {0x4980000049800000, 0x4980000049800000}, v16_int8 = {0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49}, v8_int16 = {0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980, 0x0, 0x4980}, v4_int32 = {0x49800000, 0x49800000, 0x49800000, 0x49800000}, v2_int64 = {0x4980000049800000, 0x4980000049800000}, uint128 = 0x49800000498000004980000049800000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555958064`. It copies one float, 4 bytes, from `xmm0` into the memory at `[Sum_2]`. The number is 1048576.
- **Registers:**  `rip` was `0x5555555551f2` and is now `0x5555555551fa`. The instruction is 8 bytes long (`f3 0f 11 05 6a 2e 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555958064` were `00 00 00 00` and are now `00 00 80 49`. The lowest byte stands first. As a float that is 1048576.

#### Step 65 of 82, line 135: `call clock wrt ..plt`

*read the clock*

```text
(gdb) x/i $rip
=> 0x5555555551fa <main.main_Four_Round+18>:    call   0x555555555030 <clock@plt>
(gdb) nexti
(gdb) info registers
* rax 0x34844e           3441742                r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x5555555551ff     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `clock wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 3441742 (in hex `0x34844e`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x555555958060` and is now `0x34844e`. `rip` was `0x5555555551fa` and is now `0x5555555551ff`. The instruction is 5 bytes long (`e8 31 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 82, line 136: `sub eax, ebx`

*the time that has passed*

```text
(gdb) x/i $rip
=> 0x5555555551ff <main.main_Four_Round+23>:    sub    eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x44225            279077                 r9  0x0                0                      cs     0x33               51
  rbx 0x304229           3162665                r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555201     <main.main_Four_Rou…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `eax` held 3441742 (in hex `0x34844e`). `ebx` holds 3162665 (in hex `0x304229`). The processor calculates 3441742 − 3162665 = 279077 and puts the result into `eax`.
- **Registers:**  `rax` was `0x34844e` and is now `0x44225`. `rip` was `0x5555555551ff` and is now `0x555555555201`. The instruction is 2 bytes long (`29 d8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 82, line 137: `mov ebx, eax`

*keep it*

```text
(gdb) x/i $rip
=> 0x555555555201 <main.main_Four_Round+25>:    mov    ebx,eax
(gdb) stepi
(gdb) info registers
  rax 0x44225            279077                 r9  0x0                0                      cs     0x33               51
* rbx 0x44225            279077                 r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555203     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ebx`. The number is 279077 (in hex `0x44225`). Before, `ebx` held `0x304229`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x304229` and is now `0x44225`. `rip` was `0x555555555201` and is now `0x555555555203`. The instruction is 2 bytes long (`89 c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 82, line 139: `cvtss2sd xmm0, [Sum_1]`

*load the first sum*

```text
(gdb) x/i $rip
=> 0x555555555203 <main.main_Show>:    cvtss2sd xmm0,DWORD PTR [rip+0x402e55]        # 0x555555958060
(gdb) x/4xb 0x555555958060
0x555555958060:    0x00    0x00    0x80    0x49
(gdb) stepi
(gdb) info registers
  rax 0x44225            279077                 r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555520b     <main.main_Show+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/4xb 0x555555958060
0x555555958060:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x4980, 0x0, 0x4980}, v8_half = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x4980, 0x0, 0x4980}, v4_float = {0x0, 0x41300000, 0x49800000, 0x49800000}, v2_double = {0x4130000000000000, 0x4980000049800000}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0x80, 0x49, 0x0, 0x0, 0x80, 0x49}, v8_int16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x4980, 0x0, 0x4980}, v4_int32 = {0x0, 0x41300000, 0x49800000, 0x49800000}, v2_int64 = {0x4130000000000000, 0x4980000049800000}, uint128 = 0x49800000498000004130000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555958060`. It makes a double (8 bytes) from the float 1048576. The result is 1048576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x555555555203` and is now `0x55555555520b`. The instruction is 8 bytes long (`f3 0f 5a 05 55 2e 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555958060`: `00 00 80 49`. The lowest byte stands first. Reading does not change them. As a float that is 1048576.

#### Step 69 of 82, line 140: `cvtss2sd xmm1, [Sum_2]`

*load the second sum*

```text
(gdb) x/i $rip
=> 0x55555555520b <main.main_Show+8>:    cvtss2sd xmm1,DWORD PTR [rip+0x402e51]        # 0x555555958064
(gdb) x/4xb 0x555555958064
0x555555958064:    0x00    0x00    0x80    0x49
(gdb) stepi
(gdb) info registers
  rax 0x44225            279077                 r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x0                0                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555213     <main.main_Show+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/4xb 0x555555958064
0x555555958064:    0x00    0x00    0x80    0x49
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x41300000, 0x0, 0x0}, v2_double = {0x4130000000000000, 0x0}, v16_int8 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x30, 0x41, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_int16 = {0x0, 0x0, 0x0, 0x4130, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x41300000, 0x0, 0x0}, v2_int64 = {0x4130000000000000, 0x0}, uint128 = 0x4130000000000000}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555958064`. It makes a double (8 bytes) from the float 1048576. The result is 1048576. `printf` wants doubles, that is the usual reason for this step.
- **Registers:**  `rip` was `0x55555555520b` and is now `0x555555555213`. The instruction is 8 bytes long (`f3 0f 5a 0d 51 2e 40 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555958064`: `00 00 80 49`. The lowest byte stands first. Reading does not change them. As a float that is 1048576.

#### Step 70 of 82, line 141: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555213 <main.main_Show+16>:    lea    rdi,[rip+0x2df6]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x44225            279077                 r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555521a     <main.main_Show+23>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555213` and is now `0x55555555521a`. The instruction is 7 bytes long (`48 8d 3d f6 2d 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 82, line 142: `mov eax, 2`

*2 numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555521a <main.main_Show+23>:    mov    eax,0x2
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x0                0                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2dc6c0           3000000                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555521f     <main.main_Show+28>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `2` into `eax`. That fills 4 bytes. Before, `eax` held `0x44225`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x44225` and is now `0x2`. `rip` was `0x55555555521a` and is now `0x55555555521f`. The instruction is 5 bytes long (`b8 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 82, line 143: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555521f <main.main_Show+28>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077               * r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe680     140737488348800        r13 0xf4372            1000306                fs     0x0                0
* rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555224     <main.main_Show+33>   gs_base 0x0                0
* r8  0x29               41                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x6e6f, 0x2065, 0x7962, 0x6f20, 0x656e, 0x3120, 0x3430, 0x3538}, v8_half = {0x6e6f, 0x2065, 0x7962, 0x6f20, 0x656e, 0x3120, 0x3430, 0x3538}, v4_float = {0x20656e6f, 0x6f207962, 0x3120656e, 0x35383430}, v2_double = {0x6f20796220656e6f, 0x353834303120656e}, v16_int8 = {0x6f, 0x6e, 0x65, 0x20, 0x62, 0x79, 0x20, 0x6f, 0x6e, 0x65, 0x20, 0x31, 0x30, 0x34, 0x38, 0x35}, v8_int16 = {0x6e6f, 0x2065, 0x7962, 0x6f20, 0x656e, 0x3120, 0x3430, 0x3538}, v4_int32 = {0x20656e6f, 0x6f207962, 0x3120656e, 0x35383430}, v2_int64 = {0x6f20796220656e6f, 0x353834303120656e}, uint128 = 0x353834303120656e6f20796220656e6f}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x2065, 0x3031, 0x3834, 0x3735, 0x2c36, 0x6620, 0x756f, 0x2072}, v8_half = {0x2065, 0x3031, 0x3834, 0x3735, 0x2c36, 0x6620, 0x756f, 0x2072}, v4_float = {0x30312065, 0x37353834, 0x66202c36, 0x2072756f}, v2_double = {0x3735383430312065, 0x2072756f66202c36}, v16_int8 = {0x65, 0x20, 0x31, 0x30, 0x34, 0x38, 0x35, 0x37, 0x36, 0x2c, 0x20, 0x66, 0x6f, 0x75, 0x72, 0x20}, v8_int16 = {0x2065, 0x3031, 0x3834, 0x3735, 0x2c36, 0x6620, 0x756f, 0x2072}, v4_int32 = {0x30312065, 0x37353834, 0x66202c36, 0x2072756f}, v2_int64 = {0x3735383430312065, 0x2072756f66202c36}, uint128 = 0x2072756f66202c363735383430312065}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0xff00, 0x0, 0x0, 0x0}, v2_double = {0xff00, 0x0}, v16_int8 = {0x0, 0xff, 0x0 <repeats 14 times>}, v8_int16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0xff00, 0x0, 0x0, 0x0}, v2_int64 = {0xff00, 0x0}, uint128 = 0xff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff00}, v8_half = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff00}, v4_float = {0xff00, 0x0, 0x0, 0xff000000}, v2_double = {0xff00, 0xff00000000000000}, v16_int8 = {0x0, 0xff, 0x0 <repeats 13 times>, 0xff}, v8_int16 = {0xff00, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0xff00}, v4_int32 = {0xff00, 0x0, 0x0, 0xff000000}, v2_int64 = {0xff00, 0xff00000000000000}, uint128 = 0xff00000000000000000000000000ff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 41 (in hex `0x29`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x2` and is now `0x29`. `rsi` was `0x2dc6c0` and is now `0x7fffffffe680`. `rdi` was `0x555555558010` and is now `0x7fffffffe650`. `r8` was `0x0` and is now `0x29`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x0` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555521f` and is now `0x555555555224`. The instruction is 5 bytes long (`e8 1c fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 73 of 82, line 144: `lea rdi, [Text_Time]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555224 <main.main_Show+33>:    lea    rdi,[rip+0x2e09]        # 0x555555558034
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe680     140737488348800        r13 0xf4372            1000306                fs     0x0                0
* rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555522b     <main.main_Show+40>   gs_base 0x0                0
  r8  0x29               41                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558034` goes into `rdi`. This is the address of `Text_Time`.
- **Registers:**  `rdi` was `0x7fffffffe650` and is now `0x555555558034`. `rip` was `0x555555555224` and is now `0x55555555522b`. The instruction is 7 bytes long (`48 8d 3d 09 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 82, line 145: `mov esi, r13d`

*load the first time*

```text
(gdb) x/i $rip
=> 0x55555555522b <main.main_Show+40>:    mov    esi,r13d
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0xf4372            1000306                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x55555555522e     <main.main_Show+43>   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `esi`. The number is 1000306 (in hex `0xf4372`). Before, `esi` held `0xffffe680` (with a sign that is -6528). That old number is gone now. `r13d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe680` and is now `0xf4372`. `rip` was `0x55555555522b` and is now `0x55555555522e`. The instruction is 3 bytes long (`44 89 ee`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 82, line 146: `mov edx, ebx`

*load the second time*

```text
(gdb) x/i $rip
=> 0x55555555522e <main.main_Show+43>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x29               41                     r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x44225            279077                 r12 0x0                0                      es     0x0                0
  rsi 0xf4372            1000306                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555230     <main.main_Show+45>   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is 279077 (in hex `0x44225`). Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x44225`. `rip` was `0x55555555522e` and is now `0x555555555230`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 82, line 147: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555230 <main.main_Show+45>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x44225            279077                 r12 0x0                0                      es     0x0                0
  rsi 0xf4372            1000306                r13 0xf4372            1000306                fs     0x0                0
  rdi 0x555555558034     93824992247860         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555232     <main.main_Show+47>   gs_base 0x0                0
  r8  0x29               41                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 41 (in hex `0x29`).
- **Registers:**  `rax` was `0x29` and is now `0x0`. `rip` was `0x555555555230` and is now `0x555555555232`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 82, line 148: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555232 <main.main_Show+47>:    call   0x555555555040 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555237
(gdb) continue
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077               * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe681     140737488348801        r13 0xf4372            1000306                fs     0x0                0
* rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555237     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
(gdb) info registers xmm1
xmm1           {v8_bfloat16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v8_half = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_float = {0x0, 0x0, 0x0, 0x0}, v2_double = {0x0, 0x0}, v16_int8 = {0x0 <repeats 16 times>}, v8_int16 = {0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}, v4_int32 = {0x0, 0x0, 0x0, 0x0}, v2_int64 = {0x0, 0x0}, uint128 = 0x0}
(gdb) info registers xmm2
xmm2           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
(gdb) info registers xmm3
xmm3           {v8_bfloat16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v8_half = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_float = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_double = {0xffffffffffffff00, 0xffffffffffffffff}, v16_int8 = {0x0, 0xff <repeats 15 times>}, v8_int16 = {0xff00, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff, 0xffff}, v4_int32 = {0xffffff00, 0xffffffff, 0xffffffff, 0xffffffff}, v2_int64 = {0xffffffffffffff00, 0xffffffffffffffff}, uint128 = 0xffffffffffffffffffffffffffffff00}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rdx` was `0x44225` and is now `0x0`. `rsi` was `0xf4372` and is now `0x7fffffffe681`. `rdi` was `0x555555558034` and is now `0x7fffffffe650`. `r8` was `0x29` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555232` and is now `0x555555555237`. The instruction is 5 bytes long (`e8 09 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 78 of 82, line 150: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555237 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe681     140737488348801        r13 0xf4372            1000306                fs     0x0                0
  rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe830     0x7fffffffe830       * rip    0x555555555239     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe830:    0x0000000000000001    0x00007fffffffe978
0x7fffffffe840:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
(gdb) x/60xb 0x555555558010
0x555555558010:    0x6f    0x6e    0x65    0x20    0x62    0x79    0x20    0x6f
0x555555558018:    0x6e    0x65    0x20    0x25    0x2e    0x30    0x66    0x2c
0x555555558020:    0x20    0x66    0x6f    0x75    0x72    0x20    0x61    0x74
0x555555558028:    0x20    0x6f    0x6e    0x63    0x65    0x20    0x25    0x2e
0x555555558030:    0x30    0x66    0x0a    0x00    0x63    0x6c    0x6f    0x63
0x555555558038:    0x6b    0x20    0x74    0x69    0x63    0x6b    0x73    0x3a
0x555555558040:    0x20    0x25    0x64    0x20    0x61    0x6e    0x64    0x20
0x555555558048:    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555237` and is now `0x555555555239`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 78 of the 82 steps of `race`.** You find all of them in the extra book [44-sse.pdf](../textbook/steps/44-sse.pdf).

The other steps follow in [Week 62a](../WEEK062/WEEK062a.md).

---

## More Programs

The extra book [44-sse.pdf](../textbook/steps/44-sse.pdf) shows the steps of the other programs of this chapter, too: `broken` (2), `dot` (12), `fixed` (12), `highest4` (15), `order` (13), `sparks` (262).

[Back to Week 61](WEEK061.md)
