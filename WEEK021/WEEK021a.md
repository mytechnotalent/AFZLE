# Week 21a: Every Line and Every Step in GDB

This is the second notebook of [Week 21](WEEK021.md), *Flags: ZF, SF, CF and OF and How They Are Made*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `flags.asm`: the source code

```nasm
;
; FILE: flags.asm
;
; DESCRIPTION:
; Shows four flags after additions of bytes.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

PAIRS                         equ 5                             ; number of additions

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Pairs:
  db        1, 2                                                ; nothing special
  db        200, 100                                            ; too large without a sign
  db        100, 100                                            ; too large with a sign
  db        251, 5                                              ; the result is 0
  db        128, 128                                            ; everything at once
Text_Sum:
  db        "%3d + %3d = %3d", 0                                ; line for the numbers
Text_Flags:
  db        "   CF %d  ZF %d", 0                                ; line for two flags
Text_More:
  db        "  SF %d  OF %d", 10, 0                             ; line for two more

;
; Initialize the .bss section.
; The .bss section contains data that is 0 at the start.
;
section .bss                                                    ; room section
Flags:
  resb      4                                                   ; one byte for each flag

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Adds pairs of bytes and shows the flags.
;
; @details The flags are stored right after the addition, because the next one changes them.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  push      r13                                                 ; push r13 to the stack
  lea       rbx, [Pairs]                                        ; load address of the first pair
  mov       r12d, PAIRS                                         ; load the number of pairs
.main_Add:
  mov       al, [rbx]                                           ; load the first number
  add       al, [rbx+1]                                         ; add the second one
  setc      [Flags]                                             ; store the carry flag
  setz      [Flags+1]                                           ; store the zero flag
  sets      [Flags+2]                                           ; store the sign flag
  seto      [Flags+3]                                           ; store the overflow flag
  movzx     r13d, al                                            ; keep the sum
.main_Show:
  lea       rdi, [Text_Sum]                                     ; load address of the line
  movzx     esi, byte [rbx]                                     ; load the first number
  movzx     edx, byte [rbx+1]                                   ; load the second number
  mov       ecx, r13d                                           ; load the sum
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_Flags]                                   ; load address of the line
  movzx     esi, byte [Flags]                                   ; load the carry flag
  movzx     edx, byte [Flags+1]                                 ; load the zero flag
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  lea       rdi, [Text_More]                                    ; load address of the line
  movzx     esi, byte [Flags+2]                                 ; load the sign flag
  movzx     edx, byte [Flags+3]                                 ; load the overflow flag
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  add       rbx, 2                                              ; go to the next pair
  dec       r12d                                                ; count down
  jnz       .main_Add                                           ; repeat for all pairs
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 18       | `PAIRS equ 5`                                             | It gives a number a name: `PAIRS` means `5` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 24       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 25       | `Pairs:`                                                  | A name for the memory that follows. In the code, `Pairs` is the address of its first byte, and `[Pairs]` is what lies there. |
| 26       | `db 1, 2`                                                 | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 27       | `db 200, 100`                                             | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 28       | `db 100, 100`                                             | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 29       | `db 251, 5`                                               | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 30       | `db 128, 128`                                             | It writes 2 numbers into memory. `db` means 1 byte for each number. |
| 31       | `Text_Sum:`                                               | A name for the memory that follows. In the code, `Text_Sum` is the address of its first byte, and `[Text_Sum]` is what lies there. |
| 32       | `db "%3d + %3d = %3d", 0`                                 | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 33       | `Text_Flags:`                                             | A name for the memory that follows. In the code, `Text_Flags` is the address of its first byte, and `[Text_Flags]` is what lies there. |
| 34       | `db " CF %d ZF %d", 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 0 at the end says: the text ends here. |
| 35       | `Text_More:`                                              | A name for the memory that follows. In the code, `Text_More` is the address of its first byte, and `[Text_More]` is what lies there. |
| 36       | `db " SF %d OF %d", 10, 0`                                | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 42       | `section .bss`                                            | From here on NASM reserves room in the part `.bss`. It holds data that is 0 at the start, and it takes no room in the file. |
| 43       | `Flags:`                                                  | A name for the memory that follows. In the code, `Flags` is the address of its first byte, and `[Flags]` is what lies there. |
| 44       | `resb 4`                                                  | It reserves room in memory: `4` times 1 byte. It is 0 when the program starts. |
| 50       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 60       | `main:`                                                   | The function `main` begins here. What it does: Adds pairs of bytes and shows the flags. |
| 61       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 62       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 63       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 64       | `push r13`                                                | It puts the number in `r13` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 65       | `lea rbx, [Pairs]`                                        | It works out the address of `Pairs` and puts this address into `rbx`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov r12d, PAIRS`                                         | It puts the number `PAIRS` (that is 5) into `r12d`. The old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 67       | `.main_Add:`                                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Add`. |
| 68       | `mov al, [rbx]`                                           | It goes to the memory at the address in `rbx`, reads 1 byte and copies them into `al`. The memory keeps its number. The old number in `al` is gone. No flag changes. |
| 69       | `add al, [rbx+1]`                                         | It adds the number in memory at the address in `rbx` plus 1 to `al` (1 byte). The sum stays in `al`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 70       | `setc [Flags]`                                            | It writes 1 into the memory at the place that is called `Flags` if there was a carry (CF is 1), and 0 if not. No flag changes. |
| 71       | `setz [Flags+1]`                                          | It writes 1 into the memory at the address of `Flags` plus 1 if the result was 0 (ZF is 1), and 0 if not. No flag changes. |
| 72       | `sets [Flags+2]`                                          | It writes 1 into the memory at the address of `Flags` plus 2 if the result was below 0 (SF is 1), and 0 if not. No flag changes. |
| 73       | `seto [Flags+3]`                                          | It writes 1 into the memory at the address of `Flags` plus 3 if the result did not fit with a sign (OF is 1), and 0 if not. No flag changes. |
| 74       | `movzx r13d, al`                                          | It copies the number in `al` (1 byte) into the larger register `r13d`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 75       | `.main_Show:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Show`. |
| 76       | `lea rdi, [Text_Sum]`                                     | It works out the address of `Text_Sum` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 77       | `movzx esi, byte [rbx]`                                   | It copies the number in memory at the address in `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 78       | `movzx edx, byte [rbx+1]`                                 | It copies the number in memory at the address in `rbx` plus 1 (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 79       | `mov ecx, r13d`                                           | It copies the number in `r13d` into `ecx`. `r13d` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 80       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 81       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 82       | `lea rdi, [Text_Flags]`                                   | It works out the address of `Text_Flags` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 83       | `movzx esi, byte [Flags]`                                 | It copies the number in memory at the place that is called `Flags` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 84       | `movzx edx, byte [Flags+1]`                               | It copies the number in memory at the address of `Flags` plus 1 (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 85       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 86       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 87       | `lea rdi, [Text_More]`                                    | It works out the address of `Text_More` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 88       | `movzx esi, byte [Flags+2]`                               | It copies the number in memory at the address of `Flags` plus 2 (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 89       | `movzx edx, byte [Flags+3]`                               | It copies the number in memory at the address of `Flags` plus 3 (1 byte) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 90       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 91       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 92       | `add rbx, 2`                                              | It adds the number 2 to `rbx` (8 bytes). The sum stays in `rbx`. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 93       | `dec r12d`                                                | It subtracts 1 from `r12d` (4 bytes). Writing to `r12d` sets the upper half of `r12` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 94       | `jnz .main_Add`                                           | It asks: was the result something else than 0? The flags know it: yes means ZF is 0. If yes, the program goes on at `.main_Add`. If no, it simply goes on with the next line. |
| 95       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 96       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 97       | `pop r13`                                                 | It takes the top number from the stack and puts it into `r13`, then `rsp` becomes 8 larger. No flag changes. |
| 98       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 99       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 100      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 106      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `flags` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK021
$ nasm -f elf64 flags.asm
$ gcc flags.o -o flags
$ gdb -q ./flags
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 21 flags
```

#### Step 1 of 140, line 62: `push rbx`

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
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 140, line 63: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <main+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555143     <main+3>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 140, line 64: `push r13`

*push r13 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    push   r13
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555145     <main+5>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555145`. The instruction is 2 bytes long (`41 55`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 4 of 140, line 65: `lea rbx, [Pairs]`

*load address of the first pair*

```text
(gdb) x/i $rip
=> 0x555555555145 <main+5>:    lea    rbx,[rip+0x2ec4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514c     <main+12>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rbx`. This is the address of `Pairs`.
- **Registers:**  `rbx` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555145` and is now `0x55555555514c`. The instruction is 7 bytes long (`48 8d 1d c4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 140, line 66: `mov r12d, PAIRS`

*load the number of pairs*

```text
(gdb) x/i $rip
=> 0x55555555514c <main+12>:    mov    r12d,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main.main_Add>     gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It puts the number `5` into `r12d`. That fills 4 bytes. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x5`. `rip` was `0x55555555514c` and is now `0x555555555152`. The instruction is 6 bytes long (`41 bc 05 00 00 00`), so the next one begins 6 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 140, line 68: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) stepi
(gdb) info registers
* rax 0x7ffff7e19d01     140737352146177        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Add+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Pairs`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `1`. Before, `al` held `0xe8` (with a sign that is -24). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x7ffff7e19d01`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Pairs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 7 of 140, line 69: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x02
(gdb) stepi
(gdb) info registers
* rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Add+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558011
0x555555558011:    0x02
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x1` and gets `0x555555558011`. That is the place that we call `Pairs+1`. `al` held `1`. The memory at `[rbx+1]` holds `2`. The processor calculates 1 + 2 = 3 and puts the result into `al`.
- **Registers:**  `rax` was `0x7ffff7e19d01` and is now `0x7ffff7e19d03`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Pairs+1`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 8 of 140, line 70: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Add+5>:    setb   BYTE PTR [rip+0x2ef2]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Add+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is no, so the memory at `[Flags]` becomes 0.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`0f 92 05 f2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558050` (`Text_More+22`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 9 of 140, line 71: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Add+12>:    sete   BYTE PTR [rip+0x2eec]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Add+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so the memory at `[Flags+1]` becomes 0.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`0f 94 05 ec 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558051` (`Text_More+23`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 10 of 140, line 72: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Add+19>:    sets   BYTE PTR [rip+0x2ee6]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Add+26>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`0f 98 05 e6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558052` (`Text_More+24`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 11 of 140, line 73: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Add+26>:    seto   BYTE PTR [rip+0x2ee0]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Add+33>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is no, so the memory at `[Flags+3]` becomes 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`0f 90 05 e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558053` (`Text_More+25`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 12 of 140, line 74: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944      * r13 0x3                3                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Show>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number `3` from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is `3`.
- **Registers:**  `r13` was `0x1` and is now `0x3`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 140, line 76: `lea rdi, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Show>:    lea    rdi,[rip+0x2e9c]        # 0x55555555801a
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x3                3                      fs     0x0                0
* rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801a` goes into `rdi`. This is the address of `Text_Sum`.
- **Registers:**  `rdi` was `0x1` and is now `0x55555555801a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 140, line 77: `movzx esi, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x5                5                      es     0x0                0
* rsi 0x1                1                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Show+10>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558010
0x555555558010:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Pairs`. It takes the small number `1` from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x1`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Pairs`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 15 of 140, line 78: `movzx edx, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558011
0x555555558011:    0x02
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x2                2                      r12 0x5                5                      es     0x0                0
  rsi 0x1                1                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558011
0x555555558011:    0x02
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558010`. It calculates `rbx+0x1` and gets `0x555555558011`. That is the place that we call `Pairs+1`. It takes the small number `2` from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `2`.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x2`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558011` (`Pairs+1`): `02`. The lowest byte stands first. Reading does not change them.

#### Step 16 of 140, line 79: `mov ecx, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19d03     140737352146179        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x5                5                      es     0x0                0
  rsi 0x1                1                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+17>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is `3`. Before, `ecx` held `0x55557dc0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x3`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 140, line 80: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x5                5                      es     0x0                0
  rsi 0x1                1                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Show+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19d03` (with a sign that is -136209149).
- **Registers:**  `rax` was `0x7ffff7e19d03` and is now `0x0`. `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 140, line 81: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                   * r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x6                6                      r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Show+24>   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x1` and is now `0x6`. `rdi` was `0x55555555801a` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 a1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 140, line 82: `lea rdi, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Show+24>:    lea    rdi,[rip+0x2e94]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x6                6                      r13 0x3                3                      fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Show+31>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Flags`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802a`. `rip` was `0x55555555518f` and is now `0x555555555196`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 140, line 83: `movzx esi, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Show+31>:    movzx  esi,BYTE PTR [rip+0x2eb3]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x0                0                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Show+38>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It takes the small number `0` from the memory at `[Flags]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x6` and is now `0x0`. `rip` was `0x555555555196` and is now `0x55555555519d`. The instruction is 7 bytes long (`0f b6 35 b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_More+22`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 21 of 140, line 84: `movzx edx, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Show+38>:    movzx  edx,BYTE PTR [rip+0x2ead]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Show+45>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It takes the small number `0` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x55555555519d` and is now `0x5555555551a4`. The instruction is 7 bytes long (`0f b6 15 ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558051` (`Text_More+23`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 22 of 140, line 85: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Show+45>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main.main_Show+47>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 140, line 86: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Show+47>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824       * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main.main_Show+52>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7d0`. `r8` was `0x20` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`e8 85 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 24 of 140, line 87: `lea rdi, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main.main_Show+52>:    lea    rdi,[rip+0x2e88]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <main.main_Show+59>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_More`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 88 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 140, line 88: `movzx esi, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Show+59>:    movzx  esi,BYTE PTR [rip+0x2e99]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x0                0                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b9     <main.main_Show+66>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b9`. The instruction is 7 bytes long (`0f b6 35 99 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558052` (`Text_More+24`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 26 of 140, line 89: `movzx edx, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Show+66>:    movzx  edx,BYTE PTR [rip+0x2e93]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c0     <main.main_Show+73>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It takes the small number `0` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x5555555551b9` and is now `0x5555555551c0`. The instruction is 7 bytes long (`0f b6 15 93 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558053` (`Text_More+25`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 27 of 140, line 90: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main.main_Show+73>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x0                0                      r13 0x3                3                      fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Show+75>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551c0` and is now `0x5555555551c2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 140, line 91: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Show+75>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558010     93824992247824         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Show+80>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`e8 69 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 29 of 140, line 92: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Show+80>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x5                5                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cb     <main.main_Show+84>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `rbx` held `0x555555558010`. The processor calculates 0x555555558010 + 2 = 0x555555558012 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558010` and is now `0x555555558012`. `rip` was `0x5555555551c7` and is now `0x5555555551cb`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 140, line 93: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Show+84>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Show+87>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `5`. `dec` subtracts 1, and now it holds `4`.
- **Registers:**  `r12` was `0x5` and is now `0x4`. `rip` was `0x5555555551cb` and is now `0x5555555551ce`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `dec` never touches it. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 140, line 94: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Show+87>:    jne    0x555555555152 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main.main_Add>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551ce` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 140, line 68: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558012
0x555555558012:    0xc8
(gdb) stepi
(gdb) info registers
* rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Add+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558012
0x555555558012:    0xc8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Pairs+2`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is `0xc8` (with a sign that is -56). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0xc8`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Pairs+2`): `c8`. The lowest byte stands first. Reading does not change them.

#### Step 33 of 140, line 69: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x64
(gdb) stepi
(gdb) info registers
* rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Add+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558013
0x555555558013:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. It calculates `rbx+0x1` and gets `0x555555558013`. That is the place that we call `Pairs+3`. `al` held `0xc8` (with a sign that is -56). The memory at `[rbx+1]` holds 100 (in hex `0x64`). The processor calculates -56 + 100 = 44 and puts the result into `al`.
- **Registers:**  `rax` was `0xc8` and is now `0x2c`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Pairs+3`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 34 of 140, line 70: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Add+5>:    setb   BYTE PTR [rip+0x2ef2]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Add+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is yes, so the memory at `[Flags]` becomes 1.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`0f 92 05 f2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The bytes at `0x555555558050` (`Text_More+22`) were `00` and are now `01`. The lowest byte stands first.

#### Step 35 of 140, line 71: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Add+12>:    sete   BYTE PTR [rip+0x2eec]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Add+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so the memory at `[Flags+1]` becomes 0.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`0f 94 05 ec 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558051` (`Text_More+23`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 36 of 140, line 72: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Add+19>:    sets   BYTE PTR [rip+0x2ee6]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Add+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is no, so the memory at `[Flags+2]` becomes 0.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`0f 98 05 e6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558052` (`Text_More+24`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 37 of 140, line 73: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Add+26>:    seto   BYTE PTR [rip+0x2ee0]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x3                3                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Add+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is no, so the memory at `[Flags+3]` becomes 0.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`0f 90 05 e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step writes to the bytes at `0x555555558053` (`Text_More+25`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 38 of 140, line 74: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185      * r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number 44 (in hex `0x2c`) from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 44 (in hex `0x2c`).
- **Registers:**  `r13` was `0x3` and is now `0x2c`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 140, line 76: `lea rdi, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Show>:    lea    rdi,[rip+0x2e9c]        # 0x55555555801a
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
* rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801a` goes into `rdi`. This is the address of `Text_Sum`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 140, line 77: `movzx esi, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558012
0x555555558012:    0xc8
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0xc8               200                    r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558012
0x555555558012:    0xc8
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. That is the address: `0x555555558012`. That is the place that we call `Pairs+2`. It takes the small number `0xc8` (with a sign that is -56) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 200 (in hex `0xc8`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0xc8`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558012` (`Pairs+2`): `c8`. The lowest byte stands first. Reading does not change them.

#### Step 41 of 140, line 78: `movzx edx, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x64
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0xc8               200                    r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558013
0x555555558013:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558012`. It calculates `rbx+0x1` and gets `0x555555558013`. That is the place that we call `Pairs+3`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `rdx` was `0x0` and is now `0x64`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Pairs+3`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 42 of 140, line 79: `mov ecx, r13d`

*load the sum*

```text
(gdb) x/i $rip
=> 0x555555555185 <main.main_Show+14>:    mov    ecx,r13d
(gdb) stepi
(gdb) info registers
  rax 0x2c               44                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
* rcx 0x2c               44                     r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0xc8               200                    r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Show+17>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It copies 4 bytes from `r13d` into `ecx`. The number is 44 (in hex `0x2c`). Before, `ecx` held `0`. That old number is gone now. `r13d` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2c`. `rip` was `0x555555555185` and is now `0x555555555188`. The instruction is 3 bytes long (`44 89 e9`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 140, line 80: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Show+17>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x2c               44                     r11 0x0                0                      ds     0x0                0
  rdx 0x64               100                    r12 0x4                4                      es     0x0                0
  rsi 0xc8               200                    r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518a     <main.main_Show+19>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 44 (in hex `0x2c`).
- **Registers:**  `rax` was `0x2c` and is now `0x0`. `rip` was `0x555555555188` and is now `0x55555555518a`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 140, line 81: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518a <main.main_Show+19>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Show+24>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 15 (in hex `0xf`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xf`. `rcx` was `0x2c` and is now `0x0`. `rdx` was `0x64` and is now `0x0`. `rsi` was `0xc8` and is now `0x7fffffffe801`. `rdi` was `0x55555555801a` and is now `0x7fffffffe7d0`. `rip` was `0x55555555518a` and is now `0x55555555518f`. The instruction is 5 bytes long (`e8 a1 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 45 of 140, line 82: `lea rdi, [Text_Flags]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Show+24>:    lea    rdi,[rip+0x2e94]        # 0x55555555802a
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
* rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Show+31>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802a` goes into `rdi`. This is the address of `Text_Flags`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555802a`. `rip` was `0x55555555518f` and is now `0x555555555196`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 140, line 83: `movzx esi, byte [Flags]`

*load the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Show+31>:    movzx  esi,BYTE PTR [rip+0x2eb3]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x1                1                      r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519d     <main.main_Show+38>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It takes the small number `1` from the memory at `[Flags]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `1`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x1`. `rip` was `0x555555555196` and is now `0x55555555519d`. The instruction is 7 bytes long (`0f b6 35 b3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558050` (`Text_More+22`): `01`. The lowest byte stands first. Reading does not change them.

#### Step 47 of 140, line 84: `movzx edx, byte [Flags+1]`

*load the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555519d <main.main_Show+38>:    movzx  edx,BYTE PTR [rip+0x2ead]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xf                15                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x1                1                      r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a4     <main.main_Show+45>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It takes the small number `0` from the memory at `[Flags+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x55555555519d` and is now `0x5555555551a4`. The instruction is 7 bytes long (`0f b6 15 ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558051` (`Text_More+23`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 48 of 140, line 85: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551a4 <main.main_Show+45>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x1                1                      r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555802a     93824992247850         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a6     <main.main_Show+47>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 15 (in hex `0xf`).
- **Registers:**  `rax` was `0xf` and is now `0x0`. `rip` was `0x5555555551a4` and is now `0x5555555551a6`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 140, line 86: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551a6 <main.main_Show+47>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ab     <main.main_Show+52>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x1` and is now `0x7fffffffe801`. `rdi` was `0x55555555802a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551a6` and is now `0x5555555551ab`. The instruction is 5 bytes long (`e8 85 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 50 of 140, line 87: `lea rdi, [Text_More]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x5555555551ab <main.main_Show+52>:    lea    rdi,[rip+0x2e88]        # 0x55555555803a
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
* rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b2     <main.main_Show+59>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555803a` goes into `rdi`. This is the address of `Text_More`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555803a`. `rip` was `0x5555555551ab` and is now `0x5555555551b2`. The instruction is 7 bytes long (`48 8d 3d 88 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 140, line 88: `movzx esi, byte [Flags+2]`

*load the sign flag*

```text
(gdb) x/i $rip
=> 0x5555555551b2 <main.main_Show+59>:    movzx  esi,BYTE PTR [rip+0x2e99]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x0                0                      r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551b9     <main.main_Show+66>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It takes the small number `0` from the memory at `[Flags+2]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x0`. `rip` was `0x5555555551b2` and is now `0x5555555551b9`. The instruction is 7 bytes long (`0f b6 35 99 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558052` (`Text_More+24`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 52 of 140, line 89: `movzx edx, byte [Flags+3]`

*load the overflow flag*

```text
(gdb) x/i $rip
=> 0x5555555551b9 <main.main_Show+66>:    movzx  edx,BYTE PTR [rip+0x2e93]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c0     <main.main_Show+73>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It takes the small number `0` from the memory at `[Flags+3]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is `0`.
- **Registers:**  `rip` was `0x5555555551b9` and is now `0x5555555551c0`. The instruction is 7 bytes long (`0f b6 15 93 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558053` (`Text_More+25`): `00`. The lowest byte stands first. Reading does not change them.

#### Step 53 of 140, line 90: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x5555555551c0 <main.main_Show+73>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x0                0                      r13 0x2c               44                     fs     0x0                0
  rdi 0x55555555803a     93824992247866         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c2     <main.main_Show+75>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 13 (in hex `0xd`).
- **Registers:**  `rax` was `0xd` and is now `0x0`. `rip` was `0x5555555551c0` and is now `0x5555555551c2`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 140, line 91: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x5555555551c2 <main.main_Show+75>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558012     93824992247826         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551c7     <main.main_Show+80>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 13 (in hex `0xd`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xd`. `rsi` was `0x0` and is now `0x7fffffffe801`. `rdi` was `0x55555555803a` and is now `0x7fffffffe7d0`. `rip` was `0x5555555551c2` and is now `0x5555555551c7`. The instruction is 5 bytes long (`e8 69 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 55 of 140, line 92: `add rbx, 2`

*go to the next pair*

```text
(gdb) x/i $rip
=> 0x5555555551c7 <main.main_Show+80>:    add    rbx,0x2
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
* rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551cb     <main.main_Show+84>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `rbx` held `0x555555558012`. The processor calculates 0x555555558012 + 2 = 0x555555558014 and puts the result into `rbx`.
- **Registers:**  `rbx` was `0x555555558012` and is now `0x555555558014`. `rip` was `0x5555555551c7` and is now `0x5555555551cb`. The instruction is 4 bytes long (`48 83 c3 02`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 56 of 140, line 93: `dec r12d`

*count down*

```text
(gdb) x/i $rip
=> 0x5555555551cb <main.main_Show+84>:    dec    r12d
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ce     <main.main_Show+87>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `r12d` held `4`. `dec` subtracts 1, and now it holds `3`.
- **Registers:**  `r12` was `0x4` and is now `0x3`. `rip` was `0x5555555551cb` and is now `0x5555555551ce`. The instruction is 3 bytes long (`41 ff cc`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `dec` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 57 of 140, line 94: `jnz .main_Add`

*repeat for all pairs*

```text
(gdb) x/i $rip
=> 0x5555555551ce <main.main_Show+87>:    jne    0x555555555152 <main.main_Add>
(gdb) stepi
(gdb) info registers
  rax 0xd                13                     r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555152     <main.main_Add>     gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the numbers were different (the result was not 0)? That is so when ZF is 0. Right now `ZF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Add`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x5555555551ce` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 140, line 68: `mov al, [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Add>:    mov    al,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x64
(gdb) stepi
(gdb) info registers
* rax 0x64               100                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555154     <main.main_Add+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558014
0x555555558014:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Pairs+4`. It copies 1 byte from the memory at `[rbx]` into `al`. The number is 100 (in hex `0x64`). Before, `al` held 13 (in hex `0xd`). That old number is gone now. The memory at `[rbx]` still holds its number, because `mov` only copies. `al` is only 1 byte of `rax`. The other bytes of `rax` stay as they were.
- **Registers:**  `rax` was `0xd` and is now `0x64`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`8a 03`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Pairs+4`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 59 of 140, line 69: `add al, [rbx+1]`

*add the second one*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Add+2>:    add    al,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x64
(gdb) stepi
(gdb) info registers
* rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555157     <main.main_Add+5>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558015
0x555555558015:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. It calculates `rbx+0x1` and gets `0x555555558015`. That is the place that we call `Pairs+5`. `al` held 100 (in hex `0x64`). The memory at `[rbx+1]` holds 100 (in hex `0x64`). The processor calculates 100 + 100 = -56 and puts the result into `al`.
- **Registers:**  `rax` was `0x64` and is now `0xc8`. `rip` was `0x555555555154` and is now `0x555555555157`. The instruction is 3 bytes long (`02 43 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 1, because with a sign the result did not fit. It was 0 before. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` **`SF=1`** `IF=1` `DF=0` **`OF=1`**
- **Memory:** The step reads the bytes at `0x555555558015` (`Pairs+5`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 60 of 140, line 70: `setc [Flags]`

*store the carry flag*

```text
(gdb) x/i $rip
=> 0x555555555157 <main.main_Add+5>:    setb   BYTE PTR [rip+0x2ef2]        # 0x555555558050
(gdb) x/1xb 0x555555558050
0x555555558050:    0x01
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515e     <main.main_Add+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558050
0x555555558050:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558050`. That is the place that we call `Text_More+22`. It asks the flags: is it true that the first number was below, without a sign? That is so when CF is 1. The answer is no, so the memory at `[Flags]` becomes 0.
- **Registers:**  `rip` was `0x555555555157` and is now `0x55555555515e`. The instruction is 7 bytes long (`0f 92 05 f2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x555555558050` (`Text_More+22`) were `01` and are now `00`. The lowest byte stands first.

#### Step 61 of 140, line 71: `setz [Flags+1]`

*store the zero flag*

```text
(gdb) x/i $rip
=> 0x55555555515e <main.main_Add+12>:    sete   BYTE PTR [rip+0x2eec]        # 0x555555558051
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555165     <main.main_Add+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558051
0x555555558051:    0x00
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558051`. That is the place that we call `Text_More+23`. It asks the flags: is it true that both numbers were equal (the result was 0)? That is so when ZF is 1. The answer is no, so the memory at `[Flags+1]` becomes 0.
- **Registers:**  `rip` was `0x55555555515e` and is now `0x555555555165`. The instruction is 7 bytes long (`0f 94 05 ec 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The step writes to the bytes at `0x555555558051` (`Text_More+23`): `00`. The same bytes stood there before, so nothing looks different.

#### Step 62 of 140, line 72: `sets [Flags+2]`

*store the sign flag*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Add+19>:    sets   BYTE PTR [rip+0x2ee6]        # 0x555555558052
(gdb) x/1xb 0x555555558052
0x555555558052:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516c     <main.main_Add+26>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558052
0x555555558052:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558052`. That is the place that we call `Text_More+24`. It asks the flags: is it true that the result was below 0? That is so when SF is 1. The answer is yes, so the memory at `[Flags+2]` becomes 1.
- **Registers:**  `rip` was `0x555555555165` and is now `0x55555555516c`. The instruction is 7 bytes long (`0f 98 05 e6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x555555558052` (`Text_More+24`) were `00` and are now `01`. The lowest byte stands first.

#### Step 63 of 140, line 73: `seto [Flags+3]`

*store the overflow flag*

```text
(gdb) x/i $rip
=> 0x55555555516c <main.main_Add+26>:    seto   BYTE PTR [rip+0x2ee0]        # 0x555555558053
(gdb) x/1xb 0x555555558053
0x555555558053:    0x00
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x2c               44                     fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Add+33>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558053
0x555555558053:    0x01
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558053`. That is the place that we call `Text_More+25`. It asks the flags: is it true that the result did not fit with a sign? That is so when OF is 1. The answer is yes, so the memory at `[Flags+3]` becomes 1.
- **Registers:**  `rip` was `0x55555555516c` and is now `0x555555555173`. The instruction is 7 bytes long (`0f 90 05 e0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** It only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The bytes at `0x555555558053` (`Text_More+25`) were `00` and are now `01`. The lowest byte stands first.

#### Step 64 of 140, line 74: `movzx r13d, al`

*keep the sum*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Add+33>:    movzx  r13d,al
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185      * r13 0xc8               200                    fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Show>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** It takes the small number `0xc8` (with a sign that is -56) from `al` (1 byte) and puts it into the larger `r13d` (4 bytes). The new upper bits are filled with 0. The result is 200 (in hex `0xc8`).
- **Registers:**  `r13` was `0x2c` and is now `0xc8`. `rip` was `0x555555555173` and is now `0x555555555177`. The instruction is 4 bytes long (`44 0f b6 e8`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 65 of 140, line 76: `lea rdi, [Text_Sum]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Show>:    lea    rdi,[rip+0x2e9c]        # 0x55555555801a
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0xc8               200                    fs     0x0                0
* rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Show+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801a` goes into `rdi`. This is the address of `Text_Sum`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555801a`. `rip` was `0x555555555177` and is now `0x55555555517e`. The instruction is 7 bytes long (`48 8d 3d 9c 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** This step does not touch the memory.

#### Step 66 of 140, line 77: `movzx esi, byte [rbx]`

*load the first number*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Show+7>:    movzx  esi,BYTE PTR [rbx]
(gdb) x/1xb 0x555555558014
0x555555558014:    0x64
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x3                3                      es     0x0                0
* rsi 0x64               100                    r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555181     <main.main_Show+10>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558014
0x555555558014:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. That is the address: `0x555555558014`. That is the place that we call `Pairs+4`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x64`. `rip` was `0x55555555517e` and is now `0x555555555181`. The instruction is 3 bytes long (`0f b6 33`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x555555558014` (`Pairs+4`): `64`. The lowest byte stands first. Reading does not change them.

#### Step 67 of 140, line 78: `movzx edx, byte [rbx+1]`

*load the second number*

```text
(gdb) x/i $rip
=> 0x555555555181 <main.main_Show+10>:    movzx  edx,BYTE PTR [rbx+0x1]
(gdb) x/1xb 0x555555558015
0x555555558015:    0x64
(gdb) stepi
(gdb) info registers
  rax 0xc8               200                    r9  0x0                0                      cs     0x33               51
  rbx 0x555555558014     93824992247828         r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x64               100                    r12 0x3                3                      es     0x0                0
  rsi 0x64               100                    r13 0xc8               200                    fs     0x0                0
  rdi 0x55555555801a     93824992247834         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555185     <main.main_Show+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10a82            [ SF IF OF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000001    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558015
0x555555558015:    0x64
(gdb) x/58xb 0x555555558010
0x555555558010:    0x01    0x02    0xc8    0x64    0x64    0x64    0xfb    0x05
0x555555558018:    0x80    0x80    0x25    0x33    0x64    0x20    0x2b    0x20
0x555555558020:    0x25    0x33    0x64    0x20    0x3d    0x20    0x25    0x33
0x555555558028:    0x64    0x00    0x20    0x20    0x20    0x43    0x46    0x20
0x555555558030:    0x25    0x64    0x20    0x20    0x5a    0x46    0x20    0x25
0x555555558038:    0x64    0x00    0x20    0x20    0x53    0x46    0x20    0x25
0x555555558040:    0x64    0x20    0x20    0x4f    0x46    0x20    0x25    0x64
0x555555558048:    0x0a    0x00
```

- **What:** First the processor works out the address. `rbx` holds `0x555555558014`. It calculates `rbx+0x1` and gets `0x555555558015`. That is the place that we call `Pairs+5`. It takes the small number 100 (in hex `0x64`) from the memory at `[rbx+1]` (1 byte) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 100 (in hex `0x64`).
- **Registers:**  `rdx` was `0x0` and is now `0x64`. `rip` was `0x555555555181` and is now `0x555555555185`. The instruction is 4 bytes long (`0f b6 53 01`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=1`
- **Memory:** The step reads the bytes at `0x555555558015` (`Pairs+5`): `64`. The lowest byte stands first. Reading does not change them.

**This page shows the steps 1 to 67 of the 140 steps of `flags`.** You find all of them in the extra book [17-flags.pdf](../textbook/steps/17-flags.pdf).

The other steps follow in [Week 22a](../WEEK022/WEEK022a.md).

---

## More Programs

The extra book [17-flags.pdf](../textbook/steps/17-flags.pdf) shows the steps of the other programs of this chapter, too: `answer` (6), `broken` (5), `defeated` (15), `fixed` (5), `gaps` (5), `order` (5).

[Back to Week 21](WEEK021.md)
