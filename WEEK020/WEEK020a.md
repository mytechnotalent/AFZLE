# Week 20a: Every Line and Every Step in GDB

This is the second notebook of [Week 20](WEEK020.md), *Numbers Below Zero: Two's Complement, movsx and movzx*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `twins.asm`: the source code

```nasm
;
; FILE: twins.asm
;
; DESCRIPTION:
; Shows that one row of bits can be two numbers.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Text:
  db        "%08X  without sign %u  with sign %d", 10, 0        ; line for one number

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the same bits with and without a sign.
;
; @details The register does not know which one is meant.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
.main_Five:
  mov       ebx, 5                                              ; load 5
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the bits
  mov       edx, ebx                                            ; load them again
  mov       ecx, ebx                                            ; and once more
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Negative:
  neg       ebx                                                 ; turn 5 into -5
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the bits
  mov       edx, ebx                                            ; load them again
  mov       ecx, ebx                                            ; and once more
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Smallest:
  mov       ebx, 0x80000000                                     ; load only the highest bit
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the bits
  mov       edx, ebx                                            ; load them again
  mov       ecx, ebx                                            ; and once more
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
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 24       | `db "%08X without sign %u with sign %d", 10, 0`           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `main:`                                                   | The function `main` begins here. What it does: Shows the same bits with and without a sign. |
| 41       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 42       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `.main_Five:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Five`. |
| 44       | `mov ebx, 5`                                              | It puts the number 5 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 45       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 46       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 47       | `mov edx, ebx`                                            | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 48       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 49       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 50       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 51       | `.main_Negative:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Negative`. |
| 52       | `neg ebx`                                                 | It turns the sign of `ebx` around: 5 becomes -5, and -5 becomes 5. Writing to `ebx` sets the upper half of `rbx` to 0. CF becomes 1 if the number was not 0, ZF if the result is 0, and SF if it is below 0. |
| 53       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 55       | `mov edx, ebx`                                            | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 56       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `.main_Smallest:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Smallest`. |
| 60       | `mov ebx, 0x80000000`                                     | It puts the number `0x80000000` (2147483648) into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 61       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 62       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 63       | `mov edx, ebx`                                            | It copies the number in `ebx` into `edx`. `ebx` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 64       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 65       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 66       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 67       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 70       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 76       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `twins` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK020
$ nasm -f elf64 twins.asm
$ gcc twins.o -o twins
$ gdb -q ./twins
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 20 twins
```

#### Step 1 of 25, line 42: `push rbx`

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
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555141     <main.main_Five>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 25, line 44: `mov ebx, 5`

*load 5*

```text
(gdb) x/i $rip
=> 0x555555555141 <main.main_Five>:    mov    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555146     <main.main_Five+5>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x5`. `rip` was `0x555555555141` and is now `0x555555555146`. The instruction is 5 bytes long (`bb 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 25, line 45: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555146 <main.main_Five+5>:    lea    rdi,[rip+0x2ec3]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514d     <main.main_Five+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555146` and is now `0x55555555514d`. The instruction is 7 bytes long (`48 8d 3d c3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 25, line 46: `mov esi, ebx`

*load the bits*

```text
(gdb) x/i $rip
=> 0x55555555514d <main.main_Five+12>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514f     <main.main_Five+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `5`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x5`. `rip` was `0x55555555514d` and is now `0x55555555514f`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 25, line 47: `mov edx, ebx`

*load them again*

```text
(gdb) x/i $rip
=> 0x55555555514f <main.main_Five+14>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555151     <main.main_Five+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `5`. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x5`. `rip` was `0x55555555514f` and is now `0x555555555151`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 25, line 48: `mov ecx, ebx`

*and once more*

```text
(gdb) x/i $rip
=> 0x555555555151 <main.main_Five+16>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
* rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555153     <main.main_Five+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `5`. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x5`. `rip` was `0x555555555151` and is now `0x555555555153`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 25, line 49: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Five+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x5                5                      r10 0x0                0                      ss     0x2b               43
  rcx 0x5                5                      r11 0x203              515                    ds     0x0                0
  rdx 0x5                5                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555155     <main.main_Five+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 25, line 50: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555155 <main.main_Five+20>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555515a
(gdb) continue
(gdb) info registers
* rax 0x26               38                   * r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515a     <main.main_Negative>   gs_base 0x0                0
* r8  0x26               38                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 38 (in hex `0x26`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x26`. `rcx` was `0x5` and is now `0x0`. `rdx` was `0x5` and is now `0x0`. `rsi` was `0x5` and is now `0x7fffffffe810`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x26`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555155` and is now `0x55555555515a`. The instruction is 5 bytes long (`e8 d6 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 9 of 25, line 52: `neg ebx`

*turn 5 into -5*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Negative>:    neg    ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
* rbx 0xfffffffb         4294967291             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515c     <main.main_Negative…   gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It turns the sign around: 0 − 5 = -5.
- **Registers:**  `rbx` was `0x5` and is now `0xfffffffb`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`f7 db`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because the number was not 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** **`ZF=0`** **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 25, line 53: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Negative+2>:    lea    rdi,[rip+0x2ead]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0xfffffffb         4294967291             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555163     <main.main_Negative…   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558010`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`48 8d 3d ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 25, line 54: `mov esi, ebx`

*load the bits*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Negative+9>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0xfffffffb         4294967291             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555165     <main.main_Negative…   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0xfffffffb` (with a sign that is -5). Before, `esi` held `0xffffe810` (with a sign that is -6128). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0xfffffffb`. `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 25, line 55: `mov edx, ebx`

*load them again*

```text
(gdb) x/i $rip
=> 0x555555555165 <main.main_Negative+11>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0xfffffffb         4294967291             r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xfffffffb         4294967291             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555167     <main.main_Negative…   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0xfffffffb` (with a sign that is -5). Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xfffffffb`. `rip` was `0x555555555165` and is now `0x555555555167`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 25, line 56: `mov ecx, ebx`

*and once more*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Negative+13>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x26               38                     r9  0x0                0                      cs     0x33               51
  rbx 0xfffffffb         4294967291             r10 0x1010             4112                   ss     0x2b               43
* rcx 0xfffffffb         4294967291             r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xfffffffb         4294967291             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main.main_Negative…   gs_base 0x0                0
  r8  0x26               38                     eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0xfffffffb` (with a sign that is -5). Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0xfffffffb`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 25, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Negative+15>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0xfffffffb         4294967291             r10 0x1010             4112                   ss     0x2b               43
  rcx 0xfffffffb         4294967291             r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xfffffffb         4294967291             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Negative…   gs_base 0x0                0
  r8  0x26               38                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 38 (in hex `0x26`).
- **Registers:**  `rax` was `0x26` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 25, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Negative+17>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555170
(gdb) continue
(gdb) info registers
* rax 0x30               48                   * r9  0x1                1                      cs     0x33               51
  rbx 0xfffffffb         4294967291           * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555170     <main.main_Smallest>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 48 (in hex `0x30`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x30`. `rcx` was `0xfffffffb` and is now `0x0`. `rdx` was `0xfffffffb` and is now `0x0`. `rsi` was `0xfffffffb` and is now `0x7fffffffe811`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `r8` was `0x26` and is now `0x0`. `r9` was `0x0` and is now `0x1`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516b` and is now `0x555555555170`. The instruction is 5 bytes long (`e8 c0 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 25, line 60: `mov ebx, 0x80000000`

*load only the highest bit*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Smallest>:    mov    ebx,0x80000000
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
* rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555175     <main.main_Smallest…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0x80000000` into `ebx`. That fills 4 bytes. Before, `ebx` held `0xfffffffb` (with a sign that is -5). That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0xfffffffb` and is now `0x80000000`. `rip` was `0x555555555170` and is now `0x555555555175`. The instruction is 5 bytes long (`bb 00 00 00 80`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 25, line 61: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Smallest+5>:    lea    rdi,[rip+0x2e94]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517c     <main.main_Smallest…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558010`. `rip` was `0x555555555175` and is now `0x55555555517c`. The instruction is 7 bytes long (`48 8d 3d 94 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 25, line 62: `mov esi, ebx`

*load the bits*

```text
(gdb) x/i $rip
=> 0x55555555517c <main.main_Smallest+12>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x80000000         2147483648             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517e     <main.main_Smallest…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0x80000000`. Before, `esi` held `0xffffe811` (with a sign that is -6127). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe811` and is now `0x80000000`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 25, line 63: `mov edx, ebx`

*load them again*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Smallest+14>:    mov    edx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x80000000         2147483648             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x80000000         2147483648             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555180     <main.main_Smallest…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edx`. The number is `0x80000000`. Before, `edx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x80000000`. `rip` was `0x55555555517e` and is now `0x555555555180`. The instruction is 2 bytes long (`89 da`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 25, line 64: `mov ecx, ebx`

*and once more*

```text
(gdb) x/i $rip
=> 0x555555555180 <main.main_Smallest+16>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x30               48                     r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
* rcx 0x80000000         2147483648             r11 0x0                0                      ds     0x0                0
  rdx 0x80000000         2147483648             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x80000000         2147483648             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555182     <main.main_Smallest…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `0x80000000`. Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x80000000`. `rip` was `0x555555555180` and is now `0x555555555182`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 25, line 65: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555182 <main.main_Smallest+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
  rcx 0x80000000         2147483648             r11 0x0                0                      ds     0x0                0
  rdx 0x80000000         2147483648             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x80000000         2147483648             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main.main_Smallest…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 48 (in hex `0x30`).
- **Registers:**  `rax` was `0x30` and is now `0x0`. `rip` was `0x555555555182` and is now `0x555555555184`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 25, line 66: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Smallest+20>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555189
(gdb) continue
(gdb) info registers
* rax 0x39               57                     r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 57 (in hex `0x39`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x39`. `rcx` was `0x80000000` and is now `0x0`. `rdx` was `0x80000000` and is now `0x0`. `rsi` was `0x80000000` and is now `0x7fffffffe811`. `rdi` was `0x555555558010` and is now `0x7fffffffe7e0`. `rip` was `0x555555555184` and is now `0x555555555189`. The instruction is 5 bytes long (`e8 a7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 23 of 25, line 68: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555189 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x80000000         2147483648             r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 57 (in hex `0x39`).
- **Registers:**  `rax` was `0x39` and is now `0x0`. `rip` was `0x555555555189` and is now `0x55555555518b`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 25, line 69: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555518b <main.main_Pop_Registers+2>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555518c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x80000000` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555518b` and is now `0x55555555518c`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 25, line 70: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555518c <main.main_Pop_Registers+3>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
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
0x7fffffffea00:    0x0000000000000000    0x560f286c7f2839dc
(gdb) x/37xb 0x555555558010
0x555555558010:    0x25    0x30    0x38    0x58    0x20    0x20    0x77    0x69
0x555555558018:    0x74    0x68    0x6f    0x75    0x74    0x20    0x73    0x69
0x555555558020:    0x67    0x6e    0x20    0x25    0x75    0x20    0x20    0x77
0x555555558028:    0x69    0x74    0x68    0x20    0x73    0x69    0x67    0x6e
0x555555558030:    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555518c` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `widen.asm`: the source code

```nasm
;
; FILE: widen.asm
;
; DESCRIPTION:
; Moves a small number into a large register in two ways.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen

global main                                                     ; let the linker see main

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Small:
  db        -5                                                  ; one byte with the bits FB
Text_Zero:
  db        "movzx  %08X  %d", 10, 0                            ; line for zeros
Text_Sign:
  db        "movsx  %08X  %d", 10, 0                            ; line for the sign

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Fills the upper bits with zeros, and then with the sign.
;
; @details Only movsx keeps the value of a number below zero.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
.main_Zero:
  lea       rdi, [Text_Zero]                                    ; load address of the line
  movzx     esi, byte [Small]                                   ; fill up with zeros
  mov       edx, esi                                            ; copy it
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Sign:
  lea       rdi, [Text_Sign]                                    ; load address of the line
  movsx     esi, byte [Small]                                   ; fill up with the sign
  mov       edx, esi                                            ; copy it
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
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Small:`                                                  | A name for the memory that follows. In the code, `Small` is the address of its first byte, and `[Small]` is what lies there. |
| 24       | `db -5`                                                   | It writes a number into memory. `db` means 1 byte for each number. |
| 25       | `Text_Zero:`                                              | A name for the memory that follows. In the code, `Text_Zero` is the address of its first byte, and `[Text_Zero]` is what lies there. |
| 26       | `db "movzx %08X %d", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Sign:`                                              | A name for the memory that follows. In the code, `Text_Sign` is the address of its first byte, and `[Text_Sign]` is what lies there. |
| 28       | `db "movsx %08X %d", 10, 0`                               | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 44       | `main:`                                                   | The function `main` begins here. What it does: Fills the upper bits with zeros, and then with the sign. |
| 45       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 46       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 47       | `.main_Zero:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Zero`. |
| 48       | `lea rdi, [Text_Zero]`                                    | It works out the address of `Text_Zero` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `movzx esi, byte [Small]`                                 | It copies the number in memory at the place that is called `Small` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 50       | `mov edx, esi`                                            | It copies the number in `esi` into `edx`. `esi` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 51       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 52       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 53       | `.main_Sign:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Sign`. |
| 54       | `lea rdi, [Text_Sign]`                                    | It works out the address of `Text_Sign` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `movsx esi, byte [Small]`                                 | It copies the number in memory at the place that is called `Small` (1 byte) into the larger register `esi`. The new upper bits become copies of the sign bit, so a number below zero stays the same number. No flag changes. |
| 56       | `mov edx, esi`                                            | It copies the number in `esi` into `edx`. `esi` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 60       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 61       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 62       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 68       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `widen` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK020
$ nasm -f elf64 widen.asm
$ gcc widen.o -o widen
$ gdb -q ./widen
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 20 widen
```

#### Step 1 of 14, line 46: `sub rsp, 8`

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
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555144     <main.main_Zero>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555144`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 14, line 48: `lea rdi, [Text_Zero]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555144 <main.main_Zero>:    lea    rdi,[rip+0x2ec6]        # 0x555555558011
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555514b     <main.main_Zero+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558011` goes into `rdi`. This is the address of `Text_Zero`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558011`. `rip` was `0x555555555144` and is now `0x55555555514b`. The instruction is 7 bytes long (`48 8d 3d c6 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 14, line 49: `movzx esi, byte [Small]`

*fill up with zeros*

```text
(gdb) x/i $rip
=> 0x55555555514b <main.main_Zero+7>:    movzx  esi,BYTE PTR [rip+0x2ebe]        # 0x555555558010
(gdb) x/1xb 0x555555558010
0x555555558010:    0xfb
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xfb               251                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555152     <main.main_Zero+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558010
0x555555558010:    0xfb
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Small`. It takes the small number `0xfb` (with a sign that is -5) from the memory at `[Small]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 251 (in hex `0xfb`).
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0xfb`. `rip` was `0x55555555514b` and is now `0x555555555152`. The instruction is 7 bytes long (`0f b6 35 be 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Small`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 4 of 14, line 50: `mov edx, esi`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555555152 <main.main_Zero+14>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0xfb               251                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfb               251                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555154     <main.main_Zero+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is 251 (in hex `0xfb`). Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0xfb`. `rip` was `0x555555555152` and is now `0x555555555154`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 14, line 51: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555154 <main.main_Zero+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0xfb               251                    r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfb               251                    r13 0x1                1                      fs     0x0                0
  rdi 0x555555558011     93824992247825         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555156     <main.main_Zero+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555154` and is now `0x555555555156`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 14, line 52: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555156 <main.main_Zero+18>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555515b
(gdb) continue
(gdb) info registers
* rax 0x15               21                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555515b     <main.main_Sign>    gs_base 0x0                0
* r8  0x15               21                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 21 (in hex `0x15`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x15`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0xfb` and is now `0x0`. `rsi` was `0xfb` and is now `0x7fffffffe810`. `rdi` was `0x555555558011` and is now `0x7fffffffe7e0`. `r8` was `0x7ffff7e12680` and is now `0x15`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555156` and is now `0x55555555515b`. The instruction is 5 bytes long (`e8 d5 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 7 of 14, line 54: `lea rdi, [Text_Sign]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555515b <main.main_Sign>:    lea    rdi,[rip+0x2ec0]        # 0x555555558022
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe810     140737488349200        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555162     <main.main_Sign+7>   gs_base 0x0                0
  r8  0x15               21                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558022` goes into `rdi`. This is the address of `Text_Sign`.
- **Registers:**  `rdi` was `0x7fffffffe7e0` and is now `0x555555558022`. `rip` was `0x55555555515b` and is now `0x555555555162`. The instruction is 7 bytes long (`48 8d 3d c0 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 14, line 55: `movsx esi, byte [Small]`

*fill up with the sign*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Sign+7>:    movsx  esi,BYTE PTR [rip+0x2ea7]        # 0x555555558010
(gdb) x/1xb 0x555555558010
0x555555558010:    0xfb
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555169     <main.main_Sign+14>   gs_base 0x0                0
  r8  0x15               21                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/1xb 0x555555558010
0x555555558010:    0xfb
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. NASM already knew how far the data is away from this instruction, so the address is ready: `0x555555558010`. That is the place that we call `Small`. It takes the small number `0xfb` (with a sign that is -5) from the memory at `[Small]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with copies of the sign bit, which is 1. So the value with its sign stays the same: -5. The result is `0xfffffffb` (with a sign that is -5).
- **Registers:**  `rsi` was `0x7fffffffe810` and is now `0xfffffffb`. `rip` was `0x555555555162` and is now `0x555555555169`. The instruction is 7 bytes long (`0f be 35 a7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Small`): `fb`. The lowest byte stands first. Reading does not change them.

#### Step 9 of 14, line 56: `mov edx, esi`

*copy it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Sign+14>:    mov    edx,esi
(gdb) stepi
(gdb) info registers
  rax 0x15               21                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0xfffffffb         4294967291             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516b     <main.main_Sign+16>   gs_base 0x0                0
  r8  0x15               21                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `edx`. The number is `0xfffffffb` (with a sign that is -5). Before, `edx` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0xfffffffb`. `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`89 f2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 14, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Sign+16>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0xfffffffb         4294967291             r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0xfffffffb         4294967291             r13 0x1                1                      fs     0x0                0
  rdi 0x555555558022     93824992247842         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555516d     <main.main_Sign+18>   gs_base 0x0                0
  r8  0x15               21                     eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 21 (in hex `0x15`).
- **Registers:**  `rax` was `0x15` and is now `0x0`. `rip` was `0x55555555516b` and is now `0x55555555516d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 14, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516d <main.main_Sign+18>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555172
(gdb) continue
(gdb) info registers
* rax 0x14               20                   * r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555172     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 20 (in hex `0x14`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x14`. `rdx` was `0xfffffffb` and is now `0x0`. `rsi` was `0xfffffffb` and is now `0x7fffffffe811`. `rdi` was `0x555555558022` and is now `0x7fffffffe7e0`. `r8` was `0x15` and is now `0x0`. `r9` was `0x0` and is now `0x1`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x55555555516d` and is now `0x555555555172`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 14, line 60: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555174     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 20 (in hex `0x14`).
- **Registers:**  `rax` was `0x14` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 14, line 61: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe811     140737488349201        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7e0     140737488349152        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x555555555178     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c0`. The processor calculates 0x7fffffffe9c0 + 8 = 0x7fffffffe9c8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x555555555174` and is now `0x555555555178`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 14 of 14, line 62: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555178 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x1                1                      cs     0x33               51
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
0x7fffffffea00:    0x0000000000000000    0xec6a98d87bb54f52
(gdb) x/35xb 0x555555558010
0x555555558010:    0xfb    0x6d    0x6f    0x76    0x7a    0x78    0x20    0x20
0x555555558018:    0x25    0x30    0x38    0x58    0x20    0x20    0x25    0x64
0x555555558020:    0x0a    0x00    0x6d    0x6f    0x76    0x73    0x78    0x20
0x555555558028:    0x20    0x25    0x30    0x38    0x58    0x20    0x20    0x25
0x555555558030:    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x555555555178` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## More Programs

The extra book [16-negative.pdf](../textbook/steps/16-negative.pdf) shows the steps of the other programs of this chapter, too: `bounce` (9), `broken` (5), `fixed` (5), `gaps` (4), `trace` (7), `warm` (5).

[Back to Week 20](WEEK020.md)
