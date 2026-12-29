# Week 47a: Every Line and Every Step in GDB

This is the second notebook of [Week 47](WEEK047.md), *Arrays: One Name for a Thousand Numbers*. The order is always the same: first the **source code**, then **every line of it in words**, then **how to open the program in GDB from the terminal**, and then **every step**. When a program only repeats lines that you have already seen, it runs on by itself, and the text says so.

Do this on your own computer, and compare after each step:

- `stepi` runs exactly one instruction. Where the book steps over a whole function, it writes `nexti`.
- `info registers` shows all registers. A star `*` in front of a register means: this one has just changed. `gdb` itself writes one register in each line and no star. To save room, the registers stand side by side here.
- `x/8xg $rsp` shows eight numbers of the stack.
- Addresses are different on every computer. That is normal.

---

## `list.asm`: the source code

```nasm
;
; FILE: list.asm
;
; DESCRIPTION:
; Shows every number of a list, and its address.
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
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Scores_End:
Text:
  db        "number %d  distance %2d  score %d", 10, 0          ; line for one score

COUNT                         equ (Scores_End-Scores)/4         ; how many scores there are

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Walks through the list with a number that counts.
;
; @details ebx is the number of the score, r12 is the address of the list.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  lea       r12, [Scores]                                       ; load address of the list
  mov       ebx, 0                                              ; begin with number 0
.main_Next:
  lea       rdi, [Text]                                         ; load address of the line
  mov       esi, ebx                                            ; load the number
  lea       edx, [rbx*4]                                        ; load the distance in bytes
  mov       ecx, [r12+rbx*4]                                    ; load the score
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
  inc       ebx                                                 ; go to the next one
  cmp       ebx, COUNT                                          ; compare with the count
  jl        .main_Next                                          ; repeat for all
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Scores:`                                                 | A name for the memory that follows. In the code, `Scores` is the address of its first byte, and `[Scores]` is what lies there. |
| 24       | `dd 70, 20, 90, 40, 60`                                   | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Scores_End:`                                             | A name for the memory that follows. In the code, `Scores_End` is the address of its first byte, and `[Scores_End]` is what lies there. |
| 26       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 27       | `db "number %d distance %2d score %d", 10, 0`             | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 29       | `COUNT equ (Scores_End-Scores)/4`                         | It gives a number a name: `COUNT` means `(Scores_End-Scores)/4` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 35       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 45       | `main:`                                                   | The function `main` begins here. What it does: Walks through the list with a number that counts. |
| 46       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 47       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 48       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 49       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 50       | `lea r12, [Scores]`                                       | It works out the address of `Scores` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 51       | `mov ebx, 0`                                              | It puts the number 0 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 52       | `.main_Next:`                                             | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Next`. |
| 53       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 54       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 55       | `lea edx, [rbx*4]`                                        | It works out the address in `rbx` times 4 and puts this address into `edx`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `mov ecx, [r12+rbx*4]`                                    | It goes to the memory at the address in `r12` plus `rbx` times 4, reads 4 bytes and copies them into `ecx`. The memory keeps its number. The old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 57       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 58       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 59       | `inc ebx`                                                 | It adds 1 to `ebx` (4 bytes). Writing to `ebx` sets the upper half of `rbx` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 60       | `cmp ebx, COUNT`                                          | It compares the number in `ebx` (4 bytes) with the number `COUNT` (that is (Scores\_End-Scores)/4). Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 61       | `jl .main_Next`                                           | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.main_Next`. If no, it simply goes on with the next line. |
| 62       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 63       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 64       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 65       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 66       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 67       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 73       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `list` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK047
$ nasm -f elf64 list.asm
$ gcc list.o -o list
$ gdb -q ./list
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 47 list
```

#### Step 1 of 55, line 47: `push rbx`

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
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 55, line 48: `push r12`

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
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 55, line 49: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555147     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 55, line 50: `lea r12, [Scores]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    lea    r12,[rip+0x2ec2]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `Scores`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x555555555147` and is now `0x55555555514e`. The instruction is 7 bytes long (`4c 8d 25 c2 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 55, line 51: `mov ebx, 0`

*begin with number 0*

```text
(gdb) x/i $rip
=> 0x55555555514e <main+14>:    mov    ebx,0x0
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Next>    gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `0` into `ebx`. That fills 4 bytes. The same number was already there, so nothing looks different, but the copy did happen. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rip` was `0x55555555514e` and is now `0x555555555153`. The instruction is 5 bytes long (`bb 00 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 55, line 53: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next>:    lea    rdi,[rip+0x2eca]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558024`. `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`48 8d 3d ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 55, line 54: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Next+9>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `0`. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x0`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 55, line 55: `lea edx, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+9>:    lea    edx,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+16>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `0`. The result `0` goes into `edx`.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x0`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`8d 14 9d 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 55, line 56: `mov ecx, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+16>:    mov    ecx,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
* rcx 0x46               70                     r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+20>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010` and `rbx` holds `0`. It calculates `r12+rbx*4` and gets `0x555555558010`. That is the place that we call `Scores`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `ecx`. The number is 70 (in hex `0x46`). Before, `ecx` held `0x55557dc0`. That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x46`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`41 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Scores`): `46 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 70 (in hex `0x46`).

#### Step 10 of 55, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x46               70                     r11 0x203              515                    ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x0                0                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+22>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 55, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+27>   gs_base 0x0                0
* r8  0x20               32                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x46` and is now `0x0`. `rsi` was `0x0` and is now `0x7fffffffe800`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x20`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 55, line 59: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
* rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+29>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `rbx` was `0x0` and is now `0x1`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 55, line 60: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+29>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Next+32>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `1`, with the number `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555173`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 55, line 61: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+32>:    jl     0x555555555153 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Next>    gs_base 0x0                0
  r8  0x20               32                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555173` and is now `0x555555555153`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 55, line 53: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next>:    lea    rdi,[rip+0x2eca]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558024`. `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`48 8d 3d ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 55, line 54: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Next+9>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `1`. Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x1`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 55, line 55: `lea edx, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+9>:    lea    edx,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x4                4                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+16>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `1`. The result `4` goes into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x4`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`8d 14 9d 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 55, line 56: `mov ecx, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+16>:    mov    ecx,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
* rcx 0x14               20                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+20>   gs_base 0x0                0
  r8  0x20               32                     eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010` and `rbx` holds `1`. It calculates `r12+rbx*4` and gets `0x555555558014`. That is the place that we call `Scores+4`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `ecx`. The number is 20 (in hex `0x14`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x14`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`41 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Scores+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 19 of 55, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x14               20                     r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x4                4                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+22>   gs_base 0x0                0
  r8  0x20               32                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 55, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x1                1                    * r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+27>   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x14` and is now `0x0`. `rdx` was `0x4` and is now `0x0`. `rsi` was `0x1` and is now `0x7fffffffe801`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `r8` was `0x20` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 21 of 55, line 59: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
* rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `rbx` was `0x1` and is now `0x2`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 55, line 60: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+29>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `2`, with the number `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555173`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: **`CF=1`** `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 55, line 61: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+32>:    jl     0x555555555153 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555173` and is now `0x555555555153`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 24 of 55, line 53: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next>:    lea    rdi,[rip+0x2eca]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558024`. `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`48 8d 3d ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 55, line 54: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `2`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x2`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 55, line 55: `lea edx, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+9>:    lea    edx,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x8                8                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `2`. The result `8` goes into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x8`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`8d 14 9d 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 55, line 56: `mov ecx, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+16>:    mov    ecx,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x5a               90                     r11 0x0                0                      ds     0x0                0
  rdx 0x8                8                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558018
0x555555558018:    0x5a    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010` and `rbx` holds `2`. It calculates `r12+rbx*4` and gets `0x555555558018`. That is the place that we call `Scores+8`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `ecx`. The number is 90 (in hex `0x5a`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x5a`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`41 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Scores+8`): `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 28 of 55, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
  rcx 0x5a               90                     r11 0x0                0                      ds     0x0                0
  rdx 0x8                8                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 29 of 55, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x2                2                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x5a` and is now `0x0`. `rdx` was `0x8` and is now `0x0`. `rsi` was `0x2` and is now `0x7fffffffe801`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 30 of 55, line 59: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
* rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `rbx` was `0x2` and is now `0x3`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 55, line 60: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+29>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `3`, with the number `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555173`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 55, line 61: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+32>:    jl     0x555555555153 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555173` and is now `0x555555555153`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 55, line 53: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next>:    lea    rdi,[rip+0x2eca]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558024`. `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`48 8d 3d ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 34 of 55, line 54: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `3`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x3`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 55, line 55: `lea edx, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+9>:    lea    edx,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0xc                12                     r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `3`. The result 12 (in hex `0xc`) goes into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0xc`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`8d 14 9d 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 55, line 56: `mov ecx, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+16>:    mov    ecx,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
* rcx 0x28               40                     r11 0x0                0                      ds     0x0                0
  rdx 0xc                12                     r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x28    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010` and `rbx` holds `3`. It calculates `r12+rbx*4` and gets `0x55555555801c`. That is the place that we call `Scores+12`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `ecx`. The number is 40 (in hex `0x28`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x28`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`41 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Scores+12`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 37 of 55, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x28               40                     r11 0x0                0                      ds     0x0                0
  rdx 0xc                12                     r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 38 of 55, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x28` and is now `0x0`. `rdx` was `0xc` and is now `0x0`. `rsi` was `0x3` and is now `0x7fffffffe801`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 39 of 55, line 59: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
* rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `rbx` was `0x3` and is now `0x4`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 40 of 55, line 60: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+29>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `4`, with the number `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555173`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 41 of 55, line 61: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+32>:    jl     0x555555555153 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Next>    gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.main_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555173` and is now `0x555555555153`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 42 of 55, line 53: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Next>:    lea    rdi,[rip+0x2eca]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515a     <main.main_Next+7>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x555555558024`. `rip` was `0x555555555153` and is now `0x55555555515a`. The instruction is 7 bytes long (`48 8d 3d ca 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 43 of 55, line 54: `mov esi, ebx`

*load the number*

```text
(gdb) x/i $rip
=> 0x55555555515a <main.main_Next+7>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main.main_Next+9>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `4`. Before, `esi` held `0xffffe801` (with a sign that is -6143). That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe801` and is now `0x4`. `rip` was `0x55555555515a` and is now `0x55555555515c`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 44 of 55, line 55: `lea edx, [rbx*4]`

*load the distance in bytes*

```text
(gdb) x/i $rip
=> 0x55555555515c <main.main_Next+9>:    lea    edx,[rbx*4+0x0]
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x10               16                     r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main.main_Next+16>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. Here `rbx` holds `4`. The result 16 (in hex `0x10`) goes into `edx`.
- **Registers:**  `rdx` was `0x0` and is now `0x10`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`8d 14 9d 00 00 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 45 of 55, line 56: `mov ecx, [r12+rbx*4]`

*load the score*

```text
(gdb) x/i $rip
=> 0x555555555163 <main.main_Next+16>:    mov    ecx,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
* rcx 0x3c               60                     r11 0x0                0                      ds     0x0                0
  rdx 0x10               16                     r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555167     <main.main_Next+20>   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010` and `rbx` holds `4`. It calculates `r12+rbx*4` and gets `0x555555558020`. That is the place that we call `Scores+16`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `ecx`. The number is 60 (in hex `0x3c`). Before, `ecx` held `0`. That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x0` and is now `0x3c`. `rip` was `0x555555555163` and is now `0x555555555167`. The instruction is 4 bytes long (`41 8b 0c 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Scores+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 46 of 55, line 57: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555167 <main.main_Next+20>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
  rcx 0x3c               60                     r11 0x0                0                      ds     0x0                0
  rdx 0x10               16                     r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x4                4                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555169     <main.main_Next+22>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555167` and is now `0x555555555169`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because this kind of instruction always clears it. It was 1 before. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` **`AF=0`** **`ZF=1`** **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 47 of 55, line 58: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555169 <main.main_Next+22>:    call   0x555555555030 <printf@plt>
(gdb) nexti
(gdb) info registers
* rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x4                4                      r10 0x1                1                      ss     0x2b               43
* rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516e     <main.main_Next+27>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we type `nexti` here. It runs the whole function and stops on the line after the call. When it comes back, `rax` holds what the function gives back: 32 (in hex `0x20`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x20`. `rcx` was `0x3c` and is now `0x0`. `rdx` was `0x10` and is now `0x0`. `rsi` was `0x4` and is now `0x7fffffffe801`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `rip` was `0x555555555169` and is now `0x55555555516e`. The instruction is 5 bytes long (`e8 c2 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 48 of 55, line 59: `inc ebx`

*go to the next one*

```text
(gdb) x/i $rip
=> 0x55555555516e <main.main_Next+27>:    inc    ebx
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
* rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555170     <main.main_Next+29>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `ebx` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `rbx` was `0x4` and is now `0x5`. `rip` was `0x55555555516e` and is now `0x555555555170`. The instruction is 2 bytes long (`ff c3`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 49 of 55, line 60: `cmp ebx, COUNT`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555170 <main.main_Next+29>:    cmp    ebx,0x5
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555173     <main.main_Next+32>   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `ebx`, which holds `5`, with the number `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555170` and is now `0x555555555173`. The instruction is 3 bytes long (`83 fb 05`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 50 of 55, line 61: `jl .main_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555173 <main.main_Next+32>:    jl     0x555555555153 <main.main_Next>
(gdb) stepi
(gdb) info registers
  rax 0x20               32                     r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555175     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555173` and is now `0x555555555175`. The instruction is 2 bytes long (`7c de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 51 of 55, line 63: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555175 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555177     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 32 (in hex `0x20`).
- **Registers:**  `rax` was `0x20` and is now `0x0`. `rip` was `0x555555555175` and is now `0x555555555177`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 52 of 55, line 64: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555177 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555517b     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555177` and is now `0x55555555517b`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 53 of 55, line 65: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555517b <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x5                5                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555517d     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x555555558010` and is now `0x7fffffffeaf8`. `rip` was `0x55555555517b` and is now `0x55555555517d`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 54 of 55, line 66: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555517e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x5` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555517d` and is now `0x55555555517e`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 55 of 55, line 67: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555517e <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x0b8d4829fc0e16d9
(gdb) x/55xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x6e    0x75    0x6d    0x62
0x555555558028:    0x65    0x72    0x20    0x25    0x64    0x20    0x20    0x64
0x555555558030:    0x69    0x73    0x74    0x61    0x6e    0x63    0x65    0x20
0x555555558038:    0x25    0x32    0x64    0x20    0x20    0x73    0x63    0x6f
0x555555558040:    0x72    0x65    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555517e` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `sizes.asm`: the source code

```nasm
;
; FILE: sizes.asm
;
; DESCRIPTION:
; Loads number 3 of four lists with four sizes.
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
Bytes:
  db        10, 11, 12, 13                                      ; 1 byte for each number
Words:
  dw        20, 21, 22, 23                                      ; 2 bytes for each number
Dwords:
  dd        30, 31, 32, 33                                      ; 4 bytes for each number
Qwords:
  dq        40, 41, 42, 43                                      ; 8 bytes for each number
Text:
  db        "%d %d", 10, 0                                      ; line for two numbers

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Shows the last number of each list.
;
; @details The factor behind the star is the size of one number.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, 3                                              ; always number 3
.main_Small:
  lea       r12, [Bytes]                                        ; load address of the bytes
  movzx     esi, byte [r12+rbx]                                 ; 3 times 1 byte further
  lea       r12, [Words]                                        ; load address of the words
  movzx     edx, word [r12+rbx*2]                               ; 3 times 2 bytes further
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.main_Large:
  lea       r12, [Dwords]                                       ; load address of the dwords
  mov       esi, [r12+rbx*4]                                    ; 3 times 4 bytes further
  lea       r12, [Qwords]                                       ; load address of the qwords
  mov       rdx, [r12+rbx*8]                                    ; 3 times 8 bytes further
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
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
| 14       | `extern printf`                                           | `printf` is not in this file. The linker finds it in a library. |
| 16       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Bytes:`                                                  | A name for the memory that follows. In the code, `Bytes` is the address of its first byte, and `[Bytes]` is what lies there. |
| 24       | `db 10, 11, 12, 13`                                       | It writes 4 numbers into memory. `db` means 1 byte for each number. |
| 25       | `Words:`                                                  | A name for the memory that follows. In the code, `Words` is the address of its first byte, and `[Words]` is what lies there. |
| 26       | `dw 20, 21, 22, 23`                                       | It writes 4 numbers into memory. `dw` means 2 bytes for each number. |
| 27       | `Dwords:`                                                 | A name for the memory that follows. In the code, `Dwords` is the address of its first byte, and `[Dwords]` is what lies there. |
| 28       | `dd 30, 31, 32, 33`                                       | It writes 4 numbers into memory. `dd` means 4 bytes for each number. |
| 29       | `Qwords:`                                                 | A name for the memory that follows. In the code, `Qwords` is the address of its first byte, and `[Qwords]` is what lies there. |
| 30       | `dq 40, 41, 42, 43`                                       | It writes 4 numbers into memory. `dq` means 8 bytes for each number. |
| 31       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 32       | `db "%d %d", 10, 0`                                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 38       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 48       | `main:`                                                   | The function `main` begins here. What it does: Shows the last number of each list. |
| 49       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 50       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 51       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 52       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 53       | `mov ebx, 3`                                              | It puts the number 3 into `ebx`. The old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 54       | `.main_Small:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Small`. |
| 55       | `lea r12, [Bytes]`                                        | It works out the address of `Bytes` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 56       | `movzx esi, byte [r12+rbx]`                               | It copies the number in memory at the address in `r12` plus `rbx` (1 byte) into the larger register `esi`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 57       | `lea r12, [Words]`                                        | It works out the address of `Words` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 58       | `movzx edx, word [r12+rbx*2]`                             | It copies the number in memory at the address in `r12` plus `rbx` times 2 (2 bytes) into the larger register `edx`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 59       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 60       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 61       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 62       | `.main_Large:`                                            | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Large`. |
| 63       | `lea r12, [Dwords]`                                       | It works out the address of `Dwords` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 64       | `mov esi, [r12+rbx*4]`                                    | It goes to the memory at the address in `r12` plus `rbx` times 4, reads 4 bytes and copies them into `esi`. The memory keeps its number. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 65       | `lea r12, [Qwords]`                                       | It works out the address of `Qwords` and puts this address into `r12`. It only calculates: it does not read the memory. No flag changes. |
| 66       | `mov rdx, [r12+rbx*8]`                                    | It goes to the memory at the address in `r12` plus `rbx` times 8, reads 8 bytes and copies them into `rdx`. The memory keeps its number. The old number in `rdx` is gone. No flag changes. |
| 67       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 68       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 69       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 70       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 71       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 72       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 73       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 74       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 75       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 81       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `sizes` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK047
$ nasm -f elf64 sizes.asm
$ gcc sizes.o -o sizes
$ gdb -q ./sizes
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555140 in main ()
(gdb) x/i $rip
=> 0x555555555140 <main>:    push   rbx
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 47 sizes
```

#### Step 1 of 23, line 50: `push rbx`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c8` becomes `0x7fffffffe9c0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555140` and is now `0x555555555141`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9c0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 2 of 23, line 51: `push r12`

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
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9c0` becomes `0x7fffffffe9b8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555141` and is now `0x555555555143`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 3 of 23, line 52: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555143 <main+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555147     <main+7>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555143` and is now `0x555555555147`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 4 of 23, line 53: `mov ebx, 3`

*always number 3*

```text
(gdb) x/i $rip
=> 0x555555555147 <main+7>:    mov    ebx,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555514c     <main.main_Small>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It puts the number `3` into `ebx`. That fills 4 bytes. Before, `ebx` held `0`. That old number is gone now. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x3`. `rip` was `0x555555555147` and is now `0x55555555514c`. The instruction is 5 bytes long (`bb 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 5 of 23, line 55: `lea r12, [Bytes]`

*load address of the bytes*

```text
(gdb) x/i $rip
=> 0x55555555514c <main.main_Small>:    lea    r12,[rip+0x2ebd]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x555555558010     93824992247824         es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <main.main_Small+7>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r12`. This is the address of `Bytes`.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x555555558010`. `rip` was `0x55555555514c` and is now `0x555555555153`. The instruction is 7 bytes long (`4c 8d 25 bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 6 of 23, line 56: `movzx esi, byte [r12+rbx]`

*3 times 1 byte further*

```text
(gdb) x/i $rip
=> 0x555555555153 <main.main_Small+7>:    movzx  esi,BYTE PTR [r12+rbx*1]
(gdb) x/1xb 0x555555558013
0x555555558013:    0x0d
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x555555558010     93824992247824         es     0x0                0
* rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555158     <main.main_Small+12>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/1xb 0x555555558013
0x555555558013:    0x0d
```

- **What:** First the processor works out the address. `r12` holds `0x555555558010` and `rbx` holds `3`. It calculates `r12+rbx` and gets `0x555555558013`. That is the place that we call `Bytes+3`. It takes the small number 13 (in hex `0xd`) from the memory at `[r12+rbx]` (1 byte) and puts it into the larger `esi` (4 bytes). The new upper bits are filled with 0. The result is 13 (in hex `0xd`).
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0xd`. `rip` was `0x555555555153` and is now `0x555555555158`. The instruction is 5 bytes long (`41 0f b6 34 1c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558013` (`Bytes+3`): `0d`. The lowest byte stands first. Reading does not change them.

#### Step 7 of 23, line 57: `lea r12, [Words]`

*load address of the words*

```text
(gdb) x/i $rip
=> 0x555555555158 <main.main_Small+12>:    lea    r12,[rip+0x2eb5]        # 0x555555558014
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515f     <main.main_Small+19>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558014` goes into `r12`. This is the address of `Words`.
- **Registers:**  `r12` was `0x555555558010` and is now `0x555555558014`. `rip` was `0x555555555158` and is now `0x55555555515f`. The instruction is 7 bytes long (`4c 8d 25 b5 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 8 of 23, line 58: `movzx edx, word [r12+rbx*2]`

*3 times 2 bytes further*

```text
(gdb) x/i $rip
=> 0x55555555515f <main.main_Small+19>:    movzx  edx,WORD PTR [r12+rbx*2]
(gdb) x/2xb 0x55555555801a
0x55555555801a:    0x17    0x00
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
* rdx 0x17               23                     r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555164     <main.main_Small+24>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/2xb 0x55555555801a
0x55555555801a:    0x17    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x555555558014` and `rbx` holds `3`. It calculates `r12+rbx*2` and gets `0x55555555801a`. That is the place that we call `Words+6`. It takes the small number 23 (in hex `0x17`) from the memory at `[r12+rbx*2]` (2 bytes) and puts it into the larger `edx` (4 bytes). The new upper bits are filled with 0. The result is 23 (in hex `0x17`).
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x17`. `rip` was `0x55555555515f` and is now `0x555555555164`. The instruction is 5 bytes long (`41 0f b7 14 5c`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801a` (`Words+6`): `17 00`. The lowest byte stands first. Reading does not change them. As a number that is 23 (in hex `0x17`).

#### Step 9 of 23, line 59: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555164 <main.main_Small+24>:    lea    rdi,[rip+0x2ee1]        # 0x55555555804c
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x17               23                     r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516b     <main.main_Small+31>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555804c` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x1` and is now `0x55555555804c`. `rip` was `0x555555555164` and is now `0x55555555516b`. The instruction is 7 bytes long (`48 8d 3d e1 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 23, line 60: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555516b <main.main_Small+31>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x17               23                     r12 0x555555558014     93824992247828         es     0x0                0
  rsi 0xd                13                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516d     <main.main_Small+33>   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `0xf7e19de8` (with a sign that is -136208920).
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x0`. `rip` was `0x55555555516b` and is now `0x55555555516d`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 23, line 61: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555516d <main.main_Small+33>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555172
(gdb) continue
(gdb) info registers
* rax 0x6                6                    * r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x555555558014     93824992247828         es     0x0                0
* rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555172     <main.main_Large>   gs_base 0x0                0
* r8  0x6                6                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x17` and is now `0x0`. `rsi` was `0xd` and is now `0x7fffffffe800`. `rdi` was `0x55555555804c` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0x6`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x0` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x55555555516d` and is now `0x555555555172`. The instruction is 5 bytes long (`e8 be fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 12 of 23, line 63: `lea r12, [Dwords]`

*load address of the dwords*

```text
(gdb) x/i $rip
=> 0x555555555172 <main.main_Large>:    lea    r12,[rip+0x2ea3]        # 0x55555555801c
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x55555555801c     93824992247836         es     0x0                0
  rsi 0x7fffffffe800     140737488349184        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555179     <main.main_Large+7>   gs_base 0x0                0
  r8  0x6                6                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555801c` goes into `r12`. This is the address of `Dwords`.
- **Registers:**  `r12` was `0x555555558014` and is now `0x55555555801c`. `rip` was `0x555555555172` and is now `0x555555555179`. The instruction is 7 bytes long (`4c 8d 25 a3 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 23, line 64: `mov esi, [r12+rbx*4]`

*3 times 4 bytes further*

```text
(gdb) x/i $rip
=> 0x555555555179 <main.main_Large+7>:    mov    esi,DWORD PTR [r12+rbx*4]
(gdb) x/4xb 0x555555558028
0x555555558028:    0x21    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x55555555801c     93824992247836         es     0x0                0
* rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <main.main_Large+11>   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/4xb 0x555555558028
0x555555558028:    0x21    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x55555555801c` and `rbx` holds `3`. It calculates `r12+rbx*4` and gets `0x555555558028`. That is the place that we call `Dwords+12`. It copies 4 bytes from the memory at `[r12+rbx*4]` into `esi`. The number is 33 (in hex `0x21`). Before, `esi` held `0xffffe800` (with a sign that is -6144). That old number is gone now. The memory at `[r12+rbx*4]` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffe800` and is now `0x21`. `rip` was `0x555555555179` and is now `0x55555555517d`. The instruction is 4 bytes long (`41 8b 34 9c`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558028` (`Dwords+12`): `21 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 33 (in hex `0x21`).

#### Step 14 of 23, line 65: `lea r12, [Qwords]`

*load address of the qwords*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Large+11>:    lea    r12,[rip+0x2ea8]        # 0x55555555802c
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x55555555802c     93824992247852         es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555184     <main.main_Large+18>   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555802c` goes into `r12`. This is the address of `Qwords`.
- **Registers:**  `r12` was `0x55555555801c` and is now `0x55555555802c`. `rip` was `0x55555555517d` and is now `0x555555555184`. The instruction is 7 bytes long (`4c 8d 25 a8 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 23, line 66: `mov rdx, [r12+rbx*8]`

*3 times 8 bytes further*

```text
(gdb) x/i $rip
=> 0x555555555184 <main.main_Large+18>:    mov    rdx,QWORD PTR [r12+rbx*8]
(gdb) x/8xb 0x555555558044
0x555555558044:    0x2b    0x00    0x00    0x00    0x00    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x2b               43                     r12 0x55555555802c     93824992247852         es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555188     <main.main_Large+22>   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
(gdb) x/8xb 0x555555558044
0x555555558044:    0x2b    0x00    0x00    0x00    0x00    0x00    0x00    0x00
```

- **What:** First the processor works out the address. `r12` holds `0x55555555802c` and `rbx` holds `3`. It calculates `r12+rbx*8` and gets `0x555555558044`. That is the place that we call `Qwords+24`. It copies 8 bytes from the memory at `[r12+rbx*8]` into `rdx`. The number is 43 (in hex `0x2b`). Before, `rdx` held `0`. That old number is gone now. The memory at `[r12+rbx*8]` still holds its number, because `mov` only copies.
- **Registers:**  `rdx` was `0x0` and is now `0x2b`. `rip` was `0x555555555184` and is now `0x555555555188`. The instruction is 4 bytes long (`49 8b 14 dc`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558044` (`Qwords+24`): `2b 00 00 00 00 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 43 (in hex `0x2b`).

#### Step 16 of 23, line 67: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x555555555188 <main.main_Large+22>:    lea    rdi,[rip+0x2ebd]        # 0x55555555804c
(gdb) stepi
(gdb) info registers
  rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2b               43                     r12 0x55555555802c     93824992247852         es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
* rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555518f     <main.main_Large+29>   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x55555555804c` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x7fffffffe7d0` and is now `0x55555555804c`. `rip` was `0x555555555188` and is now `0x55555555518f`. The instruction is 7 bytes long (`48 8d 3d bd 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 23, line 68: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x55555555518f <main.main_Large+29>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x2b               43                     r12 0x55555555802c     93824992247852         es     0x0                0
  rsi 0x21               33                     r13 0x1                1                      fs     0x0                0
  rdi 0x55555555804c     93824992247884         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555191     <main.main_Large+31>   gs_base 0x0                0
  r8  0x6                6                      eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x55555555518f` and is now `0x555555555191`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 23, line 69: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555191 <main.main_Large+31>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 3 at 0x555555555196
(gdb) continue
(gdb) info registers
* rax 0x6                6                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                    * r11 0x0                0                      ds     0x0                0
* rdx 0x0                0                      r12 0x55555555802c     93824992247852         es     0x0                0
* rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555196     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0x0                0                    * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: `6`. A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x6`. `rdx` was `0x2b` and is now `0x0`. `rsi` was `0x21` and is now `0x7fffffffe801`. `rdi` was `0x55555555804c` and is now `0x7fffffffe7d0`. `r8` was `0x6` and is now `0x0`. `r10` was `0x1010` and is now `0x1`. `r11` was `0x7ffff7e12ac0` and is now `0x0`. `rip` was `0x555555555191` and is now `0x555555555196`. The instruction is 5 bytes long (`e8 9a fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 19 of 23, line 71: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x555555555196 <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555802c     93824992247852         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555198     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held `6`.
- **Registers:**  `rax` was `0x6` and is now `0x0`. `rip` was `0x555555555196` and is now `0x555555555198`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 23, line 72: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555198 <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x55555555802c     93824992247852         es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555519c     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                    * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x555555555198` and is now `0x55555555519c`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 21 of 23, line 73: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519c <main.main_Pop_Registers+6>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519e     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9b8` becomes `0x7fffffffe9c0`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `r12` was `0x55555555802c` and is now `0x7fffffffeaf8`. `rip` was `0x55555555519c` and is now `0x55555555519e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 22 of 23, line 74: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555519e <main.main_Pop_Registers+8>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c8     0x7fffffffe9c8       * rip    0x55555555519f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555140    0x00007fffffffea30
0x7fffffffe9f8:    0x00007ffff7fe2d46    0x0000000000000000
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9c0` becomes `0x7fffffffe9c8`.
- **Registers:**  `rbx` was `0x3` and is now `0x0`. `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9c8`. `rip` was `0x55555555519e` and is now `0x55555555519f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 23 of 23, line 75: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x55555555519f <main.main_Pop_Registers+9>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x0                0                      r11 0x0                0                      ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffe801     140737488349185        r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9d0     0x7fffffffe9d0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0x0                0                      eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555140
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
0x7fffffffea00:    0x0000000000000000    0x7496671259c7f7e1
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9d0`. `rip` was `0x55555555519f` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9c8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `highest.asm`: the source code

```nasm
;
; FILE: highest.asm
;
; DESCRIPTION:
; Finds the highest number of a list.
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
Scores:
  dd        70, 20, 90, 40, 60                                  ; five scores
Text:
  db        "highest score: %d", 10, 0                          ; line for the result

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Finds the highest number of a list.
;
; @details eax holds the highest one so far. The list must not be empty.
;
; @param   rdi  address of the list
; @param   esi  how many numbers
; @retval  eax  the highest number
;
Highest:
.Highest_Start:
  mov       eax, [rdi]                                          ; begin with the first number
  xor       r10d, r10d                                          ; begin at number 0
.Highest_Next:
  cmp       [rdi+r10*4], eax                                    ; compare with the highest so far
  jle       .Highest_Skip                                       ; branch if it is not higher
  mov       eax, [rdi+r10*4]                                    ; keep it
.Highest_Skip:
  inc       r10d                                                ; go to the next number
  cmp       r10d, esi                                           ; compare with the count
  jl        .Highest_Next                                       ; repeat for all
  ret                                                           ; return to caller

;
; @brief   Shows the highest of five scores.
;
; @details The function gets an address and a count.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  lea       rdi, [Scores]                                       ; load address of the list
  mov       esi, 5                                              ; load the count
  call      Highest                                             ; find it
  mov       esi, eax                                            ; load the result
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
| 22       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 23       | `Scores:`                                                 | A name for the memory that follows. In the code, `Scores` is the address of its first byte, and `[Scores]` is what lies there. |
| 24       | `dd 70, 20, 90, 40, 60`                                   | It writes 5 numbers into memory. `dd` means 4 bytes for each number. |
| 25       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 26       | `db "highest score: %d", 10, 0`                           | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 32       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 43       | `Highest:`                                                | The function `Highest` begins here. What it does: Finds the highest number of a list. |
| 44       | `.Highest_Start:`                                         | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Highest_Start`. |
| 45       | `mov eax, [rdi]`                                          | It goes to the memory at the address in `rdi`, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 46       | `xor r10d, r10d`                                          | It compares `r10d` with itself, bit by bit. Equal bits give 0, so `r10d` becomes 0. This is the short way to write 0 into a register. Writing to `r10d` sets the upper half of `r10` to 0. ZF becomes 1. |
| 47       | `.Highest_Next:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Highest_Next`. |
| 48       | `cmp [rdi+r10*4], eax`                                    | It compares the number in memory at the address in `rdi` plus `r10` times 4 (4 bytes) with the number in `eax`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 49       | `jle .Highest_Skip`                                       | It asks: was the first number less or equal, with a sign? The flags know it: yes means ZF is 1, or SF and OF are different. If yes, the program goes on at `.Highest_Skip`. If no, it simply goes on with the next line. |
| 50       | `mov eax, [rdi+r10*4]`                                    | It goes to the memory at the address in `rdi` plus `r10` times 4, reads 4 bytes and copies them into `eax`. The memory keeps its number. The old number in `eax` is gone. Writing to `eax` sets the upper half of `rax` to 0. No flag changes. |
| 51       | `.Highest_Skip:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Highest_Skip`. |
| 52       | `inc r10d`                                                | It adds 1 to `r10d` (4 bytes). Writing to `r10d` sets the upper half of `r10` to 0. It sets ZF if the result is 0 and SF if it is below 0. CF does not change. |
| 53       | `cmp r10d, esi`                                           | It compares the number in `r10d` (4 bytes) with the number in `esi`. Inside, it subtracts the second from the first, throws the result away and keeps only the flags. A line after it reads them. |
| 54       | `jl .Highest_Next`                                        | It asks: was the first number less than the second, with a sign? The flags know it: yes means SF and OF are different. If yes, the program goes on at `.Highest_Next`. If no, it simply goes on with the next line. |
| 55       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 65       | `main:`                                                   | The function `main` begins here. What it does: Shows the highest of five scores. |
| 66       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 67       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 68       | `lea rdi, [Scores]`                                       | It works out the address of `Scores` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 69       | `mov esi, 5`                                              | It puts the number 5 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 70       | `call Highest`                                            | It calls the function `Highest`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Highest`. When `Highest` is done, its `ret` comes back to the next line. What `Highest` does: Finds the highest number of a list. |
| 71       | `mov esi, eax`                                            | It copies the number in `eax` into `esi`. `eax` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 72       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 73       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 74       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 75       | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 76       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 77       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 78       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 84       | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `highest` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK047
$ nasm -f elf64 highest.asm
$ gcc highest.o -o highest
$ gdb -q ./highest
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555158 in main ()
(gdb) x/i $rip
=> 0x555555555158 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 47 highest
```

#### Step 1 of 40, line 67: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555158 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555515c     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b8`. The processor calculates 0x7fffffffe9b8 − 8 = 0x7fffffffe9b0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555158` and is now `0x55555555515c`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 40, line 68: `lea rdi, [Scores]`

*load address of the list*

```text
(gdb) x/i $rip
=> 0x55555555515c <main+4>:    lea    rdi,[rip+0x2ead]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x7fffffffeae8     140737488349928        r13 0x1                1                      fs     0x0                0
* rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555163     <main+11>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `rdi`. This is the address of `Scores`.
- **Registers:**  `rdi` was `0x1` and is now `0x555555558010`. `rip` was `0x55555555515c` and is now `0x555555555163`. The instruction is 7 bytes long (`48 8d 3d ad 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 40, line 69: `mov esi, 5`

*load the count*

```text
(gdb) x/i $rip
=> 0x555555555163 <main+11>:    mov    esi,0x5
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555168     <main+16>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It puts the number `5` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeae8` (with a sign that is -5400). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeae8` and is now `0x5`. `rip` was `0x555555555163` and is now `0x555555555168`. The instruction is 5 bytes long (`be 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 40, line 70: `call Highest`

*find it*

```text
(gdb) x/i $rip
=> 0x555555555168 <main+16>:    call   0x555555555140 <Highest.Highest_Start>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555140     <Highest.Highest_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x55555555516d`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Highest`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555168` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `6d 51 55 55 55 55 00 00`. As a number that is `0x55555555516d`.

#### Step 5 of 40, line 45: `mov eax, [rdi]`

*begin with the first number*

```text
(gdb) x/i $rip
=> 0x555555555140 <Highest.Highest_Start>:    mov    eax,DWORD PTR [rdi]
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555142     <Highest.Highest_St…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010`. That is the address: `0x555555558010`. That is the place that we call `Scores`. It copies 4 bytes from the memory at `[rdi]` into `eax`. The number is 70 (in hex `0x46`). Before, `eax` held `0xf7e19de8`. That old number is gone now. The memory at `[rdi]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x46`. `rip` was `0x555555555140` and is now `0x555555555142`. The instruction is 2 bytes long (`8b 07`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Scores`): `46 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 70 (in hex `0x46`).

#### Step 6 of 40, line 46: `xor r10d, r10d`

*begin at number 0*

```text
(gdb) x/i $rip
=> 0x555555555142 <Highest.Highest_Start+2>:    xor    r10d,r10d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `r10d`. Before, it held `0`.
- **Registers:**  `rip` was `0x555555555142` and is now `0x555555555145`. The instruction is 3 bytes long (`45 31 d2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 7 of 40, line 48: `cmp [rdi+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x555555555145 <Highest.Highest_Next>:    cmp    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `r10` holds `0`. It calculates `rdi+r10*4` and gets `0x555555558010`. That is the place that we call `Scores`. `cmp` compares the memory at `[rdi+r10*4]`, which holds 70 (in hex `0x46`), with `eax`, which holds 70 (in hex `0x46`). Secretly it subtracts: 70 − 70 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`42 39 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558010` (`Scores`): `46 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 70 (in hex `0x46`).

#### Step 8 of 40, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x555555555149 <Highest.Highest_Next+4>:    jle    0x55555555514f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 1, `SF` = 0, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 40, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555514f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `0`. `inc` adds 1, and now it holds `1`.
- **Registers:**  `r10` was `0x0` and is now `0x1`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. `CF` stays 0. `inc` never touches it. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 40, line 53: `cmp r10d, esi`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555152 <Highest.Highest_Skip+3>:    cmp    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `1`, with `esi`, which holds `5`. Secretly it subtracts: 1 − 5 = -4. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`41 39 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=1`** **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 11 of 40, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555155 <Highest.Highest_Skip+6>:    jl     0x555555555145 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 40, line 48: `cmp [rdi+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x555555555145 <Highest.Highest_Next>:    cmp    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x555555558014
0x555555558014:    0x14    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `r10` holds `1`. It calculates `rdi+r10*4` and gets `0x555555558014`. That is the place that we call `Scores+4`. `cmp` compares the memory at `[rdi+r10*4]`, which holds 20 (in hex `0x14`), with `eax`, which holds 70 (in hex `0x46`). Secretly it subtracts: 20 − 70 = -50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`42 39 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=1` **`PF=0`** `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558014` (`Scores+4`): `14 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 20 (in hex `0x14`).

#### Step 13 of 40, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x555555555149 <Highest.Highest_Next+4>:    jle    0x55555555514f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x1                1                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 40, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555514f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `1`. `inc` adds 1, and now it holds `2`.
- **Registers:**  `r10` was `0x1` and is now `0x2`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 15 of 40, line 53: `cmp r10d, esi`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555152 <Highest.Highest_Skip+3>:    cmp    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `2`, with `esi`, which holds `5`. Secretly it subtracts: 2 − 5 = -3. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`41 39 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 16 of 40, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555155 <Highest.Highest_Skip+6>:    jl     0x555555555145 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 40, line 48: `cmp [rdi+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x555555555145 <Highest.Highest_Next>:    cmp    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x555555558018
0x555555558018:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x5a    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `r10` holds `2`. It calculates `rdi+r10*4` and gets `0x555555558018`. That is the place that we call `Scores+8`. `cmp` compares the memory at `[rdi+r10*4]`, which holds 90 (in hex `0x5a`), with `eax`, which holds 70 (in hex `0x46`). Secretly it subtracts: 90 − 70 = 20. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`42 39 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: **`CF=0`** **`PF=1`** **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Scores+8`): `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 18 of 40, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x555555555149 <Highest.Highest_Next+4>:    jle    0x55555555514f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x46               70                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514b     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514b`. The instruction is 2 bytes long (`7e 04`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 40, line 50: `mov eax, [rdi+r10*4]`

*keep it*

```text
(gdb) x/i $rip
=> 0x55555555514b <Highest.Highest_Next+6>:    mov    eax,DWORD PTR [rdi+r10*4]
(gdb) x/4xb 0x555555558018
0x555555558018:    0x5a    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
* rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x2                2                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x555555558018
0x555555558018:    0x5a    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `r10` holds `2`. It calculates `rdi+r10*4` and gets `0x555555558018`. That is the place that we call `Scores+8`. It copies 4 bytes from the memory at `[rdi+r10*4]` into `eax`. The number is 90 (in hex `0x5a`). Before, `eax` held 70 (in hex `0x46`). That old number is gone now. The memory at `[rdi+r10*4]` still holds its number, because `mov` only copies. `eax` is the lower half of `rax`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rax` was `0x46` and is now `0x5a`. `rip` was `0x55555555514b` and is now `0x55555555514f`. The instruction is 4 bytes long (`42 8b 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558018` (`Scores+8`): `5a 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 90 (in hex `0x5a`).

#### Step 20 of 40, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555514f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `2`. `inc` adds 1, and now it holds `3`.
- **Registers:**  `r10` was `0x2` and is now `0x3`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 0. `inc` never touches it. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 40, line 53: `cmp r10d, esi`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555152 <Highest.Highest_Skip+3>:    cmp    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `3`, with `esi`, which holds `5`. Secretly it subtracts: 3 − 5 = -2. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`41 39 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. It was 0 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: **`CF=1`** **`PF=0`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 22 of 40, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555155 <Highest.Highest_Skip+6>:    jl     0x555555555145 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 23 of 40, line 48: `cmp [rdi+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x555555555145 <Highest.Highest_Next>:    cmp    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x28    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x55555555801c
0x55555555801c:    0x28    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `r10` holds `3`. It calculates `rdi+r10*4` and gets `0x55555555801c`. That is the place that we call `Scores+12`. `cmp` compares the memory at `[rdi+r10*4]`, which holds 40 (in hex `0x28`), with `eax`, which holds 90 (in hex `0x5a`). Secretly it subtracts: 40 − 90 = -50. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`42 39 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x55555555801c` (`Scores+12`): `28 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 40 (in hex `0x28`).

#### Step 24 of 40, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x555555555149 <Highest.Highest_Next+4>:    jle    0x55555555514f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x3                3                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10293            [ CF AF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=0` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 25 of 40, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555514f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10203            [ CF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `3`. `inc` adds 1, and now it holds `4`.
- **Registers:**  `r10` was `0x3` and is now `0x4`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=0` **`AF=0`** `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 26 of 40, line 53: `cmp r10d, esi`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555152 <Highest.Highest_Skip+3>:    cmp    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `4`, with `esi`, which holds `5`. Secretly it subtracts: 4 − 5 = -1. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`41 39 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. It was 0 before. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=1` **`PF=1`** **`AF=1`** `ZF=0` **`SF=1`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 40, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555155 <Highest.Highest_Skip+6>:    jl     0x555555555145 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555145     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10297            [ CF PF AF SF IF RF…
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Next`, which stands further up. So the lines from there on run once more.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555145`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=1` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 40, line 48: `cmp [rdi+r10*4], eax`

*compare with the highest so far*

```text
(gdb) x/i $rip
=> 0x555555555145 <Highest.Highest_Next>:    cmp    DWORD PTR [rdi+r10*4],eax
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555149     <Highest.Highest_Ne…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/4xb 0x555555558020
0x555555558020:    0x3c    0x00    0x00    0x00
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** First the processor works out the address. `rdi` holds `0x555555558010` and `r10` holds `4`. It calculates `rdi+r10*4` and gets `0x555555558020`. That is the place that we call `Scores+16`. `cmp` compares the memory at `[rdi+r10*4]`, which holds 60 (in hex `0x3c`), with `eax`, which holds 90 (in hex `0x5a`). Secretly it subtracts: 60 − 90 = -30. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555145` and is now `0x555555555149`. The instruction is 4 bytes long (`42 39 04 97`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 1, because the highest bit of the result is 1, so with a sign the result is below 0. `CF` = 1, because without a sign the result did not fit: there was a carry or a borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=1` `PF=1` **`AF=0`** `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558020` (`Scores+16`): `3c 00 00 00`. The lowest byte stands first. Reading does not change them. As a number that is 60 (in hex `0x3c`).

#### Step 29 of 40, line 49: `jle .Highest_Skip`

*branch if it is not higher*

```text
(gdb) x/i $rip
=> 0x555555555149 <Highest.Highest_Next+4>:    jle    0x55555555514f <Highest.Highest_Skip>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x4                4                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555514f     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10287            [ CF PF SF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less or equal, with a sign? That is so when ZF is 1, or SF and OF are different. Right now `ZF` = 0, `SF` = 1, `OF` = 0. So the answer is yes. **The jump is taken.** `rip` gets the address of `.Highest_Skip`, and the lines in between are skipped.
- **Registers:**  `rip` was `0x555555555149` and is now `0x55555555514f`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=1` `PF=1` `AF=0` `ZF=0` `SF=1` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 30 of 40, line 52: `inc r10d`

*go to the next number*

```text
(gdb) x/i $rip
=> 0x55555555514f <Highest.Highest_Skip>:    inc    r10d
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                    * r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555152     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10207            [ CF PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `r10d` held `4`. `inc` adds 1, and now it holds `5`.
- **Registers:**  `r10` was `0x4` and is now `0x5`. `rip` was `0x55555555514f` and is now `0x555555555152`. The instruction is 3 bytes long (`41 ff c2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. `CF` stays 1. `inc` never touches it. Now: `CF=1` `PF=1` `AF=0` `ZF=0` **`SF=0`** `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 31 of 40, line 53: `cmp r10d, esi`

*compare with the count*

```text
(gdb) x/i $rip
=> 0x555555555152 <Highest.Highest_Skip+3>:    cmp    r10d,esi
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `cmp` compares `r10d`, which holds `5`, with `esi`, which holds `5`. Secretly it subtracts: 5 − 5 = 0. It throws the result away and keeps only the flags. No register and no memory gets a new number.
- **Registers:**  `rip` was `0x555555555152` and is now `0x555555555155`. The instruction is 3 bytes long (`41 39 f2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. It was 1 before. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: **`CF=0`** `PF=1` `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 32 of 40, line 54: `jl .Highest_Next`

*repeat for all*

```text
(gdb) x/i $rip
=> 0x555555555155 <Highest.Highest_Skip+6>:    jl     0x555555555145 <Highest.Highest_Next>
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555157     <Highest.Highest_Sk…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x000055555555516d    0x0000000000000000
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It asks the flags: is it true that the first number was less, with a sign? That is so when SF and OF are different. Right now `SF` = 0, `OF` = 0. So the answer is no. **The jump is not taken.** The processor simply goes on with the next line.
- **Registers:**  `rip` was `0x555555555155` and is now `0x555555555157`. The instruction is 2 bytes long (`7c ee`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** A jump only reads the flags. They stay as they were. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 33 of 40, line 55: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555157 <Highest.Highest_Skip+8>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5                5                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516d     <main+21>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x55555555516d`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555157` and is now `0x55555555516d`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `6d 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 34 of 40, line 71: `mov esi, eax`

*load the result*

```text
(gdb) x/i $rip
=> 0x55555555516d <main+21>:    mov    esi,eax
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x5a               90                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558010     93824992247824         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555516f     <main+23>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `esi`. The number is 90 (in hex `0x5a`). Before, `esi` held `5`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x5` and is now `0x5a`. `rip` was `0x55555555516d` and is now `0x55555555516f`. The instruction is 2 bytes long (`89 c6`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 35 of 40, line 72: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516f <main+23>:    lea    rdi,[rip+0x2eae]        # 0x555555558024
(gdb) stepi
(gdb) info registers
  rax 0x5a               90                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5a               90                     r13 0x1                1                      fs     0x0                0
* rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555176     <main+30>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558024` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x555555558010` and is now `0x555555558024`. `rip` was `0x55555555516f` and is now `0x555555555176`. The instruction is 7 bytes long (`48 8d 3d ae 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 36 of 40, line 73: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555176 <main+30>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x5                5                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeaf8     140737488349944        r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x5a               90                     r13 0x1                1                      fs     0x0                0
  rdi 0x555555558024     93824992247844         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555178     <main+32>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 90 (in hex `0x5a`).
- **Registers:**  `rax` was `0x5a` and is now `0x0`. `rip` was `0x555555555176` and is now `0x555555555178`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 37 of 40, line 74: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555178 <main+32>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x55555555517d
(gdb) continue
(gdb) info registers
* rax 0x12               18                   * r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
* rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517d     <main.main_Pop_Regi…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 18 (in hex `0x12`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x12`. `rcx` was `0x555555557dc0` and is now `0x0`. `rdx` was `0x7fffffffeaf8` and is now `0x0`. `rsi` was `0x5a` and is now `0x1`. `rdi` was `0x555555558024` and is now `0x7fffffffe7d0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x5` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555178` and is now `0x55555555517d`. The instruction is 5 bytes long (`e8 b3 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 38 of 40, line 76: `xor eax, eax`

*load 0, all is well*

```text
(gdb) x/i $rip
=> 0x55555555517d <main.main_Pop_Registers>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517f     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 18 (in hex `0x12`).
- **Registers:**  `rax` was `0x12` and is now `0x0`. `rip` was `0x55555555517d` and is now `0x55555555517f`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 39 of 40, line 77: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x55555555517f <main.main_Pop_Registers+2>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555183     <main.main_Pop_Regi…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00007ffff7c2a601    0x00007fffffffeaa0
0x7fffffffe9c8:    0x00007fffffffeae8    0x00000001f7fc0000
0x7fffffffe9d8:    0x0000555555555158    0x00007fffffffea20
0x7fffffffe9e8:    0x00007ffff7fe2d46    0x0000000000000000
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9b0`. The processor calculates 0x7fffffffe9b0 + 8 = 0x7fffffffe9b8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555517f` and is now `0x555555555183`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 40 of 40, line 78: `ret`

*return to Linux*

```text
(gdb) x/i $rip
=> 0x555555555183 <main.main_Pop_Registers+6>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x0                0                      r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeae8     140737488349928        es     0x0                0
  rsi 0x1                1                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7d0     140737488349136        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea60     0x7fffffffea60         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x7ffff7c2a601     <__libc_start_call_…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x00007fffffffeaa0    0x00007fffffffeae8
0x7fffffffe9d0:    0x00000001f7fc0000    0x0000555555555158
0x7fffffffe9e0:    0x00007fffffffea20    0x00007ffff7fe2d46
0x7fffffffe9f0:    0x0000000000000000    0x45e55c0b9f0fe5b1
(gdb) x/39xb 0x555555558010
0x555555558010:    0x46    0x00    0x00    0x00    0x14    0x00    0x00    0x00
0x555555558018:    0x5a    0x00    0x00    0x00    0x28    0x00    0x00    0x00
0x555555558020:    0x3c    0x00    0x00    0x00    0x68    0x69    0x67    0x68
0x555555558028:    0x65    0x73    0x74    0x20    0x73    0x63    0x6f    0x72
0x555555558030:    0x65    0x3a    0x20    0x25    0x64    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x7ffff7c2a601`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555183` and is now `0x7ffff7c2a601`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `01 a6 c2 f7 ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

This was the last step of our program. Now `rip` is in the code that called `main`.

---

## `grid.asm`: the source code

```nasm
;
; FILE: grid.asm
;
; DESCRIPTION:
; A map with rows and columns in one long list.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 26, 2026
; UPDATE DATE: December 26, 2026
;

default rel                                                     ; addresses are relative to rip

extern printf                                                   ; writes text on the screen
extern putchar                                                  ; writes one letter on the screen

global main                                                     ; let the linker see main

WIDTH                         equ 8                             ; places in one row

;
; Initialize the .data section.
; The .data section contains data with a value at the start.
;
section .data                                                   ; data section
Map:
  db        "########"                                          ; row 0
  db        "#..#...#"                                          ; row 1
  db        "#..#...#"                                          ; row 2
  db        "#......#"                                          ; row 3
  db        "########"                                          ; row 4
Text:
  db        "column %d, row %d: %c", 10, 0                      ; line for one place

;
; Initialize the .text section.
; The .text section contains executable code.
;
section .text                                                   ; code section

;
; @brief   Loads one place of the map.
;
; @details Every row above has WIDTH places. So row times WIDTH comes first.
;
; @param   edi  the column
; @param   esi  the row
; @retval  eax  the letter of the place
;
Tile_At:
.Tile_At_Load:
  imul      eax, esi, WIDTH                                     ; places in all rows above
  add       eax, edi                                            ; add the column
  lea       r10, [Map]                                          ; load address of the map
  movzx     eax, byte [r10+rax]                                 ; load the letter
  ret                                                           ; return to caller

;
; @brief   Shows one place of the map.
;
; @details It keeps both numbers over the call.
;
; @param   edi  the column
; @param   esi  the row
; @retval  None
;
Show_Tile:
.Show_Tile_Push_Registers:
  push      rbx                                                 ; push rbx to the stack
  push      r12                                                 ; push r12 to the stack
  sub       rsp, 8                                              ; reserve space on the stack
  mov       ebx, edi                                            ; keep the column
  mov       r12d, esi                                           ; keep the row
  call      Tile_At                                             ; load the letter
  mov       ecx, eax                                            ; load the letter
  mov       edx, r12d                                           ; load the row
  mov       esi, ebx                                            ; load the column
  lea       rdi, [Text]                                         ; load address of the line
  xor       eax, eax                                            ; no numbers with a point follow
  call      printf wrt ..plt                                    ; show it
.Show_Tile_Pop_Registers:
  add       rsp, 8                                              ; release the stack
  pop       r12                                                 ; pop r12 from the stack
  pop       rbx                                                 ; pop rbx from the stack
  ret                                                           ; return to caller

;
; @brief   Asks for two places.
;
; @details The first one is a wall, the second one is free.
;
; @param   None
; @retval  eax  0
;
main:
.main_Push_Registers:
  sub       rsp, 8                                              ; reserve space on the stack
  mov       edi, 3                                              ; column 3
  mov       esi, 2                                              ; row 2
  call      Show_Tile                                           ; show it
  mov       edi, 5                                              ; column 5
  mov       esi, 3                                              ; row 3
  call      Show_Tile                                           ; show it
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
| 15       | `extern putchar`                                          | `putchar` is not in this file. The linker finds it in a library. |
| 17       | `global main`                                             | It shows the name `main` to the linker. Without this line the system could not find the beginning of your program. |
| 19       | `WIDTH equ 8`                                             | It gives a number a name: `WIDTH` means `8` from now on. It makes no bytes. NASM writes the number wherever it sees the name. |
| 25       | `section .data`                                           | From here on NASM writes into the part `.data`. It holds data that has a value at the start and can be changed. |
| 26       | `Map:`                                                    | A name for the memory that follows. In the code, `Map` is the address of its first byte, and `[Map]` is what lies there. |
| 27       | `db "########"`                                           | It writes text into memory. `db` means 1 byte for each letter. |
| 28       | `db "#..#...#"`                                           | It writes text into memory. `db` means 1 byte for each letter. |
| 29       | `db "#..#...#"`                                           | It writes text into memory. `db` means 1 byte for each letter. |
| 30       | `db "#......#"`                                           | It writes text into memory. `db` means 1 byte for each letter. |
| 31       | `db "########"`                                           | It writes text into memory. `db` means 1 byte for each letter. |
| 32       | `Text:`                                                   | A name for the memory that follows. In the code, `Text` is the address of its first byte, and `[Text]` is what lies there. |
| 33       | `db "column %d, row %d: %c", 10, 0`                       | It writes text into memory. `db` means 1 byte for each letter. The 10 begins a new line. The 0 at the end says: the text ends here. |
| 39       | `section .text`                                           | From here on NASM writes into the part `.text`. It holds the instructions. It can be run, but not changed. |
| 50       | `Tile_At:`                                                | The function `Tile_At` begins here. What it does: Loads one place of the map. |
| 51       | `.Tile_At_Load:`                                          | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Tile_At_Load`. |
| 52       | `imul eax, esi, WIDTH`                                    | It multiplies the number in `esi` by the number `WIDTH` (that is 8) and puts the product into `eax`. Writing to `eax` sets the upper half of `rax` to 0. CF and OF become 1 if the product does not fit. |
| 53       | `add eax, edi`                                            | It adds the number in `edi` to `eax` (4 bytes). The sum stays in `eax`. Writing to `eax` sets the upper half of `rax` to 0. It sets the flags: ZF if the result is 0, SF if it is below 0, CF if it does not fit without a sign, OF if it does not fit with a sign. |
| 54       | `lea r10, [Map]`                                          | It works out the address of `Map` and puts this address into `r10`. It only calculates: it does not read the memory. No flag changes. |
| 55       | `movzx eax, byte [r10+rax]`                               | It copies the number in memory at the address in `r10` plus `rax` (1 byte) into the larger register `eax`. The new upper bits become 0, so the number stays the same without a sign. No flag changes. |
| 56       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 67       | `Show_Tile:`                                              | The function `Show_Tile` begins here. What it does: Shows one place of the map. |
| 68       | `.Show_Tile_Push_Registers:`                              | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tile_Push_Registers`. |
| 69       | `push rbx`                                                | It puts the number in `rbx` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 70       | `push r12`                                                | It puts the number in `r12` on the stack: first `rsp` becomes 8 smaller, then the number is written to the memory at `rsp`. No flag changes. |
| 71       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 72       | `mov ebx, edi`                                            | It copies the number in `edi` into `ebx`. `edi` keeps its number, the old number in `ebx` is gone. Writing to `ebx` sets the upper half of `rbx` to 0. No flag changes. |
| 73       | `mov r12d, esi`                                           | It copies the number in `esi` into `r12d`. `esi` keeps its number, the old number in `r12d` is gone. Writing to `r12d` sets the upper half of `r12` to 0. No flag changes. |
| 74       | `call Tile_At`                                            | It calls the function `Tile_At`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Tile_At`. When `Tile_At` is done, its `ret` comes back to the next line. What `Tile_At` does: Loads one place of the map. |
| 75       | `mov ecx, eax`                                            | It copies the number in `eax` into `ecx`. `eax` keeps its number, the old number in `ecx` is gone. Writing to `ecx` sets the upper half of `rcx` to 0. No flag changes. |
| 76       | `mov edx, r12d`                                           | It copies the number in `r12d` into `edx`. `r12d` keeps its number, the old number in `edx` is gone. Writing to `edx` sets the upper half of `rdx` to 0. No flag changes. |
| 77       | `mov esi, ebx`                                            | It copies the number in `ebx` into `esi`. `ebx` keeps its number, the old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 78       | `lea rdi, [Text]`                                         | It works out the address of `Text` and puts this address into `rdi`. It only calculates: it does not read the memory. No flag changes. |
| 79       | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 80       | `call printf wrt ..plt`                                   | It calls the function `printf`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `printf`. When `printf` is done, its `ret` comes back to the next line. What `printf` does: writes text on the screen. The words `wrt ..plt` let the linker find it in a library. |
| 81       | `.Show_Tile_Pop_Registers:`                               | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.Show_Tile_Pop_Registers`. |
| 82       | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 83       | `pop r12`                                                 | It takes the top number from the stack and puts it into `r12`, then `rsp` becomes 8 larger. No flag changes. |
| 84       | `pop rbx`                                                 | It takes the top number from the stack and puts it into `rbx`, then `rsp` becomes 8 larger. No flag changes. |
| 85       | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 95       | `main:`                                                   | The function `main` begins here. What it does: Asks for two places. |
| 96       | `.main_Push_Registers:`                                   | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Push_Registers`. |
| 97       | `sub rsp, 8`                                              | It makes `rsp` 8 smaller. That takes 8 bytes of room on the stack for this function. The flags change, but nobody reads them here. |
| 98       | `mov edi, 3`                                              | It puts the number 3 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 99       | `mov esi, 2`                                              | It puts the number 2 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 100      | `call Show_Tile`                                          | It calls the function `Show_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tile`. When `Show_Tile` is done, its `ret` comes back to the next line. What `Show_Tile` does: Shows one place of the map. |
| 101      | `mov edi, 5`                                              | It puts the number 5 into `edi`. The old number in `edi` is gone. Writing to `edi` sets the upper half of `rdi` to 0. No flag changes. |
| 102      | `mov esi, 3`                                              | It puts the number 3 into `esi`. The old number in `esi` is gone. Writing to `esi` sets the upper half of `rsi` to 0. No flag changes. |
| 103      | `call Show_Tile`                                          | It calls the function `Show_Tile`: the processor puts the address of the next line on the stack (`rsp` becomes 8 smaller) and jumps to `Show_Tile`. When `Show_Tile` is done, its `ret` comes back to the next line. What `Show_Tile` does: Shows one place of the map. |
| 104      | `.main_Pop_Registers:`                                    | A name for this place, called a label. It makes no bytes. Jumps inside the function can go to `.main_Pop_Registers`. |
| 105      | `xor eax, eax`                                            | It compares `eax` with itself, bit by bit. Equal bits give 0, so `eax` becomes 0. This is the short way to write 0 into a register. Writing to `eax` sets the upper half of `rax` to 0. ZF becomes 1. |
| 106      | `add rsp, 8`                                              | It adds 8 to `rsp`. That gives back the room on the stack that the function took at its beginning. The flags change, but nobody reads them here. |
| 107      | `ret`                                                     | It goes back to the one who called this function: it takes the return address from the top of the stack, `rsp` becomes 8 larger, and `rip` gets that address. |
| 113      | `section .note.GNU-stack noalloc noexec nowrite progbits` | A note for the Linux linker: this program needs no code on its stack. |

## `grid` in `gdb`

Open the terminal. Build the program, and start it in `gdb`. Then type the lines behind `(gdb)`:

```bash
$ cd ~/AFZLE/WEEK047
$ nasm -f elf64 grid.asm
$ gcc grid.o -o grid
$ gdb -q ./grid
(gdb) set disassembly-flavor intel
(gdb) break *main
(gdb) run
Breakpoint 1, 0x0000555555555180 in main ()
(gdb) x/i $rip
=> 0x555555555180 <main>:    sub    rsp,0x8
```

`gdb` writes some more lines in between. If it asks about `debuginfod`, type `n` and press Enter. The program stands still now, and nothing of `main` has run yet. For every step you type the four commands of the black boxes: `stepi`, `info registers`, `x/8xg $rsp`, and `x/i $rip` for the next instruction. `quit` and `y` bring you back to the terminal. From the folder `~/AFZLE` this one line does the same:

```bash
$ ./step.sh 47 grid
```

#### Step 1 of 52, line 97: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555180 <main>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
  rdi 0x1                1                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555184     <main+4>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9c8`. The processor calculates 0x7fffffffe9c8 − 8 = 0x7fffffffe9c0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9c8` and is now `0x7fffffffe9c0`. `rip` was `0x555555555180` and is now `0x555555555184`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 2 of 52, line 98: `mov edi, 3`

*column 3*

```text
(gdb) x/i $rip
=> 0x555555555184 <main+4>:    mov    edi,0x3
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x7fffffffeaf8     140737488349944        r13 0x1                1                      fs     0x0                0
* rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555189     <main+9>            gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `3` into `edi`. That fills 4 bytes. Before, `edi` held `1`. That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x1` and is now `0x3`. `rip` was `0x555555555184` and is now `0x555555555189`. The instruction is 5 bytes long (`bf 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 3 of 52, line 99: `mov esi, 2`

*row 2*

```text
(gdb) x/i $rip
=> 0x555555555189 <main+9>:    mov    esi,0x2
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555518e     <main+14>           gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `2` into `esi`. That fills 4 bytes. Before, `esi` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x7fffffffeaf8` and is now `0x2`. `rip` was `0x555555555189` and is now `0x55555555518e`. The instruction is 5 bytes long (`be 02 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 4 of 52, line 100: `call Show_Tile`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555518e <main+14>:    call   0x555555555152 <Show_Tile.Show_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555152     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555180    0x00007fffffffea30
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555193`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555518e` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `93 51 55 55 55 55 00 00`. As a number that is `0x555555555193`.

#### Step 5 of 52, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555152 <Show_Tile.Show_Tile_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555152` and is now `0x555555555153`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 6 of 52, line 70: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show_Tile.Show_Tile_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

#### Step 7 of 52, line 71: `sub rsp, 8`

*reserve space on the stack*

```text
(gdb) x/i $rip
=> 0x555555555155 <Show_Tile.Show_Tile_Push_Registers+3>:    sub    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x0                0                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555159     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a8`. The processor calculates 0x7fffffffe9a8 − 8 = 0x7fffffffe9a0 and puts the result into `rsp`. It makes room on the stack: 8 bytes. The stack grows toward smaller addresses, so we subtract.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9a0`. `rip` was `0x555555555155` and is now `0x555555555159`. The instruction is 4 bytes long (`48 83 ec 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 1, because the lowest byte of the result has an even number of ones. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 8 of 52, line 72: `mov ebx, edi`

*keep the column*

```text
(gdb) x/i $rip
=> 0x555555555159 <Show_Tile.Show_Tile_Push_Registers+7>:    mov    ebx,edi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
* rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515b     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `edi` into `ebx`. The number is `3`. Before, `ebx` held `0`. That old number is gone now. `edi` still holds its number, because `mov` only copies. `ebx` is the lower half of `rbx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rbx` was `0x0` and is now `0x3`. `rip` was `0x555555555159` and is now `0x55555555515b`. The instruction is 2 bytes long (`89 fb`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 9 of 52, line 73: `mov r12d, esi`

*keep the row*

```text
(gdb) x/i $rip
=> 0x55555555515b <Show_Tile.Show_Tile_Push_Registers+9>:    mov    r12d,esi
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960      * r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555515e     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `esi` into `r12d`. The number is `2`. Before, `r12d` held `0xffffeaf8` (with a sign that is -5384). That old number is gone now. `esi` still holds its number, because `mov` only copies. `r12d` is the lower half of `r12`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `r12` was `0x7fffffffeaf8` and is now `0x2`. `rip` was `0x55555555515b` and is now `0x55555555515e`. The instruction is 3 bytes long (`41 89 f4`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 10 of 52, line 74: `call Tile_At`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555515e <Show_Tile.Show_Tile_Push_Registers+12>:    call   0x555555555140 <Tile_At.Tile_At_Load>
(gdb) stepi
(gdb) info registers
  rax 0x7ffff7e19de8     140737352146408        r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555140     <Tile_At.Tile_At_Lo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10206            [ PF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555163    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x555555555163`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Tile_At`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe998`. `rip` was `0x55555555515e` and is now `0x555555555140`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=1` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe998`, holds `63 51 55 55 55 55 00 00`. As a number that is `0x555555555163`.

#### Step 11 of 52, line 52: `imul eax, esi, WIDTH`

*places in all rows above*

```text
(gdb) x/i $rip
=> 0x555555555140 <Tile_At.Tile_At_Load>:    imul   eax,esi,0x8
(gdb) stepi
(gdb) info registers
* rax 0x10               16                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555143     <Tile_At.Tile_At_Lo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555163    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It multiplies with a sign: 2 × 8 = 16. The result goes into `eax`.
- **Registers:**  `rax` was `0x7ffff7e19de8` and is now `0x10`. `rip` was `0x555555555140` and is now `0x555555555143`. The instruction is 3 bytes long (`6b c6 08`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** `CF` and `OF` are 0: the result fitted. The other flags have no meaning after `imul`. Now: `CF=0` **`PF=0`** `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 12 of 52, line 53: `add eax, edi`

*add the column*

```text
(gdb) x/i $rip
=> 0x555555555143 <Tile_At.Tile_At_Load+3>:    add    eax,edi
(gdb) stepi
(gdb) info registers
* rax 0x13               19                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x0                0                      ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555145     <Tile_At.Tile_At_Lo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555163    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `eax` held 16 (in hex `0x10`). `edi` holds `3`. The processor calculates 16 + 3 = 19 and puts the result into `eax`.
- **Registers:**  `rax` was `0x10` and is now `0x13`. `rip` was `0x555555555143` and is now `0x555555555145`. The instruction is 2 bytes long (`01 f8`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 13 of 52, line 54: `lea r10, [Map]`

*load address of the map*

```text
(gdb) x/i $rip
=> 0x555555555145 <Tile_At.Tile_At_Load+5>:    lea    r10,[rip+0x2ec4]        # 0x555555558010
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                    * r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x55555555514c     <Tile_At.Tile_At_Lo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555163    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558010` goes into `r10`. This is the address of `Map`.
- **Registers:**  `r10` was `0x0` and is now `0x555555558010`. `rip` was `0x555555555145` and is now `0x55555555514c`. The instruction is 7 bytes long (`4c 8d 15 c4 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 14 of 52, line 55: `movzx eax, byte [r10+rax]`

*load the letter*

```text
(gdb) x/i $rip
=> 0x55555555514c <Tile_At.Tile_At_Load+12>:    movzx  eax,BYTE PTR [r10+rax*1]
(gdb) x/1xb 0x555555558023
0x555555558023:    0x23
(gdb) stepi
(gdb) info registers
* rax 0x23               35                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe998     0x7fffffffe998       * rip    0x555555555151     <Tile_At.Tile_At_Lo…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe998:    0x0000555555555163    0x0000000000000000
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
(gdb) x/1xb 0x555555558023
0x555555558023:    0x23
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** First the processor works out the address. `r10` holds `0x555555558010` and `rax` holds 19 (in hex `0x13`). It calculates `r10+rax` and gets `0x555555558023`. That is the place that we call `Map+19`. It takes the small number 35 (in hex `0x23`) from the memory at `[r10+rax]` (1 byte) and puts it into the larger `eax` (4 bytes). The new upper bits are filled with 0. The result is 35 (in hex `0x23`).
- **Registers:**  `rax` was `0x13` and is now `0x23`. `rip` was `0x55555555514c` and is now `0x555555555151`. The instruction is 5 bytes long (`41 0f b6 04 02`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the bytes at `0x555555558023` (`Map+19`): `23`. The lowest byte stands first. Reading does not change them.

#### Step 15 of 52, line 56: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x555555555151 <Tile_At.Tile_At_Load+17>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x555555557dc0     93824992247232         r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555163     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555163`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe998` and is now `0x7fffffffe9a0`. `rip` was `0x555555555151` and is now `0x555555555163`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe998`. There stood `63 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 16 of 52, line 75: `mov ecx, eax`

*load the letter*

```text
(gdb) x/i $rip
=> 0x555555555163 <Show_Tile.Show_Tile_Push_Registers+17>:    mov    ecx,eax
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
* rcx 0x23               35                     r11 0x203              515                    ds     0x0                0
  rdx 0x7fffffffeb08     140737488349960        r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555165     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `eax` into `ecx`. The number is 35 (in hex `0x23`). Before, `ecx` held `0x55557dc0`. That old number is gone now. `eax` still holds its number, because `mov` only copies. `ecx` is the lower half of `rcx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rcx` was `0x555555557dc0` and is now `0x23`. `rip` was `0x555555555163` and is now `0x555555555165`. The instruction is 2 bytes long (`89 c1`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 17 of 52, line 76: `mov edx, r12d`

*load the row*

```text
(gdb) x/i $rip
=> 0x555555555165 <Show_Tile.Show_Tile_Push_Registers+19>:    mov    edx,r12d
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x23               35                     r11 0x203              515                    ds     0x0                0
* rdx 0x2                2                      r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555168     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `r12d` into `edx`. The number is `2`. Before, `edx` held `0xffffeb08` (with a sign that is -5368). That old number is gone now. `r12d` still holds its number, because `mov` only copies. `edx` is the lower half of `rdx`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdx` was `0x7fffffffeb08` and is now `0x2`. `rip` was `0x555555555165` and is now `0x555555555168`. The instruction is 3 bytes long (`44 89 e2`), so the next one begins 3 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 18 of 52, line 77: `mov esi, ebx`

*load the column*

```text
(gdb) x/i $rip
=> 0x555555555168 <Show_Tile.Show_Tile_Push_Registers+22>:    mov    esi,ebx
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x23               35                     r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x2                2                      es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x3                3                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x55555555516a     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It copies 4 bytes from `ebx` into `esi`. The number is `3`. Before, `esi` held `2`. That old number is gone now. `ebx` still holds its number, because `mov` only copies. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x3`. `rip` was `0x555555555168` and is now `0x55555555516a`. The instruction is 2 bytes long (`89 de`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 19 of 52, line 78: `lea rdi, [Text]`

*load address of the line*

```text
(gdb) x/i $rip
=> 0x55555555516a <Show_Tile.Show_Tile_Push_Registers+24>:    lea    rdi,[rip+0x2ec7]        # 0x555555558038
(gdb) stepi
(gdb) info registers
  rax 0x23               35                     r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x23               35                     r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x2                2                      es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
* rdi 0x555555558038     93824992247864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555171     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840        eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `lea` looks like it reads memory, but it does not. It only calculates the address and keeps it. NASM already knew how far that place is away from this instruction. The result `0x555555558038` goes into `rdi`. This is the address of `Text`.
- **Registers:**  `rdi` was `0x3` and is now `0x555555558038`. `rip` was `0x55555555516a` and is now `0x555555555171`. The instruction is 7 bytes long (`48 8d 3d c7 2e 00 00`), so the next one begins 7 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `lea` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 20 of 52, line 79: `xor eax, eax`

*no numbers with a point follow*

```text
(gdb) x/i $rip
=> 0x555555555171 <Show_Tile.Show_Tile_Push_Registers+31>:    xor    eax,eax
(gdb) stepi
(gdb) info registers
* rax 0x0                0                      r9  0x7ffff7e13fa0     140737352122272        cs     0x33               51
  rbx 0x3                3                      r10 0x555555558010     93824992247824         ss     0x2b               43
  rcx 0x23               35                     r11 0x203              515                    ds     0x0                0
  rdx 0x2                2                      r12 0x2                2                      es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x555555558038     93824992247864         r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555173     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0x7ffff7e12680     140737352115840      * eflags 0x10246            [ PF ZF IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** A number `xor` itself is always 0, because every bit is equal to itself. So this is a short way to put 0 into `eax`. Before, it held 35 (in hex `0x23`).
- **Registers:**  `rax` was `0x23` and is now `0x0`. `rip` was `0x555555555171` and is now `0x555555555173`. The instruction is 2 bytes long (`31 c0`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 1, because the result is 0. It was 0 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because this kind of instruction always clears it. `OF` = 0, because this kind of instruction always clears it. `PF` = 1, because the lowest byte of the result has an even number of ones. It was 0 before. Now: `CF=0` **`PF=1`** `AF=0` **`ZF=1`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 21 of 52, line 80: `call printf wrt ..plt`

*show it*

```text
(gdb) x/i $rip
=> 0x555555555173 <Show_Tile.Show_Tile_Push_Registers+33>:    call   0x555555555030 <printf@plt>
(gdb) tbreak *$rip+5
Temporary breakpoint 2 at 0x555555555178
(gdb) continue
(gdb) info registers
* rax 0x13               19                   * r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                    * r10 0x1010             4112                   ss     0x2b               43
* rcx 0x0                0                    * r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
* rdx 0x0                0                      r12 0x2                2                      es     0x0                0
* rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9a0     0x7fffffffe9a0       * rip    0x555555555178     <Show_Tile.Show_Til…   gs_base 0x0                0
* r8  0xa                10                   * eflags 0x246              [ PF ZF IF ]
(gdb) x/8xg $rsp
0x7fffffffe9a0:    0x0000000000000000    0x00007fffffffeaf8
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It calls a function that we did not write: `printf wrt ..plt`. Inside of it thousands of instructions may run. So we do not go in. A label stands right behind the call, and there `nexti` does not stop. So we set a breakpoint for one use at the next instruction, with `tbreak`, and type `continue`. The whole function runs, and we stop on the line after the call. When it comes back, `rax` holds what the function gives back: 19 (in hex `0x13`). A function may use the other registers for itself. That is why several of them have new numbers now. They are left over, and we must not count on them.
- **Registers:**  `rax` was `0x0` and is now `0x13`. `rcx` was `0x23` and is now `0x0`. `rdx` was `0x2` and is now `0x0`. `rsi` was `0x3` and is now `0x2`. `rdi` was `0x555555558038` and is now `0x7fffffffe7c0`. `r8` was `0x7ffff7e12680` and is now `0xa`. `r9` was `0x7ffff7e13fa0` and is now `0x0`. `r10` was `0x555555558010` and is now `0x1010`. `r11` was `0x203` and is now `0x7ffff7e12ac0`. `rip` was `0x555555555173` and is now `0x555555555178`. The instruction is 5 bytes long (`e8 b8 fe ff ff`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** The function has used the flags for itself. Never count on them after a `call`. Now: `CF=0` `PF=1` `AF=0` `ZF=1` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The function that we called has used memory for itself. What you see here is the stack after it came back.

#### Step 22 of 52, line 82: `add rsp, 8`

*release the stack*

```text
(gdb) x/i $rip
=> 0x555555555178 <Show_Tile.Show_Tile_Pop_Registers>:    add    rsp,0x8
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x2                2                      es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x55555555517c     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0xa                10                   * eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** `rsp` held `0x7fffffffe9a0`. The processor calculates 0x7fffffffe9a0 + 8 = 0x7fffffffe9a8 and puts the result into `rsp`. It gives 8 bytes of the stack back.
- **Registers:**  `rsp` was `0x7fffffffe9a0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555178` and is now `0x55555555517c`. The instruction is 4 bytes long (`48 83 c4 08`), so the next one begins 4 bytes later. All other registers keep their numbers.
- **Flags:** `ZF` = 0, because the result is not 0. It was 1 before. `SF` = 0, because the highest bit of the result is 0, so with a sign the result is not below 0. `CF` = 0, because without a sign the result fitted, there was no carry and no borrow. `OF` = 0, because with a sign the result fitted. `PF` = 0, because the lowest byte of the result has an odd number of ones. It was 1 before. Now: `CF=0` **`PF=0`** `AF=0` **`ZF=0`** `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** `rsp` points to another place now, so the window on the stack shows other places. No byte in memory has changed.

#### Step 23 of 52, line 83: `pop r12`

*pop r12 from the stack*

```text
(gdb) x/i $rip
=> 0x55555555517c <Show_Tile.Show_Tile_Pop_Registers+4>:    pop    r12
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x3                3                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                    * r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x55555555517e     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x0000555555555193
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `r12`: `0x7fffffffeaf8`. Then `rsp` becomes 8 larger: `0x7fffffffe9a8` becomes `0x7fffffffe9b0`.
- **Registers:**  `rsp` was `0x7fffffffe9a8` and is now `0x7fffffffe9b0`. `r12` was `0x2` and is now `0x7fffffffeaf8`. `rip` was `0x55555555517c` and is now `0x55555555517e`. The instruction is 2 bytes long (`41 5c`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9a8`. There stood `f8 ea ff ff ff 7f 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 24 of 52, line 84: `pop rbx`

*pop rbx from the stack*

```text
(gdb) x/i $rip
=> 0x55555555517e <Show_Tile.Show_Tile_Pop_Registers+6>:    pop    rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
* rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x55555555517f     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x0000555555555193    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555180    0x00007fffffffea30
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it reads the 8 bytes at the top of the stack, where `rsp` points, and puts them into `rbx`: `0`. Then `rsp` becomes 8 larger: `0x7fffffffe9b0` becomes `0x7fffffffe9b8`.
- **Registers:**  `rbx` was `0x3` and is now `0x0`. `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555517e` and is now `0x55555555517f`. The instruction is 1 byte long (`5b`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b0`. There stood `00 00 00 00 00 00 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 25 of 52, line 85: `ret`

*return to caller*

```text
(gdb) x/i $rip
=> 0x55555555517f <Show_Tile.Show_Tile_Pop_Registers+7>:    ret
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
  rdi 0x7fffffffe7c0     140737488349120        r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555193     <main+19>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It takes the 8 bytes at the top of the stack. They are the way back that a `call` left there: `0x555555555193`. They go into `rip`, and `rsp` becomes 8 larger. So the processor goes on behind the `call`.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9c0`. `rip` was `0x55555555517f` and is now `0x555555555193`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The step reads the top of the stack, at `0x7fffffffe9b8`. There stood `93 51 55 55 55 55 00 00`. Then `rsp` moves up. The old bytes stay where they are, but nobody uses them any more.

#### Step 26 of 52, line 101: `mov edi, 5`

*column 5*

```text
(gdb) x/i $rip
=> 0x555555555193 <main+19>:    mov    edi,0x5
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x2                2                      r13 0x1                1                      fs     0x0                0
* rdi 0x5                5                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x555555555198     <main+24>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `5` into `edi`. That fills 4 bytes. Before, `edi` held `0xffffe7c0` (with a sign that is -6208). That old number is gone now. `edi` is the lower half of `rdi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rdi` was `0x7fffffffe7c0` and is now `0x5`. `rip` was `0x555555555193` and is now `0x555555555198`. The instruction is 5 bytes long (`bf 05 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 27 of 52, line 102: `mov esi, 3`

*row 3*

```text
(gdb) x/i $rip
=> 0x555555555198 <main+24>:    mov    esi,0x3
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
* rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x5                5                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
  rsp 0x7fffffffe9c0     0x7fffffffe9c0       * rip    0x55555555519d     <main+29>           gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
0x7fffffffe9f0:    0x00007fffffffea30    0x00007ffff7fe2d46
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It puts the number `3` into `esi`. That fills 4 bytes. Before, `esi` held `2`. That old number is gone now. `esi` is the lower half of `rsi`. Writing to a 4-byte register always sets the upper half to 0.
- **Registers:**  `rsi` was `0x2` and is now `0x3`. `rip` was `0x555555555198` and is now `0x55555555519d`. The instruction is 5 bytes long (`be 03 00 00 00`), so the next one begins 5 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. `mov` never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** This step does not touch the memory.

#### Step 28 of 52, line 103: `call Show_Tile`

*show it*

```text
(gdb) x/i $rip
=> 0x55555555519d <main+29>:    call   0x555555555152 <Show_Tile.Show_Tile_Push_Registers>
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x5                5                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b8     0x7fffffffe9b8       * rip    0x555555555152     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b8:    0x00005555555551a2    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
0x7fffffffe9e8:    0x0000555555555180    0x00007fffffffea30
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First it writes the way back onto the stack: `0x5555555551a2`, the address of the line after this `call`. `rsp` becomes 8 smaller for that. Then it jumps to `Show_Tile`. Look at the first number of `x/8xg $rsp`: there stands the way back.
- **Registers:**  `rsp` was `0x7fffffffe9c0` and is now `0x7fffffffe9b8`. `rip` was `0x55555555519d` and is now `0x555555555152`. So the program goes on at another place, and not at the next line. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b8`, holds `a2 51 55 55 55 55 00 00`. As a number that is `0x5555555551a2`.

#### Step 29 of 52, line 69: `push rbx`

*push rbx to the stack*

```text
(gdb) x/i $rip
=> 0x555555555152 <Show_Tile.Show_Tile_Push_Registers>:    push   rbx
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x5                5                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9b0     0x7fffffffe9b0       * rip    0x555555555153     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9b0:    0x0000000000000000    0x00005555555551a2
0x7fffffffe9c0:    0x0000000000000000    0x00007ffff7c2a601
0x7fffffffe9d0:    0x00007fffffffeab0    0x00007fffffffeaf8
0x7fffffffe9e0:    0x00000001f7fc0000    0x0000555555555180
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b8` becomes `0x7fffffffe9b0`. Then the number `0` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b8` and is now `0x7fffffffe9b0`. `rip` was `0x555555555152` and is now `0x555555555153`. The instruction is 1 byte long (`53`), so the next one begins 1 byte later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9b0`, holds `00 00 00 00 00 00 00 00`. As a number that is `0`.

#### Step 30 of 52, line 70: `push r12`

*push r12 to the stack*

```text
(gdb) x/i $rip
=> 0x555555555153 <Show_Tile.Show_Tile_Push_Registers+1>:    push   r12
(gdb) stepi
(gdb) info registers
  rax 0x13               19                     r9  0x0                0                      cs     0x33               51
  rbx 0x0                0                      r10 0x1010             4112                   ss     0x2b               43
  rcx 0x0                0                      r11 0x7ffff7e12ac0     140737352116928        ds     0x0                0
  rdx 0x0                0                      r12 0x7fffffffeaf8     140737488349944        es     0x0                0
  rsi 0x3                3                      r13 0x1                1                      fs     0x0                0
  rdi 0x5                5                      r14 0x7ffff7ffd000     140737354125312        gs     0x0                0
  rbp 0x7fffffffea70     0x7fffffffea70         r15 0x555555557dc0     93824992247232         fs_base 0x7ffff7fa3740     140737353758528
* rsp 0x7fffffffe9a8     0x7fffffffe9a8       * rip    0x555555555155     <Show_Tile.Show_Til…   gs_base 0x0                0
  r8  0xa                10                     eflags 0x10202            [ IF RF ]
(gdb) x/8xg $rsp
0x7fffffffe9a8:    0x00007fffffffeaf8    0x0000000000000000
0x7fffffffe9b8:    0x00005555555551a2    0x0000000000000000
0x7fffffffe9c8:    0x00007ffff7c2a601    0x00007fffffffeab0
0x7fffffffe9d8:    0x00007fffffffeaf8    0x00000001f7fc0000
(gdb) x/63xb 0x555555558010
0x555555558010:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558018:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558020:    0x23    0x2e    0x2e    0x23    0x2e    0x2e    0x2e    0x23
0x555555558028:    0x23    0x2e    0x2e    0x2e    0x2e    0x2e    0x2e    0x23
0x555555558030:    0x23    0x23    0x23    0x23    0x23    0x23    0x23    0x23
0x555555558038:    0x63    0x6f    0x6c    0x75    0x6d    0x6e    0x20    0x25
0x555555558040:    0x64    0x2c    0x20    0x72    0x6f    0x77    0x20    0x25
0x555555558048:    0x64    0x3a    0x20    0x25    0x63    0x0a    0x00
```

- **What:** It does two things. First `rsp` becomes 8 smaller: `0x7fffffffe9b0` becomes `0x7fffffffe9a8`. Then the number `0x7fffffffeaf8` is written to that place in memory. It is the new top of the stack.
- **Registers:**  `rsp` was `0x7fffffffe9b0` and is now `0x7fffffffe9a8`. `rip` was `0x555555555153` and is now `0x555555555155`. The instruction is 2 bytes long (`41 54`), so the next one begins 2 bytes later. All other registers keep their numbers.
- **Flags:** No flag changes. This instruction never touches the flags. Now: `CF=0` `PF=0` `AF=0` `ZF=0` `SF=0` `IF=1` `DF=0` `OF=0`
- **Memory:** The stack has grown by 8 bytes. The new top, at `0x7fffffffe9a8`, holds `f8 ea ff ff ff 7f 00 00`. As a number that is `0x7fffffffeaf8`.

**This page shows the steps 1 to 30 of the 52 steps of `grid`.** You find all of them in the extra book [34-arrays.pdf](../textbook/steps/34-arrays.pdf).

---

## More Programs

The extra book [34-arrays.pdf](../textbook/steps/34-arrays.pdf) shows the steps of the other programs of this chapter, too: `broken` (10), `count` (43), `fixed` (10), `gaps` (26), `order` (27), `reverse` (96), `walls` (374).

[Back to Week 47](WEEK047.md)
