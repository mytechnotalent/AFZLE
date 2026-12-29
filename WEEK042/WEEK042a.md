# Week 42a: Every Line and Every Step in GDB

This is the second notebook of [Week 42](WEEK042.md), *Recursion: Functions That Call Themselves*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `depth.asm`: the source code

```nasm
;
; FILE: depth.asm
;
; DESCRIPTION:
; Shows the way down and the way up.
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
Text_Down:
  db        "%*sdown %d", 10, 0                                 ; line for the way down
Text_Up:
  db        "%*sup   %d", 10, 0                                 ; line for the way up
Text_Empty:
  db        0                                                   ; a text without letters

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows a line, dives deeper, and shows another line.
;
; @details Everything behind the call waits until all deeper calls are done.
;
; @param   edi  n
; @param   esi  spaces in front of the line
; @retval  None
;
Dive:
.Dive_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, edi                                            ; keep n
  mov       r12d, esi                                           ; keep the number of spaces
.Dive_Down:
  lea       rdx, [Text_Empty]                                   ; load address of the empty text
  mov       ecx, ebx                                            ; load n
  mov       esi, r12d                                           ; load the number of spaces
  lea       rdi, [Text_Down]                                    ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  cmp       ebx, 1                                              ; is this the bottom?
  jle       .Dive_Up                                            ; yes, turn around
.Dive_Deeper:
  lea       edi, [rbx-1]                                        ; load n - 1
  lea       esi, [r12+2]                                        ; two more spaces
  call      Dive                                                ; dive deeper
.Dive_Up:
  lea       rdx, [Text_Empty]                                   ; load address of the empty text
  mov       ecx, ebx                                            ; load n
  mov       esi, r12d                                           ; load the number of spaces
  lea       rdi, [Text_Up]                                      ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.Dive_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Dives three levels deep.
;
; @details The first line begins at the left.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 3                                              ; load the depth
  mov       esi, 0                                              ; no spaces
  call      Dive                                                ; begin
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
| 23       | `Text_Down:`                                              | A name for the memory that follows. In the code, `Text_Down` is the address of its first byte, and `[Text_Down]` is what lies there. |
| 24       | `db "%*sdown %d", 10, 0`                                  | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 25       | `Text_Up:`                                                | A name for the memory that follows. In the code, `Text_Up` is the address of its first byte, and `[Text_Up]` is what lies there. |
| 26       | `db "%*sup %d", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 27       | `Text_Empty:`                                             | A name for the memory that follows. In the code, `Text_Empty` is the address of its first byte, and `[Text_Empty]` is what lies there. |
| 28       | `db 0`                                                    | It writes a number into memory. `db` means 1 byte for each number. |
| 34       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 45       | `Dive:`                                                   | The function `Dive` begins here. What it does: Shows a line, dives deeper, and shows another line. |
| 46       | `.Dive_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Push_Registers`. |
| 47       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 51       | `mov r12d, esi`                                           | It copies the number in `esi` into `r12d`. `esi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 52       | `.Dive_Down:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Down`. |
| 53       | `lea rdx, [Text_Empty]`                                   | It works out the address of `Text_Empty` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 55       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 56       | `lea rdi, [Text_Down]`                                    | It works out the address of `Text_Down` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `cmp ebx, 1`                                              | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 60       | `jle .Dive_Up`                                            | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Dive_Up`. If no, it simply goes on with the next line. |
| 61       | `.Dive_Deeper:`                                           | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Deeper`. |
| 62       | `lea edi, [rbx-1]`                                        | It works out the address in `rbx` minus 1 and puts this address into `edi`. It only calculates: it does not read the memory. No flag changes. |
| 63       | `lea esi, [r12+2]`                                        | It works out the address in `r12` plus 2 and puts this address into `esi`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `call Dive`                                               | It calls the function `Dive`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Dive`. When `Dive` is done, its `ret` comes back to the next line. What `Dive` does: Shows a line, dives deeper, and shows another line. |
| 65       | `.Dive_Up:`                                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Up`. |
| 66       | `lea rdx, [Text_Empty]`                                   | It works out the address of `Text_Empty` and puts this address into `rdx`. It only calculates: it does not read the memory. No flag changes. |
| 67       | `mov ecx, ebx`                                            | It copies the number in `ebx` into `ecx`. `ebx` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 68       | `mov esi, r12d`                                           | It copies the number in `r12d` into `esi`. `r12d` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 69       | `lea rdi, [Text_Up]`                                      | It works out the address of `Text_Up` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 70       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 71       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 72       | `.Dive_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Dive_Pop_Registers`. |
| 73       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 74       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 76       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 86       | `main:`                                                   | The function `main` begins here. What it does: Dives three levels deep. |
| 87       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 88       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 89       | `mov edi, 3`                                              | It puts the number 3 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 90       | `mov esi, 0`                                              | It puts the number 0 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 91       | `call Dive`                                               | It calls the function `Dive`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Dive`. When `Dive` is done, its `ret` comes back to the next line. What `Dive` does: Shows a line, dives deeper, and shows another line. |
| 92       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 93       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 94       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 95       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 101      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `depth` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK042
$ nasm -f elf64 depth.asm
$ gcc depth.o -o depth
$ gdb -q ./depth
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555519a in main ()
(gdb) x/i $rip
=> 0x55555555519a <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 42 depth
```

#### Step 1 of 82, line 88: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x55555555519a <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555519e     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555519a` and is now `0x55555555519e`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 82, line 89: `mov edi, 3`

*load the depth*

```text
(gdb) x/i $rip
=> 0x55555555519e <main+4>:    mov    edi,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a3     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It puts the number `3` into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x3`. `rip` was `0x55555555519e` and is now `0x5555555551a3`. The instruction is 5 bytes long (`bf 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 82, line 90: `mov esi, 0`

*no spaces*

```text
(gdb) x/i $rip
=> 0x5555555551a3 <main+9>:    mov    esi,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551a8     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It puts the number `0` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x0`. `rip` was `0x5555555551a3` and is now `0x5555555551a8`. The instruction is 5 bytes long (`be 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 82, line 91: `call Dive`

*begin*

```text
(gdb) x/i $rip
=> 0x5555555551a8 <main+14>:    call   0x555555555140 <Dive.Dive_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555519a    0x00007fffffffea20
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551ad`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Dive`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x5555555551a8` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `ad 51 55 55 55 55 00 00`. As a number that is `0x5555555551ad`.

#### Step 5 of 82, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Dive.Dive_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 6 of 82, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <Dive.Dive_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555143     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a0` becomes `0x7fffffffe998`. Then the number `0x7fffffffeae8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `e8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeae8`.

#### Step 7 of 82, line 49: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <Dive.Dive_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555147     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe998`. The processor calculates 0x7fffffffe998 − 8 = 0x7fffffffe990 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 82, line 50: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555147 <Dive.Dive_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555149     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `3`. Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x3`. `rip` was `0x555555555147` and is now `0x555555555149`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 82, line 51: `mov r12d, esi`

*keep the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555149 <Dive.Dive_Push_Registers+9>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944      * r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514c     <Dive.Dive_Down>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `0`. Before, `r12d` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeae8` and is now `0x0`. `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 82, line 53: `lea rdx, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Dive.Dive_Down>:    lea    rdx,[rip+0x2ed5]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555153     <Dive.Dive_Down+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdx`. This is the address of `Text_Empty`.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x555555558028`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 15 d5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 82, line 54: `mov ecx, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x555555555153 <Dive.Dive_Down+7>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
* rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Dive.Dive_Down+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `3`. Before, `ecx` held `0x55557dc0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x3`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 82, line 55: `mov esi, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555155 <Dive.Dive_Down+9>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555158     <Dive.Dive_Down+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 82, line 56: `lea rdi, [Text_Down]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555158 <Dive.Dive_Down+12>:    lea    rdi,[rip+0x2eb1]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555515f     <Dive.Dive_Down+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Down`.
- **Registers:**  `rdi` was `0x3` and is now `0x555555558010`. `rip` was `0x555555555158` and is now `0x55555555515f`. The instruction is 7 bytes long (`48 8d 3d b1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 82, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515f <Dive.Dive_Down+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x3                3                      r11 0x203              515                    ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555161     <Dive.Dive_Down+21>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 82, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555161 <Dive.Dive_Down+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555166     <Dive.Dive_Down+26>   gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x555555558028` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e0`. `rdi` was `0x555555558010` and is now `0x7fffffffe7b0`. `r8` was `0x7ffff7e12680` and is now `0x7`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`e8 ca fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 16 of 82, line 59: `cmp ebx, 1`

*is this the bottom?*

```text
(gdb) x/i $rip
=> 0x555555555166 <Dive.Dive_Down+26>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555169     <Dive.Dive_Down+29>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 82, line 60: `jle .Dive_Up`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x555555555169 <Dive.Dive_Down+29>:    jle    0x555555555178 <Dive.Dive_Up>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516b     <Dive.Dive_Deeper>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`7e 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 82, line 62: `lea edi, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x55555555516b <Dive.Dive_Deeper>:    lea    edi,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e0     140737488349152        r13 0x1                1                      fs     0x0                0
* rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555516e     <Dive.Dive_Deeper+3>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `3`. The result `2` goes into `edi`.
- **Registers:**  `rdi` was `0x7fffffffe7b0` and is now `0x2`. `rip` was `0x55555555516b` and is now `0x55555555516e`. The instruction is 3 bytes long (`8d 7b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 82, line 63: `lea esi, [r12+2]`

*two more spaces*

```text
(gdb) x/i $rip
=> 0x55555555516e <Dive.Dive_Deeper+3>:    lea    esi,[r12+0x2]
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555173     <Dive.Dive_Deeper+8>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `0`. The result `2` goes into `esi`.
- **Registers:**  `rsi` was `0x7fffffffe7e0` and is now `0x2`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`41 8d 74 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 82, line 64: `call Dive`

*dive deeper*

```text
(gdb) x/i $rip
=> 0x555555555173 <Dive.Dive_Deeper+8>:    call   0x555555555140 <Dive.Dive_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555178`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Dive`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555173` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `78 51 55 55 55 55 00 00`. As a number that is `0x555555555178`.

#### Step 21 of 82, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Dive.Dive_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555141     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe988` becomes `0x7fffffffe980`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe980`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe980`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 22 of 82, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <Dive.Dive_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe978     0x7fffffffe978       * rip    0x555555555143     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe978:    0x0000000000000000    0x0000000000000003
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe980` becomes `0x7fffffffe978`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe980` and is now `0x7fffffffe978`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe978`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 23 of 82, line 49: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <Dive.Dive_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555147     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe978`. The processor calculates 0x7fffffffe978 − 8 = 0x7fffffffe970 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe978` and is now `0x7fffffffe970`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 24 of 82, line 50: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555147 <Dive.Dive_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555149     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `2`. Before, `ebx` held `3`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x3` and is now `0x2`. `rip` was `0x555555555147` and is now `0x555555555149`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 82, line 51: `mov r12d, esi`

*keep the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555149 <Dive.Dive_Push_Registers+9>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555514c     <Dive.Dive_Down>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `2`. Before, `r12d` held `0`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x0` and is now `0x2`. `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 82, line 53: `lea rdx, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Dive.Dive_Down>:    lea    rdx,[rip+0x2ed5]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555153     <Dive.Dive_Down+7>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdx`. This is the address of `Text_Empty`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555558028`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 15 d5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 82, line 54: `mov ecx, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x555555555153 <Dive.Dive_Down+7>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x2                2                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555155     <Dive.Dive_Down+9>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `2`. Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 82, line 55: `mov esi, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555155 <Dive.Dive_Down+9>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555158     <Dive.Dive_Down+12>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 82, line 56: `lea rdi, [Text_Down]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555158 <Dive.Dive_Down+12>:    lea    rdi,[rip+0x2eb1]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555515f     <Dive.Dive_Down+19>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Down`.
- **Registers:**  `rdi` was `0x2` and is now `0x555555558010`. `rip` was `0x555555555158` and is now `0x55555555515f`. The instruction is 7 bytes long (`48 8d 3d b1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 82, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515f <Dive.Dive_Down+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x2                2                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555161     <Dive.Dive_Down+21>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `7`.
- **Registers:**  `rax` was `0x7` and is now `0x0`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 82, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555161 <Dive.Dive_Down+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555166     <Dive.Dive_Down+26>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rcx` was `0x2` and is now `0x0`. `rdx` was `0x555555558028` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe7c1`. `rdi` was `0x555555558010` and is now `0x7fffffffe790`. `r8` was `0x7` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`e8 ca fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 32 of 82, line 59: `cmp ebx, 1`

*is this the bottom?*

```text
(gdb) x/i $rip
=> 0x555555555166 <Dive.Dive_Down+26>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555169     <Dive.Dive_Down+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 82, line 60: `jle .Dive_Up`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x555555555169 <Dive.Dive_Down+29>:    jle    0x555555555178 <Dive.Dive_Up>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516b     <Dive.Dive_Deeper>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555169` and is now `0x55555555516b`. The instruction is 2 bytes long (`7e 0d`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 82, line 62: `lea edi, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x55555555516b <Dive.Dive_Deeper>:    lea    edi,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555516e     <Dive.Dive_Deeper+3>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `1` goes into `edi`.
- **Registers:**  `rdi` was `0x7fffffffe790` and is now `0x1`. `rip` was `0x55555555516b` and is now `0x55555555516e`. The instruction is 3 bytes long (`8d 7b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 82, line 63: `lea esi, [r12+2]`

*two more spaces*

```text
(gdb) x/i $rip
=> 0x55555555516e <Dive.Dive_Deeper+3>:    lea    esi,[r12+0x2]
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555173     <Dive.Dive_Deeper+8>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `r12` holds `2`. The result `4` goes into `esi`.
- **Registers:**  `rsi` was `0x7fffffffe7c1` and is now `0x4`. `rip` was `0x55555555516e` and is now `0x555555555173`. The instruction is 5 bytes long (`41 8d 74 24 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 82, line 64: `call Dive`

*dive deeper*

```text
(gdb) x/i $rip
=> 0x555555555173 <Dive.Dive_Deeper+8>:    call   0x555555555140 <Dive.Dive_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x555555555140     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x0000555555555178    0x000000ba00000006
0x7fffffffe978:    0x0000000000000000    0x0000000000000003
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555178`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Dive`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe970` and is now `0x7fffffffe968`. `rip` was `0x555555555173` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe968`, holds `78 51 55 55 55 55 00 00`. As a number that is `0x555555555178`.

#### Step 37 of 82, line 47: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Dive.Dive_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555141     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe968` becomes `0x7fffffffe960`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe960`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe960`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 38 of 82, line 48: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555141 <Dive.Dive_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555143     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x0000000000000002    0x0000000000000002
0x7fffffffe968:    0x0000555555555178    0x000000ba00000006
0x7fffffffe978:    0x0000000000000000    0x0000000000000003
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe960` becomes `0x7fffffffe958`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe960` and is now `0x7fffffffe958`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe958`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 39 of 82, line 49: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <Dive.Dive_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555147     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe958`. The processor calculates 0x7fffffffe958 − 8 = 0x7fffffffe950 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe950`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 82, line 50: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555147 <Dive.Dive_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555149     <Dive.Dive_Push_Reg…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `1`. Before, `ebx` held `2`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x555555555147` and is now `0x555555555149`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 82, line 51: `mov r12d, esi`

*keep the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555149 <Dive.Dive_Push_Registers+9>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555514c     <Dive.Dive_Down>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `4`. Before, `r12d` held `2`. That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x2` and is now `0x4`. `rip` was `0x555555555149` and is now `0x55555555514c`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 82, line 53: `lea rdx, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x55555555514c <Dive.Dive_Down>:    lea    rdx,[rip+0x2ed5]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555153     <Dive.Dive_Down+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdx`. This is the address of `Text_Empty`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555558028`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`48 8d 15 d5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 82, line 54: `mov ecx, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x555555555153 <Dive.Dive_Down+7>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555155     <Dive.Dive_Down+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 82, line 55: `mov esi, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555155 <Dive.Dive_Down+9>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555158     <Dive.Dive_Down+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `4`. The same number was already there, so nothing looks different, but the copy did happen. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 82, line 56: `lea rdi, [Text_Down]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555158 <Dive.Dive_Down+12>:    lea    rdi,[rip+0x2eb1]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555515f     <Dive.Dive_Down+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text_Down`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555158` and is now `0x55555555515f`. The instruction is 7 bytes long (`48 8d 3d b1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 82, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555515f <Dive.Dive_Down+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555161     <Dive.Dive_Down+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x55555555515f` and is now `0x555555555161`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 82, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555161 <Dive.Dive_Down+21>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555166     <Dive.Dive_Down+26>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x1` and is now `0x0`. `rdx` was `0x555555558028` and is now `0x0`. `rsi` was `0x4` and is now `0x7fffffffe7a1`. `rdi` was `0x555555558010` and is now `0x7fffffffe770`. `rip` was `0x555555555161` and is now `0x555555555166`. The instruction is 5 bytes long (`e8 ca fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 82, line 59: `cmp ebx, 1`

*is this the bottom?*

```text
(gdb) x/i $rip
=> 0x555555555166 <Dive.Dive_Down+26>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555169     <Dive.Dive_Down+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555166` and is now `0x555555555169`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 82, line 60: `jle .Dive_Up`

*yes, turn around*

```text
(gdb) x/i $rip
=> 0x555555555169 <Dive.Dive_Down+29>:    jle    0x555555555178 <Dive.Dive_Up>
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555178     <Dive.Dive_Up>      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Dive_Up`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555169` and is now `0x555555555178`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 82, line 66: `lea rdx, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x555555555178 <Dive.Dive_Up>:    lea    rdx,[rip+0x2ea9]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555517f     <Dive.Dive_Up+7>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdx`. This is the address of `Text_Empty`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555558028`. `rip` was `0x555555555178` and is now `0x55555555517f`. The instruction is 7 bytes long (`48 8d 15 a9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 82, line 67: `mov ecx, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x55555555517f <Dive.Dive_Up+7>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555181     <Dive.Dive_Up+9>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `1`. Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x1`. `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 82, line 68: `mov esi, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555181 <Dive.Dive_Up+9>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555184     <Dive.Dive_Up+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `4`. Before, `esi` held `0xffffe7a1` (with a sign that is -6239). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7a1` and is now `0x4`. `rip` was `0x555555555181` and is now `0x555555555184`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 82, line 69: `lea rdi, [Text_Up]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555184 <Dive.Dive_Up+12>:    lea    rdi,[rip+0x2e91]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555518b     <Dive.Dive_Up+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text_Up`.
- **Registers:**  `rdi` was `0x7fffffffe770` and is now `0x55555555801c`. `rip` was `0x555555555184` and is now `0x55555555518b`. The instruction is 7 bytes long (`48 8d 3d 91 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 82, line 70: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518b <Dive.Dive_Up+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x1                1                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x4                4                      es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x55555555518d     <Dive.Dive_Up+21>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 82, line 71: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518d <Dive.Dive_Up+21>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555192
(gdb) continue
(gdb) info registers
* rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x4                4                      es     0x0                0
* rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe950     0x7fffffffe950       * rip    0x555555555192     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe950:    0x0000000001a00000    0x0000000000000002
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 11 (in hex `0xb`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0xb`. `rcx` was `0x1` and is now `0x0`. `rdx` was `0x555555558028` and is now `0x0`. `rsi` was `0x4` and is now `0x7fffffffe7a1`. `rdi` was `0x55555555801c` and is now `0x7fffffffe770`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 56 of 82, line 73: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <Dive.Dive_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x4                4                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe958     0x7fffffffe958       * rip    0x555555555196     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe958:    0x0000000000000002    0x0000000000000002
0x7fffffffe968:    0x0000555555555178    0x000000ba00000006
0x7fffffffe978:    0x0000000000000000    0x0000000000000003
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe950`. The processor calculates 0x7fffffffe950 + 8 = 0x7fffffffe958 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe950` and is now `0x7fffffffe958`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 57 of 82, line 74: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <Dive.Dive_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe960     0x7fffffffe960       * rip    0x555555555198     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe960:    0x0000000000000002    0x0000555555555178
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe958` becomes `0x7fffffffe960`.
- **Registers:**  `rsp` was `0x7fffffffe958` and is now `0x7fffffffe960`. `r12` was `0x4` and is now `0x2`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe958`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 58 of 82, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Dive.Dive_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe968     0x7fffffffe968       * rip    0x555555555199     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe968:    0x0000555555555178    0x000000ba00000006
0x7fffffffe978:    0x0000000000000000    0x0000000000000003
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe960` becomes `0x7fffffffe968`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rsp` was `0x7fffffffe960` and is now `0x7fffffffe968`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe960`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 59 of 82, line 76: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Dive.Dive_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555178     <Dive.Dive_Up>      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555178`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe968` and is now `0x7fffffffe970`. `rip` was `0x555555555199` and is now `0x555555555178`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe968`. There stood `78 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 60 of 82, line 66: `lea rdx, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x555555555178 <Dive.Dive_Up>:    lea    rdx,[rip+0x2ea9]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555517f     <Dive.Dive_Up+7>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdx`. This is the address of `Text_Empty`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555558028`. `rip` was `0x555555555178` and is now `0x55555555517f`. The instruction is 7 bytes long (`48 8d 15 a9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 82, line 67: `mov ecx, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x55555555517f <Dive.Dive_Up+7>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x2                2                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7a1     140737488349089        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555181     <Dive.Dive_Up+9>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `2`. Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x2`. `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 82, line 68: `mov esi, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555181 <Dive.Dive_Up+9>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x2                2                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe770     140737488349040        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555184     <Dive.Dive_Up+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `2`. Before, `esi` held `0xffffe7a1` (with a sign that is -6239). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7a1` and is now `0x2`. `rip` was `0x555555555181` and is now `0x555555555184`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 63 of 82, line 69: `lea rdi, [Text_Up]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555184 <Dive.Dive_Up+12>:    lea    rdi,[rip+0x2e91]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0xb                11                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x2                2                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555518b     <Dive.Dive_Up+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text_Up`.
- **Registers:**  `rdi` was `0x7fffffffe770` and is now `0x55555555801c`. `rip` was `0x555555555184` and is now `0x55555555518b`. The instruction is 7 bytes long (`48 8d 3d 91 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 64 of 82, line 70: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518b <Dive.Dive_Up+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x2                2                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x55555555518d     <Dive.Dive_Up+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 11 (in hex `0xb`).
- **Registers:**  `rax` was `0xb` and is now `0x0`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 82, line 71: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518d <Dive.Dive_Up+21>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555192
(gdb) continue
(gdb) info registers
* rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe970     0x7fffffffe970       * rip    0x555555555192     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe970:    0x000000ba00000006    0x0000000000000000
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `9`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x9`. `rcx` was `0x2` and is now `0x0`. `rdx` was `0x555555558028` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe7c1`. `rdi` was `0x55555555801c` and is now `0x7fffffffe790`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 66 of 82, line 73: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <Dive.Dive_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe978     0x7fffffffe978       * rip    0x555555555196     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe978:    0x0000000000000000    0x0000000000000003
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe970`. The processor calculates 0x7fffffffe970 + 8 = 0x7fffffffe978 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe970` and is now `0x7fffffffe978`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 67 of 82, line 74: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <Dive.Dive_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555198     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000003    0x0000555555555178
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe978` becomes `0x7fffffffe980`.
- **Registers:**  `rsp` was `0x7fffffffe978` and is now `0x7fffffffe980`. `r12` was `0x2` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe978`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 68 of 82, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Dive.Dive_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555199     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555178    0x0000000000000000
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x7fffffffe980` becomes `0x7fffffffe988`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rsp` was `0x7fffffffe980` and is now `0x7fffffffe988`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe980`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 69 of 82, line 76: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Dive.Dive_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555178     <Dive.Dive_Up>      gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555178`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555199` and is now `0x555555555178`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `78 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 70 of 82, line 66: `lea rdx, [Text_Empty]`

*load address of the empty text*

```text
(gdb) x/i $rip
=> 0x555555555178 <Dive.Dive_Up>:    lea    rdx,[rip+0x2ea9]        # 0x555555558028
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555517f     <Dive.Dive_Up+7>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558028` goes into `rdx`. This is the address of `Text_Empty`.
- **Registers:**  `rdx` was `0x0` and is now `0x555555558028`. `rip` was `0x555555555178` and is now `0x55555555517f`. The instruction is 7 bytes long (`48 8d 15 a9 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 82, line 67: `mov ecx, ebx`

*load n*

```text
(gdb) x/i $rip
=> 0x55555555517f <Dive.Dive_Up+7>:    mov    ecx,ebx
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
* rcx 0x3                3                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7c1     140737488349121        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555181     <Dive.Dive_Up+9>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `ebx` into `ecx`. The number is `3`. Before, `ecx` held `0`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3`. `rip` was `0x55555555517f` and is now `0x555555555181`. The instruction is 2 bytes long (`89 d9`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 72 of 82, line 68: `mov esi, r12d`

*load the number of spaces*

```text
(gdb) x/i $rip
=> 0x555555555181 <Dive.Dive_Up+9>:    mov    esi,r12d
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x3                3                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe790     140737488349072        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555184     <Dive.Dive_Up+12>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It copies 4 bytes from `r12d` into `esi`. The number is `0`. Before, `esi` held `0xffffe7c1` (with a sign that is -6207). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe7c1` and is now `0x0`. `rip` was `0x555555555181` and is now `0x555555555184`. The instruction is 3 bytes long (`44 89 e6`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 73 of 82, line 69: `lea rdi, [Text_Up]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555184 <Dive.Dive_Up+12>:    lea    rdi,[rip+0x2e91]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x9                9                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x3                3                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
* rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518b     <Dive.Dive_Up+19>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `rdi`. This is the address of `Text_Up`.
- **Registers:**  `rdi` was `0x7fffffffe790` and is now `0x55555555801c`. `rip` was `0x555555555184` and is now `0x55555555518b`. The instruction is 7 bytes long (`48 8d 3d 91 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 82, line 70: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518b <Dive.Dive_Up+19>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x3                3                      r11 0x0                0                      ds     0x0                0
  rdx 0x555555558028     93824992247848         r12 0x0                0                      es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x55555555801c     93824992247836         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555518d     <Dive.Dive_Up+21>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `9`.
- **Registers:**  `rax` was `0x9` and is now `0x0`. `rip` was `0x55555555518b` and is now `0x55555555518d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 75 of 82, line 71: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518d <Dive.Dive_Up+21>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 4 at 0x555555555192
(gdb) continue
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x0                0                      es     0x0                0
* rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555192     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000000    0x00007fffffffeae8
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rcx` was `0x3` and is now `0x0`. `rdx` was `0x555555558028` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe7e1`. `rdi` was `0x55555555801c` and is now `0x7fffffffe7b0`. `rip` was `0x55555555518d` and is now `0x555555555192`. The instruction is 5 bytes long (`e8 9e fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 76 of 82, line 73: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555192 <Dive.Dive_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x0                0                      es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555196     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x00007fffffffeae8    0x0000000000000000
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe990`. The processor calculates 0x7fffffffe990 + 8 = 0x7fffffffe998 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x555555555192` and is now `0x555555555196`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 77 of 82, line 74: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x555555555196 <Dive.Dive_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555198     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00005555555551ad
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeae8`. Then `rsp` becomes 8 larger: `0x7fffffffe998` becomes `0x7fffffffe9a0`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `r12` was `0x0` and is now `0x7fffffffeae8`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `e8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 78 of 82, line 75: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <Dive.Dive_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555199     <Dive.Dive_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00005555555551ad    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555519a    0x00007fffffffea20
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rbx` was `0x3` and is now `0x0`. `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555198` and is now `0x555555555199`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 79 of 82, line 76: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555199 <Dive.Dive_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551ad     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x5555555551ad`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555199` and is now `0x5555555551ad`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `ad 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 80 of 82, line 93: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x5555555551ad <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x5555555551af     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `7`.
- **Registers:**  `rax` was `0x7` and is now `0x0`. `rip` was `0x5555555551ad` and is now `0x5555555551af`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 81 of 82, line 94: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x5555555551af <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x5555555551b3     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555519a    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x5555555551af` and is now `0x5555555551b3`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 82 of 82, line 95: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x5555555551b3 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe7e1     140737488349153        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7b0     140737488349104        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555519a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0xeaa07b1f3319906d
(gdb) x/25xb 0x555555558010
0x555555558010:    0x25    0x2a    0x73    0x64    0x6f    0x77    0x6e    0x20
0x555555558018:    0x25    0x64    0x0a    0x00    0x25    0x2a    0x73    0x75
0x555555558020:    0x70    0x20    0x20    0x20    0x25    0x64    0x0a    0x00
0x555555558028:    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x5555555551b3` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `factorial.asm`: the source code

```nasm
;
; FILE: factorial.asm
;
; DESCRIPTION:
; A function that calls itself.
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
  db        "%d! = %d", 10, 0                                   ; line for one result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Multiplies all numbers from 1 to n.
;
; @details It calls itself with n - 1 until n is 1.
;
; @param   edi  n
; @retval  eax  the product
;
Factorial:
.Factorial_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, edi                                            ; keep n
  mov       eax, 1                                              ; the answer for 1
  cmp       ebx, 1                                              ; is it the smallest case?
  jle       .Factorial_Pop_Registers                            ; yes, return at once
.Factorial_Smaller:
  lea       edi, [rbx-1]                                        ; load n - 1
  call      Factorial                                           ; solve the smaller task
  imul      eax, ebx                                            ; multiply its answer by n
.Factorial_Pop_Registers:
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Shows the first six factorials.
;
; @details ebx counts from 1 to 6.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  mov       ebx, 1                                              ; begin with 1
.main_Next:
  mov       edi, ebx                                            ; load the number
  call      Factorial                                           ; calculate
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the number
  mov       edx, eax                                            ; load the result
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; count
  cmp       ebx, 6                                              ; compare with the last one
  jle       .main_Next                                          ; repeat for all six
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
| 24       | `db "%d! = %d", 10, 0`                                    | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 30       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 40       | `Factorial:`                                              | The function `Factorial` begins here. What it does: Multiplies all numbers from 1 to n. |
| 41       | `.Factorial_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Factorial_Push_Registers`. |
| 42       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 43       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 44       | `mov eax, 1`                                              | It puts the number 1 into `eax`. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 45       | `cmp ebx, 1`                                              | It compares the number in `ebx` (4 bytes) with the number 1. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 46       | `jle .Factorial_Pop_Registers`                            | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Factorial_Pop_Registers`. If no, it simply goes on with the next line. |
| 47       | `.Factorial_Smaller:`                                     | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Factorial_Smaller`. |
| 48       | `lea edi, [rbx-1]`                                        | It works out the address in `rbx` minus 1 and puts this address into `edi`. It only calculates: it does not read the memory. No flag changes. |
| 49       | `call Factorial`                                          | It calls the function `Factorial`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Factorial`. When `Factorial` is done, its `ret` comes back to the next line. What `Factorial` does: Multiplies all numbers from 1 to n. |
| 50       | `imul eax, ebx`                                           | It multiplies `eax` by the number in `ebx`. The product stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 51       | `.Factorial_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Factorial_Pop_Registers`. |
| 52       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 53       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 63       | `main:`                                                   | The function `main` begins here. What it does: Shows the first six factorials. |
| 64       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 65       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 66       | `mov ebx, 1`                                              | It puts the number 1 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 67       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 68       | `mov edi, ebx`                                            | It copies the number in `ebx` into `edi`. `ebx` keeps its number, the old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 69       | `call Factorial`                                          | It calls the function `Factorial`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Factorial`. When `Factorial` is done, its `ret` comes back to the next line. What `Factorial` does: Multiplies all numbers from 1 to n. |
| 70       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 71       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 72       | `mov edx, eax`                                            | It copies the number in `eax` into `edx`. `eax` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 73       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 74       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 76       | `cmp ebx, 6`                                              | It compares the number in `ebx` (4 bytes) with the number 6. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 77       | `jle .main_Next`                                          | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 78       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 79       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 80       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 81       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 87       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `factorial` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK042
$ nasm -f elf64 factorial.asm
$ gcc factorial.o -o factorial
$ gdb -q ./factorial
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x000055555555515a in main ()
(gdb) x/i $rip
=> 0x55555555515a <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 42 factorial
```

#### Step 1 of 257, line 65: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x55555555515a <main>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515b     <main+1>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x55555555515a` and is now `0x55555555515b`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 257, line 66: `mov ebx, 1`

*begin with 1*

```text
(gdb) x/i $rip
=> 0x55555555515b <main+1>:    mov    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555515b` and is now `0x555555555160`. The instruction is 5 bytes long (`bb 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 257, line 68: `mov edi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555162     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 257, line 69: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+2>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555167`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555162` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `67 51 55 55 55 55 00 00`. As a number that is `0x555555555167`.

#### Step 5 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `1` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `01 00 00 00 00 00 00 00`. As a number that is `1`.

#### Step 6 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `1`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `0xf7e19de8`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x1`. `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555158     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000001    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Factorial_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x555555555158`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 257, line 52: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <Factorial.Factorial_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555159     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `1`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555158` and is now `0x555555555159`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `01 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 11 of 257, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555159 <Factorial.Factorial_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555167`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555159` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `67 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 12 of 257, line 70: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+7>:    lea    rdi,[rip+0x2ea2]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555167` and is now `0x55555555516e`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 257, line 71: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+14>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `1`. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x1`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 257, line 72: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+16>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x1                1                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+18>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `1`. Before, `edx` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeaf8` and is now `0x1`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 257, line 73: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x1                1                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x1                1                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `1`.
- **Registers:**  `rax` was `0x1` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 257, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+20>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                    * r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Next+25>   gs_base 0x0                0
* r8  0x7                7                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x1` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe800`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x7`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555174` and is now `0x555555555179`. The instruction is 5 bytes long (`e8 b7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 17 of 257, line 75: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 257, line 76: `cmp ebx, 6`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+27>:    cmp    ebx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+30>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `6`. Secretly it subtracts: 2 − 6 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`83 fb 06`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 257, line 77: `jle .main_Next`

*repeat for all six*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+30>:    jle    0x555555555160 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next>    gs_base 0x0                0
  r8  0x7                7                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 257, line 68: `mov edi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555162     <main.main_Next+2>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `2`. Before, `edi` held `0xffffe7d0` (with a sign that is -6192). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x2`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 257, line 69: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+2>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555167`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555162` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `67 51 55 55 55 55 00 00`. As a number that is `0x555555555167`.

#### Step 22 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 23 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `2`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `7`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7` and is now `0x1`. `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=0`** **`PF=0`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514d     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 257, line 48: `lea edi, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x55555555514d <Factorial.Factorial_Smaller>:    lea    edi,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555150     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `1` goes into `edi`.
- **Registers:**  `rdi` was `0x2` and is now `0x1`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`8d 7b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 257, line 49: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x555555555150 <Factorial.Factorial_Smaller+3>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555155    0x0000000000000002
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555150` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `55 51 55 55 55 55 00 00`. As a number that is `0x555555555155`.

#### Step 29 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000002    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 30 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000002    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `1`. Before, `ebx` held `2`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000002    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000002    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555158     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000002    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Factorial_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x555555555158`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 257, line 52: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <Factorial.Factorial_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555159     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555155    0x0000000000000002
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x555555555158` and is now `0x555555555159`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 35 of 257, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555159 <Factorial.Factorial_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555155     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555155`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555159` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `55 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 36 of 257, line 50: `imul eax, ebx`

*multiply its answer by n*

```text
(gdb) x/i $rip
=> 0x555555555155 <Factorial.Factorial_Smaller+8>:    imul   eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555158     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000002    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 2 = 2. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`0f af c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 257, line 52: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <Factorial.Factorial_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555159     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555158` and is now `0x555555555159`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 38 of 257, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555159 <Factorial.Factorial_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555167`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555159` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `67 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 39 of 257, line 70: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+7>:    lea    rdi,[rip+0x2ea2]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+14>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555167` and is now `0x55555555516e`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 257, line 71: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+14>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `2`. Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x2`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 257, line 72: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+16>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+18>   gs_base 0x0                0
  r8  0x7                7                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `2`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x2`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 257, line 73: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2                2                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7                7                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `2`.
- **Registers:**  `rax` was `0x2` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 257, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+20>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Next+25>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe801`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `r8` was `0x7` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555174` and is now `0x555555555179`. The instruction is 5 bytes long (`e8 b7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 44 of 257, line 75: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 257, line 76: `cmp ebx, 6`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+27>:    cmp    ebx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `6`. Secretly it subtracts: 3 − 6 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`83 fb 06`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 46 of 257, line 77: `jle .main_Next`

*repeat for all six*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+30>:    jle    0x555555555160 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 257, line 68: `mov edi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555162     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `3`. Before, `edi` held `0xffffe7d0` (with a sign that is -6192). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x3`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 48 of 257, line 69: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+2>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555167`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555162` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `67 51 55 55 55 55 00 00`. As a number that is `0x555555555167`.

#### Step 49 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 50 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `3`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `7`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7` and is now `0x1`. `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=0`** `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 53 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514d     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 54 of 257, line 48: `lea edi, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x55555555514d <Factorial.Factorial_Smaller>:    lea    edi,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555150     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `3`. The result `2` goes into `edi`.
- **Registers:**  `rdi` was `0x3` and is now `0x2`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`8d 7b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 55 of 257, line 49: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x555555555150 <Factorial.Factorial_Smaller+3>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555155    0x0000000000000003
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555150` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `55 51 55 55 55 55 00 00`. As a number that is `0x555555555155`.

#### Step 56 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `3` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `03 00 00 00 00 00 00 00`. As a number that is `3`.

#### Step 57 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `2`. Before, `ebx` held `3`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x3` and is now `0x2`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 58 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 59 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `1`. Secretly it subtracts: 2 − 1 = 1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 60 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x2                2                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514d     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 61 of 257, line 48: `lea edi, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x55555555514d <Factorial.Factorial_Smaller>:    lea    edi,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555150     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `1` goes into `edi`.
- **Registers:**  `rdi` was `0x2` and is now `0x1`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`8d 7b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 62 of 257, line 49: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x555555555150 <Factorial.Factorial_Smaller+3>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555155    0x0000000000000003
0x7fffffffe998:    0x0000555555555155    0x0000000000000003
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe990` and is now `0x7fffffffe988`. `rip` was `0x555555555150` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe988`, holds `55 51 55 55 55 55 00 00`. As a number that is `0x555555555155`.

#### Step 63 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000002    0x0000555555555155
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe988` becomes `0x7fffffffe980`. Then the number `2` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe980`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe980`, holds `02 00 00 00 00 00 00 00`. As a number that is `2`.

#### Step 64 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000002    0x0000555555555155
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `1`. Before, `ebx` held `2`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x2` and is now `0x1`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 65 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000002    0x0000555555555155
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 66 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000002    0x0000555555555155
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `1`. Secretly it subtracts: 1 − 1 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 67 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe980     0x7fffffffe980       * rip    0x555555555158     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe980:    0x0000000000000002    0x0000555555555155
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Factorial_Pop_Registers`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x555555555158`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 68 of 257, line 52: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <Factorial.Factorial_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe988     0x7fffffffe988       * rip    0x555555555159     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe988:    0x0000555555555155    0x0000000000000003
0x7fffffffe998:    0x0000555555555155    0x0000000000000003
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `2`. Then `rsp` becomes 8 larger: `0x7fffffffe980` becomes `0x7fffffffe988`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rsp` was `0x7fffffffe980` and is now `0x7fffffffe988`. `rip` was `0x555555555158` and is now `0x555555555159`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe980`. There stood `02 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 69 of 257, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555159 <Factorial.Factorial_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555155     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555155`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe988` and is now `0x7fffffffe990`. `rip` was `0x555555555159` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe988`. There stood `55 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 70 of 257, line 50: `imul eax, ebx`

*multiply its answer by n*

```text
(gdb) x/i $rip
=> 0x555555555155 <Factorial.Factorial_Smaller+8>:    imul   eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555158     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000003    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It multiplies with a sign: 1 × 2 = 2. The result goes into `eax`.
- **Registers:**  `rax` was `0x1` and is now `0x2`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`0f af c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 71 of 257, line 52: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <Factorial.Factorial_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555159     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555155    0x0000000000000003
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x7fffffffe990` becomes `0x7fffffffe998`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rsp` was `0x7fffffffe990` and is now `0x7fffffffe998`. `rip` was `0x555555555158` and is now `0x555555555159`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe990`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 72 of 257, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555159 <Factorial.Factorial_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x2                2                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555155     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555155`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555159` and is now `0x555555555155`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `55 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 73 of 257, line 50: `imul eax, ebx`

*multiply its answer by n*

```text
(gdb) x/i $rip
=> 0x555555555155 <Factorial.Factorial_Smaller+8>:    imul   eax,ebx
(gdb) stepi
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555158     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000003    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It multiplies with a sign: 2 × 3 = 6. The result goes into `eax`.
- **Registers:**  `rax` was `0x2` and is now `0x6`. `rip` was `0x555555555155` and is now `0x555555555158`. The instruction is 3 bytes long (`0f af c3`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=1`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 74 of 257, line 52: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <Factorial.Factorial_Pop_Registers>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555159     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `3`. Then `rsp` becomes 8 larger: `0x7fffffffe9a0` becomes `0x7fffffffe9a8`.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555158` and is now `0x555555555159`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a0`. There stood `03 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 75 of 257, line 53: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555159 <Factorial.Factorial_Pop_Registers+1>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555167`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555159` and is now `0x555555555167`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `67 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 76 of 257, line 70: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+7>:    lea    rdi,[rip+0x2ea2]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+14>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x555555555167` and is now `0x55555555516e`. The instruction is 7 bytes long (`48 8d 3d a2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 77 of 257, line 71: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+14>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `3`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x3`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 78 of 257, line 72: `mov edx, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+16>:    mov    edx,eax
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Next+18>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `edx`. The number is `6`. Before, `edx` held `0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x0` and is now `0x6`. `rip` was `0x555555555170` and is now `0x555555555172`. The instruction is 2 bytes long (`89 c2`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 79 of 257, line 73: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Next+18>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x6                6                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555174     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x555555555172` and is now `0x555555555174`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 80 of 257, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555174 <main.main_Next+20>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Next+25>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: `7`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x7`. `rdx` was `0x6` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe801`. `rdi` was `0x555555558010` and is now `0x7fffffffe7d0`. `rip` was `0x555555555174` and is now `0x555555555179`. The instruction is 5 bytes long (`e8 b7 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 81 of 257, line 75: `inc ebx`

*count*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Next+25>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517b     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x555555555179` and is now `0x55555555517b`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 82 of 257, line 76: `cmp ebx, 6`

*compare with the last one*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Next+27>:    cmp    ebx,0x6
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <main.main_Next+30>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `6`. Secretly it subtracts: 4 − 6 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x55555555517b` and is now `0x55555555517e`. The instruction is 3 bytes long (`83 fb 06`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 83 of 257, line 77: `jle .main_Next`

*repeat for all six*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Next+30>:    jle    0x555555555160 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555160     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x55555555517e` and is now `0x555555555160`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 84 of 257, line 68: `mov edi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x555555555160 <main.main_Next>:    mov    edi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555162     <main.main_Next+2>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `edi`. The number is `4`. Before, `edi` held `0xffffe7d0` (with a sign that is -6192). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x4`. `rip` was `0x555555555160` and is now `0x555555555162`. The instruction is 2 bytes long (`89 df`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 85 of 257, line 69: `call Factorial`

*calculate*

```text
(gdb) x/i $rip
=> 0x555555555162 <main.main_Next+2>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x000055555555515a    0x00007fffffffea20
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555167`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555162` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `67 51 55 55 55 55 00 00`. As a number that is `0x555555555167`.

#### Step 86 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9a8` becomes `0x7fffffffe9a0`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a0`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 87 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7                7                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `4`. The same number was already there, so nothing looks different, but the copy did happen. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 88 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
* rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. Before, `eax` held `7`. That old number is gone now. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7` and is now `0x1`. `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 89 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `1`. Secretly it subtracts: 4 − 1 = 3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 90 of 257, line 46: `jle .Factorial_Pop_Registers`

*yes, return at once*

```text
(gdb) x/i $rip
=> 0x55555555514b <Factorial.Factorial_Push_Registers+11>:    jle    0x555555555158 <Factorial.Factorial_Pop_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x4                4                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555514d     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x55555555514b` and is now `0x55555555514d`. The instruction is 2 bytes long (`7e 0b`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 91 of 257, line 48: `lea edi, [rbx-1]`

*load n - 1*

```text
(gdb) x/i $rip
=> 0x55555555514d <Factorial.Factorial_Smaller>:    lea    edi,[rbx-0x1]
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555150     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x000055555555515a
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `4`. The result `3` goes into `edi`.
- **Registers:**  `rdi` was `0x4` and is now `0x3`. `rip` was `0x55555555514d` and is now `0x555555555150`. The instruction is 3 bytes long (`8d 7b ff`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 92 of 257, line 49: `call Factorial`

*solve the smaller task*

```text
(gdb) x/i $rip
=> 0x555555555150 <Factorial.Factorial_Smaller+3>:    call   0x555555555140 <Factorial.Factorial_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555155    0x0000000000000004
0x7fffffffe9a8:    0x0000555555555167    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555155`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Factorial`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x555555555150` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `55 51 55 55 55 55 00 00`. As a number that is `0x555555555155`.

#### Step 93 of 257, line 42: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555140 <Factorial.Factorial_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555141     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000004    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe998` becomes `0x7fffffffe990`. Then the number `4` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe990`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe990`, holds `04 00 00 00 00 00 00 00`. As a number that is `4`.

#### Step 94 of 257, line 43: `mov ebx, edi`

*keep n*

```text
(gdb) x/i $rip
=> 0x555555555141 <Factorial.Factorial_Push_Registers+1>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555143     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000004    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `3`. Before, `ebx` held `4`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x4` and is now `0x3`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 95 of 257, line 44: `mov eax, 1`

*the answer for 1*

```text
(gdb) x/i $rip
=> 0x555555555143 <Factorial.Factorial_Push_Registers+3>:    mov    eax,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x555555555148     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000004    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** It puts the number `1` into `eax`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x555555555143` and is now `0x555555555148`. The instruction is 5 bytes long (`b8 01 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 96 of 257, line 45: `cmp ebx, 1`

*is it the smallest case?*

```text
(gdb) x/i $rip
=> 0x555555555148 <Factorial.Factorial_Push_Registers+8>:    cmp    ebx,0x1
(gdb) stepi
(gdb) info registers
  rax 0x1                1                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe990     0x7fffffffe990       * rip    0x55555555514b     <Factorial.Factoria…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe990:    0x0000000000000004    0x0000555555555155
0x7fffffffe9a0:    0x0000000000000004    0x0000555555555167
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
(gdb) x/10xb 0x555555558010
0x555555558010:    0x25    0x64    0x21    0x20    0x3d    0x20    0x25    0x64
0x555555558018:    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `1`. Secretly it subtracts: 3 − 1 = 2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555148` and is now `0x55555555514b`. The instruction is 3 bytes long (`83 fb 01`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

**This page shows the steps 1 to 96 of the 257 steps of `factorial`.** You find all of them in the extra book [30-recursion.pdf](../textbook/steps/30-recursion.pdf).

---

## More Programs

The extra book [30-recursion.pdf](../textbook/steps/30-recursion.pdf) shows the steps of the other programs of this chapter, too: `broken` (8), `flood` (578), `order` (43), `power` (36).

[Back to Week 42](WEEK042.md)
