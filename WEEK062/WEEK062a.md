# Week 62a: Every Line and Every Step in GDB

This is the second notebook of [Week 62](WEEK062.md), *SSE: Horizontal Sums, Measuring Speed and Data That Fits*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

This page goes on where [Week 61a](../WEEK061/WEEK061a.md) has stopped. There you also find the source code of `race`, and the way into `gdb`.

#### Step 79 of 82, line 151: `pop r13`

*pop r13 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555239 <main.main_Pop_Registers+2>:    pop    r13
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe681     140737488348801      * r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe838     0x7fffffffe838       * rip    0x55555555523b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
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

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r13`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe830` becomes `0x7fffffffe838`.
- **Registers:**  `rsp` was `0x7fffffffe830` and is now `0x7fffffffe838`. `r13` was `0xf4372` and is now `0x1`. `rip` was `0x555555555239` and is now `0x55555555523b`. The instruction is 2 bytes long (`41 5d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe830`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 80 of 82, line 152: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555523b <main.main_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x44225            279077                 r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe681     140737488348801        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe840     0x7fffffffe840       * rip    0x55555555523d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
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

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffe978`. Then `rsp` becomes 8 larger: `0x7fffffffe838` becomes `0x7fffffffe840`.
- **Registers:**  `rsp` was `0x7fffffffe838` and is now `0x7fffffffe840`. `r12` was `0x0` and is now `0x7fffffffe978`. `rip` was `0x55555555523b` and is now `0x55555555523d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe838`. There stood `78 e9 ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 81 of 82, line 153: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555523d <main.main_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe681     140737488348801        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe848     0x7fffffffe848       * rip    0x55555555523e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe848:    0x00007ffff7c2a601    0x00007fffffffe930
0x7fffffffe858:    0x00007fffffffe978    0x00000001f7fc0000
0x7fffffffe868:    0x0000555555555193    0x00007fffffffe8b0
0x7fffffffe878:    0x00007ffff7fe2d46    0x0000000000000000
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

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe840` becomes `0x7fffffffe848`.
- **Registers:**  `rbx` was `0x44225` and is now `0x0`. `rsp` was `0x7fffffffe840` and is now `0x7fffffffe848`. `rip` was `0x55555555523d` and is now `0x55555555523e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe840`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 82 of 82, line 154: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555523e <main.main_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffe978     140737488349560        es     0x0                0
  rsi 0x7fffffffe681     140737488348801        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe650     140737488348752        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffe8f0     0x7fffffffe8f0         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe850     0x7fffffffe850       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe850:    0x00007fffffffe930    0x00007fffffffe978
0x7fffffffe860:    0x00000001f7fc0000    0x0000555555555193
0x7fffffffe870:    0x00007fffffffe8b0    0x00007ffff7fe2d46
0x7fffffffe880:    0x0000000000000000    0x80dabb1baa96edda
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

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe848` and is now `0x7fffffffe850`. `rip` was `0x55555555523e` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe848`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

---

## `bright.asm`: the source code

```nasm
;
; FILE: bright.asm
;
; DESCRIPTION:
; Makes 16 points of a picture brighter.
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
Points:
  db        0, 20, 40, 60, 80, 100, 120, 140                    ; first 8 points
  db        160, 180, 200, 210, 220, 230, 240, 255              ; last 8 points
More:
  times     16 db 50                                            ; add 50 to every point
Form:
  db        "%d ", 0                                            ; one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds 50 to 16 bytes, and stops at 255.
;
; @details paddusb means: add bytes without a sign and saturate.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  movdqa    xmm0, [Points]                                      ; load 16 points at once
  paddusb   xmm0, [More]                                        ; add 50 to each of them
  movdqa    [Points], xmm0                                      ; store 16 points at once
  xor       ebx, ebx                                            ; begin with point 0
.main_Next:
  lea       rax, [Points]                                       ; load address of the points
  lea       rdi, [Form]                                         ; load address of the line
  movzx     esi, byte [rax+rbx]                                 ; load one point
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, 16                                             ; compare with the count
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
| 25       | `Points:`                                                 | A name for the memory that follows. In the code, `Points` is the address of its first byte, and `[Points]` is what lies there. |
| 26       | `db 0, 20, 40, 60, 80, 100, 120, 140`                     | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 27       | `db 160, 180, 200, 210, 220, 230, 240, 255`               | It writes 8 numbers into memory. `db` means 1 byte for each number. |
| 28       | `More:`                                                   | A name for the memory that follows. In the code, `More` is the address of its first byte, and `[More]` is what lies there. |
| 29       | `times 16 db 50`                                          | It writes a number into memory. `db` means 1 byte for each number. `times 16` does it 16 times. |
| 30       | `Form:`                                                   | A name for the memory that follows. In the code, `Form` is the address of its first byte, and `[Form]` is what lies there. |
| 31       | `db "%d ", 0`                                             | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 37       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 47       | `main:`                                                   | The function `main` begins here. What it does: Adds 50 to 16 bytes, and stops at 255. |
| 48       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 49       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 50       | `movdqa xmm0, [Points]`                                   | It copies 16 bytes from the memory at the place that is called `Points` into `xmm0`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 51       | `paddusb xmm0, [More]`                                    | It adds 16 bytes to the 16 bytes in `xmm0`, all at once. A sum above 255 stays at 255. No flag changes. |
| 52       | `movdqa [Points], xmm0`                                   | It copies 16 bytes from `xmm0` into the memory at the place that is called `Points`. The address must be divisible by 16, or the program crashes. No flag changes. |
| 53       | `xor ebx, ebx`                                            | It compares `ebx` with itself, bit by bit. Equal bits give 0, so `ebx` becomes 0. This is the short way to write 0 into a register. Writing to `ebx` sets the upper half of `rbx` to 0. ZF becomes 1. |
| 54       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 55       | `lea rax, [Points]`                                       | It works out the address of `Points` and puts this address into `rax`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `lea rdi, [Form]`                                         | It works out the address of `Form` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `movzx esi, byte [rax+rbx]`                               | It copies the number in memory at the address in `rax` plus `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 58       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 59       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 60       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 61       | `cmp ebx, 16`                                             | It compares the number in `ebx` (4 bytes) with the number 16. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 62       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 63       | `mov edi, 10`                                             | It puts the number 10 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 64       | `call putchar wrt ..plt`                                  | It calls the function `putchar`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `putchar`. When `putchar` is done, its `ret` comes back to the next line. What `putchar` does: writes one letter on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 65       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 66       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 67       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 68       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 74       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `bright` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK062
$ nasm -f elf64 bright.asm
$ gcc bright.o -o bright
$ gdb -q ./bright
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555150 in main ()
(gdb) x/i $rip
=> 0x555555555150 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 62 bright
```

#### Step 1 of 138, line 49: `push rbx`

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
(gdb) x/36xb 0x555555558010
0x555555558010:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x555555558018:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555150` and is now `0x555555555151`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 138, line 50: `movdqa xmm0, [Points]`

*load 16 points at once*

```text
(gdb) x/i $rip
=> 0x555555555151 <main+1>:    movdqa xmm0,XMMWORD PTR [rip+0x2eb7]        # 0x555555558010
(gdb) x/16xb 0x555555558010
0x555555558010:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x555555558018:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555159     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/16xb 0x555555558010
0x555555558010:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x555555558018:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x555555558018:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x1400, 0x3c28, 0x6450, 0x8c78, 0xb4a0, 0xd2c8, 0xe6dc, 0xfff0}, v8_half = {0x1400, 0x3c28, 0x6450, 0x8c78, 0xb4a0, 0xd2c8, 0xe6dc, 0xfff0}, v4_float = {0x3c281400, 0x8c786450, 0xd2c8b4a0, 0xfff0e6dc}, v2_double = {0x8c7864503c281400, 0xfff0e6dcd2c8b4a0}, v16_int8 = {0x0, 0x14, 0x28, 0x3c, 0x50, 0x64, 0x78, 0x8c, 0xa0, 0xb4, 0xc8, 0xd2, 0xdc, 0xe6, 0xf0, 0xff}, v8_int16 = {0x1400, 0x3c28, 0x6450, 0x8c78, 0xb4a0, 0xd2c8, 0xe6dc, 0xfff0}, v4_int32 = {0x3c281400, 0x8c786450, 0xd2c8b4a0, 0xfff0e6dc}, v2_int64 = {0x8c7864503c281400, 0xfff0e6dcd2c8b4a0}, uint128 = 0xfff0e6dcd2c8b4a08c7864503c281400}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Points`. It copies 16 bytes at once from the memory at `[Points]` into `xmm0`. These are the bytes, each as a number from 0 to 255: ` 0 20 40 60 80 100 120 140 160 180 200 210 220 230 240 255` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x555555555151` and is now `0x555555555159`. The instruction is 8 bytes long (`66 0f 6f 05 b7 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Points`): `00 14 28 3c 50 64 78 8c a0 b4 c8 d2 dc e6 f0 ff`. The lowest byte stands first. Reading does not change them.

#### Step 3 of 138, line 51: `paddusb xmm0, [More]`

*add 50 to each of them*

```text
(gdb) x/i $rip
=> 0x555555555159 <main+9>:    paddusb xmm0,XMMWORD PTR [rip+0x2ebf]        # 0x555555558020
(gdb) x/16xb 0x555555558020
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555161     <main+17>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/16xb 0x555555558020
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
(gdb) x/36xb 0x555555558010
0x555555558010:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x555555558018:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v8_half = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_float = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_double = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, v16_int8 = {0x32, 0x46, 0x5a, 0x6e, 0x82, 0x96, 0xaa, 0xbe, 0xd2, 0xe6, 0xfa, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_int16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_int32 = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_int64 = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, uint128 = 0xfffffffffffae6d2beaa96826e5a4632}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558020`. That is the place that we call `More`. It adds 16 pairs of bytes at once. A result above 255 stays at 255. That is what the `us` in the name means: unsigned, with saturation. ` 0 20 40 60 80 100 120 140 160 180 200 210 220 230 240 255 first 50 50 50 50 50 50 50 50 50 50 50 50 50 50 50 50 second 50 70 90 110 130 150 170 190 210 230 250 255 255 255 255 255 result`
- **Registers:**  `rip` was `0x555555555159` and is now `0x555555555161`. The instruction is 8 bytes long (`66 0f dc 05 bf 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`More`): `32 32 32 32 32 32 32 32 32 32 32 32 32 32 32 32`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 138, line 52: `movdqa [Points], xmm0`

*store 16 points at once*

```text
(gdb) x/i $rip
=> 0x555555555161 <main+17>:    movdqa XMMWORD PTR [rip+0x2ea7],xmm0        # 0x555555558010
(gdb) x/16xb 0x555555558010
0x555555558010:    0x00    0x14    0x28    0x3c    0x50    0x64    0x78    0x8c
0x555555558018:    0xa0    0xb4    0xc8    0xd2    0xdc    0xe6    0xf0    0xff
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main+25>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/16xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v8_half = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_float = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_double = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, v16_int8 = {0x32, 0x46, 0x5a, 0x6e, 0x82, 0x96, 0xaa, 0xbe, 0xd2, 0xe6, 0xfa, 0xff, 0xff, 0xff, 0xff, 0xff}, v8_int16 = {0x4632, 0x6e5a, 0x9682, 0xbeaa, 0xe6d2, 0xfffa, 0xffff, 0xffff}, v4_int32 = {0x6e5a4632, 0xbeaa9682, 0xfffae6d2, 0xffffffff}, v2_int64 = {0xbeaa96826e5a4632, 0xfffffffffffae6d2}, uint128 = 0xfffffffffffae6d2beaa96826e5a4632}
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Points`. It copies 16 bytes at once from `xmm0` into the memory at `[Points]`. These are the bytes, each as a number from 0 to 255: ` 50 70 90 110 130 150 170 190 210 230 250 255 255 255 255 255` The `a` in the name means \_aligned\_: an address in memory must be a multiple of 16.
- **Registers:**  `rip` was `0x555555555161` and is now `0x555555555169`. The instruction is 8 bytes long (`66 0f 7f 05 a7 2e 00 00`), so the next one begins 8 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction works with the float registers and leaves the flags alone. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558010` (`Points`) were `00 14 28 3c 50 64 78 8c a0 b4 c8 d2 dc e6 f0 ff` and are now `32 46 5a 6e 82 96 aa be d2 e6 fa ff ff ff ff ff`. The lowest byte stands first.

#### Step 5 of 138, line 53: `xor ebx, ebx`

*begin with point 0*

```text
(gdb) x/i $rip
=> 0x555555555169 <main+25>:    xor    ebx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `ebx`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x32
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558010
0x555555558010:    0x32
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `0`. It calculates `rax+rbx` and gets `0x555555558010`. That is the place that we call `Points`. It takes the small number 50 (in hex `0x32`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 50 (in hex `0x32`).
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x32`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Points`): `32`. The lowest byte stands first. Reading does not change them.

#### Step 9 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557db8     93824992247224         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x32               50                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                    * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
* r8  0x3                3                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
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
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rcx` was `0x555555557db8` and is now `0x0`. `rdx` was `0x7fffffffeb08` and is now `0x0`. `rsi` was `0x32` and is now `0x7fffffffe810`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x3`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 11 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number 16 (in hex `0x10`). Secretly it subtracts: 1 − 16 = -15. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x3                3                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x3` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x46
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x46               70                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x3                3                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558011
0x555555558011:    0x46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `1`. It calculates `rax+rbx` and gets `0x555555558011`. That is the place that we call `Points+1`. It takes the small number 70 (in hex `0x46`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 70 (in hex `0x46`).
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0x46`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Points+1`): `46`. The lowest byte stands first. Reading does not change them.

#### Step 17 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x46               70                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x3                3                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
(gdb) info registers xmm0
xmm0           {v8_bfloat16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v8_half = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_float = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_double = {0x2525252525252525, 0x2525252525252525}, v16_int8 = {0x25 <repeats 16 times>}, v8_int16 = {0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525, 0x2525}, v4_int32 = {0x25252525, 0x25252525, 0x25252525, 0x25252525}, v2_int64 = {0x2525252525252525, 0x2525252525252525}, uint128 = 0x25252525252525252525252525252525}
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x46` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `r8` was `0x3` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number 16 (in hex `0x10`). Secretly it subtracts: 2 − 16 = -14. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x3` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558012
0x555555558012:    0x5a
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x5a               90                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558012
0x555555558012:    0x5a
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `2`. It calculates `rax+rbx` and gets `0x555555558012`. That is the place that we call `Points+2`. It takes the small number 90 (in hex `0x5a`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 90 (in hex `0x5a`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x5a`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Points+2`): `5a`. The lowest byte stands first. Reading does not change them.

#### Step 25 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5a               90                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `3`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x3`. `rsi` was `0x5a` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 27 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number 16 (in hex `0x10`). Secretly it subtracts: 3 − 16 = -13. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x3                3                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x3` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x6e
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x6e               110                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558013
0x555555558013:    0x6e
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `3`. It calculates `rax+rbx` and gets `0x555555558013`. That is the place that we call `Points+3`. It takes the small number 110 (in hex `0x6e`) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 110 (in hex `0x6e`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x6e`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Points+3`): `6e`. The lowest byte stands first. Reading does not change them.

#### Step 33 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x6e               110                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0x6e` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 35 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number 16 (in hex `0x10`). Secretly it subtracts: 4 − 16 = -12. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x82
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x82               130                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558014
0x555555558014:    0x82
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `4`. It calculates `rax+rbx` and gets `0x555555558014`. That is the place that we call `Points+4`. It takes the small number `0x82` (with a sign that is -126) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 130 (in hex `0x82`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x82`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Points+4`): `82`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x82               130                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0x82` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 43 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rbx` was `0x4` and is now `0x5`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number 16 (in hex `0x10`). Secretly it subtracts: 5 − 16 = -11. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x96
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x96               150                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558015
0x555555558015:    0x96
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `5`. It calculates `rax+rbx` and gets `0x555555558015`. That is the place that we call `Points+5`. It takes the small number `0x96` (with a sign that is -106) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 150 (in hex `0x96`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x96`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558015` (`Points+5`): `96`. The lowest byte stands first. Reading does not change them.

#### Step 49 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x96               150                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0x96` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 51 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `5`. `inc` adds 1, and now it holds `6`.
- **Registers:**  `rbx` was `0x5` and is now `0x6`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `6`, with the number 16 (in hex `0x10`). Secretly it subtracts: 6 − 16 = -10. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558016
0x555555558016:    0xaa
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xaa               170                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558016
0x555555558016:    0xaa
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `6`. It calculates `rax+rbx` and gets `0x555555558016`. That is the place that we call `Points+6`. It takes the small number `0xaa` (with a sign that is -86) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 170 (in hex `0xaa`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xaa`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558016` (`Points+6`): `aa`. The lowest byte stands first. Reading does not change them.

#### Step 57 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xaa               170                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x6                6                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xaa` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 59 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `6`. `inc` adds 1, and now it holds `7`.
- **Registers:**  `rbx` was `0x6` and is now `0x7`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `7`, with the number 16 (in hex `0x10`). Secretly it subtracts: 7 − 16 = -9. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558017
0x555555558017:    0xbe
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xbe               190                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558017
0x555555558017:    0xbe
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `7`. It calculates `rax+rbx` and gets `0x555555558017`. That is the place that we call `Points+7`. It takes the small number `0xbe` (with a sign that is -66) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 190 (in hex `0xbe`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xbe`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558017` (`Points+7`): `be`. The lowest byte stands first. Reading does not change them.

#### Step 65 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xbe               190                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x7                7                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xbe` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 67 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `7`. `inc` adds 1, and now it holds `8`.
- **Registers:**  `rbx` was `0x7` and is now `0x8`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `8`, with the number 16 (in hex `0x10`). Secretly it subtracts: 8 − 16 = -8. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 69 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 70 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558018
0x555555558018:    0xd2
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xd2               210                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558018
0x555555558018:    0xd2
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `8`. It calculates `rax+rbx` and gets `0x555555558018`. That is the place that we call `Points+8`. It takes the small number `0xd2` (with a sign that is -46) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 210 (in hex `0xd2`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xd2`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Points+8`): `d2`. The lowest byte stands first. Reading does not change them.

#### Step 73 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xd2               210                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x8                8                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xd2` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 75 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `8`. `inc` adds 1, and now it holds `9`.
- **Registers:**  `rbx` was `0x8` and is now `0x9`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 76 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds `9`, with the number 16 (in hex `0x10`). Secretly it subtracts: 9 − 16 = -7. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x555555558019
0x555555558019:    0xe6
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xe6               230                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558019
0x555555558019:    0xe6
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds `9`. It calculates `rax+rbx` and gets `0x555555558019`. That is the place that we call `Points+9`. It takes the small number `0xe6` (with a sign that is -26) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 230 (in hex `0xe6`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xe6`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558019` (`Points+9`): `e6`. The lowest byte stands first. Reading does not change them.

#### Step 81 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xe6               230                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x9                9                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xe6` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 83 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held `9`. `inc` adds 1, and now it holds 10 (in hex `0xa`).
- **Registers:**  `rbx` was `0x9` and is now `0xa`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 10 (in hex `0xa`), with the number 16 (in hex `0x10`). Secretly it subtracts: 10 − 16 = -6. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 86 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 87 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x55555555801a
0x55555555801a:    0xfa
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xfa               250                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801a
0x55555555801a:    0xfa
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds 10 (in hex `0xa`). It calculates `rax+rbx` and gets `0x55555555801a`. That is the place that we call `Points+10`. It takes the small number `0xfa` (with a sign that is -6) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 250 (in hex `0xfa`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xfa`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801a` (`Points+10`): `fa`. The lowest byte stands first. Reading does not change them.

#### Step 89 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfa               250                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xa                10                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xfa` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 91 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 10 (in hex `0xa`). `inc` adds 1, and now it holds 11 (in hex `0xb`).
- **Registers:**  `rbx` was `0xa` and is now `0xb`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 11 (in hex `0xb`), with the number 16 (in hex `0x10`). Secretly it subtracts: 11 − 16 = -5. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 93 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 94 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x55555555801b
0x55555555801b:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801b
0x55555555801b:    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds 11 (in hex `0xb`). It calculates `rax+rbx` and gets `0x55555555801b`. That is the place that we call `Points+11`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xff`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801b` (`Points+11`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 97 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 98 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xb                11                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xff` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 99 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 11 (in hex `0xb`). `inc` adds 1, and now it holds 12 (in hex `0xc`).
- **Registers:**  `rbx` was `0xb` and is now `0xc`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 100 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 12 (in hex `0xc`), with the number 16 (in hex `0x10`). Secretly it subtracts: 12 − 16 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 101 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 102 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 103 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 104 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x55555555801c
0x55555555801c:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801c
0x55555555801c:    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds 12 (in hex `0xc`). It calculates `rax+rbx` and gets `0x55555555801c`. That is the place that we call `Points+12`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xff`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Points+12`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 105 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 106 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xc                12                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xff` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 107 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 12 (in hex `0xc`). `inc` adds 1, and now it holds 13 (in hex `0xd`).
- **Registers:**  `rbx` was `0xc` and is now `0xd`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 108 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 13 (in hex `0xd`), with the number 16 (in hex `0x10`). Secretly it subtracts: 13 − 16 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 109 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 110 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 111 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 112 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x55555555801d
0x55555555801d:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801d
0x55555555801d:    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds 13 (in hex `0xd`). It calculates `rax+rbx` and gets `0x55555555801d`. That is the place that we call `Points+13`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xff`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801d` (`Points+13`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 113 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 114 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xd                13                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xff` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 115 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 13 (in hex `0xd`). `inc` adds 1, and now it holds 14 (in hex `0xe`).
- **Registers:**  `rbx` was `0xd` and is now `0xe`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 116 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 14 (in hex `0xe`), with the number 16 (in hex `0x10`). Secretly it subtracts: 14 − 16 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 117 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 118 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 119 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 120 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x55555555801e
0x55555555801e:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10283            [ CF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801e
0x55555555801e:    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds 14 (in hex `0xe`). It calculates `rax+rbx` and gets `0x55555555801e`. That is the place that we call `Points+14`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xff`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801e` (`Points+14`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 121 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 122 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xe                14                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xff` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 123 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 14 (in hex `0xe`). `inc` adds 1, and now it holds 15 (in hex `0xf`).
- **Registers:**  `rbx` was `0xe` and is now `0xf`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 124 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 15 (in hex `0xf`), with the number 16 (in hex `0x10`). Secretly it subtracts: 15 − 16 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=1`** `PF=1` `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 125 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555516b`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 126 of 138, line 55: `lea rax, [Points]`

*load address of the points*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Next>:    lea    rax,[rip+0x2e9e]        # 0x555555558010
(gdb) stepi
(gdb) info registers
* rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rax`. This is the address of `Points`.
- **Registers:**  `rax` was `0x4` and is now `0x555555558010`. `rip` was `0x55555555516b` and is now `0x555555555172`. The instruction is 7 bytes long (`48 8d 05 9e 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 127 of 138, line 56: `lea rdi, [Form]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+7>:    lea    rdi,[rip+0x2eb7]        # 0x555555558030
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555179     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558030` goes into `rdi`. This is the address of `Form`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558030`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`48 8d 3d b7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 128 of 138, line 57: `movzx esi, byte [rax+rbx]`

*load one point*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+14>:    movzx  esi,BYTE PTR [rax+rbx*1]
(gdb) x/1xb 0x55555555801f
0x55555555801f:    0xff
(gdb) stepi
(gdb) info registers
  rax 0x555555558010     93824992247824         r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x55555555801f
0x55555555801f:    0xff
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** First the processor works out the address. `rax` holds `0x555555558010` and `rbx` holds 15 (in hex `0xf`). It calculates `rax+rbx` and gets `0x55555555801f`. That is the place that we call `Points+15`. It takes the small number `0xff` (with a sign that is -1) from the memory at `[rax+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 255 (in hex `0xff`).
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0xff`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`0f b6 34 18`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801f` (`Points+15`): `ff`. The lowest byte stands first. Reading does not change them.

#### Step 129 of 138, line 58: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xff               255                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558030     93824992247856         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517f     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0x55558010`.
- **Registers:**  `rax` was `0x555555558010` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 130 of 138, line 59: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Next+20>:    call   0x555555555040 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0xf                15                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `4`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x4`. `rsi` was `0xff` and is now `0x7fffffffe811`. `rdi` was `0x555555558030` and is now `0x7fffffffe7e0`. `rip` was `0x55555555517f` and is now `0x555555555184`. The instruction is 5 bytes long (`e8 bc fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 131 of 138, line 60: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
* rbx 0x10               16                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555186     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10212            [ AF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `ebx` held 15 (in hex `0xf`). `inc` adds 1, and now it holds 16 (in hex `0x10`).
- **Registers:**  `rbx` was `0xf` and is now `0x10`. `rip` was `0x555555555184` and is now `0x555555555186`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** **`AF=1`** **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 132 of 138, line 61: `cmp ebx, 16`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555186 <main.main_Next+27>:    cmp    ebx,0x10
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** `cmp` compares `ebx`, which holds 16 (in hex `0x10`), with the number 16 (in hex `0x10`). Secretly it subtracts: 16 − 16 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555186` and is now `0x555555555189`. The instruction is 3 bytes long (`83 fb 10`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** **`AF=0`** **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 133 of 138, line 62: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Next+30>:    jl     0x55555555516b <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518b     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`7c e0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 134 of 138, line 63: `mov edi, 10`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Next+32>:    mov    edi,0xa
(gdb) stepi
(gdb) info registers
  rax 0x4                4                      r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0xa                10                     r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555190     <main.main_Next+37>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It puts the number 10 (in hex `0xa`) into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7e0` (with a sign that is -6176). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0xa`. `rip` was `0x55555555518b` and is now `0x555555555190`. The instruction is 5 bytes long (`bf 0a 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 135 of 138, line 64: `call putchar wrt ..plt`

*end the line*

```text
(gdb) x/i $rip
=> 0x555555555190 <main.main_Next+37>:    call   0x555555555030 <putchar@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555195
(gdb) continue
(gdb) info registers
* rax 0xa                10                     r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1                1                      ss     0x2b               43
* rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
* rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x55555555904e     93824992251982         r13 0x1                1                      fs     0x0                0
* rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555195     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x206              [ PF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It calls a function that we did not write: `putchar wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 10 (in hex `0xa`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x4` and is now `0xa`. `rcx` was `0x0` and is now `0x7ffff7e14750`. `rdx` was `0x0` and is now `0x7ffff7e14750`. `rsi` was `0x7fffffffe811` and is now `0x55555555904e`. `rdi` was `0xa` and is now `0x7ffff7e13580`. `rip` was `0x555555555190` and is now `0x555555555195`. The instruction is 5 bytes long (`e8 9b fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 136 of 138, line 66: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555195 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x10               16                     r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555904e     93824992251982         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555197     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 10 (in hex `0xa`).
- **Registers:**  `rax` was `0xa` and is now `0x0`. `rip` was `0x555555555195` and is now `0x555555555197`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 137 of 138, line 67: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555197 <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555904e     93824992251982         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555198     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555150    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x10` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555197` and is now `0x555555555198`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 138 of 138, line 68: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x7ffff7e14750     140737352124240        r11 0x0                0                      ds     0x0                0
  rdx 0x7ffff7e14750     140737352124240        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x55555555904e     93824992251982         r13 0x1                1                      fs     0x0                0
  rdi 0x7ffff7e13580     140737352119680        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557db8     93824992247224         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555150
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x6d577163fcbdbedc
(gdb) x/36xb 0x555555558010
0x555555558010:    0x32    0x46    0x5a    0x6e    0x82    0x96    0xaa    0xbe
0x555555558018:    0xd2    0xe6    0xfa    0xff    0xff    0xff    0xff    0xff
0x555555558020:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558028:    0x32    0x32    0x32    0x32    0x32    0x32    0x32    0x32
0x555555558030:    0x25    0x64    0x20    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555198` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

**This page shows the steps 79 to 82 of the 82 steps of `race`.** You find all of them in the extra book [44-sse.pdf](../textbook/steps/44-sse.pdf).

---

## More Programs

The extra book [44-sse.pdf](../textbook/steps/44-sse.pdf) shows the steps of the other programs of this chapter, too: `broken` (2), `dot` (12), `fixed` (12), `highest4` (15), `order` (13), `sparks` (262).

[Back to Week 62](WEEK062.md)
